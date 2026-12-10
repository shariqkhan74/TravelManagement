-- ============================================================================
-- TravelManagement (Database: Shariq) - Stored Procedures (Forex, POS, Banking, Reports)
-- ============================================================================

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- 1. MONEY EXCHANGE (BUY / SELL) & CURRENCY STOCK
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_MoneyExchange_Create
    @ExchangeType   NVARCHAR(10),
    @CustomerId     INT = NULL,
    @CustomerName   NVARCHAR(150),
    @CustomerPhone  NVARCHAR(30) = NULL,
    @PassportOrIdNo NVARCHAR(50) = NULL,
    @CurrencyId     INT,
    @ForeignAmount  DECIMAL(18,4),
    @ExchangeRate   DECIMAL(18,6),
    @PaymentMode    NVARCHAR(20),
    @BankId         INT = NULL,
    @ExchangeDate   DATE,
    @Remarks        NVARCHAR(400) = NULL,
    @CreatedBy      INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @ExchangeType NOT IN (N'BUY', N'SELL') THROW 50201, N'Invalid exchange type.', 1;
    IF @ForeignAmount <= 0 OR @ExchangeRate <= 0 THROW 50202, N'Foreign amount and rate must be positive.', 1;
    IF @PaymentMode = N'Bank' AND (@BankId IS NULL OR @BankId = 0) THROW 50203, N'Select a bank account for bank mode.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyId = @CurrencyId AND IsBaseCurrency = 1)
        THROW 50204, N'Cannot trade base currency against itself.', 1;

    DECLARE @LocalAmount DECIMAL(18,2) = ROUND(@ForeignAmount * @ExchangeRate, 2);
    DECLARE @CashAcc  INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');
    DECLARE @BankAcc  INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
    DECLARE @ForexAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1004');
    DECLARE @FxRevAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'4006');
    DECLARE @FxCogAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'5002');

    BEGIN TRAN;
        DECLARE @CurrQty DECIMAL(18,4) = 0, @AvgCost DECIMAL(18,6) = 0;
        SELECT @CurrQty = AvailableQty, @AvgCost = AvgCostRate
        FROM dbo.CurrencyStock WITH (UPDLOCK, HOLDLOCK)
        WHERE CurrencyId = @CurrencyId;

        IF @CurrQty IS NULL
        BEGIN
            INSERT INTO dbo.CurrencyStock (CurrencyId, AvailableQty, AvgCostRate, LastUpdatedBy)
            VALUES (@CurrencyId, 0, 0, @CreatedBy);
            SET @CurrQty = 0;
            SET @AvgCost = 0;
        END

        DECLARE @NewQty DECIMAL(18,4), @NewAvgCost DECIMAL(18,6), @CostRate DECIMAL(18,6) = 0, @ProfitAmt DECIMAL(18,2) = 0;
        DECLARE @CurrencyCode NVARCHAR(10) = (SELECT CurrencyCode FROM dbo.Currencies WHERE CurrencyId = @CurrencyId);

        IF @ExchangeType = N'BUY'
        BEGIN
            SET @NewQty = @CurrQty + @ForeignAmount;
            SET @NewAvgCost = CASE WHEN @NewQty > 0
                THEN ((@CurrQty * @AvgCost) + @LocalAmount) / @NewQty
                ELSE @ExchangeRate END;
            SET @CostRate = @ExchangeRate;
            SET @ProfitAmt = 0;

            UPDATE dbo.CurrencyStock
            SET AvailableQty = @NewQty, AvgCostRate = @NewAvgCost,
                LastUpdatedBy = @CreatedBy, LastUpdatedDate = SYSDATETIME()
            WHERE CurrencyId = @CurrencyId;
        END
        ELSE -- SELL
        BEGIN
            IF @CurrQty < @ForeignAmount
                THROW 50205, N'Insufficient foreign currency stock available for sale.', 1;

            SET @NewQty = @CurrQty - @ForeignAmount;
            SET @CostRate = CASE WHEN @AvgCost > 0 THEN @AvgCost ELSE @ExchangeRate END;
            DECLARE @CostAmt DECIMAL(18,2) = ROUND(@ForeignAmount * @CostRate, 2);
            SET @ProfitAmt = @LocalAmount - @CostAmt;

            UPDATE dbo.CurrencyStock
            SET AvailableQty = @NewQty, LastUpdatedBy = @CreatedBy, LastUpdatedDate = SYSDATETIME()
            WHERE CurrencyId = @CurrencyId;
        END

        DECLARE @NextNum INT = ISNULL((SELECT MAX(ExchangeId) FROM dbo.MoneyExchanges), 0) + 1;
        DECLARE @ReceiptNo NVARCHAR(30) = N'FX-' + FORMAT(@ExchangeDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.MoneyExchanges (ReceiptNo, ExchangeType, CustomerId, CustomerName, CustomerPhone, PassportOrIdNo,
            CurrencyId, ForeignAmount, ExchangeRate, LocalAmount, CostRate, ProfitAmount, PaymentMode, BankId, ExchangeDate, Remarks, CreatedBy)
        VALUES (@ReceiptNo, @ExchangeType, NULLIF(@CustomerId, 0), @CustomerName, @CustomerPhone, @PassportOrIdNo,
            @CurrencyId, @ForeignAmount, @ExchangeRate, @LocalAmount, @CostRate, @ProfitAmt, @PaymentMode,
            CASE WHEN @PaymentMode = N'Bank' THEN @BankId ELSE NULL END, @ExchangeDate, @Remarks, @CreatedBy);

        DECLARE @ExchangeId INT = SCOPE_IDENTITY();

        -- Currency Stock Ledger
        INSERT INTO dbo.CurrencyStockLedger (CurrencyId, TransactionType, QuantityIn, QuantityOut, Rate, ReferenceType, ReferenceId, BalanceAfter, Remarks, CreatedBy)
        VALUES (
            @CurrencyId, @ExchangeType,
            CASE WHEN @ExchangeType = N'BUY' THEN @ForeignAmount ELSE 0 END,
            CASE WHEN @ExchangeType = N'SELL' THEN @ForeignAmount ELSE 0 END,
            @ExchangeRate, N'EXCHANGE', @ExchangeId, @NewQty,
            @ExchangeType + N' ' + @CurrencyCode + N' (' + @ReceiptNo + N')', @CreatedBy
        );

        -- Double-Entry Journal
        IF @ExchangeType = N'BUY'
        BEGIN
            INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
            VALUES (N'JV-' + @ReceiptNo, @ExchangeDate, N'EXCHANGE', @ExchangeId,
                N'Forex BUY ' + CAST(@ForeignAmount AS NVARCHAR(30)) + N' ' + @CurrencyCode + N' @ ' + CAST(@ExchangeRate AS NVARCHAR(20)),
                @LocalAmount, @LocalAmount, @CreatedBy);
            DECLARE @JBuy INT = SCOPE_IDENTITY();

            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JBuy, @ForexAcc, @LocalAmount, 0, N'Currency stock purchased ' + @CurrencyCode);

            IF @PaymentMode = N'Bank'
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JBuy, @BankAcc, @BankId, 0, @LocalAmount, N'Paid via bank for ' + @ReceiptNo);
                UPDATE dbo.Banks SET CurrentBalance = CurrentBalance - @LocalAmount WHERE BankId = @BankId;
            END
            ELSE
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JBuy, @CashAcc, 0, @LocalAmount, N'Paid cash for ' + @ReceiptNo);
            END
        END
        ELSE -- SELL
        BEGIN
            DECLARE @CogsAmt DECIMAL(18,2) = ROUND(@ForeignAmount * @CostRate, 2);
            DECLARE @TotSell DECIMAL(18,2) = @LocalAmount + @CogsAmt;

            INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
            VALUES (N'JV-' + @ReceiptNo, @ExchangeDate, N'EXCHANGE', @ExchangeId,
                N'Forex SELL ' + CAST(@ForeignAmount AS NVARCHAR(30)) + N' ' + @CurrencyCode + N' @ ' + CAST(@ExchangeRate AS NVARCHAR(20)),
                @TotSell, @TotSell, @CreatedBy);
            DECLARE @JSell INT = SCOPE_IDENTITY();

            IF @PaymentMode = N'Bank'
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JSell, @BankAcc, @BankId, @LocalAmount, 0, N'Bank receipt for ' + @ReceiptNo);
                UPDATE dbo.Banks SET CurrentBalance = CurrentBalance + @LocalAmount WHERE BankId = @BankId;
            END
            ELSE
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JSell, @CashAcc, @LocalAmount, 0, N'Cash receipt for ' + @ReceiptNo);
            END

            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES
                (@JSell, @FxRevAcc, 0, @LocalAmount, N'Forex sale revenue ' + @CurrencyCode),
                (@JSell, @FxCogAcc, @CogsAmt, 0, N'Cost of currency sold ' + @CurrencyCode),
                (@JSell, @ForexAcc, 0, @CogsAmt, N'Reduce currency inventory ' + @CurrencyCode);
        END

        DECLARE @AuditDesc NVARCHAR(500) = N'Forex ' + @ExchangeType + N' ' + @ReceiptNo;
        EXEC dbo.sp_AuditLog_Insert N'MoneyExchanges', @ExchangeId, N'EXCHANGE', @AuditDesc, NULL, @CurrencyCode, NULL, @CreatedBy;
    COMMIT TRAN;

    SELECT @ExchangeId AS ExchangeId, @ReceiptNo AS ReceiptNo;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_MoneyExchange_GetList
    @ExchangeType NVARCHAR(10) = NULL,
    @CurrencyId   INT = NULL,
    @Search       NVARCHAR(100) = NULL,
    @FromDate     DATE = NULL,
    @ToDate       DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.ExchangeId, m.ReceiptNo, m.ExchangeType, m.CustomerId, m.CustomerName, m.CustomerPhone,
           m.PassportOrIdNo, m.CurrencyId, c.CurrencyCode, c.Symbol,
           m.ForeignAmount, m.ExchangeRate, m.LocalAmount, m.CostRate, m.ProfitAmount,
           m.PaymentMode, bk.BankName, m.ExchangeDate, m.Remarks, m.CreatedDate
    FROM dbo.MoneyExchanges m
    INNER JOIN dbo.Currencies c ON m.CurrencyId = c.CurrencyId
    LEFT JOIN dbo.Banks bk ON m.BankId = bk.BankId
    WHERE (@ExchangeType IS NULL OR @ExchangeType = N'' OR m.ExchangeType = @ExchangeType)
      AND (@CurrencyId IS NULL OR @CurrencyId = 0 OR m.CurrencyId = @CurrencyId)
      AND (@FromDate IS NULL OR m.ExchangeDate >= @FromDate)
      AND (@ToDate IS NULL OR m.ExchangeDate <= @ToDate)
      AND (@Search IS NULL OR @Search = N''
           OR m.ReceiptNo LIKE N'%' + @Search + N'%'
           OR m.CustomerName LIKE N'%' + @Search + N'%'
           OR c.CurrencyCode LIKE N'%' + @Search + N'%')
    ORDER BY m.ExchangeId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_MoneyExchange_GetById
    @ExchangeId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.*, c.CurrencyCode, c.CurrencyName, c.Symbol, bk.BankName, bk.AccountNumber, u.FullName AS CreatedByName
    FROM dbo.MoneyExchanges m
    INNER JOIN dbo.Currencies c ON m.CurrencyId = c.CurrencyId
    LEFT JOIN dbo.Banks bk ON m.BankId = bk.BankId
    LEFT JOIN dbo.Users u ON m.CreatedBy = u.UserId
    WHERE m.ExchangeId = @ExchangeId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_CurrencyStock_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.CurrencyId, c.CurrencyCode, c.CurrencyName, c.Symbol,
           ISNULL(cs.AvailableQty, 0) AS AvailableQty,
           ISNULL(cs.AvgCostRate, 0) AS AvgCostRate,
           CAST(ISNULL(cs.AvailableQty, 0) * ISNULL(cs.AvgCostRate, 0) AS DECIMAL(18,2)) AS StockValuationINR,
           cs.LastUpdatedDate
    FROM dbo.Currencies c
    LEFT JOIN dbo.CurrencyStock cs ON c.CurrencyId = cs.CurrencyId
    WHERE c.IsBaseCurrency = 0 AND c.IsActive = 1
    ORDER BY c.CurrencyCode;
END
GO

-- ============================================================================
-- 2. CARD SWIPE / POS TRANSACTIONS (PCI-SAFE: ONLY LAST 4 DIGITS)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_CardSwipe_Create
    @CustomerId     INT = NULL,
    @CardHolderName NVARCHAR(150),
    @CardLast4      CHAR(4),
    @CardNetwork    NVARCHAR(30),
    @CardType       NVARCHAR(20),
    @SwipeAmount    DECIMAL(18,2),
    @MDRPercent     DECIMAL(6,3),
    @BankId         INT,
    @TerminalRefNo  NVARCHAR(60),
    @SwipeDate      DATE,
    @Remarks        NVARCHAR(400) = NULL,
    @CreatedBy      INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @CardLast4 NOT LIKE N'[0-9][0-9][0-9][0-9]'
        THROW 50220, N'CardLast4 must be exactly 4 numeric digits.', 1;
    IF @SwipeAmount <= 0 THROW 50221, N'Swipe amount must be positive.', 1;
    IF @MDRPercent < 0 OR @MDRPercent > 25 THROW 50222, N'Invalid MDR percentage.', 1;

    DECLARE @MDRCharge DECIMAL(18,2) = ROUND(@SwipeAmount * (@MDRPercent / 100.0), 2);
    DECLARE @NetAmount DECIMAL(18,2) = @SwipeAmount - @MDRCharge;

    DECLARE @BankAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
    DECLARE @ARAcc   INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1003');
    DECLARE @SvcAcc  INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'4005');
    DECLARE @MdrAcc  INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'5003');

    BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(SwipeId) FROM dbo.CardSwipeTransactions), 0) + 1;
        DECLARE @TxnNo NVARCHAR(30) = N'POS-' + FORMAT(@SwipeDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.CardSwipeTransactions (TransactionNo, CustomerId, CardHolderName, CardLast4, CardNetwork, CardType,
            SwipeAmount, MDRPercent, MDRCharge, NetAmount, BankId, TerminalRefNo, SwipeDate, Remarks, CreatedBy)
        VALUES (@TxnNo, NULLIF(@CustomerId, 0), @CardHolderName, @CardLast4, @CardNetwork, @CardType,
            @SwipeAmount, @MDRPercent, @MDRCharge, @NetAmount, @BankId, @TerminalRefNo, @SwipeDate, @Remarks, @CreatedBy);

        DECLARE @SwipeId INT = SCOPE_IDENTITY();

        UPDATE dbo.Banks SET CurrentBalance = CurrentBalance + @NetAmount WHERE BankId = @BankId;

        IF NULLIF(@CustomerId, 0) IS NOT NULL
        BEGIN
            UPDATE dbo.Customers
            SET CurrentBalance = CurrentBalance - @SwipeAmount,
                ModifiedBy = @CreatedBy, ModifiedDate = SYSDATETIME()
            WHERE CustomerId = @CustomerId;
        END

        INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
        VALUES (N'JV-' + @TxnNo, @SwipeDate, N'CARDSWIPE', @SwipeId,
            N'POS Card Swipe ****' + @CardLast4 + N' (' + @CardNetwork + N') - ' + @CardHolderName,
            @SwipeAmount, @SwipeAmount, @CreatedBy);
        DECLARE @JId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
        VALUES (@JId, @BankAcc, @BankId, @NetAmount, 0, N'POS settlement to bank ' + @TxnNo);

        IF @MDRCharge > 0
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @MdrAcc, @MDRCharge, 0, N'POS MDR charges ' + @TxnNo);
        END

        IF NULLIF(@CustomerId, 0) IS NOT NULL
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, CustomerId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @ARAcc, @CustomerId, 0, @SwipeAmount, N'Customer payment via POS ' + @TxnNo);
        END
        ELSE
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @SvcAcc, 0, @SwipeAmount, N'Walk-in POS collection ' + @TxnNo);
        END

        DECLARE @AuditDesc NVARCHAR(500) = N'Recorded POS swipe ' + @TxnNo;
        DECLARE @AuditCard NVARCHAR(20) = N'****' + @CardLast4;
        EXEC dbo.sp_AuditLog_Insert N'CardSwipeTransactions', @SwipeId, N'INSERT', @AuditDesc, NULL, @AuditCard, NULL, @CreatedBy;
    COMMIT TRAN;

    SELECT @SwipeId AS SwipeId, @TxnNo AS TransactionNo;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_CardSwipe_GetList
    @Search   NVARCHAR(100) = NULL,
    @FromDate DATE = NULL,
    @ToDate   DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.SwipeId, s.TransactionNo, s.CustomerId, c.FullName AS CustomerName,
           s.CardHolderName, s.CardLast4, s.CardNetwork, s.CardType,
           s.SwipeAmount, s.MDRPercent, s.MDRCharge, s.NetAmount,
           s.BankId, bk.BankName, s.TerminalRefNo, s.SwipeDate, s.Remarks, s.CreatedDate
    FROM dbo.CardSwipeTransactions s
    LEFT JOIN dbo.Customers c ON s.CustomerId = c.CustomerId
    INNER JOIN dbo.Banks bk ON s.BankId = bk.BankId
    WHERE (@FromDate IS NULL OR s.SwipeDate >= @FromDate)
      AND (@ToDate IS NULL OR s.SwipeDate <= @ToDate)
      AND (@Search IS NULL OR @Search = N''
           OR s.TransactionNo LIKE N'%' + @Search + N'%'
           OR s.CardHolderName LIKE N'%' + @Search + N'%'
           OR s.TerminalRefNo LIKE N'%' + @Search + N'%'
           OR s.CardLast4 LIKE N'%' + @Search + N'%')
    ORDER BY s.SwipeId DESC;
END
GO

-- ============================================================================
-- 3. BANK TRANSACTIONS (DEPOSIT / WITHDRAWAL / TRANSFER / INTEREST / CHARGE)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_BankTransaction_Create
    @BankId      INT,
    @ToBankId    INT = NULL,
    @TxnType     NVARCHAR(20),
    @Amount      DECIMAL(18,2),
    @TxnDate     DATE,
    @ChequeOrUTR NVARCHAR(60) = NULL,
    @Description NVARCHAR(400) = NULL,
    @CreatedBy   INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Amount <= 0 THROW 50240, N'Amount must be positive.', 1;
    IF @TxnType = N'TRANSFER' AND (@ToBankId IS NULL OR @ToBankId = 0 OR @ToBankId = @BankId)
        THROW 50241, N'Select a valid destination bank for transfer.', 1;

    DECLARE @CashAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');
    DECLARE @BankAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
    DECLARE @IntAcc  INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'4007');
    DECLARE @ChgAcc  INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'5003');

    BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(BankTxnId) FROM dbo.BankTransactions), 0) + 1;
        DECLARE @RefNo NVARCHAR(30) = N'BNK-' + FORMAT(@TxnDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.BankTransactions (TxnRefNo, BankId, ToBankId, TxnType, Amount, TxnDate, ChequeOrUTR, Description, CreatedBy)
        VALUES (@RefNo, @BankId, CASE WHEN @TxnType = N'TRANSFER' THEN @ToBankId ELSE NULL END,
                @TxnType, @Amount, @TxnDate, @ChequeOrUTR, @Description, @CreatedBy);
        DECLARE @TxnId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
        VALUES (N'JV-' + @RefNo, @TxnDate, N'BANKTXN', @TxnId,
                @TxnType + N' ' + @RefNo + N': ' + ISNULL(@Description, N''), @Amount, @Amount, @CreatedBy);
        DECLARE @JId INT = SCOPE_IDENTITY();

        IF @TxnType = N'DEPOSIT'
        BEGIN
            UPDATE dbo.Banks SET CurrentBalance = CurrentBalance + @Amount WHERE BankId = @BankId;
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @BankAcc, @BankId, @Amount, 0, N'Cash deposited to bank'),
                   (@JId, @CashAcc, NULL, 0, @Amount, N'Cash out for bank deposit');
        END
        ELSE IF @TxnType = N'WITHDRAWAL'
        BEGIN
            UPDATE dbo.Banks SET CurrentBalance = CurrentBalance - @Amount WHERE BankId = @BankId;
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @CashAcc, NULL, @Amount, 0, N'Cash withdrawn from bank'),
                   (@JId, @BankAcc, @BankId, 0, @Amount, N'Bank withdrawal');
        END
        ELSE IF @TxnType = N'TRANSFER'
        BEGIN
            UPDATE dbo.Banks SET CurrentBalance = CurrentBalance - @Amount WHERE BankId = @BankId;
            UPDATE dbo.Banks SET CurrentBalance = CurrentBalance + @Amount WHERE BankId = @ToBankId;
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @BankAcc, @ToBankId, @Amount, 0, N'Inter-bank transfer received'),
                   (@JId, @BankAcc, @BankId, 0, @Amount, N'Inter-bank transfer sent');
        END
        ELSE IF @TxnType = N'INTEREST'
        BEGIN
            UPDATE dbo.Banks SET CurrentBalance = CurrentBalance + @Amount WHERE BankId = @BankId;
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @BankAcc, @BankId, @Amount, 0, N'Bank interest credited'),
                   (@JId, @IntAcc, NULL, 0, @Amount, N'Interest income');
        END
        ELSE IF @TxnType = N'CHARGE'
        BEGIN
            UPDATE dbo.Banks SET CurrentBalance = CurrentBalance - @Amount WHERE BankId = @BankId;
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @ChgAcc, NULL, @Amount, 0, N'Bank service charges'),
                   (@JId, @BankAcc, @BankId, 0, @Amount, N'Bank charge debited');
        END

        DECLARE @AuditDesc NVARCHAR(500) = N'Bank ' + @TxnType + N' ' + @RefNo;
        EXEC dbo.sp_AuditLog_Insert N'BankTransactions', @TxnId, N'INSERT', @AuditDesc, NULL, NULL, NULL, @CreatedBy;
    COMMIT TRAN;

    SELECT @TxnId AS BankTxnId, @RefNo AS TxnRefNo;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_BankTransaction_GetList
    @BankId   INT = NULL,
    @TxnType  NVARCHAR(20) = NULL,
    @FromDate DATE = NULL,
    @ToDate   DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.BankTxnId, t.TxnRefNo, t.BankId, b1.BankName, b1.AccountNumber,
           t.ToBankId, b2.BankName AS ToBankName, t.TxnType, t.Amount, t.TxnDate,
           t.ChequeOrUTR, t.Description, t.CreatedDate
    FROM dbo.BankTransactions t
    INNER JOIN dbo.Banks b1 ON t.BankId = b1.BankId
    LEFT JOIN dbo.Banks b2 ON t.ToBankId = b2.BankId
    WHERE (@BankId IS NULL OR @BankId = 0 OR t.BankId = @BankId OR t.ToBankId = @BankId)
      AND (@TxnType IS NULL OR @TxnType = N'' OR t.TxnType = @TxnType)
      AND (@FromDate IS NULL OR t.TxnDate >= @FromDate)
      AND (@ToDate IS NULL OR t.TxnDate <= @ToDate)
    ORDER BY t.BankTxnId DESC;
END
GO

-- ============================================================================
-- 4. EXPENSES
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Expense_Create
    @CategoryId  INT,
    @ExpenseDate DATE,
    @Amount      DECIMAL(18,2),
    @PaymentMode NVARCHAR(20),
    @BankId      INT = NULL,
    @PaidTo      NVARCHAR(150),
    @ReferenceNo NVARCHAR(60) = NULL,
    @Description NVARCHAR(500) = NULL,
    @CreatedBy   INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Amount <= 0 THROW 50260, N'Expense amount must be positive.', 1;
    IF @PaymentMode = N'Bank' AND (@BankId IS NULL OR @BankId = 0)
        THROW 50261, N'Select a bank account for bank expense payment.', 1;

    DECLARE @CashAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');
    DECLARE @BankAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
    DECLARE @ExpAcc  INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'5004');
    DECLARE @CatName NVARCHAR(100) = (SELECT CategoryName FROM dbo.ExpenseCategories WHERE CategoryId = @CategoryId);

    BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(ExpenseId) FROM dbo.Expenses), 0) + 1;
        DECLARE @VoucherNo NVARCHAR(30) = N'EXP-' + FORMAT(@ExpenseDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.Expenses (VoucherNo, CategoryId, ExpenseDate, Amount, PaymentMode, BankId, PaidTo, ReferenceNo, Description, CreatedBy)
        VALUES (@VoucherNo, @CategoryId, @ExpenseDate, @Amount, @PaymentMode,
                CASE WHEN @PaymentMode = N'Bank' THEN @BankId ELSE NULL END, @PaidTo, @ReferenceNo, @Description, @CreatedBy);
        DECLARE @ExpenseId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
        VALUES (N'JV-' + @VoucherNo, @ExpenseDate, N'EXPENSE', @ExpenseId,
                @CatName + N' - Paid to ' + @PaidTo + N' (' + @VoucherNo + N')', @Amount, @Amount, @CreatedBy);
        DECLARE @JId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
        VALUES (@JId, @ExpAcc, @Amount, 0, @CatName + N': ' + ISNULL(@Description, @PaidTo));

        IF @PaymentMode = N'Bank'
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @BankAcc, @BankId, 0, @Amount, N'Paid via bank ' + @VoucherNo);
            UPDATE dbo.Banks SET CurrentBalance = CurrentBalance - @Amount WHERE BankId = @BankId;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @CashAcc, 0, @Amount, N'Paid in cash ' + @VoucherNo);
        END

        DECLARE @AuditDesc NVARCHAR(500) = N'Recorded expense ' + @VoucherNo;
        EXEC dbo.sp_AuditLog_Insert N'Expenses', @ExpenseId, N'INSERT', @AuditDesc, NULL, @CatName, NULL, @CreatedBy;
    COMMIT TRAN;

    SELECT @ExpenseId AS ExpenseId, @VoucherNo AS VoucherNo;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Expense_GetList
    @CategoryId INT = NULL,
    @Search     NVARCHAR(100) = NULL,
    @FromDate   DATE = NULL,
    @ToDate     DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.ExpenseId, e.VoucherNo, e.CategoryId, ec.CategoryName, e.ExpenseDate,
           e.Amount, e.PaymentMode, e.BankId, bk.BankName, e.PaidTo, e.ReferenceNo, e.Description, e.CreatedDate
    FROM dbo.Expenses e
    INNER JOIN dbo.ExpenseCategories ec ON e.CategoryId = ec.CategoryId
    LEFT JOIN dbo.Banks bk ON e.BankId = bk.BankId
    WHERE (@CategoryId IS NULL OR @CategoryId = 0 OR e.CategoryId = @CategoryId)
      AND (@FromDate IS NULL OR e.ExpenseDate >= @FromDate)
      AND (@ToDate IS NULL OR e.ExpenseDate <= @ToDate)
      AND (@Search IS NULL OR @Search = N''
           OR e.VoucherNo LIKE N'%' + @Search + N'%'
           OR e.PaidTo LIKE N'%' + @Search + N'%'
           OR ec.CategoryName LIKE N'%' + @Search + N'%'
           OR e.Description LIKE N'%' + @Search + N'%')
    ORDER BY e.ExpenseId DESC;
END
GO

-- ============================================================================
-- 5. CUSTOMER RECEIPTS & SUPPLIER PAYMENTS
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_ReceiptPayment_Create
    @VoucherType NVARCHAR(15),
    @VoucherDate DATE,
    @CustomerId  INT = NULL,
    @SupplierId  INT = NULL,
    @Amount      DECIMAL(18,2),
    @PaymentMode NVARCHAR(20),
    @BankId      INT = NULL,
    @ReferenceNo NVARCHAR(60) = NULL,
    @Narration   NVARCHAR(500) = NULL,
    @CreatedBy   INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @VoucherType NOT IN (N'RECEIPT', N'PAYMENT') THROW 50280, N'Invalid voucher type.', 1;
    IF @Amount <= 0 THROW 50281, N'Amount must be positive.', 1;
    IF @PaymentMode = N'Bank' AND (@BankId IS NULL OR @BankId = 0)
        THROW 50282, N'Select a bank account for bank mode.', 1;

    DECLARE @CashAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');
    DECLARE @BankAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
    DECLARE @ARAcc   INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1003');
    DECLARE @APAcc   INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'2001');

    BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(VoucherId) FROM dbo.ReceiptsPayments), 0) + 1;
        DECLARE @Prefix NVARCHAR(10) = CASE WHEN @VoucherType = N'RECEIPT' THEN N'RCP-' ELSE N'PAY-' END;
        DECLARE @VoucherNo NVARCHAR(30) = @Prefix + FORMAT(@VoucherDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.ReceiptsPayments (VoucherNo, VoucherType, VoucherDate, CustomerId, SupplierId, Amount, PaymentMode, BankId, ReferenceNo, Narration, CreatedBy)
        VALUES (@VoucherNo, @VoucherType, @VoucherDate, NULLIF(@CustomerId, 0), NULLIF(@SupplierId, 0),
                @Amount, @PaymentMode, CASE WHEN @PaymentMode = N'Bank' THEN @BankId ELSE NULL END,
                @ReferenceNo, @Narration, @CreatedBy);
        DECLARE @VoucherId INT = SCOPE_IDENTITY();

        IF @VoucherType = N'RECEIPT'
        BEGIN
            IF NULLIF(@CustomerId, 0) IS NULL THROW 50283, N'Customer is required for receipt.', 1;
            DECLARE @CustName NVARCHAR(150) = (SELECT FullName FROM dbo.Customers WHERE CustomerId = @CustomerId);

            UPDATE dbo.Customers
            SET CurrentBalance = CurrentBalance - @Amount, ModifiedBy = @CreatedBy, ModifiedDate = SYSDATETIME()
            WHERE CustomerId = @CustomerId;

            INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
            VALUES (N'JV-' + @VoucherNo, @VoucherDate, N'RECEIPT', @VoucherId,
                    N'Receipt from ' + @CustName + N' (' + @VoucherNo + N')', @Amount, @Amount, @CreatedBy);
            DECLARE @JRec INT = SCOPE_IDENTITY();

            IF @PaymentMode = N'Bank'
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JRec, @BankAcc, @BankId, @Amount, 0, N'Bank receipt ' + @VoucherNo);
                UPDATE dbo.Banks SET CurrentBalance = CurrentBalance + @Amount WHERE BankId = @BankId;
            END
            ELSE
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JRec, @CashAcc, @Amount, 0, N'Cash receipt ' + @VoucherNo);
            END

            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, CustomerId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JRec, @ARAcc, @CustomerId, 0, @Amount, ISNULL(@Narration, N'Customer receipt ' + @VoucherNo));

            DECLARE @AuditDesc NVARCHAR(500) = N'Customer receipt ' + @VoucherNo;
            EXEC dbo.sp_AuditLog_Insert N'ReceiptsPayments', @VoucherId, N'RECEIPT', @AuditDesc, NULL, @CustName, NULL, @CreatedBy;
        END
        ELSE -- PAYMENT
        BEGIN
            IF NULLIF(@SupplierId, 0) IS NULL THROW 50284, N'Supplier is required for payment.', 1;
            DECLARE @SupName NVARCHAR(150) = (SELECT SupplierName FROM dbo.Suppliers WHERE SupplierId = @SupplierId);

            UPDATE dbo.Suppliers
            SET CurrentBalance = CurrentBalance - @Amount, ModifiedBy = @CreatedBy, ModifiedDate = SYSDATETIME()
            WHERE SupplierId = @SupplierId;

            INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
            VALUES (N'JV-' + @VoucherNo, @VoucherDate, N'PAYMENT', @VoucherId,
                    N'Payment to ' + @SupName + N' (' + @VoucherNo + N')', @Amount, @Amount, @CreatedBy);
            DECLARE @JPay INT = SCOPE_IDENTITY();

            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, SupplierId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JPay, @APAcc, @SupplierId, @Amount, 0, ISNULL(@Narration, N'Supplier payment ' + @VoucherNo));

            IF @PaymentMode = N'Bank'
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JPay, @BankAcc, @BankId, 0, @Amount, N'Bank payment ' + @VoucherNo);
                UPDATE dbo.Banks SET CurrentBalance = CurrentBalance - @Amount WHERE BankId = @BankId;
            END
            ELSE
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JPay, @CashAcc, 0, @Amount, N'Cash payment ' + @VoucherNo);
            END

            DECLARE @AuditDescPay NVARCHAR(500) = N'Supplier payment ' + @VoucherNo;
            EXEC dbo.sp_AuditLog_Insert N'ReceiptsPayments', @VoucherId, N'PAYMENT', @AuditDescPay, NULL, @SupName, NULL, @CreatedBy;
        END
    COMMIT TRAN;

    SELECT @VoucherId AS VoucherId, @VoucherNo AS VoucherNo;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ReceiptPayment_GetList
    @VoucherType NVARCHAR(15) = NULL,
    @Search      NVARCHAR(100) = NULL,
    @FromDate    DATE = NULL,
    @ToDate      DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT rp.VoucherId, rp.VoucherNo, rp.VoucherType, rp.VoucherDate,
           rp.CustomerId, c.FullName AS CustomerName,
           rp.SupplierId, s.SupplierName,
           COALESCE(c.FullName, s.SupplierName) AS PartyName,
           rp.Amount, rp.PaymentMode, rp.BankId, bk.BankName, rp.ReferenceNo, rp.Narration, rp.CreatedDate
    FROM dbo.ReceiptsPayments rp
    LEFT JOIN dbo.Customers c ON rp.CustomerId = c.CustomerId
    LEFT JOIN dbo.Suppliers s ON rp.SupplierId = s.SupplierId
    LEFT JOIN dbo.Banks bk ON rp.BankId = bk.BankId
    WHERE (@VoucherType IS NULL OR @VoucherType = N'' OR rp.VoucherType = @VoucherType)
      AND (@FromDate IS NULL OR rp.VoucherDate >= @FromDate)
      AND (@ToDate IS NULL OR rp.VoucherDate <= @ToDate)
      AND (@Search IS NULL OR @Search = N''
           OR rp.VoucherNo LIKE N'%' + @Search + N'%'
           OR c.FullName LIKE N'%' + @Search + N'%'
           OR s.SupplierName LIKE N'%' + @Search + N'%'
           OR rp.Narration LIKE N'%' + @Search + N'%')
    ORDER BY rp.VoucherId DESC;
END
GO

-- ============================================================================
-- 6. ACCOUNTING REPORTS: CASH BOOK, BANK BOOK, DAY BOOK, PROFIT & LOSS, DASHBOARD
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Report_CashBook
    @FromDate DATE,
    @ToDate   DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @CashAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');

    DECLARE @OpeningBalance DECIMAL(18,2) = ISNULL((
        SELECT SUM(jel.DebitAmount - jel.CreditAmount)
        FROM dbo.JournalEntryLines jel
        INNER JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId
        WHERE jel.AccountId = @CashAcc AND je.JournalDate < @FromDate
    ), 0);

    SELECT @OpeningBalance AS OpeningBalance;

    ;WITH Rows AS (
        SELECT je.JournalId, je.VoucherNo, je.JournalDate, je.ReferenceType, je.Narration,
               jel.LineNarration, jel.DebitAmount, jel.CreditAmount,
               SUM(jel.DebitAmount - jel.CreditAmount) OVER (ORDER BY je.JournalDate, je.JournalId, jel.LineId ROWS UNBOUNDED PRECEDING) AS RunningDelta
        FROM dbo.JournalEntryLines jel
        INNER JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId
        WHERE jel.AccountId = @CashAcc
          AND je.JournalDate BETWEEN @FromDate AND @ToDate
    )
    SELECT JournalId, VoucherNo, JournalDate, ReferenceType, Narration, LineNarration,
           DebitAmount, CreditAmount, (@OpeningBalance + RunningDelta) AS RunningBalance
    FROM Rows
    ORDER BY JournalDate, JournalId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Report_BankBook
    @BankId   INT = NULL,
    @FromDate DATE,
    @ToDate   DATE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @BankAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');

    DECLARE @OpeningBalance DECIMAL(18,2) = ISNULL((
        SELECT SUM(jel.DebitAmount - jel.CreditAmount)
        FROM dbo.JournalEntryLines jel
        INNER JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId
        WHERE jel.AccountId = @BankAcc
          AND (@BankId IS NULL OR @BankId = 0 OR jel.BankId = @BankId)
          AND je.JournalDate < @FromDate
    ), 0);

    SELECT @OpeningBalance AS OpeningBalance;

    ;WITH Rows AS (
        SELECT je.JournalId, je.VoucherNo, je.JournalDate, je.ReferenceType, je.Narration,
               bk.BankName, bk.AccountNumber, jel.LineNarration, jel.DebitAmount, jel.CreditAmount,
               SUM(jel.DebitAmount - jel.CreditAmount) OVER (ORDER BY je.JournalDate, je.JournalId, jel.LineId ROWS UNBOUNDED PRECEDING) AS RunningDelta
        FROM dbo.JournalEntryLines jel
        INNER JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId
        LEFT JOIN dbo.Banks bk ON jel.BankId = bk.BankId
        WHERE jel.AccountId = @BankAcc
          AND (@BankId IS NULL OR @BankId = 0 OR jel.BankId = @BankId)
          AND je.JournalDate BETWEEN @FromDate AND @ToDate
    )
    SELECT JournalId, VoucherNo, JournalDate, ReferenceType, Narration,
           BankName, AccountNumber, LineNarration, DebitAmount, CreditAmount,
           (@OpeningBalance + RunningDelta) AS RunningBalance
    FROM Rows
    ORDER BY JournalDate, JournalId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Report_DayBook
    @FromDate      DATE,
    @ToDate        DATE,
    @ReferenceType NVARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT je.JournalId, je.VoucherNo, je.JournalDate, je.ReferenceType, je.Narration,
           ac.AccountCode, ac.AccountName, ac.AccountType,
           jel.DebitAmount, jel.CreditAmount, jel.LineNarration,
           bk.BankName, c.FullName AS CustomerName, s.SupplierName
    FROM dbo.JournalEntries je
    INNER JOIN dbo.JournalEntryLines jel ON je.JournalId = jel.JournalId
    INNER JOIN dbo.AccountsChart ac ON jel.AccountId = ac.AccountId
    LEFT JOIN dbo.Banks bk ON jel.BankId = bk.BankId
    LEFT JOIN dbo.Customers c ON jel.CustomerId = c.CustomerId
    LEFT JOIN dbo.Suppliers s ON jel.SupplierId = s.SupplierId
    WHERE je.JournalDate BETWEEN @FromDate AND @ToDate
      AND (@ReferenceType IS NULL OR @ReferenceType = N'' OR je.ReferenceType = @ReferenceType)
    ORDER BY je.JournalDate DESC, je.JournalId DESC, jel.LineId ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Report_ProfitLoss
    @FromDate DATE,
    @ToDate   DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ac.AccountCode, ac.AccountName, ac.AccountType,
           CASE WHEN ac.AccountType = N'Income'
                THEN ISNULL(SUM(jel.CreditAmount - jel.DebitAmount), 0)
                ELSE ISNULL(SUM(jel.DebitAmount - jel.CreditAmount), 0)
           END AS NetAmount
    FROM dbo.AccountsChart ac
    LEFT JOIN dbo.JournalEntryLines jel ON ac.AccountId = jel.AccountId
    LEFT JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId AND je.JournalDate BETWEEN @FromDate AND @ToDate
    WHERE ac.AccountType IN (N'Income', N'Expense')
    GROUP BY ac.AccountCode, ac.AccountName, ac.AccountType
    HAVING CASE WHEN ac.AccountType = N'Income'
                THEN ISNULL(SUM(jel.CreditAmount - jel.DebitAmount), 0)
                ELSE ISNULL(SUM(jel.DebitAmount - jel.CreditAmount), 0)
           END <> 0
    ORDER BY ac.AccountType DESC, ac.AccountCode;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Dashboard_GetSummary
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CashAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');

    -- Result Set 1: KPI Cards
    SELECT
        ISNULL((SELECT SUM(TotalAmount) FROM dbo.Bookings WHERE BookingStatus <> N'Cancelled'), 0) AS TotalBookingSales,
        ISNULL((SELECT COUNT(*) FROM dbo.Bookings WHERE BookingStatus <> N'Cancelled'), 0) AS TotalBookingsCount,
        ISNULL((SELECT SUM(LocalAmount) FROM dbo.MoneyExchanges), 0) AS TotalForexVolume,
        ISNULL((SELECT SUM(ProfitAmount) FROM dbo.MoneyExchanges WHERE ExchangeType = N'SELL'), 0) AS TotalForexProfit,
        ISNULL((SELECT SUM(SwipeAmount) FROM dbo.CardSwipeTransactions), 0) AS TotalCardSwipeVolume,
        ISNULL((SELECT SUM(jel.DebitAmount - jel.CreditAmount) FROM dbo.JournalEntryLines jel WHERE jel.AccountId = @CashAcc), 0) AS CashInHand,
        ISNULL((SELECT SUM(CurrentBalance) FROM dbo.Banks WHERE IsActive = 1), 0) AS TotalBankBalance,
        ISNULL((SELECT SUM(CurrentBalance) FROM dbo.Customers WHERE IsActive = 1 AND CurrentBalance > 0), 0) AS TotalReceivables,
        ISNULL((SELECT SUM(CurrentBalance) FROM dbo.Suppliers WHERE IsActive = 1 AND CurrentBalance > 0), 0) AS TotalPayables,
        ISNULL((SELECT SUM(Amount) FROM dbo.Expenses), 0) AS TotalExpenses;

    -- Result Set 2: Bookings by Type
    SELECT BookingType, COUNT(*) AS BookingCount, ISNULL(SUM(TotalAmount), 0) AS TotalSales
    FROM dbo.Bookings
    WHERE BookingStatus <> N'Cancelled'
    GROUP BY BookingType;

    -- Result Set 3: Last 6 Months Revenue vs Expense
    SELECT FORMAT(je.JournalDate, N'yyyy-MM') AS MonthKey,
           FORMAT(je.JournalDate, N'MMM yy') AS MonthLabel,
           ISNULL(SUM(CASE WHEN ac.AccountType = N'Income' THEN jel.CreditAmount - jel.DebitAmount ELSE 0 END), 0) AS Income,
           ISNULL(SUM(CASE WHEN ac.AccountType = N'Expense' THEN jel.DebitAmount - jel.CreditAmount ELSE 0 END), 0) AS Expense
    FROM dbo.JournalEntries je
    INNER JOIN dbo.JournalEntryLines jel ON je.JournalId = jel.JournalId
    INNER JOIN dbo.AccountsChart ac ON jel.AccountId = ac.AccountId
    WHERE je.JournalDate >= DATEADD(MONTH, -5, DATEFROMPARTS(YEAR(SYSDATETIME()), MONTH(SYSDATETIME()), 1))
    GROUP BY FORMAT(je.JournalDate, N'yyyy-MM'), FORMAT(je.JournalDate, N'MMM yy')
    ORDER BY MonthKey;

    -- Result Set 4: Currency Stock Summary
    SELECT c.CurrencyCode, c.Symbol, cs.AvailableQty, cs.AvgCostRate,
           CAST(cs.AvailableQty * cs.AvgCostRate AS DECIMAL(18,2)) AS ValuationINR
    FROM dbo.CurrencyStock cs
    INNER JOIN dbo.Currencies c ON cs.CurrencyId = c.CurrencyId
    WHERE c.IsBaseCurrency = 0 AND c.IsActive = 1
    ORDER BY c.CurrencyCode;

    -- Result Set 5: Recent Bookings
    SELECT TOP 8 b.BookingId, b.BookingRef, b.BookingType, c.FullName AS CustomerName,
           b.TravelDate, b.TotalAmount, b.BalanceAmount, b.BookingStatus
    FROM dbo.Bookings b
    INNER JOIN dbo.Customers c ON b.CustomerId = c.CustomerId
    ORDER BY b.BookingId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Supplier_GetLedger
    @SupplierId INT,
    @FromDate   DATE = NULL,
    @ToDate     DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @APAccountId INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'2001');
    DECLARE @Opening DECIMAL(18,2) = (SELECT OpeningBalance FROM dbo.Suppliers WHERE SupplierId = @SupplierId);

    DECLARE @PriorNet DECIMAL(18,2) = 0;
    IF @FromDate IS NOT NULL
    BEGIN
        SELECT @PriorNet = ISNULL(SUM(jel.CreditAmount - jel.DebitAmount), 0)
        FROM dbo.JournalEntryLines jel
        INNER JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId
        WHERE jel.SupplierId = @SupplierId
          AND jel.AccountId = @APAccountId
          AND je.JournalDate < @FromDate;
    END

    ;WITH Rows AS (
        SELECT je.JournalId, je.VoucherNo, je.JournalDate, je.ReferenceType, je.Narration,
               jel.DebitAmount, jel.CreditAmount,
               SUM(jel.CreditAmount - jel.DebitAmount) OVER (ORDER BY je.JournalDate, je.JournalId, jel.LineId ROWS UNBOUNDED PRECEDING) AS RunningDelta
        FROM dbo.JournalEntryLines jel
        INNER JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId
        WHERE jel.SupplierId = @SupplierId
          AND jel.AccountId = @APAccountId
          AND (@FromDate IS NULL OR je.JournalDate >= @FromDate)
          AND (@ToDate IS NULL OR je.JournalDate <= @ToDate)
    )
    SELECT JournalId, VoucherNo, JournalDate, ReferenceType, Narration,
           DebitAmount, CreditAmount,
           (@Opening + @PriorNet + RunningDelta) AS RunningBalance
    FROM Rows
    ORDER BY JournalDate, JournalId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_CurrencyStockLedger_GetList
    @CurrencyId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 200 sl.StockLedgerId, sl.CurrencyId, c.CurrencyCode, sl.TransactionType,
           sl.QuantityIn, sl.QuantityOut, sl.Rate, sl.ReferenceType, sl.ReferenceId,
           sl.BalanceAfter, sl.Remarks, sl.CreatedDate
    FROM dbo.CurrencyStockLedger sl
    INNER JOIN dbo.Currencies c ON sl.CurrencyId = c.CurrencyId
    WHERE (@CurrencyId IS NULL OR @CurrencyId = 0 OR sl.CurrencyId = @CurrencyId)
    ORDER BY sl.StockLedgerId DESC;
END
GO

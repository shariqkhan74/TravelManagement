-- ============================================================================
-- TravelManagement (Database: Shariq) - Stored Procedures (Auth, Users, Audit & Masters)
-- ============================================================================

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- AUDIT LOGGING
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_AuditLog_Insert
    @TableName   NVARCHAR(100),
    @RecordId    NVARCHAR(60) = NULL,
    @ActionType  NVARCHAR(30),
    @Description NVARCHAR(500),
    @OldValues   NVARCHAR(MAX) = NULL,
    @NewValues   NVARCHAR(MAX) = NULL,
    @IPAddress   NVARCHAR(64) = NULL,
    @CreatedBy   INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.AuditLogs (TableName, RecordId, ActionType, Description, OldValues, NewValues, IPAddress, CreatedBy)
    VALUES (@TableName, @RecordId, @ActionType, @Description, @OldValues, @NewValues, @IPAddress, @CreatedBy);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_AuditLog_GetRecent
    @TopCount INT = 100,
    @Search   NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopCount)
        a.AuditId, a.TableName, a.RecordId, a.ActionType, a.Description,
        a.IPAddress, a.CreatedDate, ISNULL(u.Username, N'System') AS CreatedByUser
    FROM dbo.AuditLogs a
    LEFT JOIN dbo.Users u ON a.CreatedBy = u.UserId
    WHERE (@Search IS NULL OR @Search = N''
           OR a.TableName LIKE N'%' + @Search + N'%'
           OR a.ActionType LIKE N'%' + @Search + N'%'
           OR a.Description LIKE N'%' + @Search + N'%')
    ORDER BY a.AuditId DESC;
END
GO

-- ============================================================================
-- AUTHENTICATION & USERS
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_User_Authenticate
    @Username NVARCHAR(60)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserId, u.Username, u.Password, u.FullName,
           u.Email, u.Phone, u.RoleId, r.RoleName, u.IsActive, u.LastLoginDate
    FROM dbo.Users u
    INNER JOIN dbo.Roles r ON u.RoleId = r.RoleId
    WHERE u.Username = @Username;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_UpdateLastLogin
    @UserId    INT,
    @IPAddress NVARCHAR(64) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Users SET LastLoginDate = SYSDATETIME() WHERE UserId = @UserId;
    EXEC dbo.sp_AuditLog_Insert
        @TableName = N'Users',
        @RecordId = @UserId,
        @ActionType = N'LOGIN',
        @Description = N'User signed in successfully',
        @IPAddress = @IPAddress,
        @CreatedBy = @UserId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Role_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT RoleId, RoleName, Description FROM dbo.Roles WHERE IsActive = 1 ORDER BY RoleId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_GetAll
    @Search NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.UserId, u.Username, u.FullName, u.Email, u.Phone,
           u.RoleId, r.RoleName, u.IsActive, u.LastLoginDate, u.CreatedDate
    FROM dbo.Users u
    INNER JOIN dbo.Roles r ON u.RoleId = r.RoleId
    WHERE (@Search IS NULL OR @Search = N''
           OR u.Username LIKE N'%' + @Search + N'%'
           OR u.FullName LIKE N'%' + @Search + N'%'
           OR u.Email LIKE N'%' + @Search + N'%')
    ORDER BY u.UserId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_User_Save
    @UserId    INT = 0,
    @Username  NVARCHAR(60),
    @Password  NVARCHAR(150) = NULL,
    @FullName  NVARCHAR(120),
    @Email     NVARCHAR(150) = NULL,
    @Phone     NVARCHAR(30) = NULL,
    @RoleId    INT,
    @IsActive  BIT,
    @CreatedBy INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @UserId = 0
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.Users WHERE Username = @Username)
            THROW 50001, N'Username already exists.', 1;

        INSERT INTO dbo.Users (Username, Password, FullName, Email, Phone, RoleId, IsActive, CreatedBy)
        VALUES (@Username, @Password, @FullName, @Email, @Phone, @RoleId, @IsActive, @CreatedBy);

        DECLARE @NewId INT = SCOPE_IDENTITY();
        EXEC dbo.sp_AuditLog_Insert N'Users', @NewId, N'INSERT', N'Created user account', NULL, @Username, NULL, @CreatedBy;
        SELECT @NewId AS UserId;
    END
    ELSE
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.Users WHERE Username = @Username AND UserId <> @UserId)
            THROW 50002, N'Username already exists for another user.', 1;

        UPDATE dbo.Users
        SET Username     = @Username,
            FullName     = @FullName,
            Email        = @Email,
            Phone        = @Phone,
            RoleId       = @RoleId,
            IsActive     = @IsActive,
            Password     = CASE WHEN NULLIF(@Password, N'') IS NOT NULL THEN @Password ELSE Password END,
            ModifiedBy   = @CreatedBy,
            ModifiedDate = SYSDATETIME()
        WHERE UserId = @UserId;

        EXEC dbo.sp_AuditLog_Insert N'Users', @UserId, N'UPDATE', N'Updated user account', NULL, @Username, NULL, @CreatedBy;
        SELECT @UserId AS UserId;
    END
END
GO

-- ============================================================================
-- CURRENCIES & EXCHANGE RATES
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Currency_GetAll
    @OnlyActive BIT = 0,
    @ExcludeBase BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.CurrencyId, c.CurrencyCode, c.CurrencyName, c.Symbol, c.IsBaseCurrency, c.IsActive,
           ISNULL(cs.AvailableQty, 0) AS AvailableQty,
           ISNULL(cs.AvgCostRate, 0) AS AvgCostRate
    FROM dbo.Currencies c
    LEFT JOIN dbo.CurrencyStock cs ON c.CurrencyId = cs.CurrencyId
    WHERE (@OnlyActive = 0 OR c.IsActive = 1)
      AND (@ExcludeBase = 0 OR c.IsBaseCurrency = 0)
    ORDER BY c.IsBaseCurrency DESC, c.CurrencyCode;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Currency_Save
    @CurrencyId     INT = 0,
    @CurrencyCode   NVARCHAR(10),
    @CurrencyName   NVARCHAR(80),
    @Symbol         NVARCHAR(10),
    @IsBaseCurrency BIT = 0,
    @IsActive       BIT = 1,
    @CreatedBy      INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @CurrencyCode = UPPER(LTRIM(RTRIM(@CurrencyCode)));

    BEGIN TRAN;
    IF @CurrencyId = 0
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = @CurrencyCode)
            THROW 50010, N'Currency code already exists.', 1;

        INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, IsActive, CreatedBy)
        VALUES (@CurrencyCode, @CurrencyName, @Symbol, @IsBaseCurrency, @IsActive, @CreatedBy);

        SET @CurrencyId = SCOPE_IDENTITY();
        INSERT INTO dbo.CurrencyStock (CurrencyId, AvailableQty, AvgCostRate, LastUpdatedBy)
        VALUES (@CurrencyId, 0, 0, @CreatedBy);

        EXEC dbo.sp_AuditLog_Insert N'Currencies', @CurrencyId, N'INSERT', N'Added currency master', NULL, @CurrencyCode, NULL, @CreatedBy;
    END
    ELSE
    BEGIN
        UPDATE dbo.Currencies
        SET CurrencyCode = @CurrencyCode,
            CurrencyName = @CurrencyName,
            Symbol = @Symbol,
            IsBaseCurrency = @IsBaseCurrency,
            IsActive = @IsActive
        WHERE CurrencyId = @CurrencyId;

        EXEC dbo.sp_AuditLog_Insert N'Currencies', @CurrencyId, N'UPDATE', N'Updated currency master', NULL, @CurrencyCode, NULL, @CreatedBy;
    END
    COMMIT TRAN;
    SELECT @CurrencyId AS CurrencyId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ExchangeRate_GetAll
    @CurrencyId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.RateId, r.CurrencyId, c.CurrencyCode, c.CurrencyName, c.Symbol,
           r.BuyRate, r.SellRate, r.EffectiveDate, r.IsActive, r.CreatedDate
    FROM dbo.ExchangeRates r
    INNER JOIN dbo.Currencies c ON r.CurrencyId = c.CurrencyId
    WHERE (@CurrencyId IS NULL OR @CurrencyId = 0 OR r.CurrencyId = @CurrencyId)
    ORDER BY r.EffectiveDate DESC, r.RateId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ExchangeRate_GetLatest
    @CurrencyId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1 r.RateId, r.CurrencyId, c.CurrencyCode, r.BuyRate, r.SellRate, r.EffectiveDate,
           ISNULL(cs.AvailableQty, 0) AS AvailableQty, ISNULL(cs.AvgCostRate, 0) AS AvgCostRate
    FROM dbo.ExchangeRates r
    INNER JOIN dbo.Currencies c ON r.CurrencyId = c.CurrencyId
    LEFT JOIN dbo.CurrencyStock cs ON c.CurrencyId = cs.CurrencyId
    WHERE r.CurrencyId = @CurrencyId AND r.IsActive = 1
    ORDER BY r.EffectiveDate DESC, r.RateId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ExchangeRate_Save
    @RateId        INT = 0,
    @CurrencyId    INT,
    @BuyRate       DECIMAL(18,6),
    @SellRate      DECIMAL(18,6),
    @EffectiveDate DATE,
    @IsActive      BIT = 1,
    @CreatedBy     INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @BuyRate <= 0 OR @SellRate <= 0
        THROW 50011, N'Buy and Sell rates must be greater than zero.', 1;

    IF @RateId = 0
    BEGIN
        IF @IsActive = 1
            UPDATE dbo.ExchangeRates SET IsActive = 0 WHERE CurrencyId = @CurrencyId AND IsActive = 1;

        INSERT INTO dbo.ExchangeRates (CurrencyId, BuyRate, SellRate, EffectiveDate, IsActive, CreatedBy)
        VALUES (@CurrencyId, @BuyRate, @SellRate, @EffectiveDate, @IsActive, @CreatedBy);
        SET @RateId = SCOPE_IDENTITY();
        EXEC dbo.sp_AuditLog_Insert N'ExchangeRates', @RateId, N'INSERT', N'Saved new exchange rate', NULL, NULL, NULL, @CreatedBy;
    END
    ELSE
    BEGIN
        UPDATE dbo.ExchangeRates
        SET CurrencyId = @CurrencyId, BuyRate = @BuyRate, SellRate = @SellRate,
            EffectiveDate = @EffectiveDate, IsActive = @IsActive
        WHERE RateId = @RateId;
        EXEC dbo.sp_AuditLog_Insert N'ExchangeRates', @RateId, N'UPDATE', N'Updated exchange rate', NULL, NULL, NULL, @CreatedBy;
    END
    SELECT @RateId AS RateId;
END
GO

-- ============================================================================
-- BANKS & EXPENSE CATEGORIES
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Bank_GetAll
    @OnlyActive BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT BankId, BankName, BranchName, AccountNumber, AccountHolderName,
           IFSCCode, AccountType, OpeningBalance, CurrentBalance, IsActive, CreatedDate
    FROM dbo.Banks
    WHERE (@OnlyActive = 0 OR IsActive = 1)
    ORDER BY BankName, AccountNumber;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Bank_Save
    @BankId            INT = 0,
    @BankName          NVARCHAR(120),
    @BranchName        NVARCHAR(120) = NULL,
    @AccountNumber     NVARCHAR(50),
    @AccountHolderName NVARCHAR(150),
    @IFSCCode          NVARCHAR(30) = NULL,
    @AccountType       NVARCHAR(30),
    @OpeningBalance    DECIMAL(18,2) = 0,
    @IsActive          BIT = 1,
    @CreatedBy         INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @BankId = 0
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.Banks WHERE AccountNumber = @AccountNumber)
            THROW 50020, N'Bank account number already exists.', 1;

        BEGIN TRAN;
        INSERT INTO dbo.Banks (BankName, BranchName, AccountNumber, AccountHolderName, IFSCCode, AccountType, OpeningBalance, CurrentBalance, IsActive, CreatedBy)
        VALUES (@BankName, @BranchName, @AccountNumber, @AccountHolderName, @IFSCCode, @AccountType, @OpeningBalance, @OpeningBalance, @IsActive, @CreatedBy);
        SET @BankId = SCOPE_IDENTITY();

        IF @OpeningBalance > 0
        BEGIN
            DECLARE @BankAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
            DECLARE @EquityAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'3001');
            DECLARE @VNo NVARCHAR(30) = N'OBNK-' + RIGHT(N'00000' + CAST(@BankId AS NVARCHAR(10)), 5);

            INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
            VALUES (@VNo, CAST(SYSDATETIME() AS DATE), N'OPENING', @BankId, N'Opening balance for ' + @BankName + N' (' + @AccountNumber + N')', @OpeningBalance, @OpeningBalance, @CreatedBy);
            DECLARE @JId INT = SCOPE_IDENTITY();
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @BankAcc, @BankId, @OpeningBalance, 0, N'Bank Opening Balance'),
                   (@JId, @EquityAcc, NULL, 0, @OpeningBalance, N'Opening Equity');
        END

        EXEC dbo.sp_AuditLog_Insert N'Banks', @BankId, N'INSERT', N'Created bank account', NULL, @AccountNumber, NULL, @CreatedBy;
        COMMIT TRAN;
    END
    ELSE
    BEGIN
        UPDATE dbo.Banks
        SET BankName = @BankName, BranchName = @BranchName, AccountNumber = @AccountNumber,
            AccountHolderName = @AccountHolderName, IFSCCode = @IFSCCode,
            AccountType = @AccountType, IsActive = @IsActive
        WHERE BankId = @BankId;
        EXEC dbo.sp_AuditLog_Insert N'Banks', @BankId, N'UPDATE', N'Updated bank account', NULL, @AccountNumber, NULL, @CreatedBy;
    END
    SELECT @BankId AS BankId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ExpenseCategory_GetAll
    @OnlyActive BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CategoryId, CategoryName, Description, IsActive, CreatedDate
    FROM dbo.ExpenseCategories
    WHERE (@OnlyActive = 0 OR IsActive = 1)
    ORDER BY CategoryName;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_ExpenseCategory_Save
    @CategoryId   INT = 0,
    @CategoryName NVARCHAR(100),
    @Description  NVARCHAR(250) = NULL,
    @IsActive     BIT = 1,
    @CreatedBy    INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @CategoryId = 0
    BEGIN
        IF EXISTS (SELECT 1 FROM dbo.ExpenseCategories WHERE CategoryName = @CategoryName)
            THROW 50025, N'Expense category already exists.', 1;

        INSERT INTO dbo.ExpenseCategories (CategoryName, Description, IsActive, CreatedBy)
        VALUES (@CategoryName, @Description, @IsActive, @CreatedBy);
        SET @CategoryId = SCOPE_IDENTITY();
        EXEC dbo.sp_AuditLog_Insert N'ExpenseCategories', @CategoryId, N'INSERT', N'Created expense category', NULL, @CategoryName, NULL, @CreatedBy;
    END
    ELSE
    BEGIN
        UPDATE dbo.ExpenseCategories
        SET CategoryName = @CategoryName, Description = @Description, IsActive = @IsActive
        WHERE CategoryId = @CategoryId;
        EXEC dbo.sp_AuditLog_Insert N'ExpenseCategories', @CategoryId, N'UPDATE', N'Updated expense category', NULL, @CategoryName, NULL, @CreatedBy;
    END
    SELECT @CategoryId AS CategoryId;
END
GO

-- ============================================================================
-- CUSTOMERS & SUPPLIERS
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Customer_GetAll
    @Search     NVARCHAR(120) = NULL,
    @OnlyActive BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CustomerId, CustomerCode, FullName, Phone, Email, Address,
           PassportNumber, PANNumber, GSTNumber, OpeningBalance, CurrentBalance, IsActive, CreatedDate
    FROM dbo.Customers
    WHERE (@OnlyActive = 0 OR IsActive = 1)
      AND (@Search IS NULL OR @Search = N''
           OR CustomerCode LIKE N'%' + @Search + N'%'
           OR FullName LIKE N'%' + @Search + N'%'
           OR Phone LIKE N'%' + @Search + N'%'
           OR Email LIKE N'%' + @Search + N'%'
           OR PassportNumber LIKE N'%' + @Search + N'%')
    ORDER BY CustomerId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Customer_GetById
    @CustomerId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CustomerId, CustomerCode, FullName, Phone, Email, Address,
           PassportNumber, PANNumber, GSTNumber, OpeningBalance, CurrentBalance, IsActive, CreatedDate
    FROM dbo.Customers
    WHERE CustomerId = @CustomerId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Customer_Save
    @CustomerId     INT = 0,
    @FullName       NVARCHAR(150),
    @Phone          NVARCHAR(30),
    @Email          NVARCHAR(150) = NULL,
    @Address        NVARCHAR(350) = NULL,
    @PassportNumber NVARCHAR(40) = NULL,
    @PANNumber      NVARCHAR(30) = NULL,
    @GSTNumber      NVARCHAR(30) = NULL,
    @OpeningBalance DECIMAL(18,2) = 0,
    @IsActive       BIT = 1,
    @CreatedBy      INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @CustomerId = 0
    BEGIN
        BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(CustomerId) FROM dbo.Customers), 0) + 1;
        DECLARE @Code NVARCHAR(30) = N'CUST-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.Customers (CustomerCode, FullName, Phone, Email, Address, PassportNumber, PANNumber, GSTNumber, OpeningBalance, CurrentBalance, IsActive, CreatedBy)
        VALUES (@Code, @FullName, @Phone, @Email, @Address, @PassportNumber, @PANNumber, @GSTNumber, @OpeningBalance, @OpeningBalance, @IsActive, @CreatedBy);

        SET @CustomerId = SCOPE_IDENTITY();
        EXEC dbo.sp_AuditLog_Insert N'Customers', @CustomerId, N'INSERT', N'Created customer profile', NULL, @FullName, NULL, @CreatedBy;
        COMMIT TRAN;
    END
    ELSE
    BEGIN
        UPDATE dbo.Customers
        SET FullName = @FullName, Phone = @Phone, Email = @Email, Address = @Address,
            PassportNumber = @PassportNumber, PANNumber = @PANNumber, GSTNumber = @GSTNumber,
            IsActive = @IsActive, ModifiedBy = @CreatedBy, ModifiedDate = SYSDATETIME()
        WHERE CustomerId = @CustomerId;
        EXEC dbo.sp_AuditLog_Insert N'Customers', @CustomerId, N'UPDATE', N'Updated customer profile', NULL, @FullName, NULL, @CreatedBy;
    END
    SELECT @CustomerId AS CustomerId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Customer_GetLedger
    @CustomerId INT,
    @FromDate   DATE = NULL,
    @ToDate     DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ARAccountId INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1003');
    DECLARE @Opening DECIMAL(18,2) = (SELECT OpeningBalance FROM dbo.Customers WHERE CustomerId = @CustomerId);

    DECLARE @PriorNet DECIMAL(18,2) = 0;
    IF @FromDate IS NOT NULL
    BEGIN
        SELECT @PriorNet = ISNULL(SUM(jel.DebitAmount - jel.CreditAmount), 0)
        FROM dbo.JournalEntryLines jel
        INNER JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId
        WHERE jel.CustomerId = @CustomerId
          AND jel.AccountId = @ARAccountId
          AND je.JournalDate < @FromDate;
    END

    ;WITH Rows AS (
        SELECT je.JournalId, je.VoucherNo, je.JournalDate, je.ReferenceType, je.Narration,
               jel.DebitAmount, jel.CreditAmount,
               SUM(jel.DebitAmount - jel.CreditAmount) OVER (ORDER BY je.JournalDate, je.JournalId, jel.LineId ROWS UNBOUNDED PRECEDING) AS RunningDelta
        FROM dbo.JournalEntryLines jel
        INNER JOIN dbo.JournalEntries je ON jel.JournalId = je.JournalId
        WHERE jel.CustomerId = @CustomerId
          AND jel.AccountId = @ARAccountId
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

CREATE OR ALTER PROCEDURE dbo.sp_Supplier_GetAll
    @Search       NVARCHAR(120) = NULL,
    @SupplierType NVARCHAR(40) = NULL,
    @OnlyActive   BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SupplierId, SupplierCode, SupplierName, SupplierType, ContactPerson,
           Phone, Email, Address, GSTNumber, OpeningBalance, CurrentBalance, IsActive, CreatedDate
    FROM dbo.Suppliers
    WHERE (@OnlyActive = 0 OR IsActive = 1)
      AND (@SupplierType IS NULL OR @SupplierType = N'' OR SupplierType = @SupplierType)
      AND (@Search IS NULL OR @Search = N''
           OR SupplierCode LIKE N'%' + @Search + N'%'
           OR SupplierName LIKE N'%' + @Search + N'%'
           OR ContactPerson LIKE N'%' + @Search + N'%'
           OR Phone LIKE N'%' + @Search + N'%')
    ORDER BY SupplierId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Supplier_GetById
    @SupplierId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SupplierId, SupplierCode, SupplierName, SupplierType, ContactPerson,
           Phone, Email, Address, GSTNumber, OpeningBalance, CurrentBalance, IsActive, CreatedDate
    FROM dbo.Suppliers
    WHERE SupplierId = @SupplierId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Supplier_Save
    @SupplierId     INT = 0,
    @SupplierName   NVARCHAR(150),
    @SupplierType   NVARCHAR(40),
    @ContactPerson  NVARCHAR(120) = NULL,
    @Phone          NVARCHAR(30),
    @Email          NVARCHAR(150) = NULL,
    @Address        NVARCHAR(350) = NULL,
    @GSTNumber      NVARCHAR(30) = NULL,
    @OpeningBalance DECIMAL(18,2) = 0,
    @IsActive       BIT = 1,
    @CreatedBy      INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @SupplierId = 0
    BEGIN
        BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(SupplierId) FROM dbo.Suppliers), 0) + 1;
        DECLARE @Code NVARCHAR(30) = N'SUP-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.Suppliers (SupplierCode, SupplierName, SupplierType, ContactPerson, Phone, Email, Address, GSTNumber, OpeningBalance, CurrentBalance, IsActive, CreatedBy)
        VALUES (@Code, @SupplierName, @SupplierType, @ContactPerson, @Phone, @Email, @Address, @GSTNumber, @OpeningBalance, @OpeningBalance, @IsActive, @CreatedBy);

        SET @SupplierId = SCOPE_IDENTITY();
        EXEC dbo.sp_AuditLog_Insert N'Suppliers', @SupplierId, N'INSERT', N'Created supplier profile', NULL, @SupplierName, NULL, @CreatedBy;
        COMMIT TRAN;
    END
    ELSE
    BEGIN
        UPDATE dbo.Suppliers
        SET SupplierName = @SupplierName, SupplierType = @SupplierType, ContactPerson = @ContactPerson,
            Phone = @Phone, Email = @Email, Address = @Address, GSTNumber = @GSTNumber,
            IsActive = @IsActive, ModifiedBy = @CreatedBy, ModifiedDate = SYSDATETIME()
        WHERE SupplierId = @SupplierId;
        EXEC dbo.sp_AuditLog_Insert N'Suppliers', @SupplierId, N'UPDATE', N'Updated supplier profile', NULL, @SupplierName, NULL, @CreatedBy;
    END
    SELECT @SupplierId AS SupplierId;
END
GO

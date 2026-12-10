-- ============================================================================
-- TravelManagementDB (Target Database: Shariq) - Complete SQL Server Schema
-- Target: Microsoft SQL Server 2016+ / 2019
-- Architecture: Normalized Relational Schema + Double-Entry Accounting + Audit
-- ============================================================================

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- 1. SECURITY, ROLES, USERS & AUDIT LOGS
-- ============================================================================

IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Roles (
        RoleId          INT IDENTITY(1,1) PRIMARY KEY,
        RoleName        NVARCHAR(50) NOT NULL UNIQUE,
        Description     NVARCHAR(250) NULL,
        IsActive        BIT NOT NULL CONSTRAINT DF_Roles_IsActive DEFAULT (1),
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_Roles_CreatedDate DEFAULT (SYSDATETIME())
    );
END
GO

IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Users (
        UserId          INT IDENTITY(1,1) PRIMARY KEY,
        Username        NVARCHAR(60) NOT NULL UNIQUE,
        Password        NVARCHAR(150) NOT NULL,
        FullName        NVARCHAR(120) NOT NULL,
        Email           NVARCHAR(150) NULL,
        Phone           NVARCHAR(30) NULL,
        RoleId          INT NOT NULL CONSTRAINT FK_Users_Roles FOREIGN KEY REFERENCES dbo.Roles(RoleId),
        IsActive        BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
        LastLoginDate   DATETIME2(0) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_Users_CreatedDate DEFAULT (SYSDATETIME()),
        ModifiedBy      INT NULL,
        ModifiedDate    DATETIME2(0) NULL
    );
END
GO

IF OBJECT_ID(N'dbo.AuditLogs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AuditLogs (
        AuditId         BIGINT IDENTITY(1,1) PRIMARY KEY,
        TableName       NVARCHAR(100) NOT NULL,
        RecordId        NVARCHAR(60) NULL,
        ActionType      NVARCHAR(30) NOT NULL,
        Description     NVARCHAR(500) NOT NULL,
        OldValues       NVARCHAR(MAX) NULL,
        NewValues       NVARCHAR(MAX) NULL,
        IPAddress       NVARCHAR(64) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_AuditLogs_CreatedDate DEFAULT (SYSDATETIME())
    );
    CREATE INDEX IX_AuditLogs_CreatedDate ON dbo.AuditLogs(CreatedDate DESC);
    CREATE INDEX IX_AuditLogs_TableName ON dbo.AuditLogs(TableName, RecordId);
END
GO

-- ============================================================================
-- 2. DOUBLE-ENTRY ACCOUNTING CHART & JOURNALS
-- ============================================================================

IF OBJECT_ID(N'dbo.AccountsChart', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AccountsChart (
        AccountId       INT IDENTITY(1,1) PRIMARY KEY,
        AccountCode     NVARCHAR(20) NOT NULL UNIQUE,
        AccountName     NVARCHAR(150) NOT NULL,
        AccountType     NVARCHAR(20) NOT NULL CONSTRAINT CK_AccountsChart_Type CHECK (AccountType IN (N'Asset', N'Liability', N'Equity', N'Income', N'Expense')),
        ParentAccountId INT NULL CONSTRAINT FK_AccountsChart_Parent FOREIGN KEY REFERENCES dbo.AccountsChart(AccountId),
        IsSystemAccount BIT NOT NULL CONSTRAINT DF_AccountsChart_IsSystem DEFAULT (0),
        IsActive        BIT NOT NULL CONSTRAINT DF_AccountsChart_IsActive DEFAULT (1),
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_AccountsChart_CreatedDate DEFAULT (SYSDATETIME())
    );
END
GO

-- ============================================================================
-- 3. MASTER TABLES (CURRENCIES, EXCHANGE RATES, STOCK, BANKS, CATEGORIES)
-- ============================================================================

IF OBJECT_ID(N'dbo.Currencies', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Currencies (
        CurrencyId      INT IDENTITY(1,1) PRIMARY KEY,
        CurrencyCode    NVARCHAR(10) NOT NULL UNIQUE,
        CurrencyName    NVARCHAR(80) NOT NULL,
        Symbol          NVARCHAR(10) NOT NULL,
        IsBaseCurrency  BIT NOT NULL CONSTRAINT DF_Currencies_IsBase DEFAULT (0),
        IsActive        BIT NOT NULL CONSTRAINT DF_Currencies_IsActive DEFAULT (1),
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_Currencies_CreatedDate DEFAULT (SYSDATETIME())
    );
END
GO

IF OBJECT_ID(N'dbo.ExchangeRates', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ExchangeRates (
        RateId          INT IDENTITY(1,1) PRIMARY KEY,
        CurrencyId      INT NOT NULL CONSTRAINT FK_ExchangeRates_Currencies FOREIGN KEY REFERENCES dbo.Currencies(CurrencyId),
        BuyRate         DECIMAL(18,6) NOT NULL CONSTRAINT CK_ExchangeRates_Buy CHECK (BuyRate > 0),
        SellRate        DECIMAL(18,6) NOT NULL CONSTRAINT CK_ExchangeRates_Sell CHECK (SellRate > 0),
        EffectiveDate   DATE NOT NULL,
        IsActive        BIT NOT NULL CONSTRAINT DF_ExchangeRates_IsActive DEFAULT (1),
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_ExchangeRates_CreatedDate DEFAULT (SYSDATETIME())
    );
    CREATE INDEX IX_ExchangeRates_Currency_Date ON dbo.ExchangeRates(CurrencyId, EffectiveDate DESC, IsActive);
END
GO

IF OBJECT_ID(N'dbo.CurrencyStock', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CurrencyStock (
        StockId         INT IDENTITY(1,1) PRIMARY KEY,
        CurrencyId      INT NOT NULL UNIQUE CONSTRAINT FK_CurrencyStock_Currencies FOREIGN KEY REFERENCES dbo.Currencies(CurrencyId),
        AvailableQty    DECIMAL(18,4) NOT NULL CONSTRAINT DF_CurrencyStock_Qty DEFAULT (0),
        AvgCostRate     DECIMAL(18,6) NOT NULL CONSTRAINT DF_CurrencyStock_AvgCost DEFAULT (0),
        LastUpdatedBy   INT NULL,
        LastUpdatedDate DATETIME2(0) NOT NULL CONSTRAINT DF_CurrencyStock_Updated DEFAULT (SYSDATETIME())
    );
END
GO

IF OBJECT_ID(N'dbo.CurrencyStockLedger', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CurrencyStockLedger (
        StockLedgerId   BIGINT IDENTITY(1,1) PRIMARY KEY,
        CurrencyId      INT NOT NULL CONSTRAINT FK_StockLedger_Currencies FOREIGN KEY REFERENCES dbo.Currencies(CurrencyId),
        TransactionType NVARCHAR(20) NOT NULL CONSTRAINT CK_StockLedger_Type CHECK (TransactionType IN (N'OPENING', N'BUY', N'SELL', N'ADJUSTMENT')),
        QuantityIn      DECIMAL(18,4) NOT NULL CONSTRAINT DF_StockLedger_In DEFAULT (0),
        QuantityOut     DECIMAL(18,4) NOT NULL CONSTRAINT DF_StockLedger_Out DEFAULT (0),
        Rate            DECIMAL(18,6) NOT NULL CONSTRAINT DF_StockLedger_Rate DEFAULT (0),
        ReferenceType   NVARCHAR(40) NULL,
        ReferenceId     INT NULL,
        BalanceAfter    DECIMAL(18,4) NOT NULL,
        Remarks         NVARCHAR(300) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_StockLedger_CreatedDate DEFAULT (SYSDATETIME())
    );
    CREATE INDEX IX_CurrencyStockLedger_Currency ON dbo.CurrencyStockLedger(CurrencyId, CreatedDate DESC);
END
GO

IF OBJECT_ID(N'dbo.Banks', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Banks (
        BankId              INT IDENTITY(1,1) PRIMARY KEY,
        BankName            NVARCHAR(120) NOT NULL,
        BranchName          NVARCHAR(120) NULL,
        AccountNumber       NVARCHAR(50) NOT NULL UNIQUE,
        AccountHolderName   NVARCHAR(150) NOT NULL,
        IFSCCode            NVARCHAR(30) NULL,
        AccountType         NVARCHAR(30) NOT NULL CONSTRAINT DF_Banks_Type DEFAULT (N'Current'),
        OpeningBalance      DECIMAL(18,2) NOT NULL CONSTRAINT DF_Banks_OpenBal DEFAULT (0),
        CurrentBalance      DECIMAL(18,2) NOT NULL CONSTRAINT DF_Banks_CurrBal DEFAULT (0),
        IsActive            BIT NOT NULL CONSTRAINT DF_Banks_IsActive DEFAULT (1),
        CreatedBy           INT NULL,
        CreatedDate         DATETIME2(0) NOT NULL CONSTRAINT DF_Banks_CreatedDate DEFAULT (SYSDATETIME())
    );
END
GO

IF OBJECT_ID(N'dbo.ExpenseCategories', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ExpenseCategories (
        CategoryId      INT IDENTITY(1,1) PRIMARY KEY,
        CategoryName    NVARCHAR(100) NOT NULL UNIQUE,
        Description     NVARCHAR(250) NULL,
        IsActive        BIT NOT NULL CONSTRAINT DF_ExpenseCategories_IsActive DEFAULT (1),
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_ExpenseCategories_CreatedDate DEFAULT (SYSDATETIME())
    );
END
GO

-- ============================================================================
-- 4. CUSTOMERS & SUPPLIERS
-- ============================================================================

IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customers (
        CustomerId      INT IDENTITY(1,1) PRIMARY KEY,
        CustomerCode    NVARCHAR(30) NOT NULL UNIQUE,
        FullName        NVARCHAR(150) NOT NULL,
        Phone           NVARCHAR(30) NOT NULL,
        Email           NVARCHAR(150) NULL,
        Address         NVARCHAR(350) NULL,
        PassportNumber  NVARCHAR(40) NULL,
        PANNumber       NVARCHAR(30) NULL,
        GSTNumber       NVARCHAR(30) NULL,
        OpeningBalance  DECIMAL(18,2) NOT NULL CONSTRAINT DF_Customers_OpenBal DEFAULT (0),
        CurrentBalance  DECIMAL(18,2) NOT NULL CONSTRAINT DF_Customers_CurrBal DEFAULT (0),
        IsActive        BIT NOT NULL CONSTRAINT DF_Customers_IsActive DEFAULT (1),
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_Customers_CreatedDate DEFAULT (SYSDATETIME()),
        ModifiedBy      INT NULL,
        ModifiedDate    DATETIME2(0) NULL
    );
    CREATE INDEX IX_Customers_Name_Phone ON dbo.Customers(FullName, Phone);
END
GO

IF OBJECT_ID(N'dbo.Suppliers', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Suppliers (
        SupplierId      INT IDENTITY(1,1) PRIMARY KEY,
        SupplierCode    NVARCHAR(30) NOT NULL UNIQUE,
        SupplierName    NVARCHAR(150) NOT NULL,
        SupplierType    NVARCHAR(40) NOT NULL CONSTRAINT CK_Suppliers_Type CHECK (SupplierType IN (N'Airline', N'Railway', N'BusOperator', N'TourOperator', N'ForexDealer', N'General')),
        ContactPerson   NVARCHAR(120) NULL,
        Phone           NVARCHAR(30) NOT NULL,
        Email           NVARCHAR(150) NULL,
        Address         NVARCHAR(350) NULL,
        GSTNumber       NVARCHAR(30) NULL,
        OpeningBalance  DECIMAL(18,2) NOT NULL CONSTRAINT DF_Suppliers_OpenBal DEFAULT (0),
        CurrentBalance  DECIMAL(18,2) NOT NULL CONSTRAINT DF_Suppliers_CurrBal DEFAULT (0),
        IsActive        BIT NOT NULL CONSTRAINT DF_Suppliers_IsActive DEFAULT (1),
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_Suppliers_CreatedDate DEFAULT (SYSDATETIME()),
        ModifiedBy      INT NULL,
        ModifiedDate    DATETIME2(0) NULL
    );
    CREATE INDEX IX_Suppliers_Name ON dbo.Suppliers(SupplierName, SupplierType);
END
GO

-- ============================================================================
-- 5. TRAVEL BOOKINGS (UNIFIED HEADER + MODE-SPECIFIC DETAILS)
-- ============================================================================

IF OBJECT_ID(N'dbo.Bookings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Bookings (
        BookingId       INT IDENTITY(1,1) PRIMARY KEY,
        BookingRef      NVARCHAR(30) NOT NULL UNIQUE,
        BookingType     NVARCHAR(20) NOT NULL CONSTRAINT CK_Bookings_Type CHECK (BookingType IN (N'FLIGHT', N'RAILWAY', N'BUS', N'TOUR')),
        CustomerId      INT NOT NULL CONSTRAINT FK_Bookings_Customers FOREIGN KEY REFERENCES dbo.Customers(CustomerId),
        SupplierId      INT NULL CONSTRAINT FK_Bookings_Suppliers FOREIGN KEY REFERENCES dbo.Suppliers(SupplierId),
        BookingDate     DATE NOT NULL CONSTRAINT DF_Bookings_BookingDate DEFAULT (CAST(SYSDATETIME() AS DATE)),
        TravelDate      DATE NOT NULL,
        BaseFare        DECIMAL(18,2) NOT NULL CONSTRAINT DF_Bookings_BaseFare DEFAULT (0),
        Taxes           DECIMAL(18,2) NOT NULL CONSTRAINT DF_Bookings_Taxes DEFAULT (0),
        ServiceCharge   DECIMAL(18,2) NOT NULL CONSTRAINT DF_Bookings_ServiceCharge DEFAULT (0),
        Discount        DECIMAL(18,2) NOT NULL CONSTRAINT DF_Bookings_Discount DEFAULT (0),
        TotalAmount     DECIMAL(18,2) NOT NULL,
        SupplierCost    DECIMAL(18,2) NOT NULL CONSTRAINT DF_Bookings_SupplierCost DEFAULT (0),
        PaidAmount      DECIMAL(18,2) NOT NULL CONSTRAINT DF_Bookings_PaidAmount DEFAULT (0),
        BalanceAmount   DECIMAL(18,2) NOT NULL CONSTRAINT DF_Bookings_BalanceAmount DEFAULT (0),
        PaymentMode     NVARCHAR(20) NOT NULL CONSTRAINT DF_Bookings_PaymentMode DEFAULT (N'Credit'),
        BankId          INT NULL CONSTRAINT FK_Bookings_Banks FOREIGN KEY REFERENCES dbo.Banks(BankId),
        BookingStatus   NVARCHAR(20) NOT NULL CONSTRAINT DF_Bookings_Status DEFAULT (N'Confirmed'),
        Remarks         NVARCHAR(500) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_Bookings_CreatedDate DEFAULT (SYSDATETIME()),
        ModifiedBy      INT NULL,
        ModifiedDate    DATETIME2(0) NULL
    );
    CREATE INDEX IX_Bookings_Type_Date ON dbo.Bookings(BookingType, BookingDate DESC);
    CREATE INDEX IX_Bookings_Customer ON dbo.Bookings(CustomerId);
END
GO

IF OBJECT_ID(N'dbo.FlightBookings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FlightBookings (
        FlightBookingId     INT IDENTITY(1,1) PRIMARY KEY,
        BookingId           INT NOT NULL UNIQUE CONSTRAINT FK_FlightBookings_Bookings FOREIGN KEY REFERENCES dbo.Bookings(BookingId),
        PNR                 NVARCHAR(30) NOT NULL,
        AirlineName         NVARCHAR(100) NOT NULL,
        FlightNumber        NVARCHAR(30) NOT NULL,
        OriginAirport       NVARCHAR(60) NOT NULL,
        DestinationAirport  NVARCHAR(60) NOT NULL,
        DepartureDateTime   DATETIME2(0) NOT NULL,
        ArrivalDateTime     DATETIME2(0) NULL,
        CabinClass          NVARCHAR(30) NOT NULL CONSTRAINT DF_Flight_Cabin DEFAULT (N'Economy'),
        PassengerCount      INT NOT NULL CONSTRAINT DF_Flight_Pax DEFAULT (1),
        PassengerDetails    NVARCHAR(1000) NULL
    );
END
GO

IF OBJECT_ID(N'dbo.RailwayBookings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.RailwayBookings (
        RailwayBookingId    INT IDENTITY(1,1) PRIMARY KEY,
        BookingId           INT NOT NULL UNIQUE CONSTRAINT FK_RailwayBookings_Bookings FOREIGN KEY REFERENCES dbo.Bookings(BookingId),
        PNR                 NVARCHAR(30) NOT NULL,
        TrainNumber         NVARCHAR(30) NOT NULL,
        TrainName           NVARCHAR(120) NOT NULL,
        FromStation         NVARCHAR(80) NOT NULL,
        ToStation           NVARCHAR(80) NOT NULL,
        JourneyDate         DATE NOT NULL,
        CoachClass          NVARCHAR(30) NOT NULL,
        Quota               NVARCHAR(30) NOT NULL CONSTRAINT DF_Rail_Quota DEFAULT (N'General'),
        PassengerCount      INT NOT NULL CONSTRAINT DF_Rail_Pax DEFAULT (1),
        PassengerDetails    NVARCHAR(1000) NULL
    );
END
GO

IF OBJECT_ID(N'dbo.BusBookings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BusBookings (
        BusBookingId        INT IDENTITY(1,1) PRIMARY KEY,
        BookingId           INT NOT NULL UNIQUE CONSTRAINT FK_BusBookings_Bookings FOREIGN KEY REFERENCES dbo.Bookings(BookingId),
        TicketNumber        NVARCHAR(40) NOT NULL,
        OperatorName        NVARCHAR(120) NOT NULL,
        BusType             NVARCHAR(60) NOT NULL,
        BoardingPoint       NVARCHAR(120) NOT NULL,
        DroppingPoint       NVARCHAR(120) NOT NULL,
        JourneyDate         DATE NOT NULL,
        SeatNumbers         NVARCHAR(120) NOT NULL,
        PassengerCount      INT NOT NULL CONSTRAINT DF_Bus_Pax DEFAULT (1),
        PassengerDetails    NVARCHAR(1000) NULL
    );
END
GO

IF OBJECT_ID(N'dbo.TourPackageBookings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TourPackageBookings (
        TourBookingId       INT IDENTITY(1,1) PRIMARY KEY,
        BookingId           INT NOT NULL UNIQUE CONSTRAINT FK_TourBookings_Bookings FOREIGN KEY REFERENCES dbo.Bookings(BookingId),
        PackageName         NVARCHAR(150) NOT NULL,
        Destination         NVARCHAR(150) NOT NULL,
        StartDate           DATE NOT NULL,
        EndDate             DATE NOT NULL,
        DurationDays        INT NOT NULL,
        AdultsCount         INT NOT NULL CONSTRAINT DF_Tour_Adults DEFAULT (1),
        ChildrenCount       INT NOT NULL CONSTRAINT DF_Tour_Children DEFAULT (0),
        HotelCategory       NVARCHAR(50) NULL,
        IncludesFlight      BIT NOT NULL CONSTRAINT DF_Tour_Flight DEFAULT (0),
        ItinerarySummary    NVARCHAR(2000) NULL
    );
END
GO

-- ============================================================================
-- 6. MONEY EXCHANGE, CARD SWIPE (NO SENSITIVE CARD DATA), BANK TXNS, EXPENSES
-- ============================================================================

IF OBJECT_ID(N'dbo.MoneyExchanges', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MoneyExchanges (
        ExchangeId      INT IDENTITY(1,1) PRIMARY KEY,
        ReceiptNo       NVARCHAR(30) NOT NULL UNIQUE,
        ExchangeType    NVARCHAR(10) NOT NULL CONSTRAINT CK_MoneyExchanges_Type CHECK (ExchangeType IN (N'BUY', N'SELL')),
        CustomerId      INT NULL CONSTRAINT FK_MoneyExchanges_Customers FOREIGN KEY REFERENCES dbo.Customers(CustomerId),
        CustomerName    NVARCHAR(150) NOT NULL,
        CustomerPhone   NVARCHAR(30) NULL,
        PassportOrIdNo  NVARCHAR(50) NULL,
        CurrencyId      INT NOT NULL CONSTRAINT FK_MoneyExchanges_Currencies FOREIGN KEY REFERENCES dbo.Currencies(CurrencyId),
        ForeignAmount   DECIMAL(18,4) NOT NULL CONSTRAINT CK_MoneyExchanges_ForeignAmt CHECK (ForeignAmount > 0),
        ExchangeRate    DECIMAL(18,6) NOT NULL CONSTRAINT CK_MoneyExchanges_Rate CHECK (ExchangeRate > 0),
        LocalAmount     DECIMAL(18,2) NOT NULL CONSTRAINT CK_MoneyExchanges_LocalAmt CHECK (LocalAmount > 0),
        CostRate        DECIMAL(18,6) NOT NULL CONSTRAINT DF_MoneyExchanges_CostRate DEFAULT (0),
        ProfitAmount    DECIMAL(18,2) NOT NULL CONSTRAINT DF_MoneyExchanges_Profit DEFAULT (0),
        PaymentMode     NVARCHAR(20) NOT NULL CONSTRAINT CK_MoneyExchanges_PayMode CHECK (PaymentMode IN (N'Cash', N'Bank')),
        BankId          INT NULL CONSTRAINT FK_MoneyExchanges_Banks FOREIGN KEY REFERENCES dbo.Banks(BankId),
        ExchangeDate    DATE NOT NULL CONSTRAINT DF_MoneyExchanges_Date DEFAULT (CAST(SYSDATETIME() AS DATE)),
        Remarks         NVARCHAR(400) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_MoneyExchanges_CreatedDate DEFAULT (SYSDATETIME())
    );
    CREATE INDEX IX_MoneyExchanges_Date ON dbo.MoneyExchanges(ExchangeDate DESC);
END
GO

IF OBJECT_ID(N'dbo.CardSwipeTransactions', N'U') IS NULL
BEGIN
    -- PCI-Safe: Only non-sensitive masked CardLast4 (4 digits) & network stored. Never store PAN, CVV, PIN, or Expiry.
    CREATE TABLE dbo.CardSwipeTransactions (
        SwipeId         INT IDENTITY(1,1) PRIMARY KEY,
        TransactionNo   NVARCHAR(30) NOT NULL UNIQUE,
        CustomerId      INT NULL CONSTRAINT FK_CardSwipe_Customers FOREIGN KEY REFERENCES dbo.Customers(CustomerId),
        CardHolderName  NVARCHAR(150) NOT NULL,
        CardLast4       CHAR(4) NOT NULL CONSTRAINT CK_CardSwipe_Last4 CHECK (CardLast4 LIKE '[0-9][0-9][0-9][0-9]'),
        CardNetwork     NVARCHAR(30) NOT NULL,
        CardType        NVARCHAR(20) NOT NULL CONSTRAINT CK_CardSwipe_CardType CHECK (CardType IN (N'Credit', N'Debit')),
        SwipeAmount     DECIMAL(18,2) NOT NULL CONSTRAINT CK_CardSwipe_Amt CHECK (SwipeAmount > 0),
        MDRPercent      DECIMAL(6,3) NOT NULL CONSTRAINT DF_CardSwipe_MDRPct DEFAULT (0),
        MDRCharge       DECIMAL(18,2) NOT NULL CONSTRAINT DF_CardSwipe_MDRCharge DEFAULT (0),
        NetAmount       DECIMAL(18,2) NOT NULL,
        BankId          INT NOT NULL CONSTRAINT FK_CardSwipe_Banks FOREIGN KEY REFERENCES dbo.Banks(BankId),
        TerminalRefNo   NVARCHAR(60) NOT NULL,
        SwipeDate       DATE NOT NULL CONSTRAINT DF_CardSwipe_Date DEFAULT (CAST(SYSDATETIME() AS DATE)),
        Remarks         NVARCHAR(400) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_CardSwipe_CreatedDate DEFAULT (SYSDATETIME())
    );
    CREATE INDEX IX_CardSwipe_Date ON dbo.CardSwipeTransactions(SwipeDate DESC);
END
GO

IF OBJECT_ID(N'dbo.BankTransactions', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BankTransactions (
        BankTxnId       INT IDENTITY(1,1) PRIMARY KEY,
        TxnRefNo        NVARCHAR(30) NOT NULL UNIQUE,
        BankId          INT NOT NULL CONSTRAINT FK_BankTxns_Banks FOREIGN KEY REFERENCES dbo.Banks(BankId),
        ToBankId        INT NULL CONSTRAINT FK_BankTxns_ToBanks FOREIGN KEY REFERENCES dbo.Banks(BankId),
        TxnType         NVARCHAR(20) NOT NULL CONSTRAINT CK_BankTxns_Type CHECK (TxnType IN (N'DEPOSIT', N'WITHDRAWAL', N'TRANSFER', N'INTEREST', N'CHARGE')),
        Amount          DECIMAL(18,2) NOT NULL CONSTRAINT CK_BankTxns_Amt CHECK (Amount > 0),
        TxnDate         DATE NOT NULL CONSTRAINT DF_BankTxns_Date DEFAULT (CAST(SYSDATETIME() AS DATE)),
        ChequeOrUTR     NVARCHAR(60) NULL,
        Description     NVARCHAR(400) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_BankTxns_CreatedDate DEFAULT (SYSDATETIME())
    );
    CREATE INDEX IX_BankTransactions_Date ON dbo.BankTransactions(TxnDate DESC);
END
GO

IF OBJECT_ID(N'dbo.Expenses', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Expenses (
        ExpenseId       INT IDENTITY(1,1) PRIMARY KEY,
        VoucherNo       NVARCHAR(30) NOT NULL UNIQUE,
        CategoryId      INT NOT NULL CONSTRAINT FK_Expenses_Categories FOREIGN KEY REFERENCES dbo.ExpenseCategories(CategoryId),
        ExpenseDate     DATE NOT NULL CONSTRAINT DF_Expenses_Date DEFAULT (CAST(SYSDATETIME() AS DATE)),
        Amount          DECIMAL(18,2) NOT NULL CONSTRAINT CK_Expenses_Amt CHECK (Amount > 0),
        PaymentMode     NVARCHAR(20) NOT NULL CONSTRAINT CK_Expenses_PayMode CHECK (PaymentMode IN (N'Cash', N'Bank')),
        BankId          INT NULL CONSTRAINT FK_Expenses_Banks FOREIGN KEY REFERENCES dbo.Banks(BankId),
        PaidTo          NVARCHAR(150) NOT NULL,
        ReferenceNo     NVARCHAR(60) NULL,
        Description     NVARCHAR(500) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_Expenses_CreatedDate DEFAULT (SYSDATETIME())
    );
    CREATE INDEX IX_Expenses_Date ON dbo.Expenses(ExpenseDate DESC);
END
GO

IF OBJECT_ID(N'dbo.ReceiptsPayments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ReceiptsPayments (
        VoucherId       INT IDENTITY(1,1) PRIMARY KEY,
        VoucherNo       NVARCHAR(30) NOT NULL UNIQUE,
        VoucherType     NVARCHAR(15) NOT NULL CONSTRAINT CK_ReceiptsPayments_Type CHECK (VoucherType IN (N'RECEIPT', N'PAYMENT')),
        VoucherDate     DATE NOT NULL CONSTRAINT DF_ReceiptsPayments_Date DEFAULT (CAST(SYSDATETIME() AS DATE)),
        CustomerId      INT NULL CONSTRAINT FK_ReceiptsPayments_Customers FOREIGN KEY REFERENCES dbo.Customers(CustomerId),
        SupplierId      INT NULL CONSTRAINT FK_ReceiptsPayments_Suppliers FOREIGN KEY REFERENCES dbo.Suppliers(SupplierId),
        Amount          DECIMAL(18,2) NOT NULL CONSTRAINT CK_ReceiptsPayments_Amt CHECK (Amount > 0),
        PaymentMode     NVARCHAR(20) NOT NULL CONSTRAINT CK_ReceiptsPayments_Mode CHECK (PaymentMode IN (N'Cash', N'Bank')),
        BankId          INT NULL CONSTRAINT FK_ReceiptsPayments_Banks FOREIGN KEY REFERENCES dbo.Banks(BankId),
        ReferenceNo     NVARCHAR(60) NULL,
        Narration       NVARCHAR(500) NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_ReceiptsPayments_CreatedDate DEFAULT (SYSDATETIME())
    );
    CREATE INDEX IX_ReceiptsPayments_Date ON dbo.ReceiptsPayments(VoucherDate DESC);
END
GO

-- ============================================================================
-- 7. JOURNAL ENTRIES (DOUBLE-ENTRY ACCOUNTING LEDGER)
-- ============================================================================

IF OBJECT_ID(N'dbo.JournalEntries', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.JournalEntries (
        JournalId       INT IDENTITY(1,1) PRIMARY KEY,
        VoucherNo       NVARCHAR(30) NOT NULL UNIQUE,
        JournalDate     DATE NOT NULL,
        ReferenceType   NVARCHAR(30) NOT NULL,
        ReferenceId     INT NULL,
        Narration       NVARCHAR(500) NOT NULL,
        TotalDebit      DECIMAL(18,2) NOT NULL,
        TotalCredit     DECIMAL(18,2) NOT NULL,
        CreatedBy       INT NULL,
        CreatedDate     DATETIME2(0) NOT NULL CONSTRAINT DF_JournalEntries_CreatedDate DEFAULT (SYSDATETIME()),
        CONSTRAINT CK_JournalEntries_Balanced CHECK (TotalDebit = TotalCredit)
    );
    CREATE INDEX IX_JournalEntries_Date ON dbo.JournalEntries(JournalDate DESC);
    CREATE INDEX IX_JournalEntries_Ref ON dbo.JournalEntries(ReferenceType, ReferenceId);
END
GO

IF OBJECT_ID(N'dbo.JournalEntryLines', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.JournalEntryLines (
        LineId          BIGINT IDENTITY(1,1) PRIMARY KEY,
        JournalId       INT NOT NULL CONSTRAINT FK_JournalLines_Journal FOREIGN KEY REFERENCES dbo.JournalEntries(JournalId),
        AccountId       INT NOT NULL CONSTRAINT FK_JournalLines_Account FOREIGN KEY REFERENCES dbo.AccountsChart(AccountId),
        BankId          INT NULL CONSTRAINT FK_JournalLines_Bank FOREIGN KEY REFERENCES dbo.Banks(BankId),
        CustomerId      INT NULL CONSTRAINT FK_JournalLines_Customer FOREIGN KEY REFERENCES dbo.Customers(CustomerId),
        SupplierId      INT NULL CONSTRAINT FK_JournalLines_Supplier FOREIGN KEY REFERENCES dbo.Suppliers(SupplierId),
        DebitAmount     DECIMAL(18,2) NOT NULL CONSTRAINT DF_JournalLines_Dr DEFAULT (0),
        CreditAmount    DECIMAL(18,2) NOT NULL CONSTRAINT DF_JournalLines_Cr DEFAULT (0),
        LineNarration   NVARCHAR(300) NULL
    );
    CREATE INDEX IX_JournalEntryLines_Account ON dbo.JournalEntryLines(AccountId);
    CREATE INDEX IX_JournalEntryLines_Bank ON dbo.JournalEntryLines(BankId);
    CREATE INDEX IX_JournalEntryLines_Customer ON dbo.JournalEntryLines(CustomerId);
    CREATE INDEX IX_JournalEntryLines_Supplier ON dbo.JournalEntryLines(SupplierId);
END
GO

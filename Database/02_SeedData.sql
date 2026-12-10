-- ============================================================================
-- TravelManagement (Database: Shariq) - Initial Seed Data
-- ============================================================================

SET NOCOUNT ON;
GO

-- 1. ROLES
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Admin')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Admin', N'Full system administrator access');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Manager')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Manager', N'Operations and financial supervisor');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Accountant')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Accountant', N'Accounting, banking, expenses and reports');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = N'Agent')
    INSERT INTO dbo.Roles (RoleName, Description) VALUES (N'Agent', N'Travel bookings, customers and currency desk');
GO

-- 2. DEFAULT USERS (Plain Text Passwords)
-- Passwords:
--   admin      -> Admin@123
--   accountant -> Account@123
--   agent      -> Agent@123
DECLARE @AdminRoleId INT = (SELECT RoleId FROM dbo.Roles WHERE RoleName = N'Admin');
DECLARE @AcctRoleId  INT = (SELECT RoleId FROM dbo.Roles WHERE RoleName = N'Accountant');
DECLARE @AgentRoleId INT = (SELECT RoleId FROM dbo.Roles WHERE RoleName = N'Agent');

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = N'admin')
    INSERT INTO dbo.Users (Username, Password, FullName, Email, Phone, RoleId, IsActive, CreatedBy)
    VALUES (N'admin', N'Admin@123', N'System Administrator', N'admin@travelpro.local', N'+91-9800000001', @AdminRoleId, 1, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = N'accountant')
    INSERT INTO dbo.Users (Username, Password, FullName, Email, Phone, RoleId, IsActive, CreatedBy)
    VALUES (N'accountant', N'Account@123', N'Senior Accountant', N'accounts@travelpro.local', N'+91-9800000002', @AcctRoleId, 1, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = N'agent')
    INSERT INTO dbo.Users (Username, Password, FullName, Email, Phone, RoleId, IsActive, CreatedBy)
    VALUES (N'agent', N'Agent@123', N'Travel Desk Agent', N'desk@travelpro.local', N'+91-9800000003', @AgentRoleId, 1, 1);
GO

-- 3. DOUBLE-ENTRY CHART OF ACCOUNTS
DECLARE @Accounts TABLE (Code NVARCHAR(20), Name NVARCHAR(150), Type NVARCHAR(20), IsSys BIT);
INSERT INTO @Accounts (Code, Name, Type, IsSys) VALUES
(N'1001', N'Cash in Hand', N'Asset', 1),
(N'1002', N'Bank Accounts', N'Asset', 1),
(N'1003', N'Accounts Receivable - Customers', N'Asset', 1),
(N'1004', N'Foreign Currency Inventory', N'Asset', 1),
(N'1005', N'POS Card Clearing Receivable', N'Asset', 1),
(N'2001', N'Accounts Payable - Suppliers', N'Liability', 1),
(N'2002', N'Taxes & GST Payable', N'Liability', 1),
(N'3001', N'Owner Capital & Opening Equity', N'Equity', 1),
(N'4001', N'Flight Ticket Revenue', N'Income', 1),
(N'4002', N'Railway Ticket Revenue', N'Income', 1),
(N'4003', N'Bus Ticket Revenue', N'Income', 1),
(N'4004', N'Tour Package Revenue', N'Income', 1),
(N'4005', N'Service Charge & Commission Income', N'Income', 1),
(N'4006', N'Forex Trading Revenue', N'Income', 1),
(N'4007', N'Bank Interest & Other Income', N'Income', 1),
(N'5001', N'Ticket & Tour Cost of Sales', N'Expense', 1),
(N'5002', N'Forex Cost of Currency Sold', N'Expense', 1),
(N'5003', N'Card Swipe MDR & Bank Charges', N'Expense', 1),
(N'5004', N'Operating & Administrative Expenses', N'Expense', 1);

INSERT INTO dbo.AccountsChart (AccountCode, AccountName, AccountType, IsSystemAccount, IsActive, CreatedBy)
SELECT a.Code, a.Name, a.Type, a.IsSys, 1, 1
FROM @Accounts a
WHERE NOT EXISTS (SELECT 1 FROM dbo.AccountsChart c WHERE c.AccountCode = a.Code);
GO

-- 4. CURRENCIES, INITIAL EXCHANGE RATES & CURRENCY STOCK
IF NOT EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = N'INR')
    INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, CreatedBy) VALUES (N'INR', N'Indian Rupee', N'₹', 1, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = N'USD')
    INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, CreatedBy) VALUES (N'USD', N'US Dollar', N'$', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = N'EUR')
    INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, CreatedBy) VALUES (N'EUR', N'Euro', N'€', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = N'GBP')
    INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, CreatedBy) VALUES (N'GBP', N'British Pound', N'£', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = N'AED')
    INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, CreatedBy) VALUES (N'AED', N'UAE Dirham', N'د.إ', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = N'SGD')
    INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, CreatedBy) VALUES (N'SGD', N'Singapore Dollar', N'S$', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = N'SAR')
    INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, CreatedBy) VALUES (N'SAR', N'Saudi Riyal', N'﷼', 0, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.Currencies WHERE CurrencyCode = N'THB')
    INSERT INTO dbo.Currencies (CurrencyCode, CurrencyName, Symbol, IsBaseCurrency, CreatedBy) VALUES (N'THB', N'Thai Baht', N'฿', 0, 1);
GO

-- Initialize CurrencyStock rows for all currencies
INSERT INTO dbo.CurrencyStock (CurrencyId, AvailableQty, AvgCostRate, LastUpdatedBy)
SELECT c.CurrencyId,
       CASE c.CurrencyCode
           WHEN N'USD' THEN 5000.0000
           WHEN N'EUR' THEN 3000.0000
           WHEN N'GBP' THEN 2000.0000
           WHEN N'AED' THEN 15000.0000
           WHEN N'SGD' THEN 2500.0000
           ELSE 0.0000
       END,
       CASE c.CurrencyCode
           WHEN N'USD' THEN 83.200000
           WHEN N'EUR' THEN 90.100000
           WHEN N'GBP' THEN 105.400000
           WHEN N'AED' THEN 22.650000
           WHEN N'SGD' THEN 62.100000
           ELSE 1.000000
       END,
       1
FROM dbo.Currencies c
WHERE NOT EXISTS (SELECT 1 FROM dbo.CurrencyStock cs WHERE cs.CurrencyId = c.CurrencyId);
GO

-- Seed ExchangeRates for non-base currencies
DECLARE @Today DATE = CAST(SYSDATETIME() AS DATE);
INSERT INTO dbo.ExchangeRates (CurrencyId, BuyRate, SellRate, EffectiveDate, IsActive, CreatedBy)
SELECT c.CurrencyId,
       CASE c.CurrencyCode
           WHEN N'USD' THEN 83.200000
           WHEN N'EUR' THEN 90.100000
           WHEN N'GBP' THEN 105.400000
           WHEN N'AED' THEN 22.650000
           WHEN N'SGD' THEN 62.100000
           WHEN N'SAR' THEN 22.150000
           WHEN N'THB' THEN 2.400000
       END,
       CASE c.CurrencyCode
           WHEN N'USD' THEN 84.500000
           WHEN N'EUR' THEN 91.800000
           WHEN N'GBP' THEN 107.200000
           WHEN N'AED' THEN 23.250000
           WHEN N'SGD' THEN 63.400000
           WHEN N'SAR' THEN 22.750000
           WHEN N'THB' THEN 2.580000
       END,
       @Today, 1, 1
FROM dbo.Currencies c
WHERE c.IsBaseCurrency = 0
  AND NOT EXISTS (SELECT 1 FROM dbo.ExchangeRates r WHERE r.CurrencyId = c.CurrencyId);
GO

-- 5. SAMPLE BANKS & OPENING BALANCES
IF NOT EXISTS (SELECT 1 FROM dbo.Banks WHERE AccountNumber = N'HDFC-0011223344')
BEGIN
    INSERT INTO dbo.Banks (BankName, BranchName, AccountNumber, AccountHolderName, IFSCCode, AccountType, OpeningBalance, CurrentBalance, CreatedBy)
    VALUES
    (N'HDFC Bank', N'MG Road Corporate', N'HDFC-0011223344', N'TravelPro Tours & Forex Pvt Ltd', N'HDFC0000123', N'Current', 500000.00, 500000.00, 1),
    (N'ICICI Bank', N'Connaught Place', N'ICIC-9988776655', N'TravelPro Tours & Forex Pvt Ltd', N'ICIC0000456', N'Current', 350000.00, 350000.00, 1);
END
GO

-- Opening Cash & Bank Equity Journal Entry if no journals exist yet
IF NOT EXISTS (SELECT 1 FROM dbo.JournalEntries)
BEGIN
    DECLARE @CashAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');
    DECLARE @BankAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
    DECLARE @ForexAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1004');
    DECLARE @EquityAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'3001');
    DECLARE @Bank1 INT = (SELECT TOP 1 BankId FROM dbo.Banks WHERE AccountNumber = N'HDFC-0011223344');
    DECLARE @Bank2 INT = (SELECT TOP 1 BankId FROM dbo.Banks WHERE AccountNumber = N'ICIC-9988776655');

    DECLARE @OpeningCash DECIMAL(18,2) = 150000.00;
    DECLARE @OpeningBank DECIMAL(18,2) = 850000.00;
    DECLARE @OpeningForex DECIMAL(18,2) = (SELECT ISNULL(SUM(AvailableQty * AvgCostRate), 0) FROM dbo.CurrencyStock);
    DECLARE @TotalOpen DECIMAL(18,2) = @OpeningCash + @OpeningBank + @OpeningForex;

    INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
    VALUES (N'OPEN-0001', CAST(SYSDATETIME() AS DATE), N'OPENING', NULL, N'Opening Cash, Bank & Forex Stock Balances', @TotalOpen, @TotalOpen, 1);

    DECLARE @JId INT = SCOPE_IDENTITY();
    INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
    VALUES
    (@JId, @CashAcc, NULL, @OpeningCash, 0, N'Opening Cash in Hand'),
    (@JId, @BankAcc, @Bank1, 500000.00, 0, N'Opening HDFC Bank Balance'),
    (@JId, @BankAcc, @Bank2, 350000.00, 0, N'Opening ICICI Bank Balance'),
    (@JId, @ForexAcc, NULL, @OpeningForex, 0, N'Opening Foreign Currency Stock Valuation'),
    (@JId, @EquityAcc, NULL, 0, @TotalOpen, N'Opening Capital Equity');
END
GO

-- 6. EXPENSE CATEGORIES
IF NOT EXISTS (SELECT 1 FROM dbo.ExpenseCategories)
BEGIN
    INSERT INTO dbo.ExpenseCategories (CategoryName, Description, CreatedBy) VALUES
    (N'Office Rent', N'Monthly branch office lease and maintenance', 1),
    (N'Staff Salaries', N'Employee payroll and allowances', 1),
    (N'Internet & Telecom', N'Broadband, GDS connectivity and mobile bills', 1),
    (N'Marketing & Ads', N'Digital campaigns and promotional material', 1),
    (N'Office Utilities', N'Electricity, water, stationery and pantry', 1),
    (N'Travel & Conveyance', N'Local staff travel and courier charges', 1);
END
GO

-- 7. SAMPLE CUSTOMERS & SUPPLIERS
IF NOT EXISTS (SELECT 1 FROM dbo.Customers)
BEGIN
    INSERT INTO dbo.Customers (CustomerCode, FullName, Phone, Email, Address, PassportNumber, PANNumber, OpeningBalance, CurrentBalance, CreatedBy) VALUES
    (N'CUST-0001', N'Aarav Sharma', N'9811122233', N'aarav.sharma@example.com', N'Sector 18, Gurugram, Haryana', N'Z4589120', N'ABCPS1234K', 0.00, 0.00, 1),
    (N'CUST-0002', N'Priya Nair', N'9822233344', N'priya.nair@example.com', N'Indiranagar, Bengaluru', N'P7845123', N'DEFNP5678M', 0.00, 0.00, 1),
    (N'CUST-0003', N'Rohan Mehta', N'9833344455', N'rohan.mehta@example.com', N'Bandra West, Mumbai', N'M9912345', N'GHIPM9012R', 0.00, 0.00, 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Suppliers)
BEGIN
    INSERT INTO dbo.Suppliers (SupplierCode, SupplierName, SupplierType, ContactPerson, Phone, Email, Address, OpeningBalance, CurrentBalance, CreatedBy) VALUES
    (N'SUP-0001', N'Amadeus Air Consolidator', N'Airline', N'Vikram Joshi', N'9911001122', N'support@amadeus-partner.example', N'Aerocity, New Delhi', 0.00, 0.00, 1),
    (N'SUP-0002', N'IRCTC Authorized Partner', N'Railway', N'Suresh Verma', N'9911002233', N'rail@irctc-partner.example', N'Connaught Place, New Delhi', 0.00, 0.00, 1),
    (N'SUP-0003', N'RedBus & Volvo Fleet Desk', N'BusOperator', N'Karan Kapoor', N'9911003344', N'fleet@busdesk.example', N'Koramangala, Bengaluru', 0.00, 0.00, 1),
    (N'SUP-0004', N'Global Holiday DMC', N'TourOperator', N'Meera Iyer', N'9911004455', N'ops@globaldmc.example', N'Nariman Point, Mumbai', 0.00, 0.00, 1);
END
GO

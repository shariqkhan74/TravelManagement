# TravelPro ERP — Travel Booking, Money Exchange & Financial Management

Enterprise travel agency, foreign currency exchange, and double-entry accounting system built with **ASP.NET Web Forms (.NET Framework 4.8)**, **C#**, **ADO.NET**, **Microsoft SQL Server Stored Procedures**, **Bootstrap 5**, **jQuery**, and **Chart.js**.

## Architecture
- **Three-Tier Architecture (`TravelManagement/App_Code/`)**
  - `Models/` — Domain entities using `decimal` for financial precision
  - `DAL/` — Parameterized ADO.NET (`SqlConnection`, `SqlCommand`, `SqlDataReader`, `SqlParameter`) calling SQL Server stored procedures
  - `BLL/` — Business rules, validation, and role enforcement
  - `Common/` — Session authentication, role-based authorization (`BasePage`), validation helpers
- **Database (`Database/`)**
  - `01_Schema.sql` — 24 normalized tables with double-entry ledger (`JournalEntries` / `JournalEntryLines`), `AuditLogs`, and PCI-safe card swipe records (`CardLast4` only)
  - `02_SeedData.sql` — Roles, Chart of Accounts, currencies, exchange rates, sample banks, customers, suppliers
  - `03_SP_Auth_Master.sql`, `04_SP_Bookings.sql`, `05_SP_Finance_Reports.sql` — 50 stored procedures using SQL transactions

## Modules
- Flight, Railway, Bus & Tour Package Bookings + Printable Tax Invoices
- Money Exchange (Buy/Sell), Weighted-Average Cost & Live Currency Stock + Printable Exchange Receipts
- POS / Card Swipe Transactions (MDR fee settlement)
- Bank Accounts, Deposits, Withdrawals, Inter-Bank Transfers & Bank Book
- Expenses, Customer Receipts, Supplier Payments, Customer Ledger
- Cash Book, Day Book, Profit & Loss Statement, Executive Dashboard & Audit Logs

## Setup
1. Deploy SQL scripts in `Database/` (`01_Schema.sql` through `05_SP_Finance_Reports.sql`) to Microsoft SQL Server (`SetupDatabase.bat`).
2. Configure the `TravelManagementDB` connection string in `TravelManagement/Web.config`.
3. Open `TravelManagement.sln` in Visual Studio 2022 (or host `TravelManagement/` on Windows IIS with .NET Framework 4.8).

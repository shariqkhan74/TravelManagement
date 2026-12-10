using System;
using System.Data;

namespace TravelManagement.DAL
{
    public class MasterDal
    {
        public DataTable GetCurrencies(bool onlyActive, bool excludeBase)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Currency_GetAll",
                SqlHelper.Param("@OnlyActive", onlyActive),
                SqlHelper.Param("@ExcludeBase", excludeBase)
            );
        }

        public int SaveCurrency(int currencyId, string code, string name, string symbol, bool isBase, bool isActive, int createdBy)
        {
            return Convert.ToInt32(SqlHelper.ExecuteScalar(
                "dbo.sp_Currency_Save",
                SqlHelper.Param("@CurrencyId", currencyId),
                SqlHelper.Param("@CurrencyCode", code),
                SqlHelper.Param("@CurrencyName", name),
                SqlHelper.Param("@Symbol", symbol),
                SqlHelper.Param("@IsBaseCurrency", isBase),
                SqlHelper.Param("@IsActive", isActive),
                SqlHelper.Param("@CreatedBy", createdBy)
            ));
        }

        public DataTable GetExchangeRates(int currencyId)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_ExchangeRate_GetAll",
                SqlHelper.Param("@CurrencyId", currencyId == 0 ? (object)DBNull.Value : currencyId)
            );
        }

        public DataTable GetLatestExchangeRate(int currencyId)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_ExchangeRate_GetLatest",
                SqlHelper.Param("@CurrencyId", currencyId)
            );
        }

        public int SaveExchangeRate(int rateId, int currencyId, decimal buyRate, decimal sellRate, DateTime effectiveDate, bool isActive, int createdBy)
        {
            return Convert.ToInt32(SqlHelper.ExecuteScalar(
                "dbo.sp_ExchangeRate_Save",
                SqlHelper.Param("@RateId", rateId),
                SqlHelper.Param("@CurrencyId", currencyId),
                SqlHelper.DecimalParam("@BuyRate", buyRate, 18, 6),
                SqlHelper.DecimalParam("@SellRate", sellRate, 18, 6),
                SqlHelper.Param("@EffectiveDate", effectiveDate.Date),
                SqlHelper.Param("@IsActive", isActive),
                SqlHelper.Param("@CreatedBy", createdBy)
            ));
        }

        public DataTable GetCurrencyStock()
        {
            return SqlHelper.ExecuteDataTable("dbo.sp_CurrencyStock_GetAll");
        }

        public DataTable GetCurrencyStockLedger(int currencyId)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_CurrencyStockLedger_GetList",
                SqlHelper.Param("@CurrencyId", currencyId == 0 ? (object)DBNull.Value : currencyId)
            );
        }

        public DataTable GetBanks(bool onlyActive)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Bank_GetAll",
                SqlHelper.Param("@OnlyActive", onlyActive)
            );
        }

        public int SaveBank(int bankId, string bankName, string branchName, string accountNumber,
            string holderName, string ifscCode, string accountType, decimal openingBalance, bool isActive, int createdBy)
        {
            return Convert.ToInt32(SqlHelper.ExecuteScalar(
                "dbo.sp_Bank_Save",
                SqlHelper.Param("@BankId", bankId),
                SqlHelper.Param("@BankName", bankName),
                SqlHelper.Param("@BranchName", branchName),
                SqlHelper.Param("@AccountNumber", accountNumber),
                SqlHelper.Param("@AccountHolderName", holderName),
                SqlHelper.Param("@IFSCCode", ifscCode),
                SqlHelper.Param("@AccountType", accountType),
                SqlHelper.DecimalParam("@OpeningBalance", openingBalance, 18, 2),
                SqlHelper.Param("@IsActive", isActive),
                SqlHelper.Param("@CreatedBy", createdBy)
            ));
        }

        public DataTable GetExpenseCategories(bool onlyActive)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_ExpenseCategory_GetAll",
                SqlHelper.Param("@OnlyActive", onlyActive)
            );
        }

        public int SaveExpenseCategory(int categoryId, string categoryName, string description, bool isActive, int createdBy)
        {
            return Convert.ToInt32(SqlHelper.ExecuteScalar(
                "dbo.sp_ExpenseCategory_Save",
                SqlHelper.Param("@CategoryId", categoryId),
                SqlHelper.Param("@CategoryName", categoryName),
                SqlHelper.Param("@Description", description),
                SqlHelper.Param("@IsActive", isActive),
                SqlHelper.Param("@CreatedBy", createdBy)
            ));
        }
    }
}

using System;
using System.Data;
using TravelManagement.Common;
using TravelManagement.DAL;

namespace TravelManagement.BLL
{
    public class MasterBll
    {
        private readonly MasterDal _dal = new MasterDal();

        public DataTable GetCurrencies(bool onlyActive = false, bool excludeBase = false)
        {
            return _dal.GetCurrencies(onlyActive, excludeBase);
        }

        public int SaveCurrency(int currencyId, string code, string name, string symbol, bool isBase, bool isActive, int createdBy)
        {
            code = ValidationHelper.Clean(code).ToUpperInvariant();
            name = ValidationHelper.Clean(name);
            symbol = ValidationHelper.Clean(symbol);
            if (string.IsNullOrEmpty(code) || code.Length > 10) throw new ArgumentException("Valid currency code is required.");
            if (string.IsNullOrEmpty(name)) throw new ArgumentException("Currency name is required.");
            if (string.IsNullOrEmpty(symbol)) throw new ArgumentException("Currency symbol is required.");
            return _dal.SaveCurrency(currencyId, code, name, symbol, isBase, isActive, createdBy);
        }

        public DataTable GetExchangeRates(int currencyId = 0)
        {
            return _dal.GetExchangeRates(currencyId);
        }

        public DataTable GetLatestExchangeRate(int currencyId)
        {
            return _dal.GetLatestExchangeRate(currencyId);
        }

        public int SaveExchangeRate(int rateId, int currencyId, decimal buyRate, decimal sellRate, DateTime effectiveDate, bool isActive, int createdBy)
        {
            if (currencyId <= 0) throw new ArgumentException("Select a currency.");
            if (buyRate <= 0 || sellRate <= 0) throw new ArgumentException("Buy and Sell rates must be greater than zero.");
            if (sellRate < buyRate) throw new ArgumentException("Sell rate should generally be greater than or equal to Buy rate.");
            return _dal.SaveExchangeRate(rateId, currencyId, decimal.Round(buyRate, 6), decimal.Round(sellRate, 6), effectiveDate, isActive, createdBy);
        }

        public DataTable GetCurrencyStock()
        {
            return _dal.GetCurrencyStock();
        }

        public DataTable GetCurrencyStockLedger(int currencyId = 0)
        {
            return _dal.GetCurrencyStockLedger(currencyId);
        }

        public DataTable GetBanks(bool onlyActive = false)
        {
            return _dal.GetBanks(onlyActive);
        }

        public int SaveBank(int bankId, string bankName, string branchName, string accountNumber,
            string holderName, string ifscCode, string accountType, decimal openingBalance, bool isActive, int createdBy)
        {
            bankName = ValidationHelper.Clean(bankName);
            accountNumber = ValidationHelper.Clean(accountNumber);
            holderName = ValidationHelper.Clean(holderName);
            if (string.IsNullOrEmpty(bankName)) throw new ArgumentException("Bank name is required.");
            if (string.IsNullOrEmpty(accountNumber)) throw new ArgumentException("Account number is required.");
            if (string.IsNullOrEmpty(holderName)) throw new ArgumentException("Account holder name is required.");
            if (openingBalance < 0) throw new ArgumentException("Opening balance cannot be negative.");

            return _dal.SaveBank(bankId, bankName, ValidationHelper.Clean(branchName), accountNumber, holderName,
                ValidationHelper.Clean(ifscCode).ToUpperInvariant(), accountType, decimal.Round(openingBalance, 2), isActive, createdBy);
        }

        public DataTable GetExpenseCategories(bool onlyActive = false)
        {
            return _dal.GetExpenseCategories(onlyActive);
        }

        public int SaveExpenseCategory(int categoryId, string categoryName, string description, bool isActive, int createdBy)
        {
            categoryName = ValidationHelper.Clean(categoryName);
            if (string.IsNullOrEmpty(categoryName)) throw new ArgumentException("Category name is required.");
            return _dal.SaveExpenseCategory(categoryId, categoryName, ValidationHelper.Clean(description), isActive, createdBy);
        }
    }
}

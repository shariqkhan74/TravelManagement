using System;
using System.Data;
using TravelManagement.Common;
using TravelManagement.DAL;
using TravelManagement.Models;

namespace TravelManagement.BLL
{
    public class FinanceBll
    {
        private readonly FinanceDal _dal = new FinanceDal();

        public DataTable CreateMoneyExchange(MoneyExchangeModel m)
        {
            if (m.CurrencyId <= 0) throw new ArgumentException("Select a foreign currency.");
            if (string.IsNullOrWhiteSpace(m.CustomerName)) throw new ArgumentException("Customer name is required.");
            if (m.ForeignAmount <= 0) throw new ArgumentException("Foreign amount must be greater than zero.");
            if (m.ExchangeRate <= 0) throw new ArgumentException("Exchange rate must be greater than zero.");
            if (string.Equals(m.PaymentMode, "Bank", StringComparison.OrdinalIgnoreCase) && (!m.BankId.HasValue || m.BankId.Value <= 0))
                throw new ArgumentException("Select a bank account for bank settlement.");

            m.ForeignAmount = decimal.Round(m.ForeignAmount, 4);
            m.ExchangeRate = decimal.Round(m.ExchangeRate, 6);
            return _dal.CreateMoneyExchange(m);
        }

        public DataTable GetMoneyExchanges(string exchangeType = "", int currencyId = 0, string search = "", DateTime? fromDate = null, DateTime? toDate = null)
        {
            return _dal.GetMoneyExchanges(ValidationHelper.Clean(exchangeType), currencyId, ValidationHelper.Clean(search), fromDate, toDate);
        }

        public DataTable GetMoneyExchangeById(int exchangeId)
        {
            return _dal.GetMoneyExchangeById(exchangeId);
        }

        public DataTable CreateCardSwipe(CardSwipeModel m)
        {
            if (string.IsNullOrWhiteSpace(m.CardHolderName)) throw new ArgumentException("Card holder name is required.");
            if (!ValidationHelper.IsValidLast4Digits(m.CardLast4))
                throw new ArgumentException("Enter exactly the last 4 numeric digits of the card only (never full card number).");
            if (m.SwipeAmount <= 0) throw new ArgumentException("Swipe amount must be greater than zero.");
            if (m.MDRPercent < 0 || m.MDRPercent > 25) throw new ArgumentException("MDR percentage must be between 0 and 25.");
            if (m.BankId <= 0) throw new ArgumentException("Select the settlement bank account.");
            if (string.IsNullOrWhiteSpace(m.TerminalRefNo)) throw new ArgumentException("POS terminal reference / RRN is required.");

            m.CardLast4 = m.CardLast4.Trim();
            m.SwipeAmount = decimal.Round(m.SwipeAmount, 2);
            m.MDRPercent = decimal.Round(m.MDRPercent, 3);
            return _dal.CreateCardSwipe(m);
        }

        public DataTable GetCardSwipes(string search = "", DateTime? fromDate = null, DateTime? toDate = null)
        {
            return _dal.GetCardSwipes(ValidationHelper.Clean(search), fromDate, toDate);
        }

        public DataTable CreateBankTransaction(BankTransactionModel m)
        {
            if (m.BankId <= 0) throw new ArgumentException("Select a bank account.");
            if (m.Amount <= 0) throw new ArgumentException("Transaction amount must be greater than zero.");
            if (string.Equals(m.TxnType, "TRANSFER", StringComparison.OrdinalIgnoreCase) && (!m.ToBankId.HasValue || m.ToBankId.Value <= 0 || m.ToBankId.Value == m.BankId))
                throw new ArgumentException("Select a different destination bank account for transfer.");

            m.Amount = decimal.Round(m.Amount, 2);
            return _dal.CreateBankTransaction(m);
        }

        public DataTable GetBankTransactions(int bankId = 0, string txnType = "", DateTime? fromDate = null, DateTime? toDate = null)
        {
            return _dal.GetBankTransactions(bankId, ValidationHelper.Clean(txnType), fromDate, toDate);
        }

        public DataTable CreateExpense(ExpenseModel m)
        {
            if (m.CategoryId <= 0) throw new ArgumentException("Select an expense category.");
            if (m.Amount <= 0) throw new ArgumentException("Expense amount must be greater than zero.");
            if (string.IsNullOrWhiteSpace(m.PaidTo)) throw new ArgumentException("Paid To is required.");
            if (string.Equals(m.PaymentMode, "Bank", StringComparison.OrdinalIgnoreCase) && (!m.BankId.HasValue || m.BankId.Value <= 0))
                throw new ArgumentException("Select a bank account for bank payment.");

            m.Amount = decimal.Round(m.Amount, 2);
            return _dal.CreateExpense(m);
        }

        public DataTable GetExpenses(int categoryId = 0, string search = "", DateTime? fromDate = null, DateTime? toDate = null)
        {
            return _dal.GetExpenses(categoryId, ValidationHelper.Clean(search), fromDate, toDate);
        }

        public DataTable CreateReceiptPayment(ReceiptPaymentModel m)
        {
            if (m.Amount <= 0) throw new ArgumentException("Voucher amount must be greater than zero.");
            if (string.Equals(m.VoucherType, "RECEIPT", StringComparison.OrdinalIgnoreCase) && (!m.CustomerId.HasValue || m.CustomerId.Value <= 0))
                throw new ArgumentException("Select a customer for receipt.");
            if (string.Equals(m.VoucherType, "PAYMENT", StringComparison.OrdinalIgnoreCase) && (!m.SupplierId.HasValue || m.SupplierId.Value <= 0))
                throw new ArgumentException("Select a supplier for payment.");
            if (string.Equals(m.PaymentMode, "Bank", StringComparison.OrdinalIgnoreCase) && (!m.BankId.HasValue || m.BankId.Value <= 0))
                throw new ArgumentException("Select a bank account for bank mode.");

            m.Amount = decimal.Round(m.Amount, 2);
            return _dal.CreateReceiptPayment(m);
        }

        public DataTable GetReceiptsPayments(string voucherType = "", string search = "", DateTime? fromDate = null, DateTime? toDate = null)
        {
            return _dal.GetReceiptsPayments(ValidationHelper.Clean(voucherType), ValidationHelper.Clean(search), fromDate, toDate);
        }

        public DataSet GetCashBook(DateTime fromDate, DateTime toDate)
        {
            return _dal.GetCashBook(fromDate, toDate);
        }

        public DataSet GetBankBook(int bankId, DateTime fromDate, DateTime toDate)
        {
            return _dal.GetBankBook(bankId, fromDate, toDate);
        }

        public DataTable GetDayBook(DateTime fromDate, DateTime toDate, string referenceType = "")
        {
            return _dal.GetDayBook(fromDate, toDate, ValidationHelper.Clean(referenceType));
        }

        public DataTable GetProfitLoss(DateTime fromDate, DateTime toDate)
        {
            return _dal.GetProfitLoss(fromDate, toDate);
        }

        public DataSet GetDashboardSummary()
        {
            return _dal.GetDashboardSummary();
        }
    }
}

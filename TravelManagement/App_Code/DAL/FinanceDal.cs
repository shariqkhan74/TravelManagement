using System;
using System.Data;
using TravelManagement.Models;

namespace TravelManagement.DAL
{
    public class FinanceDal
    {
        public DataTable CreateMoneyExchange(MoneyExchangeModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_MoneyExchange_Create",
                SqlHelper.Param("@ExchangeType", m.ExchangeType),
                SqlHelper.Param("@CustomerId", m.CustomerId),
                SqlHelper.Param("@CustomerName", m.CustomerName),
                SqlHelper.Param("@CustomerPhone", m.CustomerPhone),
                SqlHelper.Param("@PassportOrIdNo", m.PassportOrIdNo),
                SqlHelper.Param("@CurrencyId", m.CurrencyId),
                SqlHelper.DecimalParam("@ForeignAmount", m.ForeignAmount, 18, 4),
                SqlHelper.DecimalParam("@ExchangeRate", m.ExchangeRate, 18, 6),
                SqlHelper.Param("@PaymentMode", m.PaymentMode),
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@ExchangeDate", m.ExchangeDate.Date),
                SqlHelper.Param("@Remarks", m.Remarks),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable GetMoneyExchanges(string exchangeType, int currencyId, string search, DateTime? fromDate, DateTime? toDate)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_MoneyExchange_GetList",
                SqlHelper.Param("@ExchangeType", exchangeType),
                SqlHelper.Param("@CurrencyId", currencyId == 0 ? (object)DBNull.Value : currencyId),
                SqlHelper.Param("@Search", search),
                SqlHelper.Param("@FromDate", fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@ToDate", toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value)
            );
        }

        public DataTable GetMoneyExchangeById(int exchangeId)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_MoneyExchange_GetById",
                SqlHelper.Param("@ExchangeId", exchangeId)
            );
        }

        public DataTable CreateCardSwipe(CardSwipeModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_CardSwipe_Create",
                SqlHelper.Param("@CustomerId", m.CustomerId),
                SqlHelper.Param("@CardHolderName", m.CardHolderName),
                SqlHelper.Param("@CardLast4", m.CardLast4),
                SqlHelper.Param("@CardNetwork", m.CardNetwork),
                SqlHelper.Param("@CardType", m.CardType),
                SqlHelper.DecimalParam("@SwipeAmount", m.SwipeAmount),
                SqlHelper.DecimalParam("@MDRPercent", m.MDRPercent, 6, 3),
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@TerminalRefNo", m.TerminalRefNo),
                SqlHelper.Param("@SwipeDate", m.SwipeDate.Date),
                SqlHelper.Param("@Remarks", m.Remarks),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable GetCardSwipes(string search, DateTime? fromDate, DateTime? toDate)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_CardSwipe_GetList",
                SqlHelper.Param("@Search", search),
                SqlHelper.Param("@FromDate", fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@ToDate", toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value)
            );
        }

        public DataTable CreateBankTransaction(BankTransactionModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_BankTransaction_Create",
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@ToBankId", m.ToBankId),
                SqlHelper.Param("@TxnType", m.TxnType),
                SqlHelper.DecimalParam("@Amount", m.Amount),
                SqlHelper.Param("@TxnDate", m.TxnDate.Date),
                SqlHelper.Param("@ChequeOrUTR", m.ChequeOrUTR),
                SqlHelper.Param("@Description", m.Description),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable GetBankTransactions(int bankId, string txnType, DateTime? fromDate, DateTime? toDate)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_BankTransaction_GetList",
                SqlHelper.Param("@BankId", bankId == 0 ? (object)DBNull.Value : bankId),
                SqlHelper.Param("@TxnType", txnType),
                SqlHelper.Param("@FromDate", fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@ToDate", toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value)
            );
        }

        public DataTable CreateExpense(ExpenseModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Expense_Create",
                SqlHelper.Param("@CategoryId", m.CategoryId),
                SqlHelper.Param("@ExpenseDate", m.ExpenseDate.Date),
                SqlHelper.DecimalParam("@Amount", m.Amount),
                SqlHelper.Param("@PaymentMode", m.PaymentMode),
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@PaidTo", m.PaidTo),
                SqlHelper.Param("@ReferenceNo", m.ReferenceNo),
                SqlHelper.Param("@Description", m.Description),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable GetExpenses(int categoryId, string search, DateTime? fromDate, DateTime? toDate)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Expense_GetList",
                SqlHelper.Param("@CategoryId", categoryId == 0 ? (object)DBNull.Value : categoryId),
                SqlHelper.Param("@Search", search),
                SqlHelper.Param("@FromDate", fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@ToDate", toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value)
            );
        }

        public DataTable CreateReceiptPayment(ReceiptPaymentModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_ReceiptPayment_Create",
                SqlHelper.Param("@VoucherType", m.VoucherType),
                SqlHelper.Param("@VoucherDate", m.VoucherDate.Date),
                SqlHelper.Param("@CustomerId", m.CustomerId),
                SqlHelper.Param("@SupplierId", m.SupplierId),
                SqlHelper.DecimalParam("@Amount", m.Amount),
                SqlHelper.Param("@PaymentMode", m.PaymentMode),
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@ReferenceNo", m.ReferenceNo),
                SqlHelper.Param("@Narration", m.Narration),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable GetReceiptsPayments(string voucherType, string search, DateTime? fromDate, DateTime? toDate)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_ReceiptPayment_GetList",
                SqlHelper.Param("@VoucherType", voucherType),
                SqlHelper.Param("@Search", search),
                SqlHelper.Param("@FromDate", fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@ToDate", toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value)
            );
        }

        public DataSet GetCashBook(DateTime fromDate, DateTime toDate)
        {
            return SqlHelper.ExecuteDataSet(
                "dbo.sp_Report_CashBook",
                SqlHelper.Param("@FromDate", fromDate.Date),
                SqlHelper.Param("@ToDate", toDate.Date)
            );
        }

        public DataSet GetBankBook(int bankId, DateTime fromDate, DateTime toDate)
        {
            return SqlHelper.ExecuteDataSet(
                "dbo.sp_Report_BankBook",
                SqlHelper.Param("@BankId", bankId == 0 ? (object)DBNull.Value : bankId),
                SqlHelper.Param("@FromDate", fromDate.Date),
                SqlHelper.Param("@ToDate", toDate.Date)
            );
        }

        public DataTable GetDayBook(DateTime fromDate, DateTime toDate, string referenceType)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Report_DayBook",
                SqlHelper.Param("@FromDate", fromDate.Date),
                SqlHelper.Param("@ToDate", toDate.Date),
                SqlHelper.Param("@ReferenceType", referenceType)
            );
        }

        public DataTable GetProfitLoss(DateTime fromDate, DateTime toDate)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Report_ProfitLoss",
                SqlHelper.Param("@FromDate", fromDate.Date),
                SqlHelper.Param("@ToDate", toDate.Date)
            );
        }

        public DataSet GetDashboardSummary()
        {
            return SqlHelper.ExecuteDataSet("dbo.sp_Dashboard_GetSummary");
        }
    }
}

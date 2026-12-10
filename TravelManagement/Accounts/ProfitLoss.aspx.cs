using System;
using System.Data;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Accounts
{
    public partial class ProfitLossPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager", "Accountant" }; } }
        private readonly FinanceBll _bll = new FinanceBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFrom.Text = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1).ToString("yyyy-MM-dd");
                txtTo.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindReport();
            }
        }

        private void BindReport()
        {
            DateTime from = ValidationHelper.ParseDate(txtFrom.Text, DateTime.Today);
            DateTime to = ValidationHelper.ParseDate(txtTo.Text, DateTime.Today);
            DataTable dt = _bll.GetProfitLoss(from, to);

            decimal inc = 0m, exp = 0m;
            foreach (DataRow r in dt.Rows)
            {
                decimal amt = Convert.ToDecimal(r["NetAmount"]);
                if (r["AccountType"].ToString() == "Income") inc += amt;
                else exp += amt;
            }
            decimal net = inc - exp;

            litIncome.Text = inc.ToString("N2");
            litExpense.Text = exp.ToString("N2");
            litNetProfit.Text = (net >= 0 ? "₹ " : "- ₹ ") + Math.Abs(net).ToString("N2");

            gvPL.DataSource = dt;
            gvPL.DataBind();
        }

        protected void btnLoad_Click(object sender, EventArgs e) { BindReport(); }
    }
}

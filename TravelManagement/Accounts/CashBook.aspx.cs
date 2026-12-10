using System;
using System.Data;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Accounts
{
    public partial class CashBookPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager", "Accountant" }; } }
        private readonly FinanceBll _bll = new FinanceBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFrom.Text = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1).ToString("yyyy-MM-dd");
                txtTo.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindBook();
            }
        }

        private void BindBook()
        {
            DateTime from = ValidationHelper.ParseDate(txtFrom.Text, DateTime.Today);
            DateTime to = ValidationHelper.ParseDate(txtTo.Text, DateTime.Today);
            DataSet ds = _bll.GetCashBook(from, to);

            decimal openBal = 0m;
            if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
                openBal = Convert.ToDecimal(ds.Tables[0].Rows[0]["OpeningBalance"]);

            litOpening.Text = openBal.ToString("N2");
            decimal closing = openBal;

            if (ds.Tables.Count > 1)
            {
                DataTable dt = ds.Tables[1];
                if (dt.Rows.Count > 0)
                    closing = Convert.ToDecimal(dt.Rows[dt.Rows.Count - 1]["RunningBalance"]);
                gvCashBook.DataSource = dt;
                gvCashBook.DataBind();
            }
            litClosing.Text = closing.ToString("N2");
        }

        protected void btnLoad_Click(object sender, EventArgs e) { BindBook(); }
    }
}

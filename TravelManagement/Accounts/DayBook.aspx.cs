using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Accounts
{
    public partial class DayBookPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager", "Accountant" }; } }
        private readonly FinanceBll _bll = new FinanceBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFrom.Text = DateTime.Today.AddDays(-30).ToString("yyyy-MM-dd");
                txtTo.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindGrid();
            }
        }

        private void BindGrid()
        {
            DateTime from = ValidationHelper.ParseDate(txtFrom.Text, DateTime.Today);
            DateTime to = ValidationHelper.ParseDate(txtTo.Text, DateTime.Today);
            DataTable dt = _bll.GetDayBook(from, to, ddlType.SelectedValue);

            decimal dr = 0m, cr = 0m;
            foreach (DataRow r in dt.Rows)
            {
                dr += Convert.ToDecimal(r["DebitAmount"]);
                cr += Convert.ToDecimal(r["CreditAmount"]);
            }
            litTotDr.Text = dr.ToString("N2");
            litTotCr.Text = cr.ToString("N2");

            gvDayBook.DataSource = dt;
            gvDayBook.DataBind();
        }

        protected void btnLoad_Click(object sender, EventArgs e) { BindGrid(); }

        protected void gvDayBook_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvDayBook.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

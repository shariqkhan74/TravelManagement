using System;
using System.Data;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement
{
    public partial class DashboardPage : BasePage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Request.QueryString["denied"] == "1")
                pnlDenied.Visible = true;

            if (!IsPostBack)
                LoadDashboard();
        }

        private void LoadDashboard()
        {
            var bll = new FinanceBll();
            DataSet ds = bll.GetDashboardSummary();

            if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
            {
                DataRow r = ds.Tables[0].Rows[0];
                decimal cash = Convert.ToDecimal(r["CashInHand"]);
                decimal bank = Convert.ToDecimal(r["TotalBankBalance"]);
                litTotalSales.Text = Convert.ToDecimal(r["TotalBookingSales"]).ToString("N2");
                litBookingCount.Text = r["TotalBookingsCount"].ToString();
                litForexVolume.Text = Convert.ToDecimal(r["TotalForexVolume"]).ToString("N2");
                litForexProfit.Text = Convert.ToDecimal(r["TotalForexProfit"]).ToString("N2");
                litCashInHand.Text = cash.ToString("N2");
                litLiquidBalance.Text = (cash + bank).ToString("N2");
                litReceivables.Text = Convert.ToDecimal(r["TotalReceivables"]).ToString("N2");
                litPayables.Text = Convert.ToDecimal(r["TotalPayables"]).ToString("N2");
            }

            if (ds.Tables.Count > 3)
            {
                rptCurrencyStock.DataSource = ds.Tables[3];
                rptCurrencyStock.DataBind();
            }

            if (ds.Tables.Count > 4)
            {
                gvRecentBookings.DataSource = ds.Tables[4];
                gvRecentBookings.DataBind();
            }
        }
    }
}

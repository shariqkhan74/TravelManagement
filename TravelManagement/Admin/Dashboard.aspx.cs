using System;
using System.Collections.Generic;
using System.Data;
using System.Web.Script.Serialization;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Admin
{
    public partial class AdminDashboardPage : BasePage
    {
        protected override string[] AllowedRoles
        {
            get { return new[] { "Admin", "Manager" }; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
                LoadAdminDashboard();
        }

        private void LoadAdminDashboard()
        {
            var bll = new FinanceBll();
            DataSet ds = bll.GetDashboardSummary();
            var json = new JavaScriptSerializer();

            if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
            {
                DataRow r = ds.Tables[0].Rows[0];
                decimal cash = Convert.ToDecimal(r["CashInHand"]);
                decimal bank = Convert.ToDecimal(r["TotalBankBalance"]);
                litSales.Text = Convert.ToDecimal(r["TotalBookingSales"]).ToString("N2");
                litCount.Text = r["TotalBookingsCount"].ToString();
                litForex.Text = Convert.ToDecimal(r["TotalForexVolume"]).ToString("N2");
                litForexMargin.Text = Convert.ToDecimal(r["TotalForexProfit"]).ToString("N2");
                litCardSwipe.Text = Convert.ToDecimal(r["TotalCardSwipeVolume"]).ToString("N2");
                litExpenses.Text = Convert.ToDecimal(r["TotalExpenses"]).ToString("N2");
                litCash.Text = cash.ToString("N2");
                litBank.Text = bank.ToString("N2");
                litLiquidity.Text = (cash + bank).ToString("N2");
            }

            // Booking Mix Chart
            var tLabels = new List<string>();
            var tSales = new List<decimal>();
            if (ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0)
            {
                foreach (DataRow row in ds.Tables[1].Rows)
                {
                    tLabels.Add(row["BookingType"].ToString());
                    tSales.Add(Convert.ToDecimal(row["TotalSales"]));
                }
            }
            else
            {
                tLabels.Add("No Bookings Yet");
                tSales.Add(1);
            }
            hfTypeLabels.Value = json.Serialize(tLabels);
            hfTypeSales.Value = json.Serialize(tSales);

            // Monthly Chart
            var mLabels = new List<string>();
            var mInc = new List<decimal>();
            var mExp = new List<decimal>();
            if (ds.Tables.Count > 2 && ds.Tables[2].Rows.Count > 0)
            {
                foreach (DataRow row in ds.Tables[2].Rows)
                {
                    mLabels.Add(row["MonthLabel"].ToString());
                    mInc.Add(Convert.ToDecimal(row["Income"]));
                    mExp.Add(Convert.ToDecimal(row["Expense"]));
                }
            }
            else
            {
                mLabels.Add(DateTime.Today.ToString("MMM yy"));
                mInc.Add(0);
                mExp.Add(0);
            }
            hfMonthLabels.Value = json.Serialize(mLabels);
            hfMonthIncome.Value = json.Serialize(mInc);
            hfMonthExpense.Value = json.Serialize(mExp);

            if (ds.Tables.Count > 3)
            {
                gvStock.DataSource = ds.Tables[3];
                gvStock.DataBind();
            }

            if (ds.Tables.Count > 4)
            {
                gvBookings.DataSource = ds.Tables[4];
                gvBookings.DataBind();
            }
        }
    }
}

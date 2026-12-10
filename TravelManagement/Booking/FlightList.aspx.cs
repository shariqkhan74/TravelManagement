using System;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Booking
{
    public partial class FlightListPage : BasePage
    {
        private readonly BookingBll _bll = new BookingBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            DateTime? from = string.IsNullOrWhiteSpace(txtFrom.Text) ? (DateTime?)null : ValidationHelper.ParseDate(txtFrom.Text, DateTime.Today);
            DateTime? to = string.IsNullOrWhiteSpace(txtTo.Text) ? (DateTime?)null : ValidationHelper.ParseDate(txtTo.Text, DateTime.Today);
            gvList.DataSource = _bll.GetBookings("FLIGHT", txtSearch.Text, from, to, ddlStatus.SelectedValue);
            gvList.DataBind();
        }

        protected void btnFilter_Click(object sender, EventArgs e) { BindGrid(); }

        protected void gvList_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvList.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

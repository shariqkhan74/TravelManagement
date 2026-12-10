using System;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Customer
{
    public partial class CustomerListPage : BasePage
    {
        private readonly PartyBll _bll = new PartyBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvList.DataSource = _bll.GetCustomers(txtSearch.Text, false);
            gvList.DataBind();
        }

        protected void btnSearch_Click(object sender, EventArgs e) { BindGrid(); }

        protected void gvList_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvList.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

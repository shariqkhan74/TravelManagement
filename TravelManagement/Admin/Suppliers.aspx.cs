using System;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Admin
{
    public partial class SuppliersPage : BasePage
    {
        private readonly PartyBll _bll = new PartyBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvSuppliers.DataSource = _bll.GetSuppliers(txtSearch.Text, ddlTypeFilter.SelectedValue, false);
            gvSuppliers.DataBind();
        }

        protected void btnSearch_Click(object sender, EventArgs e) { BindGrid(); }

        protected void gvSuppliers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvSuppliers.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

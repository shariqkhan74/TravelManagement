using System;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Admin
{
    public partial class ReportsPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager" }; } }
        private readonly MasterBll _masterBll = new MasterBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlCurrency.DataSource = _masterBll.GetCurrencies(true, true);
                ddlCurrency.DataTextField = "CurrencyCode";
                ddlCurrency.DataValueField = "CurrencyId";
                ddlCurrency.DataBind();
                ddlCurrency.Items.Insert(0, new ListItem("-- All Currencies --", "0"));
                BindGrid();
            }
        }

        private void BindGrid()
        {
            int cid = ValidationHelper.ParseInt(ddlCurrency.SelectedValue);
            gvStockLedger.DataSource = _masterBll.GetCurrencyStockLedger(cid);
            gvStockLedger.DataBind();
        }

        protected void ddlCurrency_SelectedIndexChanged(object sender, EventArgs e) { BindGrid(); }

        protected void gvStockLedger_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvStockLedger.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Master
{
    public partial class ExchangeRatePage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager" }; } }
        private readonly MasterBll _bll = new MasterBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtEffectiveDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindCurrencies();
                BindGrid();
            }
        }

        private void BindCurrencies()
        {
            DataTable dt = _bll.GetCurrencies(true, true);
            ddlCurrency.DataSource = dt;
            ddlCurrency.DataTextField = "CurrencyCode";
            ddlCurrency.DataValueField = "CurrencyId";
            ddlCurrency.DataBind();

            ddlFilterCurrency.DataSource = dt;
            ddlFilterCurrency.DataTextField = "CurrencyCode";
            ddlFilterCurrency.DataValueField = "CurrencyId";
            ddlFilterCurrency.DataBind();
            ddlFilterCurrency.Items.Insert(0, new ListItem("-- All Currencies --", "0"));
        }

        private void BindGrid()
        {
            int filterId = ValidationHelper.ParseInt(ddlFilterCurrency.SelectedValue);
            gvRates.DataSource = _bll.GetExchangeRates(filterId);
            gvRates.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                _bll.SaveExchangeRate(
                    0,
                    ValidationHelper.ParseInt(ddlCurrency.SelectedValue),
                    ValidationHelper.ParseDecimal(txtBuyRate.Text),
                    ValidationHelper.ParseDecimal(txtSellRate.Text),
                    ValidationHelper.ParseDate(txtEffectiveDate.Text, DateTime.Today),
                    true,
                    CurrentUserId
                );
                txtBuyRate.Text = txtSellRate.Text = string.Empty;
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Exchange rate published and activated.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void ddlFilterCurrency_SelectedIndexChanged(object sender, EventArgs e) { BindGrid(); }

        protected void gvRates_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvRates.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

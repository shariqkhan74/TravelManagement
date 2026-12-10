using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Master
{
    public partial class CurrencyMasterPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager" }; } }
        private readonly MasterBll _bll = new MasterBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvCurrencies.DataSource = _bll.GetCurrencies(false, false);
            gvCurrencies.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                _bll.SaveCurrency(
                    ValidationHelper.ParseInt(hfCurrencyId.Value),
                    txtCode.Text, txtName.Text, txtSymbol.Text,
                    chkBase.Checked, chkActive.Checked, CurrentUserId
                );
                ClearForm();
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Currency saved successfully.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e) { ClearForm(); }

        private void ClearForm()
        {
            hfCurrencyId.Value = "0";
            txtCode.Text = txtName.Text = txtSymbol.Text = string.Empty;
            chkBase.Checked = false;
            chkActive.Checked = true;
        }

        protected void gvCurrencies_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvCurrencies.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void gvCurrencies_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditItem")
            {
                int id = Convert.ToInt32(e.CommandArgument);
                DataTable dt = _bll.GetCurrencies(false, false);
                DataRow[] rows = dt.Select("CurrencyId = " + id);
                if (rows.Length > 0)
                {
                    DataRow r = rows[0];
                    hfCurrencyId.Value = id.ToString();
                    txtCode.Text = r["CurrencyCode"].ToString();
                    txtName.Text = r["CurrencyName"].ToString();
                    txtSymbol.Text = r["Symbol"].ToString();
                    chkBase.Checked = Convert.ToBoolean(r["IsBaseCurrency"]);
                    chkActive.Checked = Convert.ToBoolean(r["IsActive"]);
                }
            }
        }
    }
}

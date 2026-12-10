using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Master
{
    public partial class BankMasterPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager" }; } }
        private readonly MasterBll _bll = new MasterBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvBanks.DataSource = _bll.GetBanks(false);
            gvBanks.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                _bll.SaveBank(
                    ValidationHelper.ParseInt(hfBankId.Value),
                    txtBankName.Text, txtBranch.Text, txtAccountNo.Text, txtHolder.Text,
                    txtIFSC.Text, ddlType.SelectedValue, ValidationHelper.ParseDecimal(txtOpening.Text),
                    chkActive.Checked, CurrentUserId
                );
                ClearForm();
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Bank account saved successfully.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e) { ClearForm(); }

        private void ClearForm()
        {
            hfBankId.Value = "0";
            txtBankName.Text = txtBranch.Text = txtAccountNo.Text = txtHolder.Text = txtIFSC.Text = string.Empty;
            txtOpening.Text = "0";
            txtOpening.Enabled = true;
            chkActive.Checked = true;
        }

        protected void gvBanks_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvBanks.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void gvBanks_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditItem")
            {
                int id = Convert.ToInt32(e.CommandArgument);
                DataTable dt = _bll.GetBanks(false);
                DataRow[] rows = dt.Select("BankId = " + id);
                if (rows.Length > 0)
                {
                    DataRow r = rows[0];
                    hfBankId.Value = id.ToString();
                    txtBankName.Text = r["BankName"].ToString();
                    txtBranch.Text = r["BranchName"].ToString();
                    txtAccountNo.Text = r["AccountNumber"].ToString();
                    txtHolder.Text = r["AccountHolderName"].ToString();
                    txtIFSC.Text = r["IFSCCode"].ToString();
                    ddlType.SelectedValue = r["AccountType"].ToString();
                    txtOpening.Text = Convert.ToDecimal(r["OpeningBalance"]).ToString("0.00");
                    txtOpening.Enabled = false;
                    chkActive.Checked = Convert.ToBoolean(r["IsActive"]);
                }
            }
        }
    }
}

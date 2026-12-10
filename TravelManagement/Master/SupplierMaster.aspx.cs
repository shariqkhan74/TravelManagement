using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Master
{
    public partial class SupplierMasterPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager" }; } }
        private readonly PartyBll _bll = new PartyBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvSuppliers.DataSource = _bll.GetSuppliers(txtSearch.Text, "", false);
            gvSuppliers.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                _bll.SaveSupplier(
                    ValidationHelper.ParseInt(hfSupplierId.Value),
                    txtName.Text, ddlType.SelectedValue, txtContact.Text, txtPhone.Text,
                    txtEmail.Text, txtAddress.Text, txtGST.Text,
                    ValidationHelper.ParseDecimal(txtOpening.Text), chkActive.Checked, CurrentUserId
                );
                ClearForm();
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Supplier saved successfully.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e) { BindGrid(); }
        protected void btnClear_Click(object sender, EventArgs e) { ClearForm(); }

        private void ClearForm()
        {
            hfSupplierId.Value = "0";
            txtName.Text = txtContact.Text = txtPhone.Text = txtEmail.Text = txtAddress.Text = txtGST.Text = string.Empty;
            txtOpening.Text = "0";
            txtOpening.Enabled = true;
            chkActive.Checked = true;
        }

        protected void gvSuppliers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvSuppliers.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void gvSuppliers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditItem")
            {
                int id = Convert.ToInt32(e.CommandArgument);
                DataTable dt = _bll.GetSupplierById(id);
                if (dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    hfSupplierId.Value = id.ToString();
                    txtName.Text = r["SupplierName"].ToString();
                    ddlType.SelectedValue = r["SupplierType"].ToString();
                    txtContact.Text = r["ContactPerson"].ToString();
                    txtPhone.Text = r["Phone"].ToString();
                    txtEmail.Text = r["Email"].ToString();
                    txtAddress.Text = r["Address"].ToString();
                    txtGST.Text = r["GSTNumber"].ToString();
                    txtOpening.Text = Convert.ToDecimal(r["OpeningBalance"]).ToString("0.00");
                    txtOpening.Enabled = false;
                    chkActive.Checked = Convert.ToBoolean(r["IsActive"]);
                }
            }
        }
    }
}

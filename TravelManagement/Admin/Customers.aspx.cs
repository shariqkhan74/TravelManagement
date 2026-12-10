using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Admin
{
    public partial class CustomersPage : BasePage
    {
        private readonly PartyBll _bll = new PartyBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvCustomers.DataSource = _bll.GetCustomers(txtSearch.Text, false);
            gvCustomers.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                _bll.SaveCustomer(
                    ValidationHelper.ParseInt(hfCustomerId.Value),
                    txtName.Text, txtPhone.Text, txtEmail.Text, txtAddress.Text,
                    txtPassport.Text, txtPAN.Text, txtGST.Text,
                    ValidationHelper.ParseDecimal(txtOpening.Text), chkActive.Checked, CurrentUserId
                );
                ClearForm();
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Customer saved successfully.", true);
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
            hfCustomerId.Value = "0";
            txtName.Text = txtPhone.Text = txtEmail.Text = txtAddress.Text = txtPassport.Text = txtPAN.Text = txtGST.Text = string.Empty;
            txtOpening.Text = "0";
            txtOpening.Enabled = true;
            chkActive.Checked = true;
        }

        protected void gvCustomers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvCustomers.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void gvCustomers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditItem")
            {
                int id = Convert.ToInt32(e.CommandArgument);
                DataTable dt = _bll.GetCustomerById(id);
                if (dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    hfCustomerId.Value = id.ToString();
                    txtName.Text = r["FullName"].ToString();
                    txtPhone.Text = r["Phone"].ToString();
                    txtEmail.Text = r["Email"].ToString();
                    txtAddress.Text = r["Address"].ToString();
                    txtPassport.Text = r["PassportNumber"].ToString();
                    txtPAN.Text = r["PANNumber"].ToString();
                    txtGST.Text = r["GSTNumber"].ToString();
                    txtOpening.Text = Convert.ToDecimal(r["OpeningBalance"]).ToString("0.00");
                    txtOpening.Enabled = false;
                    chkActive.Checked = Convert.ToBoolean(r["IsActive"]);
                }
            }
        }
    }
}

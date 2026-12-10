using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Admin
{
    public partial class UsersPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin" }; } }
        private readonly AuthBll _bll = new AuthBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlRole.DataSource = _bll.GetRoles();
                ddlRole.DataTextField = "RoleName";
                ddlRole.DataValueField = "RoleId";
                ddlRole.DataBind();
                BindGrids();
            }
        }

        private void BindGrids()
        {
            gvUsers.DataSource = _bll.GetUsers(txtSearch.Text);
            gvUsers.DataBind();

            gvAudit.DataSource = _bll.GetRecentAuditLogs(100, "");
            gvAudit.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                _bll.SaveUser(
                    ValidationHelper.ParseInt(hfUserId.Value),
                    txtUsername.Text, txtPassword.Text, txtFullName.Text,
                    txtEmail.Text, txtPhone.Text,
                    ValidationHelper.ParseInt(ddlRole.SelectedValue),
                    chkActive.Checked, CurrentUserId
                );
                ClearForm();
                BindGrids();
                ShowAlert(pnlAlert, litAlert, "User saved successfully.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e) { ClearForm(); }
        protected void btnSearch_Click(object sender, EventArgs e) { BindGrids(); }

        private void ClearForm()
        {
            hfUserId.Value = "0";
            txtUsername.Text = txtPassword.Text = txtFullName.Text = txtEmail.Text = txtPhone.Text = string.Empty;
            chkActive.Checked = true;
        }

        protected void gvUsers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvUsers.PageIndex = e.NewPageIndex;
            BindGrids();
        }

        protected void gvAudit_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvAudit.PageIndex = e.NewPageIndex;
            BindGrids();
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditItem")
            {
                int id = Convert.ToInt32(e.CommandArgument);
                DataTable dt = _bll.GetUsers("");
                DataRow[] rows = dt.Select("UserId = " + id);
                if (rows.Length > 0)
                {
                    DataRow r = rows[0];
                    hfUserId.Value = id.ToString();
                    txtUsername.Text = r["Username"].ToString();
                    txtFullName.Text = r["FullName"].ToString();
                    txtEmail.Text = r["Email"].ToString();
                    txtPhone.Text = r["Phone"].ToString();
                    ddlRole.SelectedValue = r["RoleId"].ToString();
                    chkActive.Checked = Convert.ToBoolean(r["IsActive"]);
                }
            }
        }
    }
}

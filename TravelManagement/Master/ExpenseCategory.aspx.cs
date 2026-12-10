using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Master
{
    public partial class ExpenseCategoryPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager" }; } }
        private readonly MasterBll _bll = new MasterBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindGrid();
        }

        private void BindGrid()
        {
            gvCategories.DataSource = _bll.GetExpenseCategories(false);
            gvCategories.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                _bll.SaveExpenseCategory(ValidationHelper.ParseInt(hfCategoryId.Value), txtName.Text, txtDescription.Text, chkActive.Checked, CurrentUserId);
                ClearForm();
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Expense category saved.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e) { ClearForm(); }

        private void ClearForm()
        {
            hfCategoryId.Value = "0";
            txtName.Text = txtDescription.Text = string.Empty;
            chkActive.Checked = true;
        }

        protected void gvCategories_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvCategories.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        protected void gvCategories_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "EditItem")
            {
                int id = Convert.ToInt32(e.CommandArgument);
                DataTable dt = _bll.GetExpenseCategories(false);
                DataRow[] rows = dt.Select("CategoryId = " + id);
                if (rows.Length > 0)
                {
                    DataRow r = rows[0];
                    hfCategoryId.Value = id.ToString();
                    txtName.Text = r["CategoryName"].ToString();
                    txtDescription.Text = r["Description"].ToString();
                    chkActive.Checked = Convert.ToBoolean(r["IsActive"]);
                }
            }
        }
    }
}

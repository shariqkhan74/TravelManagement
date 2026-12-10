using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement.Admin
{
    public partial class ExpensesPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager", "Accountant" }; } }
        private readonly MasterBll _masterBll = new MasterBll();
        private readonly FinanceBll _finBll = new FinanceBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindDropdowns();
                BindGrid();
            }
        }

        private void BindDropdowns()
        {
            ddlCategory.DataSource = _masterBll.GetExpenseCategories(true);
            ddlCategory.DataTextField = "CategoryName";
            ddlCategory.DataValueField = "CategoryId";
            ddlCategory.DataBind();

            ddlBank.DataSource = _masterBll.GetBanks(true);
            ddlBank.DataTextField = "BankName";
            ddlBank.DataValueField = "BankId";
            ddlBank.DataBind();
        }

        private void BindGrid()
        {
            gvExpenses.DataSource = _finBll.GetExpenses(0, txtSearch.Text);
            gvExpenses.DataBind();
        }

        protected void ddlPayMode_SelectedIndexChanged(object sender, EventArgs e)
        {
            divBank.Visible = ddlPayMode.SelectedValue == "Bank";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                var model = new ExpenseModel
                {
                    CategoryId = ValidationHelper.ParseInt(ddlCategory.SelectedValue),
                    ExpenseDate = ValidationHelper.ParseDate(txtDate.Text, DateTime.Today),
                    Amount = ValidationHelper.ParseDecimal(txtAmount.Text),
                    PaymentMode = ddlPayMode.SelectedValue,
                    BankId = ddlPayMode.SelectedValue == "Bank" ? (int?)ValidationHelper.ParseInt(ddlBank.SelectedValue) : null,
                    PaidTo = txtPaidTo.Text.Trim(),
                    ReferenceNo = txtRef.Text.Trim(),
                    Description = txtDesc.Text.Trim(),
                    CreatedBy = CurrentUserId
                };

                DataTable res = _finBll.CreateExpense(model);
                string vNo = res.Rows[0]["VoucherNo"].ToString();
                txtAmount.Text = txtPaidTo.Text = txtRef.Text = txtDesc.Text = string.Empty;
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Expense voucher " + vNo + " saved and posted to ledger.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e) { BindGrid(); }

        protected void gvExpenses_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvExpenses.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

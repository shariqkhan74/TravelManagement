using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement.Admin
{
    public partial class BankTransactionsPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager", "Accountant" }; } }
        private readonly MasterBll _masterBll = new MasterBll();
        private readonly FinanceBll _finBll = new FinanceBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindBanks();
                BindGrid();
            }
        }

        private void BindBanks()
        {
            DataTable dt = _masterBll.GetBanks(true);
            ddlBank.DataSource = dt;
            ddlBank.DataTextField = "BankName";
            ddlBank.DataValueField = "BankId";
            ddlBank.DataBind();

            ddlToBank.DataSource = dt;
            ddlToBank.DataTextField = "BankName";
            ddlToBank.DataValueField = "BankId";
            ddlToBank.DataBind();

            ddlFilterBank.DataSource = dt;
            ddlFilterBank.DataTextField = "BankName";
            ddlFilterBank.DataValueField = "BankId";
            ddlFilterBank.DataBind();
            ddlFilterBank.Items.Insert(0, new ListItem("-- All Banks --", "0"));
        }

        private void BindGrid()
        {
            int filterBankId = ValidationHelper.ParseInt(ddlFilterBank.SelectedValue);
            gvTxns.DataSource = _finBll.GetBankTransactions(filterBankId);
            gvTxns.DataBind();
        }

        protected void ddlType_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlToBank.Visible = ddlType.SelectedValue == "TRANSFER";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                var model = new BankTransactionModel
                {
                    BankId = ValidationHelper.ParseInt(ddlBank.SelectedValue),
                    ToBankId = ddlType.SelectedValue == "TRANSFER" ? (int?)ValidationHelper.ParseInt(ddlToBank.SelectedValue) : null,
                    TxnType = ddlType.SelectedValue,
                    Amount = ValidationHelper.ParseDecimal(txtAmount.Text),
                    TxnDate = ValidationHelper.ParseDate(txtDate.Text, DateTime.Today),
                    ChequeOrUTR = txtRef.Text.Trim(),
                    Description = txtDesc.Text.Trim(),
                    CreatedBy = CurrentUserId
                };

                DataTable res = _finBll.CreateBankTransaction(model);
                string refNo = res.Rows[0]["TxnRefNo"].ToString();
                txtAmount.Text = txtRef.Text = txtDesc.Text = string.Empty;
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Bank transaction " + refNo + " posted successfully.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void ddlFilter_Changed(object sender, EventArgs e) { BindGrid(); }

        protected void gvTxns_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvTxns.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

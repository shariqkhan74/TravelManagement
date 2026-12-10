using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement.Accounts
{
    public partial class ReceiptPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager", "Accountant" }; } }
        private readonly PartyBll _partyBll = new PartyBll();
        private readonly MasterBll _masterBll = new MasterBll();
        private readonly FinanceBll _finBll = new FinanceBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindDropdowns();
                int qCust = ValidationHelper.ParseInt(Request.QueryString["custId"]);
                if (qCust > 0 && ddlCustomer.Items.FindByValue(qCust.ToString()) != null)
                {
                    ddlCustomer.SelectedValue = qCust.ToString();
                }
                LoadCustomerDue();
                BindGrid();
            }
        }

        private void BindDropdowns()
        {
            ddlCustomer.DataSource = _partyBll.GetCustomers("", true);
            ddlCustomer.DataTextField = "FullName";
            ddlCustomer.DataValueField = "CustomerId";
            ddlCustomer.DataBind();
            ddlCustomer.Items.Insert(0, new ListItem("-- Select Customer --", "0"));

            ddlBank.DataSource = _masterBll.GetBanks(true);
            ddlBank.DataTextField = "BankName";
            ddlBank.DataValueField = "BankId";
            ddlBank.DataBind();
        }

        private void LoadCustomerDue()
        {
            int id = ValidationHelper.ParseInt(ddlCustomer.SelectedValue);
            if (id <= 0) { litCustDue.Text = "0.00"; return; }
            DataTable dt = _partyBll.GetCustomerById(id);
            if (dt.Rows.Count > 0)
                litCustDue.Text = Convert.ToDecimal(dt.Rows[0]["CurrentBalance"]).ToString("N2");
        }

        private void BindGrid()
        {
            gvList.DataSource = _finBll.GetReceiptsPayments("RECEIPT", txtSearch.Text);
            gvList.DataBind();
        }

        protected void ddlCustomer_SelectedIndexChanged(object sender, EventArgs e) { LoadCustomerDue(); }

        protected void ddlPayMode_SelectedIndexChanged(object sender, EventArgs e)
        {
            divBank.Visible = ddlPayMode.SelectedValue == "Bank";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                var model = new ReceiptPaymentModel
                {
                    VoucherType = "RECEIPT",
                    VoucherDate = ValidationHelper.ParseDate(txtDate.Text, DateTime.Today),
                    CustomerId = ValidationHelper.ParseInt(ddlCustomer.SelectedValue),
                    Amount = ValidationHelper.ParseDecimal(txtAmount.Text),
                    PaymentMode = ddlPayMode.SelectedValue,
                    BankId = ddlPayMode.SelectedValue == "Bank" ? (int?)ValidationHelper.ParseInt(ddlBank.SelectedValue) : null,
                    ReferenceNo = txtRef.Text.Trim(),
                    Narration = txtNarration.Text.Trim(),
                    CreatedBy = CurrentUserId
                };

                DataTable res = _finBll.CreateReceiptPayment(model);
                string vNo = res.Rows[0]["VoucherNo"].ToString();
                txtAmount.Text = txtRef.Text = txtNarration.Text = string.Empty;
                LoadCustomerDue();
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Receipt voucher " + vNo + " posted to ledger.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e) { BindGrid(); }

        protected void gvList_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvList.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

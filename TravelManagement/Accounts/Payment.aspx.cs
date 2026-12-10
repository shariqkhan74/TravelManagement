using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement.Accounts
{
    public partial class PaymentPage : BasePage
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
                int qSup = ValidationHelper.ParseInt(Request.QueryString["supId"]);
                if (qSup > 0 && ddlSupplier.Items.FindByValue(qSup.ToString()) != null)
                {
                    ddlSupplier.SelectedValue = qSup.ToString();
                }
                LoadSupplierDue();
                BindGrid();
            }
        }

        private void BindDropdowns()
        {
            ddlSupplier.DataSource = _partyBll.GetSuppliers("", "", true);
            ddlSupplier.DataTextField = "SupplierName";
            ddlSupplier.DataValueField = "SupplierId";
            ddlSupplier.DataBind();
            ddlSupplier.Items.Insert(0, new ListItem("-- Select Supplier --", "0"));

            ddlBank.DataSource = _masterBll.GetBanks(true);
            ddlBank.DataTextField = "BankName";
            ddlBank.DataValueField = "BankId";
            ddlBank.DataBind();
        }

        private void LoadSupplierDue()
        {
            int id = ValidationHelper.ParseInt(ddlSupplier.SelectedValue);
            if (id <= 0) { litSupDue.Text = "0.00"; return; }
            DataTable dt = _partyBll.GetSupplierById(id);
            if (dt.Rows.Count > 0)
                litSupDue.Text = Convert.ToDecimal(dt.Rows[0]["CurrentBalance"]).ToString("N2");
        }

        private void BindGrid()
        {
            gvList.DataSource = _finBll.GetReceiptsPayments("PAYMENT", txtSearch.Text);
            gvList.DataBind();
        }

        protected void ddlSupplier_SelectedIndexChanged(object sender, EventArgs e) { LoadSupplierDue(); }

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
                    VoucherType = "PAYMENT",
                    VoucherDate = ValidationHelper.ParseDate(txtDate.Text, DateTime.Today),
                    SupplierId = ValidationHelper.ParseInt(ddlSupplier.SelectedValue),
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
                LoadSupplierDue();
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "Payment voucher " + vNo + " posted to ledger.", true);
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

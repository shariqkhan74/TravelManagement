using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement.Admin
{
    public partial class CardSwipePage : BasePage
    {
        private readonly PartyBll _partyBll = new PartyBll();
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
            ddlCustomer.DataSource = _partyBll.GetCustomers("", true);
            ddlCustomer.DataTextField = "FullName";
            ddlCustomer.DataValueField = "CustomerId";
            ddlCustomer.DataBind();
            ddlCustomer.Items.Insert(0, new ListItem("-- Walk-in POS Collection --", "0"));

            ddlBank.DataSource = _masterBll.GetBanks(true);
            ddlBank.DataTextField = "BankName";
            ddlBank.DataValueField = "BankId";
            ddlBank.DataBind();
        }

        private void BindGrid()
        {
            gvSwipes.DataSource = _finBll.GetCardSwipes(txtSearch.Text);
            gvSwipes.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                int custId = ValidationHelper.ParseInt(ddlCustomer.SelectedValue);
                var model = new CardSwipeModel
                {
                    CustomerId = custId > 0 ? (int?)custId : null,
                    CardHolderName = txtHolder.Text.Trim(),
                    CardLast4 = txtLast4.Text.Trim(),
                    CardNetwork = ddlNetwork.SelectedValue,
                    CardType = ddlCardType.SelectedValue,
                    SwipeAmount = ValidationHelper.ParseDecimal(txtAmount.Text),
                    MDRPercent = ValidationHelper.ParseDecimal(txtMDR.Text),
                    BankId = ValidationHelper.ParseInt(ddlBank.SelectedValue),
                    TerminalRefNo = txtRRN.Text.Trim(),
                    SwipeDate = ValidationHelper.ParseDate(txtDate.Text, DateTime.Today),
                    Remarks = txtRemarks.Text.Trim(),
                    CreatedBy = CurrentUserId
                };

                DataTable res = _finBll.CreateCardSwipe(model);
                string txnNo = res.Rows[0]["TransactionNo"].ToString();
                txtHolder.Text = txtLast4.Text = txtAmount.Text = txtRRN.Text = txtRemarks.Text = string.Empty;
                BindGrid();
                ShowAlert(pnlAlert, litAlert, "POS Card Swipe " + txnNo + " settled to bank & ledger.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e) { BindGrid(); }

        protected void gvSwipes_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvSwipes.PageIndex = e.NewPageIndex;
            BindGrid();
        }
    }
}

using System;
using System.Configuration;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement.Admin
{
    public partial class MoneyExchangePage : BasePage
    {
        private readonly MasterBll _masterBll = new MasterBll();
        private readonly PartyBll _partyBll = new PartyBll();
        private readonly FinanceBll _finBll = new FinanceBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindDropdowns();
                LoadRateAndStock();
                BindGrids();

                int rcpId = ValidationHelper.ParseInt(Request.QueryString["receiptId"]);
                if (rcpId > 0) ShowReceipt(rcpId);
            }
        }

        private void BindDropdowns()
        {
            ddlCurrency.DataSource = _masterBll.GetCurrencies(true, true);
            ddlCurrency.DataTextField = "CurrencyCode";
            ddlCurrency.DataValueField = "CurrencyId";
            ddlCurrency.DataBind();

            ddlCustomer.DataSource = _partyBll.GetCustomers("", true);
            ddlCustomer.DataTextField = "FullName";
            ddlCustomer.DataValueField = "CustomerId";
            ddlCustomer.DataBind();
            ddlCustomer.Items.Insert(0, new ListItem("-- Walk-in / Manual Entry --", "0"));

            ddlBank.DataSource = _masterBll.GetBanks(true);
            ddlBank.DataTextField = "BankName";
            ddlBank.DataValueField = "BankId";
            ddlBank.DataBind();
        }

        private void LoadRateAndStock()
        {
            int currId = ValidationHelper.ParseInt(ddlCurrency.SelectedValue);
            if (currId <= 0) return;

            DataTable dt = _masterBll.GetLatestExchangeRate(currId);
            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                decimal rate = ddlExType.SelectedValue == "BUY"
                    ? Convert.ToDecimal(r["BuyRate"])
                    : Convert.ToDecimal(r["SellRate"]);
                litStockAvail.Text = Convert.ToDecimal(r["AvailableQty"]).ToString("N2") + " " + r["CurrencyCode"];
                litStdRate.Text = rate.ToString("N4");
                txtRate.Text = rate.ToString("0.0000");
            }
            else
            {
                litStockAvail.Text = "0.00";
                litStdRate.Text = "0.0000";
            }
        }

        private void BindGrids()
        {
            gvStock.DataSource = _masterBll.GetCurrencyStock();
            gvStock.DataBind();

            gvExchanges.DataSource = _finBll.GetMoneyExchanges("", 0, txtSearch.Text);
            gvExchanges.DataBind();
        }

        protected void ddlCurrencyOrType_Changed(object sender, EventArgs e)
        {
            LoadRateAndStock();
        }

        protected void ddlCustomer_SelectedIndexChanged(object sender, EventArgs e)
        {
            int custId = ValidationHelper.ParseInt(ddlCustomer.SelectedValue);
            if (custId > 0)
            {
                DataTable dt = _partyBll.GetCustomerById(custId);
                if (dt.Rows.Count > 0)
                {
                    txtCustName.Text = dt.Rows[0]["FullName"].ToString();
                    txtCustPhone.Text = dt.Rows[0]["Phone"].ToString();
                    txtIdNo.Text = dt.Rows[0]["PassportNumber"].ToString();
                }
            }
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
                int custId = ValidationHelper.ParseInt(ddlCustomer.SelectedValue);
                var model = new MoneyExchangeModel
                {
                    ExchangeType = ddlExType.SelectedValue,
                    CustomerId = custId > 0 ? (int?)custId : null,
                    CustomerName = txtCustName.Text.Trim(),
                    CustomerPhone = txtCustPhone.Text.Trim(),
                    PassportOrIdNo = txtIdNo.Text.Trim(),
                    CurrencyId = ValidationHelper.ParseInt(ddlCurrency.SelectedValue),
                    ForeignAmount = ValidationHelper.ParseDecimal(txtForeignAmt.Text),
                    ExchangeRate = ValidationHelper.ParseDecimal(txtRate.Text),
                    PaymentMode = ddlPayMode.SelectedValue,
                    BankId = ddlPayMode.SelectedValue == "Bank" ? (int?)ValidationHelper.ParseInt(ddlBank.SelectedValue) : null,
                    ExchangeDate = ValidationHelper.ParseDate(txtDate.Text, DateTime.Today),
                    Remarks = txtRemarks.Text.Trim(),
                    CreatedBy = CurrentUserId
                };

                DataTable res = _finBll.CreateMoneyExchange(model);
                int exId = Convert.ToInt32(res.Rows[0]["ExchangeId"]);
                string rcpNo = res.Rows[0]["ReceiptNo"].ToString();

                txtForeignAmt.Text = txtRemarks.Text = string.Empty;
                LoadRateAndStock();
                BindGrids();
                ShowReceipt(exId);
                ShowAlert(pnlAlert, litAlert, "Exchange " + rcpNo + " completed. Stock & ledger updated.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        private void ShowReceipt(int exchangeId)
        {
            DataTable dt = _finBll.GetMoneyExchangeById(exchangeId);
            if (dt.Rows.Count == 0) return;

            DataRow r = dt.Rows[0];
            pnlReceiptView.Visible = true;
            litRcpCompany.Text = Server.HtmlEncode(ConfigurationManager.AppSettings["CompanyName"]);
            litRcpNo.Text = Server.HtmlEncode(r["ReceiptNo"].ToString());
            litRcpDate.Text = Convert.ToDateTime(r["ExchangeDate"]).ToString("dd-MMM-yyyy");
            litRcpCust.Text = Server.HtmlEncode(r["CustomerName"].ToString());
            litRcpPhone.Text = Server.HtmlEncode(r["CustomerPhone"].ToString());
            litRcpIdNo.Text = Server.HtmlEncode(r["PassportOrIdNo"].ToString());
            litRcpType.Text = r["ExchangeType"].ToString() == "BUY" ? "PURCHASED BY AGENCY (BUY)" : "SOLD TO CUSTOMER (SELL)";
            litRcpPayMode.Text = Server.HtmlEncode(r["PaymentMode"].ToString());
            litRcpCurrency.Text = Server.HtmlEncode(r["CurrencyCode"] + " - " + r["CurrencyName"]);
            litRcpForeignAmt.Text = r["Symbol"] + " " + Convert.ToDecimal(r["ForeignAmount"]).ToString("N2");
            litRcpRate.Text = Convert.ToDecimal(r["ExchangeRate"]).ToString("N4");
            litRcpLocalAmt.Text = Convert.ToDecimal(r["LocalAmount"]).ToString("N2");
        }

        protected void btnCloseReceipt_Click(object sender, EventArgs e) { pnlReceiptView.Visible = false; }
        protected void btnSearch_Click(object sender, EventArgs e) { BindGrids(); }

        protected void gvExchanges_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvExchanges.PageIndex = e.NewPageIndex;
            BindGrids();
        }

        protected void gvExchanges_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "PrintReceipt")
            {
                ShowReceipt(Convert.ToInt32(e.CommandArgument));
            }
        }
    }
}

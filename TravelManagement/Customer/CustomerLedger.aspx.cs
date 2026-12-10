using System;
using System.Data;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Customer
{
    public partial class CustomerLedgerPage : BasePage
    {
        private readonly PartyBll _bll = new PartyBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFrom.Text = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1).ToString("yyyy-MM-dd");
                txtTo.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindCustomers();

                int qId = ValidationHelper.ParseInt(Request.QueryString["id"]);
                if (qId > 0 && ddlCustomer.Items.FindByValue(qId.ToString()) != null)
                {
                    ddlCustomer.SelectedValue = qId.ToString();
                }
                LoadStatement();
            }
        }

        private void BindCustomers()
        {
            ddlCustomer.DataSource = _bll.GetCustomers("", false);
            ddlCustomer.DataTextField = "FullName";
            ddlCustomer.DataValueField = "CustomerId";
            ddlCustomer.DataBind();
        }

        protected void btnLoad_Click(object sender, EventArgs e) { LoadStatement(); }

        private void LoadStatement()
        {
            int custId = ValidationHelper.ParseInt(ddlCustomer.SelectedValue);
            if (custId <= 0) return;

            DataTable cust = _bll.GetCustomerById(custId);
            if (cust.Rows.Count > 0)
            {
                DataRow r = cust.Rows[0];
                litCustomerTitle.Text = Server.HtmlEncode(r["FullName"] + " (" + r["CustomerCode"] + ")");
                litCustomerInfo.Text = Server.HtmlEncode("Phone: " + r["Phone"] + " | Opening: ₹" + Convert.ToDecimal(r["OpeningBalance"]).ToString("N2"));
                litBalance.Text = Convert.ToDecimal(r["CurrentBalance"]).ToString("N2");
            }

            DateTime from = ValidationHelper.ParseDate(txtFrom.Text, DateTime.Today.AddMonths(-1));
            DateTime to = ValidationHelper.ParseDate(txtTo.Text, DateTime.Today);
            gvLedger.DataSource = _bll.GetCustomerLedger(custId, from, to);
            gvLedger.DataBind();
        }
    }
}

using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement.Admin
{
    public partial class FlightBookingPage : BasePage
    {
        private readonly PartyBll _partyBll = new PartyBll();
        private readonly MasterBll _masterBll = new MasterBll();
        private readonly BookingBll _bookingBll = new BookingBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtBookingDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtDeparture.Text = DateTime.Now.AddDays(1).ToString("yyyy-MM-ddTHH:mm");
                BindDropdowns();
            }
        }

        private void BindDropdowns()
        {
            ddlCustomer.DataSource = _partyBll.GetCustomers("", true);
            ddlCustomer.DataTextField = "FullName";
            ddlCustomer.DataValueField = "CustomerId";
            ddlCustomer.DataBind();
            ddlCustomer.Items.Insert(0, new ListItem("-- Select Customer --", "0"));

            ddlSupplier.DataSource = _partyBll.GetSuppliers("", "", true);
            ddlSupplier.DataTextField = "SupplierName";
            ddlSupplier.DataValueField = "SupplierId";
            ddlSupplier.DataBind();
            ddlSupplier.Items.Insert(0, new ListItem("-- Optional Supplier --", "0"));

            ddlBank.DataSource = _masterBll.GetBanks(true);
            ddlBank.DataTextField = "BankName";
            ddlBank.DataValueField = "BankId";
            ddlBank.DataBind();
        }

        protected void ddlPayMode_SelectedIndexChanged(object sender, EventArgs e)
        {
            pnlBank.Visible = ddlPayMode.SelectedValue == "Bank";
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                DateTime depDt;
                if (!DateTime.TryParse(txtDeparture.Text, out depDt)) depDt = DateTime.Today.AddDays(1);
                DateTime arrDt;
                DateTime? arrival = DateTime.TryParse(txtArrival.Text, out arrDt) ? (DateTime?)arrDt : null;

                int supId = ValidationHelper.ParseInt(ddlSupplier.SelectedValue);
                var model = new FlightBookingModel
                {
                    CustomerId = ValidationHelper.ParseInt(ddlCustomer.SelectedValue),
                    SupplierId = supId > 0 ? (int?)supId : null,
                    BookingDate = ValidationHelper.ParseDate(txtBookingDate.Text, DateTime.Today),
                    TravelDate = depDt.Date,
                    BaseFare = ValidationHelper.ParseDecimal(txtBaseFare.Text),
                    Taxes = ValidationHelper.ParseDecimal(txtTaxes.Text),
                    ServiceCharge = ValidationHelper.ParseDecimal(txtServiceCharge.Text),
                    Discount = ValidationHelper.ParseDecimal(txtDiscount.Text),
                    SupplierCost = ValidationHelper.ParseDecimal(txtSupplierCost.Text),
                    PaidAmount = ValidationHelper.ParseDecimal(txtPaidAmount.Text),
                    PaymentMode = ddlPayMode.SelectedValue,
                    BankId = ddlPayMode.SelectedValue == "Bank" ? (int?)ValidationHelper.ParseInt(ddlBank.SelectedValue) : null,
                    Remarks = txtRemarks.Text.Trim(),
                    PNR = txtPNR.Text.Trim(),
                    AirlineName = txtAirline.Text.Trim(),
                    FlightNumber = txtFlightNo.Text.Trim(),
                    OriginAirport = txtOrigin.Text.Trim(),
                    DestinationAirport = txtDest.Text.Trim(),
                    DepartureDateTime = depDt,
                    ArrivalDateTime = arrival,
                    CabinClass = ddlCabin.SelectedValue,
                    PassengerCount = ValidationHelper.ParseInt(txtPaxCount.Text, 1),
                    PassengerDetails = txtPaxDetails.Text.Trim(),
                    CreatedBy = CurrentUserId
                };

                DataTable res = _bookingBll.CreateFlightBooking(model);
                int bookingId = Convert.ToInt32(res.Rows[0]["BookingId"]);
                string bookingRef = res.Rows[0]["BookingRef"].ToString();

                lnkInvoice.Visible = true;
                lnkInvoice.NavigateUrl = "~/Booking/BookingInvoice.aspx?id=" + bookingId;
                ShowAlert(pnlAlert, litAlert, "Flight booking " + bookingRef + " saved and posted to ledger.", true);
                ClearAmounts();
            }
            catch (Exception ex)
            {
                lnkInvoice.Visible = false;
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }

        private void ClearAmounts()
        {
            txtPNR.Text = txtFlightNo.Text = txtPaxDetails.Text = txtRemarks.Text = string.Empty;
            txtBaseFare.Text = txtTaxes.Text = txtServiceCharge.Text = txtDiscount.Text = txtSupplierCost.Text = txtPaidAmount.Text = "0";
        }
    }
}

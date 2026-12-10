using System;
using System.Data;
using System.Web.UI.WebControls;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement.Admin
{
    public partial class TourPackagePage : BasePage
    {
        private readonly PartyBll _partyBll = new PartyBll();
        private readonly MasterBll _masterBll = new MasterBll();
        private readonly BookingBll _bookingBll = new BookingBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtBookingDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtStartDate.Text = DateTime.Today.AddDays(7).ToString("yyyy-MM-dd");
                txtEndDate.Text = DateTime.Today.AddDays(12).ToString("yyyy-MM-dd");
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
                int supId = ValidationHelper.ParseInt(ddlSupplier.SelectedValue);
                DateTime start = ValidationHelper.ParseDate(txtStartDate.Text, DateTime.Today.AddDays(7));
                DateTime end = ValidationHelper.ParseDate(txtEndDate.Text, start.AddDays(5));
                var model = new TourBookingModel
                {
                    CustomerId = ValidationHelper.ParseInt(ddlCustomer.SelectedValue),
                    SupplierId = supId > 0 ? (int?)supId : null,
                    BookingDate = ValidationHelper.ParseDate(txtBookingDate.Text, DateTime.Today),
                    TravelDate = start,
                    StartDate = start,
                    EndDate = end,
                    BaseFare = ValidationHelper.ParseDecimal(txtBaseFare.Text),
                    Taxes = ValidationHelper.ParseDecimal(txtTaxes.Text),
                    ServiceCharge = ValidationHelper.ParseDecimal(txtServiceCharge.Text),
                    Discount = ValidationHelper.ParseDecimal(txtDiscount.Text),
                    SupplierCost = ValidationHelper.ParseDecimal(txtSupplierCost.Text),
                    PaidAmount = ValidationHelper.ParseDecimal(txtPaidAmount.Text),
                    PaymentMode = ddlPayMode.SelectedValue,
                    BankId = ddlPayMode.SelectedValue == "Bank" ? (int?)ValidationHelper.ParseInt(ddlBank.SelectedValue) : null,
                    Remarks = txtRemarks.Text.Trim(),
                    PackageName = txtPackageName.Text.Trim(),
                    Destination = txtDestination.Text.Trim(),
                    DurationDays = ValidationHelper.ParseInt(txtDays.Text, 1),
                    AdultsCount = ValidationHelper.ParseInt(txtAdults.Text, 1),
                    ChildrenCount = ValidationHelper.ParseInt(txtChildren.Text, 0),
                    HotelCategory = ddlHotel.SelectedValue,
                    IncludesFlight = chkFlight.Checked,
                    ItinerarySummary = txtItinerary.Text.Trim(),
                    CreatedBy = CurrentUserId
                };

                DataTable res = _bookingBll.CreateTourBooking(model);
                int bookingId = Convert.ToInt32(res.Rows[0]["BookingId"]);
                string bookingRef = res.Rows[0]["BookingRef"].ToString();

                lnkInvoice.Visible = true;
                lnkInvoice.NavigateUrl = "~/Booking/BookingInvoice.aspx?id=" + bookingId;
                ShowAlert(pnlAlert, litAlert, "Tour package booking " + bookingRef + " confirmed and posted to ledger.", true);
                txtPackageName.Text = txtDestination.Text = txtItinerary.Text = txtRemarks.Text = string.Empty;
                txtBaseFare.Text = txtTaxes.Text = txtServiceCharge.Text = txtDiscount.Text = txtSupplierCost.Text = txtPaidAmount.Text = "0";
            }
            catch (Exception ex)
            {
                lnkInvoice.Visible = false;
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }
    }
}

using System;
using System.Configuration;
using System.Data;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Booking
{
    public partial class BookingInvoicePage : BasePage
    {
        private readonly BookingBll _bll = new BookingBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadInvoice();
        }

        private void LoadInvoice()
        {
            int id = ValidationHelper.ParseInt(Request.QueryString["id"]);
            if (id <= 0) Response.Redirect("~/Dashboard.aspx", true);

            litCompanyName.Text = Server.HtmlEncode(ConfigurationManager.AppSettings["CompanyName"]);
            litCompanyAddress.Text = Server.HtmlEncode(ConfigurationManager.AppSettings["CompanyAddress"]);
            litCompanyPhone.Text = Server.HtmlEncode(ConfigurationManager.AppSettings["CompanyPhone"]);
            litCompanyGST.Text = Server.HtmlEncode(ConfigurationManager.AppSettings["CompanyGST"]);

            DataTable dt = _bll.GetBookingDetails(id);
            if (dt.Rows.Count == 0) return;

            DataRow r = dt.Rows[0];
            string bType = r["BookingType"].ToString();

            litBookingRef.Text = Server.HtmlEncode(r["BookingRef"].ToString());
            litBookingDate.Text = Convert.ToDateTime(r["BookingDate"]).ToString("dd-MMM-yyyy");
            litStatus.Text = Server.HtmlEncode(r["BookingStatus"].ToString());
            litTravelDate.Text = Convert.ToDateTime(r["TravelDate"]).ToString("dd-MMM-yyyy");
            litPayMode.Text = Server.HtmlEncode(r["PaymentMode"].ToString());

            litCustName.Text = Server.HtmlEncode(r["CustomerName"].ToString());
            litCustAddress.Text = Server.HtmlEncode(r["CustomerAddress"].ToString());
            litCustPhone.Text = Server.HtmlEncode(r["CustomerPhone"].ToString());
            litCustGST.Text = Server.HtmlEncode(r["CustomerGST"] == DBNull.Value || string.IsNullOrEmpty(r["CustomerGST"].ToString()) ? "N/A" : r["CustomerGST"].ToString());

            decimal baseFare = Convert.ToDecimal(r["BaseFare"]);
            decimal taxes = Convert.ToDecimal(r["Taxes"]);
            decimal svc = Convert.ToDecimal(r["ServiceCharge"]);
            decimal disc = Convert.ToDecimal(r["Discount"]);

            litBase.Text = baseFare.ToString("N2");
            litTax.Text = taxes.ToString("N2");
            litSvc.Text = svc.ToString("N2");
            litGross.Text = (baseFare + taxes + svc).ToString("N2");
            litDiscount.Text = disc.ToString("N2");
            litTotal.Text = Convert.ToDecimal(r["TotalAmount"]).ToString("N2");
            litPaid.Text = Convert.ToDecimal(r["PaidAmount"]).ToString("N2");
            litBalance.Text = Convert.ToDecimal(r["BalanceAmount"]).ToString("N2");

            if (bType == "FLIGHT")
            {
                litServiceTitle.Text = "Flight Ticket Booking";
                litLineDescription.Text = Server.HtmlEncode(string.Format("Airline: {0} ({1}) | PNR: {2} | Sector: {3} -> {4} | Class: {5} | Pax: {6}",
                    r["AirlineName"], r["FlightNumber"], r["FlightPNR"], r["OriginAirport"], r["DestinationAirport"], r["CabinClass"], r["FlightPax"]));
            }
            else if (bType == "RAILWAY")
            {
                litServiceTitle.Text = "Railway Ticket Booking";
                litLineDescription.Text = Server.HtmlEncode(string.Format("Train: {0} - {1} | PNR: {2} | Route: {3} -> {4} | Class: {5} | Pax: {6}",
                    r["TrainNumber"], r["TrainName"], r["RailPNR"], r["FromStation"], r["ToStation"], r["CoachClass"], r["RailPax"]));
            }
            else if (bType == "BUS")
            {
                litServiceTitle.Text = "Bus Ticket Booking";
                litLineDescription.Text = Server.HtmlEncode(string.Format("Operator: {0} ({1}) | Ticket: {2} | {3} -> {4} | Seats: {5}",
                    r["OperatorName"], r["BusType"], r["TicketNumber"], r["BoardingPoint"], r["DroppingPoint"], r["SeatNumbers"]));
            }
            else
            {
                litServiceTitle.Text = "Tour Package Booking";
                litLineDescription.Text = Server.HtmlEncode(string.Format("Package: {0} | Destination: {1} | {2} Days | Hotel: {3}",
                    r["PackageName"], r["TourDestination"], r["DurationDays"], r["HotelCategory"]));
            }
        }
    }
}

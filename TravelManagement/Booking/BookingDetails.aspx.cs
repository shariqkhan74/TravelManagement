using System;
using System.Data;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Booking
{
    public partial class BookingDetailsPage : BasePage
    {
        private readonly BookingBll _bll = new BookingBll();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadDetails();
        }

        private void LoadDetails()
        {
            int id = ValidationHelper.ParseInt(Request.QueryString["id"]);
            if (id <= 0)
            {
                Response.Redirect("~/Dashboard.aspx", true);
                return;
            }

            DataTable dt = _bll.GetBookingDetails(id);
            if (dt.Rows.Count == 0)
            {
                ShowAlert(pnlAlert, litAlert, "Booking not found.", false);
                btnCancelBooking.Visible = false;
                return;
            }

            DataRow r = dt.Rows[0];
            string bType = r["BookingType"].ToString();
            string status = r["BookingStatus"].ToString();

            litBookingRef.Text = Server.HtmlEncode(r["BookingRef"].ToString());
            litMeta.Text = Server.HtmlEncode(bType + " | Booked: " + Convert.ToDateTime(r["BookingDate"]).ToString("dd-MMM-yyyy") + " | Travel: " + Convert.ToDateTime(r["TravelDate"]).ToString("dd-MMM-yyyy"));
            lnkInvoice.NavigateUrl = "~/Booking/BookingInvoice.aspx?id=" + id;
            btnCancelBooking.Visible = status != "Cancelled";

            litCustomer.Text = Server.HtmlEncode(r["CustomerName"] + " (" + r["CustomerCode"] + ")");
            litPhone.Text = Server.HtmlEncode(r["CustomerPhone"].ToString());
            litSupplier.Text = Server.HtmlEncode(r["SupplierName"] == DBNull.Value ? "Direct / None" : r["SupplierName"].ToString());
            litStatus.Text = Server.HtmlEncode(status);

            litBase.Text = Convert.ToDecimal(r["BaseFare"]).ToString("N2");
            litTax.Text = Convert.ToDecimal(r["Taxes"]).ToString("N2");
            litSvc.Text = Convert.ToDecimal(r["ServiceCharge"]).ToString("N2");
            litDisc.Text = Convert.ToDecimal(r["Discount"]).ToString("N2");
            litTotal.Text = Convert.ToDecimal(r["TotalAmount"]).ToString("N2");
            litPayMode.Text = Server.HtmlEncode(r["PaymentMode"].ToString());
            litPaid.Text = Convert.ToDecimal(r["PaidAmount"]).ToString("N2");
            litBal.Text = Convert.ToDecimal(r["BalanceAmount"]).ToString("N2");

            string html = string.Empty;
            if (bType == "FLIGHT")
            {
                html = string.Format("<strong>PNR:</strong> {0} | <strong>Airline:</strong> {1} ({2})<br/><strong>Route:</strong> {3} &rarr; {4} | <strong>Class:</strong> {5} | <strong>Pax:</strong> {6}<br/><strong>Passengers:</strong> {7}",
                    Server.HtmlEncode(r["FlightPNR"].ToString()), Server.HtmlEncode(r["AirlineName"].ToString()), Server.HtmlEncode(r["FlightNumber"].ToString()),
                    Server.HtmlEncode(r["OriginAirport"].ToString()), Server.HtmlEncode(r["DestinationAirport"].ToString()),
                    Server.HtmlEncode(r["CabinClass"].ToString()), r["FlightPax"], Server.HtmlEncode(r["FlightPaxDetails"].ToString()));
            }
            else if (bType == "RAILWAY")
            {
                html = string.Format("<strong>PNR:</strong> {0} | <strong>Train:</strong> {1} - {2}<br/><strong>Route:</strong> {3} &rarr; {4} | <strong>Class/Quota:</strong> {5} / {6} | <strong>Pax:</strong> {7}<br/><strong>Passengers:</strong> {8}",
                    Server.HtmlEncode(r["RailPNR"].ToString()), Server.HtmlEncode(r["TrainNumber"].ToString()), Server.HtmlEncode(r["TrainName"].ToString()),
                    Server.HtmlEncode(r["FromStation"].ToString()), Server.HtmlEncode(r["ToStation"].ToString()),
                    Server.HtmlEncode(r["CoachClass"].ToString()), Server.HtmlEncode(r["Quota"].ToString()), r["RailPax"], Server.HtmlEncode(r["RailPaxDetails"].ToString()));
            }
            else if (bType == "BUS")
            {
                html = string.Format("<strong>Ticket #:</strong> {0} | <strong>Operator:</strong> {1} ({2})<br/><strong>Route:</strong> {3} &rarr; {4} | <strong>Seats:</strong> {5} | <strong>Pax:</strong> {6}<br/><strong>Passengers:</strong> {7}",
                    Server.HtmlEncode(r["TicketNumber"].ToString()), Server.HtmlEncode(r["OperatorName"].ToString()), Server.HtmlEncode(r["BusType"].ToString()),
                    Server.HtmlEncode(r["BoardingPoint"].ToString()), Server.HtmlEncode(r["DroppingPoint"].ToString()),
                    Server.HtmlEncode(r["SeatNumbers"].ToString()), r["BusPax"], Server.HtmlEncode(r["BusPaxDetails"].ToString()));
            }
            else
            {
                html = string.Format("<strong>Package:</strong> {0} ({1})<br/><strong>Dates:</strong> {2:dd-MMM-yyyy} to {3:dd-MMM-yyyy} ({4} Days) | <strong>Hotel:</strong> {5} | <strong>Adults/Children:</strong> {6}/{7}<br/><strong>Itinerary:</strong> {8}",
                    Server.HtmlEncode(r["PackageName"].ToString()), Server.HtmlEncode(r["TourDestination"].ToString()),
                    Convert.ToDateTime(r["StartDate"]), Convert.ToDateTime(r["EndDate"]), r["DurationDays"],
                    Server.HtmlEncode(r["HotelCategory"].ToString()), r["AdultsCount"], r["ChildrenCount"], Server.HtmlEncode(r["ItinerarySummary"].ToString()));
            }
            litItineraryDetails.Text = html;
        }

        protected void btnCancelBooking_Click(object sender, EventArgs e)
        {
            int id = ValidationHelper.ParseInt(Request.QueryString["id"]);
            try
            {
                _bll.CancelBooking(id, "Cancelled from Booking Details", CurrentUserId);
                LoadDetails();
                ShowAlert(pnlAlert, litAlert, "Booking cancelled and accounting reversal posted.", true);
            }
            catch (Exception ex)
            {
                ShowAlert(pnlAlert, litAlert, ValidationHelper.ExtractFriendlyError(ex), false);
            }
        }
    }
}

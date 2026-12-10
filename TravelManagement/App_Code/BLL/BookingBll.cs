using System;
using System.Data;
using TravelManagement.Common;
using TravelManagement.DAL;
using TravelManagement.Models;

namespace TravelManagement.BLL
{
    public class BookingBll
    {
        private readonly BookingDal _dal = new BookingDal();

        private static void ValidateCommonBooking(BookingBaseModel m)
        {
            if (m.CustomerId <= 0) throw new ArgumentException("Please select a customer.");
            if (m.BaseFare < 0 || m.Taxes < 0 || m.ServiceCharge < 0 || m.Discount < 0 || m.SupplierCost < 0)
                throw new ArgumentException("Financial amounts cannot be negative.");

            decimal total = decimal.Round((m.BaseFare + m.Taxes + m.ServiceCharge) - m.Discount, 2);
            if (total <= 0) throw new ArgumentException("Total booking amount must be greater than zero.");
            if (m.PaidAmount < 0 || m.PaidAmount > total)
                throw new ArgumentException("Paid amount must be between 0 and the total booking amount.");

            if (m.PaidAmount > 0 && string.Equals(m.PaymentMode, "Bank", StringComparison.OrdinalIgnoreCase) && (!m.BankId.HasValue || m.BankId.Value <= 0))
                throw new ArgumentException("Please select a bank account for bank payment.");

            m.BaseFare = decimal.Round(m.BaseFare, 2);
            m.Taxes = decimal.Round(m.Taxes, 2);
            m.ServiceCharge = decimal.Round(m.ServiceCharge, 2);
            m.Discount = decimal.Round(m.Discount, 2);
            m.SupplierCost = decimal.Round(m.SupplierCost, 2);
            m.PaidAmount = decimal.Round(m.PaidAmount, 2);
        }

        public DataTable CreateFlightBooking(FlightBookingModel m)
        {
            ValidateCommonBooking(m);
            if (string.IsNullOrWhiteSpace(m.PNR)) throw new ArgumentException("Flight PNR is required.");
            if (string.IsNullOrWhiteSpace(m.AirlineName)) throw new ArgumentException("Airline name is required.");
            if (string.IsNullOrWhiteSpace(m.FlightNumber)) throw new ArgumentException("Flight number is required.");
            if (string.IsNullOrWhiteSpace(m.OriginAirport) || string.IsNullOrWhiteSpace(m.DestinationAirport))
                throw new ArgumentException("Origin and destination airports are required.");
            if (m.PassengerCount <= 0) throw new ArgumentException("Passenger count must be at least 1.");
            return _dal.CreateFlightBooking(m);
        }

        public DataTable CreateRailwayBooking(RailwayBookingModel m)
        {
            ValidateCommonBooking(m);
            if (string.IsNullOrWhiteSpace(m.PNR)) throw new ArgumentException("Railway PNR is required.");
            if (string.IsNullOrWhiteSpace(m.TrainNumber) || string.IsNullOrWhiteSpace(m.TrainName))
                throw new ArgumentException("Train number and name are required.");
            if (string.IsNullOrWhiteSpace(m.FromStation) || string.IsNullOrWhiteSpace(m.ToStation))
                throw new ArgumentException("From and To stations are required.");
            if (m.PassengerCount <= 0) throw new ArgumentException("Passenger count must be at least 1.");
            return _dal.CreateRailwayBooking(m);
        }

        public DataTable CreateBusBooking(BusBookingModel m)
        {
            ValidateCommonBooking(m);
            if (string.IsNullOrWhiteSpace(m.TicketNumber)) throw new ArgumentException("Bus ticket number is required.");
            if (string.IsNullOrWhiteSpace(m.OperatorName)) throw new ArgumentException("Bus operator name is required.");
            if (string.IsNullOrWhiteSpace(m.BoardingPoint) || string.IsNullOrWhiteSpace(m.DroppingPoint))
                throw new ArgumentException("Boarding and dropping points are required.");
            if (string.IsNullOrWhiteSpace(m.SeatNumbers)) throw new ArgumentException("Seat numbers are required.");
            if (m.PassengerCount <= 0) throw new ArgumentException("Passenger count must be at least 1.");
            return _dal.CreateBusBooking(m);
        }

        public DataTable CreateTourBooking(TourBookingModel m)
        {
            ValidateCommonBooking(m);
            if (string.IsNullOrWhiteSpace(m.PackageName)) throw new ArgumentException("Tour package name is required.");
            if (string.IsNullOrWhiteSpace(m.Destination)) throw new ArgumentException("Tour destination is required.");
            if (m.EndDate < m.StartDate) throw new ArgumentException("Tour end date cannot be earlier than start date.");
            if (m.DurationDays <= 0) m.DurationDays = (int)(m.EndDate.Date - m.StartDate.Date).TotalDays + 1;
            if (m.AdultsCount <= 0) throw new ArgumentException("At least 1 adult is required.");
            return _dal.CreateTourBooking(m);
        }

        public DataTable GetBookings(string bookingType = "", string search = "", DateTime? fromDate = null, DateTime? toDate = null, string status = "")
        {
            return _dal.GetBookings(ValidationHelper.Clean(bookingType), ValidationHelper.Clean(search), fromDate, toDate, ValidationHelper.Clean(status));
        }

        public DataTable GetBookingDetails(int bookingId)
        {
            return _dal.GetBookingDetails(bookingId);
        }

        public void CancelBooking(int bookingId, string remarks, int createdBy)
        {
            if (bookingId <= 0) throw new ArgumentException("Invalid booking ID.");
            _dal.CancelBooking(bookingId, ValidationHelper.Clean(remarks), createdBy);
        }
    }
}

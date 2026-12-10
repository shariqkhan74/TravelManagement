using System;
using System.Data;
using TravelManagement.Models;

namespace TravelManagement.DAL
{
    public class BookingDal
    {
        public DataTable CreateFlightBooking(FlightBookingModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Booking_CreateFlight",
                SqlHelper.Param("@CustomerId", m.CustomerId),
                SqlHelper.Param("@SupplierId", m.SupplierId),
                SqlHelper.Param("@BookingDate", m.BookingDate.Date),
                SqlHelper.Param("@TravelDate", m.TravelDate.Date),
                SqlHelper.DecimalParam("@BaseFare", m.BaseFare),
                SqlHelper.DecimalParam("@Taxes", m.Taxes),
                SqlHelper.DecimalParam("@ServiceCharge", m.ServiceCharge),
                SqlHelper.DecimalParam("@Discount", m.Discount),
                SqlHelper.DecimalParam("@SupplierCost", m.SupplierCost),
                SqlHelper.DecimalParam("@PaidAmount", m.PaidAmount),
                SqlHelper.Param("@PaymentMode", m.PaymentMode),
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@Remarks", m.Remarks),
                SqlHelper.Param("@PNR", m.PNR),
                SqlHelper.Param("@AirlineName", m.AirlineName),
                SqlHelper.Param("@FlightNumber", m.FlightNumber),
                SqlHelper.Param("@OriginAirport", m.OriginAirport),
                SqlHelper.Param("@DestinationAirport", m.DestinationAirport),
                SqlHelper.Param("@DepartureDateTime", m.DepartureDateTime),
                SqlHelper.Param("@ArrivalDateTime", m.ArrivalDateTime),
                SqlHelper.Param("@CabinClass", m.CabinClass),
                SqlHelper.Param("@PassengerCount", m.PassengerCount),
                SqlHelper.Param("@PassengerDetails", m.PassengerDetails),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable CreateRailwayBooking(RailwayBookingModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Booking_CreateRailway",
                SqlHelper.Param("@CustomerId", m.CustomerId),
                SqlHelper.Param("@SupplierId", m.SupplierId),
                SqlHelper.Param("@BookingDate", m.BookingDate.Date),
                SqlHelper.Param("@JourneyDate", m.JourneyDate.Date),
                SqlHelper.DecimalParam("@BaseFare", m.BaseFare),
                SqlHelper.DecimalParam("@Taxes", m.Taxes),
                SqlHelper.DecimalParam("@ServiceCharge", m.ServiceCharge),
                SqlHelper.DecimalParam("@Discount", m.Discount),
                SqlHelper.DecimalParam("@SupplierCost", m.SupplierCost),
                SqlHelper.DecimalParam("@PaidAmount", m.PaidAmount),
                SqlHelper.Param("@PaymentMode", m.PaymentMode),
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@Remarks", m.Remarks),
                SqlHelper.Param("@PNR", m.PNR),
                SqlHelper.Param("@TrainNumber", m.TrainNumber),
                SqlHelper.Param("@TrainName", m.TrainName),
                SqlHelper.Param("@FromStation", m.FromStation),
                SqlHelper.Param("@ToStation", m.ToStation),
                SqlHelper.Param("@CoachClass", m.CoachClass),
                SqlHelper.Param("@Quota", m.Quota),
                SqlHelper.Param("@PassengerCount", m.PassengerCount),
                SqlHelper.Param("@PassengerDetails", m.PassengerDetails),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable CreateBusBooking(BusBookingModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Booking_CreateBus",
                SqlHelper.Param("@CustomerId", m.CustomerId),
                SqlHelper.Param("@SupplierId", m.SupplierId),
                SqlHelper.Param("@BookingDate", m.BookingDate.Date),
                SqlHelper.Param("@JourneyDate", m.JourneyDate.Date),
                SqlHelper.DecimalParam("@BaseFare", m.BaseFare),
                SqlHelper.DecimalParam("@Taxes", m.Taxes),
                SqlHelper.DecimalParam("@ServiceCharge", m.ServiceCharge),
                SqlHelper.DecimalParam("@Discount", m.Discount),
                SqlHelper.DecimalParam("@SupplierCost", m.SupplierCost),
                SqlHelper.DecimalParam("@PaidAmount", m.PaidAmount),
                SqlHelper.Param("@PaymentMode", m.PaymentMode),
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@Remarks", m.Remarks),
                SqlHelper.Param("@TicketNumber", m.TicketNumber),
                SqlHelper.Param("@OperatorName", m.OperatorName),
                SqlHelper.Param("@BusType", m.BusType),
                SqlHelper.Param("@BoardingPoint", m.BoardingPoint),
                SqlHelper.Param("@DroppingPoint", m.DroppingPoint),
                SqlHelper.Param("@SeatNumbers", m.SeatNumbers),
                SqlHelper.Param("@PassengerCount", m.PassengerCount),
                SqlHelper.Param("@PassengerDetails", m.PassengerDetails),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable CreateTourBooking(TourBookingModel m)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Booking_CreateTour",
                SqlHelper.Param("@CustomerId", m.CustomerId),
                SqlHelper.Param("@SupplierId", m.SupplierId),
                SqlHelper.Param("@BookingDate", m.BookingDate.Date),
                SqlHelper.Param("@StartDate", m.StartDate.Date),
                SqlHelper.Param("@EndDate", m.EndDate.Date),
                SqlHelper.DecimalParam("@BaseFare", m.BaseFare),
                SqlHelper.DecimalParam("@Taxes", m.Taxes),
                SqlHelper.DecimalParam("@ServiceCharge", m.ServiceCharge),
                SqlHelper.DecimalParam("@Discount", m.Discount),
                SqlHelper.DecimalParam("@SupplierCost", m.SupplierCost),
                SqlHelper.DecimalParam("@PaidAmount", m.PaidAmount),
                SqlHelper.Param("@PaymentMode", m.PaymentMode),
                SqlHelper.Param("@BankId", m.BankId),
                SqlHelper.Param("@Remarks", m.Remarks),
                SqlHelper.Param("@PackageName", m.PackageName),
                SqlHelper.Param("@Destination", m.Destination),
                SqlHelper.Param("@DurationDays", m.DurationDays),
                SqlHelper.Param("@AdultsCount", m.AdultsCount),
                SqlHelper.Param("@ChildrenCount", m.ChildrenCount),
                SqlHelper.Param("@HotelCategory", m.HotelCategory),
                SqlHelper.Param("@IncludesFlight", m.IncludesFlight),
                SqlHelper.Param("@ItinerarySummary", m.ItinerarySummary),
                SqlHelper.Param("@CreatedBy", m.CreatedBy)
            );
        }

        public DataTable GetBookings(string bookingType, string search, DateTime? fromDate, DateTime? toDate, string status)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Booking_GetList",
                SqlHelper.Param("@BookingType", bookingType),
                SqlHelper.Param("@Search", search),
                SqlHelper.Param("@FromDate", fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@ToDate", toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@Status", status)
            );
        }

        public DataTable GetBookingDetails(int bookingId)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Booking_GetDetails",
                SqlHelper.Param("@BookingId", bookingId)
            );
        }

        public void CancelBooking(int bookingId, string remarks, int createdBy)
        {
            SqlHelper.ExecuteNonQuery(
                "dbo.sp_Booking_Cancel",
                SqlHelper.Param("@BookingId", bookingId),
                SqlHelper.Param("@Remarks", remarks),
                SqlHelper.Param("@CreatedBy", createdBy)
            );
        }
    }
}

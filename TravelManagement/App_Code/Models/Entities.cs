using System;

namespace TravelManagement.Models
{
    public class UserInfo
    {
        public int UserId { get; set; }
        public string Username { get; set; }
        public string Password { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string Phone { get; set; }
        public int RoleId { get; set; }
        public string RoleName { get; set; }
        public bool IsActive { get; set; }
        public DateTime? LastLoginDate { get; set; }
    }

    public class BookingBaseModel
    {
        public int CustomerId { get; set; }
        public int? SupplierId { get; set; }
        public DateTime BookingDate { get; set; }
        public DateTime TravelDate { get; set; }
        public decimal BaseFare { get; set; }
        public decimal Taxes { get; set; }
        public decimal ServiceCharge { get; set; }
        public decimal Discount { get; set; }
        public decimal SupplierCost { get; set; }
        public decimal PaidAmount { get; set; }
        public string PaymentMode { get; set; }
        public int? BankId { get; set; }
        public string Remarks { get; set; }
        public int CreatedBy { get; set; }
    }

    public class FlightBookingModel : BookingBaseModel
    {
        public string PNR { get; set; }
        public string AirlineName { get; set; }
        public string FlightNumber { get; set; }
        public string OriginAirport { get; set; }
        public string DestinationAirport { get; set; }
        public DateTime DepartureDateTime { get; set; }
        public DateTime? ArrivalDateTime { get; set; }
        public string CabinClass { get; set; }
        public int PassengerCount { get; set; }
        public string PassengerDetails { get; set; }
    }

    public class RailwayBookingModel : BookingBaseModel
    {
        public string PNR { get; set; }
        public string TrainNumber { get; set; }
        public string TrainName { get; set; }
        public string FromStation { get; set; }
        public string ToStation { get; set; }
        public DateTime JourneyDate { get; set; }
        public string CoachClass { get; set; }
        public string Quota { get; set; }
        public int PassengerCount { get; set; }
        public string PassengerDetails { get; set; }
    }

    public class BusBookingModel : BookingBaseModel
    {
        public string TicketNumber { get; set; }
        public string OperatorName { get; set; }
        public string BusType { get; set; }
        public string BoardingPoint { get; set; }
        public string DroppingPoint { get; set; }
        public DateTime JourneyDate { get; set; }
        public string SeatNumbers { get; set; }
        public int PassengerCount { get; set; }
        public string PassengerDetails { get; set; }
    }

    public class TourBookingModel : BookingBaseModel
    {
        public string PackageName { get; set; }
        public string Destination { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public int DurationDays { get; set; }
        public int AdultsCount { get; set; }
        public int ChildrenCount { get; set; }
        public string HotelCategory { get; set; }
        public bool IncludesFlight { get; set; }
        public string ItinerarySummary { get; set; }
    }

    public class MoneyExchangeModel
    {
        public string ExchangeType { get; set; }
        public int? CustomerId { get; set; }
        public string CustomerName { get; set; }
        public string CustomerPhone { get; set; }
        public string PassportOrIdNo { get; set; }
        public int CurrencyId { get; set; }
        public decimal ForeignAmount { get; set; }
        public decimal ExchangeRate { get; set; }
        public string PaymentMode { get; set; }
        public int? BankId { get; set; }
        public DateTime ExchangeDate { get; set; }
        public string Remarks { get; set; }
        public int CreatedBy { get; set; }
    }

    public class CardSwipeModel
    {
        public int? CustomerId { get; set; }
        public string CardHolderName { get; set; }
        public string CardLast4 { get; set; }
        public string CardNetwork { get; set; }
        public string CardType { get; set; }
        public decimal SwipeAmount { get; set; }
        public decimal MDRPercent { get; set; }
        public int BankId { get; set; }
        public string TerminalRefNo { get; set; }
        public DateTime SwipeDate { get; set; }
        public string Remarks { get; set; }
        public int CreatedBy { get; set; }
    }

    public class BankTransactionModel
    {
        public int BankId { get; set; }
        public int? ToBankId { get; set; }
        public string TxnType { get; set; }
        public decimal Amount { get; set; }
        public DateTime TxnDate { get; set; }
        public string ChequeOrUTR { get; set; }
        public string Description { get; set; }
        public int CreatedBy { get; set; }
    }

    public class ExpenseModel
    {
        public int CategoryId { get; set; }
        public DateTime ExpenseDate { get; set; }
        public decimal Amount { get; set; }
        public string PaymentMode { get; set; }
        public int? BankId { get; set; }
        public string PaidTo { get; set; }
        public string ReferenceNo { get; set; }
        public string Description { get; set; }
        public int CreatedBy { get; set; }
    }

    public class ReceiptPaymentModel
    {
        public string VoucherType { get; set; }
        public DateTime VoucherDate { get; set; }
        public int? CustomerId { get; set; }
        public int? SupplierId { get; set; }
        public decimal Amount { get; set; }
        public string PaymentMode { get; set; }
        public int? BankId { get; set; }
        public string ReferenceNo { get; set; }
        public string Narration { get; set; }
        public int CreatedBy { get; set; }
    }
}

-- ============================================================================
-- TravelManagement (Database: Shariq) - Stored Procedures (Bookings)
-- ============================================================================

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- ============================================================================
-- SHARED ACCOUNTING HELPER FOR BOOKINGS (CALLED INSIDE ACTIVE TRANSACTION)
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Booking_PostAccounting
    @BookingId     INT,
    @BookingRef    NVARCHAR(30),
    @BookingType   NVARCHAR(20),
    @BookingDate   DATE,
    @CustomerId    INT,
    @SupplierId    INT = NULL,
    @TotalAmount   DECIMAL(18,2),
    @ServiceCharge DECIMAL(18,2),
    @SupplierCost  DECIMAL(18,2),
    @PaidAmount    DECIMAL(18,2),
    @PaymentMode   NVARCHAR(20),
    @BankId        INT = NULL,
    @CreatedBy     INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CashAcc      INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');
    DECLARE @BankAcc      INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
    DECLARE @ARAcc        INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1003');
    DECLARE @APAcc        INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'2001');
    DECLARE @SvcIncAcc    INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'4005');
    DECLARE @CostSalesAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'5001');

    DECLARE @RevAcc INT = (
        SELECT AccountId FROM dbo.AccountsChart
        WHERE AccountCode = CASE @BookingType
            WHEN N'FLIGHT'  THEN N'4001'
            WHEN N'RAILWAY' THEN N'4002'
            WHEN N'BUS'     THEN N'4003'
            ELSE N'4004'
        END
    );

    DECLARE @TicketRev DECIMAL(18,2) = @TotalAmount - @ServiceCharge;
    IF @TicketRev < 0 SET @TicketRev = 0;

    -- Update customer receivable balance
    UPDATE dbo.Customers
    SET CurrentBalance = CurrentBalance + (@TotalAmount - @PaidAmount),
        ModifiedBy = @CreatedBy,
        ModifiedDate = SYSDATETIME()
    WHERE CustomerId = @CustomerId;

    -- Update supplier payable balance if supplier & cost provided
    IF @SupplierId IS NOT NULL AND @SupplierCost > 0
    BEGIN
        UPDATE dbo.Suppliers
        SET CurrentBalance = CurrentBalance + @SupplierCost,
            ModifiedBy = @CreatedBy,
            ModifiedDate = SYSDATETIME()
        WHERE SupplierId = @SupplierId;
    END

    -- Calculate balanced Journal Totals
    DECLARE @TotalDr DECIMAL(18,2) = @TotalAmount
        + (CASE WHEN @SupplierId IS NOT NULL AND @SupplierCost > 0 THEN @SupplierCost ELSE 0 END)
        + (CASE WHEN @PaidAmount > 0 THEN @PaidAmount ELSE 0 END);

    DECLARE @VoucherNo NVARCHAR(30) = N'JV-' + @BookingRef;

    INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
    VALUES (@VoucherNo, @BookingDate, N'BOOKING', @BookingId, @BookingType + N' Booking ' + @BookingRef, @TotalDr, @TotalDr, @CreatedBy);

    DECLARE @JId INT = SCOPE_IDENTITY();

    -- 1. Customer Billing (Dr AR, Cr Revenue + Service Charge)
    INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, CustomerId, DebitAmount, CreditAmount, LineNarration)
    VALUES (@JId, @ARAcc, @CustomerId, @TotalAmount, 0, N'Billed customer for ' + @BookingRef);

    IF @TicketRev > 0
    BEGIN
        INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
        VALUES (@JId, @RevAcc, 0, @TicketRev, @BookingType + N' fare revenue');
    END

    IF @ServiceCharge > 0
    BEGIN
        INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
        VALUES (@JId, @SvcIncAcc, 0, @ServiceCharge, N'Booking service charge');
    END

    -- 2. Supplier Cost Recognition (Dr Cost of Sales, Cr Accounts Payable)
    IF @SupplierId IS NOT NULL AND @SupplierCost > 0
    BEGIN
        INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
        VALUES (@JId, @CostSalesAcc, @SupplierCost, 0, N'Supplier cost for ' + @BookingRef);

        INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, SupplierId, DebitAmount, CreditAmount, LineNarration)
        VALUES (@JId, @APAcc, @SupplierId, 0, @SupplierCost, N'Payable to supplier for ' + @BookingRef);
    END

    -- 3. Immediate Payment Received (Dr Cash/Bank, Cr AR)
    IF @PaidAmount > 0
    BEGIN
        IF @PaymentMode = N'Bank' AND @BankId IS NOT NULL
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @BankAcc, @BankId, @PaidAmount, 0, N'Bank receipt for ' + @BookingRef);

            UPDATE dbo.Banks SET CurrentBalance = CurrentBalance + @PaidAmount WHERE BankId = @BankId;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @CashAcc, @PaidAmount, 0, N'Cash receipt for ' + @BookingRef);
        END

        INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, CustomerId, DebitAmount, CreditAmount, LineNarration)
        VALUES (@JId, @ARAcc, @CustomerId, 0, @PaidAmount, N'Payment received on booking ' + @BookingRef);
    END
END
GO

-- ============================================================================
-- 1. FLIGHT BOOKING
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Booking_CreateFlight
    @CustomerId         INT,
    @SupplierId         INT = NULL,
    @BookingDate        DATE,
    @TravelDate         DATE,
    @BaseFare           DECIMAL(18,2),
    @Taxes              DECIMAL(18,2),
    @ServiceCharge      DECIMAL(18,2),
    @Discount           DECIMAL(18,2),
    @SupplierCost       DECIMAL(18,2),
    @PaidAmount         DECIMAL(18,2),
    @PaymentMode        NVARCHAR(20),
    @BankId             INT = NULL,
    @Remarks            NVARCHAR(500) = NULL,
    @PNR                NVARCHAR(30),
    @AirlineName        NVARCHAR(100),
    @FlightNumber       NVARCHAR(30),
    @OriginAirport      NVARCHAR(60),
    @DestinationAirport NVARCHAR(60),
    @DepartureDateTime  DATETIME2(0),
    @ArrivalDateTime    DATETIME2(0) = NULL,
    @CabinClass         NVARCHAR(30),
    @PassengerCount     INT,
    @PassengerDetails   NVARCHAR(1000) = NULL,
    @CreatedBy          INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @TotalAmount DECIMAL(18,2) = (@BaseFare + @Taxes + @ServiceCharge) - @Discount;
    IF @TotalAmount <= 0 THROW 50101, N'Total booking amount must be greater than zero.', 1;
    IF @PaidAmount < 0 OR @PaidAmount > @TotalAmount THROW 50102, N'Paid amount cannot be negative or exceed total amount.', 1;
    IF @PaidAmount > 0 AND @PaymentMode = N'Bank' AND (@BankId IS NULL OR @BankId = 0)
        THROW 50103, N'Select a bank account for bank payment mode.', 1;

    DECLARE @BalanceAmount DECIMAL(18,2) = @TotalAmount - @PaidAmount;

    BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(BookingId) FROM dbo.Bookings), 0) + 1;
        DECLARE @BookingRef NVARCHAR(30) = N'FLT-' + FORMAT(@BookingDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.Bookings (BookingRef, BookingType, CustomerId, SupplierId, BookingDate, TravelDate,
            BaseFare, Taxes, ServiceCharge, Discount, TotalAmount, SupplierCost, PaidAmount, BalanceAmount,
            PaymentMode, BankId, BookingStatus, Remarks, CreatedBy)
        VALUES (@BookingRef, N'FLIGHT', @CustomerId, @SupplierId, @BookingDate, @TravelDate,
            @BaseFare, @Taxes, @ServiceCharge, @Discount, @TotalAmount, @SupplierCost, @PaidAmount, @BalanceAmount,
            @PaymentMode, CASE WHEN @PaymentMode = N'Bank' THEN @BankId ELSE NULL END, N'Confirmed', @Remarks, @CreatedBy);

        DECLARE @BookingId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.FlightBookings (BookingId, PNR, AirlineName, FlightNumber, OriginAirport, DestinationAirport,
            DepartureDateTime, ArrivalDateTime, CabinClass, PassengerCount, PassengerDetails)
        VALUES (@BookingId, UPPER(@PNR), @AirlineName, UPPER(@FlightNumber), UPPER(@OriginAirport), UPPER(@DestinationAirport),
            @DepartureDateTime, @ArrivalDateTime, @CabinClass, @PassengerCount, @PassengerDetails);

        EXEC dbo.sp_Booking_PostAccounting @BookingId, @BookingRef, N'FLIGHT', @BookingDate, @CustomerId, @SupplierId,
            @TotalAmount, @ServiceCharge, @SupplierCost, @PaidAmount, @PaymentMode, @BankId, @CreatedBy;

        DECLARE @AuditDesc NVARCHAR(500) = N'Created flight booking ' + @BookingRef;
        EXEC dbo.sp_AuditLog_Insert N'FlightBookings', @BookingId, N'INSERT', @AuditDesc, NULL, @PNR, NULL, @CreatedBy;
    COMMIT TRAN;

    SELECT @BookingId AS BookingId, @BookingRef AS BookingRef;
END
GO

-- ============================================================================
-- 2. RAILWAY BOOKING
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Booking_CreateRailway
    @CustomerId       INT,
    @SupplierId       INT = NULL,
    @BookingDate      DATE,
    @JourneyDate      DATE,
    @BaseFare         DECIMAL(18,2),
    @Taxes            DECIMAL(18,2),
    @ServiceCharge    DECIMAL(18,2),
    @Discount         DECIMAL(18,2),
    @SupplierCost     DECIMAL(18,2),
    @PaidAmount       DECIMAL(18,2),
    @PaymentMode      NVARCHAR(20),
    @BankId           INT = NULL,
    @Remarks          NVARCHAR(500) = NULL,
    @PNR              NVARCHAR(30),
    @TrainNumber      NVARCHAR(30),
    @TrainName        NVARCHAR(120),
    @FromStation      NVARCHAR(80),
    @ToStation        NVARCHAR(80),
    @CoachClass       NVARCHAR(30),
    @Quota            NVARCHAR(30),
    @PassengerCount   INT,
    @PassengerDetails NVARCHAR(1000) = NULL,
    @CreatedBy        INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @TotalAmount DECIMAL(18,2) = (@BaseFare + @Taxes + @ServiceCharge) - @Discount;
    IF @TotalAmount <= 0 THROW 50111, N'Total booking amount must be greater than zero.', 1;
    IF @PaidAmount < 0 OR @PaidAmount > @TotalAmount THROW 50112, N'Paid amount cannot exceed total amount.', 1;
    IF @PaidAmount > 0 AND @PaymentMode = N'Bank' AND (@BankId IS NULL OR @BankId = 0)
        THROW 50113, N'Select a bank account for bank payment mode.', 1;

    DECLARE @BalanceAmount DECIMAL(18,2) = @TotalAmount - @PaidAmount;

    BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(BookingId) FROM dbo.Bookings), 0) + 1;
        DECLARE @BookingRef NVARCHAR(30) = N'RLY-' + FORMAT(@BookingDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.Bookings (BookingRef, BookingType, CustomerId, SupplierId, BookingDate, TravelDate,
            BaseFare, Taxes, ServiceCharge, Discount, TotalAmount, SupplierCost, PaidAmount, BalanceAmount,
            PaymentMode, BankId, BookingStatus, Remarks, CreatedBy)
        VALUES (@BookingRef, N'RAILWAY', @CustomerId, @SupplierId, @BookingDate, @JourneyDate,
            @BaseFare, @Taxes, @ServiceCharge, @Discount, @TotalAmount, @SupplierCost, @PaidAmount, @BalanceAmount,
            @PaymentMode, CASE WHEN @PaymentMode = N'Bank' THEN @BankId ELSE NULL END, N'Confirmed', @Remarks, @CreatedBy);

        DECLARE @BookingId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.RailwayBookings (BookingId, PNR, TrainNumber, TrainName, FromStation, ToStation,
            JourneyDate, CoachClass, Quota, PassengerCount, PassengerDetails)
        VALUES (@BookingId, UPPER(@PNR), @TrainNumber, @TrainName, @FromStation, @ToStation,
            @JourneyDate, @CoachClass, @Quota, @PassengerCount, @PassengerDetails);

        EXEC dbo.sp_Booking_PostAccounting @BookingId, @BookingRef, N'RAILWAY', @BookingDate, @CustomerId, @SupplierId,
            @TotalAmount, @ServiceCharge, @SupplierCost, @PaidAmount, @PaymentMode, @BankId, @CreatedBy;

        DECLARE @AuditDesc NVARCHAR(500) = N'Created railway booking ' + @BookingRef;
        EXEC dbo.sp_AuditLog_Insert N'RailwayBookings', @BookingId, N'INSERT', @AuditDesc, NULL, @PNR, NULL, @CreatedBy;
    COMMIT TRAN;

    SELECT @BookingId AS BookingId, @BookingRef AS BookingRef;
END
GO

-- ============================================================================
-- 3. BUS BOOKING
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Booking_CreateBus
    @CustomerId       INT,
    @SupplierId       INT = NULL,
    @BookingDate      DATE,
    @JourneyDate      DATE,
    @BaseFare         DECIMAL(18,2),
    @Taxes            DECIMAL(18,2),
    @ServiceCharge    DECIMAL(18,2),
    @Discount         DECIMAL(18,2),
    @SupplierCost     DECIMAL(18,2),
    @PaidAmount       DECIMAL(18,2),
    @PaymentMode      NVARCHAR(20),
    @BankId           INT = NULL,
    @Remarks          NVARCHAR(500) = NULL,
    @TicketNumber     NVARCHAR(40),
    @OperatorName     NVARCHAR(120),
    @BusType          NVARCHAR(60),
    @BoardingPoint    NVARCHAR(120),
    @DroppingPoint    NVARCHAR(120),
    @SeatNumbers      NVARCHAR(120),
    @PassengerCount   INT,
    @PassengerDetails NVARCHAR(1000) = NULL,
    @CreatedBy        INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @TotalAmount DECIMAL(18,2) = (@BaseFare + @Taxes + @ServiceCharge) - @Discount;
    IF @TotalAmount <= 0 THROW 50121, N'Total booking amount must be greater than zero.', 1;
    IF @PaidAmount < 0 OR @PaidAmount > @TotalAmount THROW 50122, N'Paid amount cannot exceed total amount.', 1;
    IF @PaidAmount > 0 AND @PaymentMode = N'Bank' AND (@BankId IS NULL OR @BankId = 0)
        THROW 50123, N'Select a bank account for bank payment mode.', 1;

    DECLARE @BalanceAmount DECIMAL(18,2) = @TotalAmount - @PaidAmount;

    BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(BookingId) FROM dbo.Bookings), 0) + 1;
        DECLARE @BookingRef NVARCHAR(30) = N'BUS-' + FORMAT(@BookingDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.Bookings (BookingRef, BookingType, CustomerId, SupplierId, BookingDate, TravelDate,
            BaseFare, Taxes, ServiceCharge, Discount, TotalAmount, SupplierCost, PaidAmount, BalanceAmount,
            PaymentMode, BankId, BookingStatus, Remarks, CreatedBy)
        VALUES (@BookingRef, N'BUS', @CustomerId, @SupplierId, @BookingDate, @JourneyDate,
            @BaseFare, @Taxes, @ServiceCharge, @Discount, @TotalAmount, @SupplierCost, @PaidAmount, @BalanceAmount,
            @PaymentMode, CASE WHEN @PaymentMode = N'Bank' THEN @BankId ELSE NULL END, N'Confirmed', @Remarks, @CreatedBy);

        DECLARE @BookingId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.BusBookings (BookingId, TicketNumber, OperatorName, BusType, BoardingPoint, DroppingPoint,
            JourneyDate, SeatNumbers, PassengerCount, PassengerDetails)
        VALUES (@BookingId, UPPER(@TicketNumber), @OperatorName, @BusType, @BoardingPoint, @DroppingPoint,
            @JourneyDate, @SeatNumbers, @PassengerCount, @PassengerDetails);

        EXEC dbo.sp_Booking_PostAccounting @BookingId, @BookingRef, N'BUS', @BookingDate, @CustomerId, @SupplierId,
            @TotalAmount, @ServiceCharge, @SupplierCost, @PaidAmount, @PaymentMode, @BankId, @CreatedBy;

        DECLARE @AuditDesc NVARCHAR(500) = N'Created bus booking ' + @BookingRef;
        EXEC dbo.sp_AuditLog_Insert N'BusBookings', @BookingId, N'INSERT', @AuditDesc, NULL, @TicketNumber, NULL, @CreatedBy;
    COMMIT TRAN;

    SELECT @BookingId AS BookingId, @BookingRef AS BookingRef;
END
GO

-- ============================================================================
-- 4. TOUR PACKAGE BOOKING
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Booking_CreateTour
    @CustomerId       INT,
    @SupplierId       INT = NULL,
    @BookingDate      DATE,
    @StartDate        DATE,
    @EndDate          DATE,
    @BaseFare         DECIMAL(18,2),
    @Taxes            DECIMAL(18,2),
    @ServiceCharge    DECIMAL(18,2),
    @Discount         DECIMAL(18,2),
    @SupplierCost     DECIMAL(18,2),
    @PaidAmount       DECIMAL(18,2),
    @PaymentMode      NVARCHAR(20),
    @BankId           INT = NULL,
    @Remarks          NVARCHAR(500) = NULL,
    @PackageName      NVARCHAR(150),
    @Destination      NVARCHAR(150),
    @DurationDays     INT,
    @AdultsCount      INT,
    @ChildrenCount    INT,
    @HotelCategory    NVARCHAR(50) = NULL,
    @IncludesFlight   BIT = 0,
    @ItinerarySummary NVARCHAR(2000) = NULL,
    @CreatedBy        INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @TotalAmount DECIMAL(18,2) = (@BaseFare + @Taxes + @ServiceCharge) - @Discount;
    IF @TotalAmount <= 0 THROW 50131, N'Total booking amount must be greater than zero.', 1;
    IF @PaidAmount < 0 OR @PaidAmount > @TotalAmount THROW 50132, N'Paid amount cannot exceed total amount.', 1;
    IF @PaidAmount > 0 AND @PaymentMode = N'Bank' AND (@BankId IS NULL OR @BankId = 0)
        THROW 50133, N'Select a bank account for bank payment mode.', 1;

    DECLARE @BalanceAmount DECIMAL(18,2) = @TotalAmount - @PaidAmount;

    BEGIN TRAN;
        DECLARE @NextNum INT = ISNULL((SELECT MAX(BookingId) FROM dbo.Bookings), 0) + 1;
        DECLARE @BookingRef NVARCHAR(30) = N'TUR-' + FORMAT(@BookingDate, N'yyMM') + N'-' + RIGHT(N'0000' + CAST(@NextNum AS NVARCHAR(10)), 4);

        INSERT INTO dbo.Bookings (BookingRef, BookingType, CustomerId, SupplierId, BookingDate, TravelDate,
            BaseFare, Taxes, ServiceCharge, Discount, TotalAmount, SupplierCost, PaidAmount, BalanceAmount,
            PaymentMode, BankId, BookingStatus, Remarks, CreatedBy)
        VALUES (@BookingRef, N'TOUR', @CustomerId, @SupplierId, @BookingDate, @StartDate,
            @BaseFare, @Taxes, @ServiceCharge, @Discount, @TotalAmount, @SupplierCost, @PaidAmount, @BalanceAmount,
            @PaymentMode, CASE WHEN @PaymentMode = N'Bank' THEN @BankId ELSE NULL END, N'Confirmed', @Remarks, @CreatedBy);

        DECLARE @BookingId INT = SCOPE_IDENTITY();

        INSERT INTO dbo.TourPackageBookings (BookingId, PackageName, Destination, StartDate, EndDate, DurationDays,
            AdultsCount, ChildrenCount, HotelCategory, IncludesFlight, ItinerarySummary)
        VALUES (@BookingId, @PackageName, @Destination, @StartDate, @EndDate, @DurationDays,
            @AdultsCount, @ChildrenCount, @HotelCategory, @IncludesFlight, @ItinerarySummary);

        EXEC dbo.sp_Booking_PostAccounting @BookingId, @BookingRef, N'TOUR', @BookingDate, @CustomerId, @SupplierId,
            @TotalAmount, @ServiceCharge, @SupplierCost, @PaidAmount, @PaymentMode, @BankId, @CreatedBy;

        DECLARE @AuditDesc NVARCHAR(500) = N'Created tour booking ' + @BookingRef;
        EXEC dbo.sp_AuditLog_Insert N'TourPackageBookings', @BookingId, N'INSERT', @AuditDesc, NULL, @PackageName, NULL, @CreatedBy;
    COMMIT TRAN;

    SELECT @BookingId AS BookingId, @BookingRef AS BookingRef;
END
GO

-- ============================================================================
-- 5. BOOKING LIST, DETAILS & CANCELLATION
-- ============================================================================
CREATE OR ALTER PROCEDURE dbo.sp_Booking_GetList
    @BookingType NVARCHAR(20) = NULL,
    @Search      NVARCHAR(120) = NULL,
    @FromDate    DATE = NULL,
    @ToDate      DATE = NULL,
    @Status      NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.BookingId, b.BookingRef, b.BookingType, b.BookingDate, b.TravelDate,
           b.CustomerId, c.FullName AS CustomerName, c.Phone AS CustomerPhone,
           b.SupplierId, s.SupplierName,
           b.BaseFare, b.Taxes, b.ServiceCharge, b.Discount, b.TotalAmount,
           b.SupplierCost, b.PaidAmount, b.BalanceAmount, b.PaymentMode, b.BookingStatus,
           COALESCE(fb.PNR, rb.PNR, bb.TicketNumber, tp.PackageName) AS ReferenceDetail,
           COALESCE(fb.OriginAirport + N' → ' + fb.DestinationAirport,
                    rb.FromStation + N' → ' + rb.ToStation,
                    bb.BoardingPoint + N' → ' + bb.DroppingPoint,
                    tp.Destination) AS RouteOrDestination,
           b.CreatedDate
    FROM dbo.Bookings b
    INNER JOIN dbo.Customers c ON b.CustomerId = c.CustomerId
    LEFT JOIN dbo.Suppliers s ON b.SupplierId = s.SupplierId
    LEFT JOIN dbo.FlightBookings fb ON b.BookingId = fb.BookingId
    LEFT JOIN dbo.RailwayBookings rb ON b.BookingId = rb.BookingId
    LEFT JOIN dbo.BusBookings bb ON b.BookingId = bb.BookingId
    LEFT JOIN dbo.TourPackageBookings tp ON b.BookingId = tp.BookingId
    WHERE (@BookingType IS NULL OR @BookingType = N'' OR b.BookingType = @BookingType)
      AND (@Status IS NULL OR @Status = N'' OR b.BookingStatus = @Status)
      AND (@FromDate IS NULL OR b.BookingDate >= @FromDate)
      AND (@ToDate IS NULL OR b.BookingDate <= @ToDate)
      AND (@Search IS NULL OR @Search = N''
           OR b.BookingRef LIKE N'%' + @Search + N'%'
           OR c.FullName LIKE N'%' + @Search + N'%'
           OR c.Phone LIKE N'%' + @Search + N'%'
           OR fb.PNR LIKE N'%' + @Search + N'%'
           OR rb.PNR LIKE N'%' + @Search + N'%'
           OR bb.TicketNumber LIKE N'%' + @Search + N'%'
           OR tp.PackageName LIKE N'%' + @Search + N'%')
    ORDER BY b.BookingId DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Booking_GetDetails
    @BookingId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.*, c.CustomerCode, c.FullName AS CustomerName, c.Phone AS CustomerPhone,
           c.Email AS CustomerEmail, c.Address AS CustomerAddress, c.PassportNumber, c.GSTNumber AS CustomerGST,
           s.SupplierName, s.SupplierType, s.Phone AS SupplierPhone,
           bk.BankName, bk.AccountNumber,
           u.FullName AS CreatedByName,
           -- Flight
           fb.PNR AS FlightPNR, fb.AirlineName, fb.FlightNumber, fb.OriginAirport, fb.DestinationAirport,
           fb.DepartureDateTime, fb.ArrivalDateTime, fb.CabinClass, fb.PassengerCount AS FlightPax, fb.PassengerDetails AS FlightPaxDetails,
           -- Railway
           rb.PNR AS RailPNR, rb.TrainNumber, rb.TrainName, rb.FromStation, rb.ToStation,
           rb.JourneyDate AS RailJourneyDate, rb.CoachClass, rb.Quota, rb.PassengerCount AS RailPax, rb.PassengerDetails AS RailPaxDetails,
           -- Bus
           bb.TicketNumber, bb.OperatorName, bb.BusType, bb.BoardingPoint, bb.DroppingPoint,
           bb.JourneyDate AS BusJourneyDate, bb.SeatNumbers, bb.PassengerCount AS BusPax, bb.PassengerDetails AS BusPaxDetails,
           -- Tour
           tp.PackageName, tp.Destination AS TourDestination, tp.StartDate, tp.EndDate, tp.DurationDays,
           tp.AdultsCount, tp.ChildrenCount, tp.HotelCategory, tp.IncludesFlight, tp.ItinerarySummary
    FROM dbo.Bookings b
    INNER JOIN dbo.Customers c ON b.CustomerId = c.CustomerId
    LEFT JOIN dbo.Suppliers s ON b.SupplierId = s.SupplierId
    LEFT JOIN dbo.Banks bk ON b.BankId = bk.BankId
    LEFT JOIN dbo.Users u ON b.CreatedBy = u.UserId
    LEFT JOIN dbo.FlightBookings fb ON b.BookingId = fb.BookingId
    LEFT JOIN dbo.RailwayBookings rb ON b.BookingId = rb.BookingId
    LEFT JOIN dbo.BusBookings bb ON b.BookingId = bb.BookingId
    LEFT JOIN dbo.TourPackageBookings tp ON b.BookingId = tp.BookingId
    WHERE b.BookingId = @BookingId;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Booking_Cancel
    @BookingId INT,
    @Remarks   NVARCHAR(300) = NULL,
    @CreatedBy INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Status NVARCHAR(20), @BookingRef NVARCHAR(30), @BookingType NVARCHAR(20),
            @CustomerId INT, @SupplierId INT, @TotalAmount DECIMAL(18,2), @ServiceCharge DECIMAL(18,2),
            @SupplierCost DECIMAL(18,2), @PaidAmount DECIMAL(18,2), @PaymentMode NVARCHAR(20), @BankId INT;

    SELECT @Status = BookingStatus, @BookingRef = BookingRef, @BookingType = BookingType,
           @CustomerId = CustomerId, @SupplierId = SupplierId, @TotalAmount = TotalAmount,
           @ServiceCharge = ServiceCharge, @SupplierCost = SupplierCost, @PaidAmount = PaidAmount,
           @PaymentMode = PaymentMode, @BankId = BankId
    FROM dbo.Bookings WHERE BookingId = @BookingId;

    IF @BookingRef IS NULL THROW 50140, N'Booking not found.', 1;
    IF @Status = N'Cancelled' THROW 50141, N'Booking is already cancelled.', 1;

    BEGIN TRAN;
        UPDATE dbo.Bookings
        SET BookingStatus = N'Cancelled',
            Remarks = ISNULL(Remarks, N'') + N' | Cancelled: ' + ISNULL(@Remarks, N'User cancelled'),
            ModifiedBy = @CreatedBy,
            ModifiedDate = SYSDATETIME()
        WHERE BookingId = @BookingId;

        -- Reverse customer balance
        UPDATE dbo.Customers
        SET CurrentBalance = CurrentBalance - (@TotalAmount - @PaidAmount),
            ModifiedBy = @CreatedBy, ModifiedDate = SYSDATETIME()
        WHERE CustomerId = @CustomerId;

        -- Reverse supplier balance
        IF @SupplierId IS NOT NULL AND @SupplierCost > 0
        BEGIN
            UPDATE dbo.Suppliers
            SET CurrentBalance = CurrentBalance - @SupplierCost,
                ModifiedBy = @CreatedBy, ModifiedDate = SYSDATETIME()
            WHERE SupplierId = @SupplierId;
        END

        -- Reversal Journal Entry
        DECLARE @CashAcc      INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1001');
        DECLARE @BankAcc      INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1002');
        DECLARE @ARAcc        INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'1003');
        DECLARE @APAcc        INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'2001');
        DECLARE @SvcIncAcc    INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'4005');
        DECLARE @CostSalesAcc INT = (SELECT AccountId FROM dbo.AccountsChart WHERE AccountCode = N'5001');
        DECLARE @RevAcc INT = (
            SELECT AccountId FROM dbo.AccountsChart
            WHERE AccountCode = CASE @BookingType
                WHEN N'FLIGHT' THEN N'4001' WHEN N'RAILWAY' THEN N'4002'
                WHEN N'BUS' THEN N'4003' ELSE N'4004' END
        );

        DECLARE @TicketRev DECIMAL(18,2) = @TotalAmount - @ServiceCharge;
        IF @TicketRev < 0 SET @TicketRev = 0;

        DECLARE @TotalDr DECIMAL(18,2) = @TotalAmount
            + (CASE WHEN @SupplierId IS NOT NULL AND @SupplierCost > 0 THEN @SupplierCost ELSE 0 END)
            + (CASE WHEN @PaidAmount > 0 THEN @PaidAmount ELSE 0 END);

        DECLARE @VoucherNo NVARCHAR(30) = N'REV-' + @BookingRef;
        INSERT INTO dbo.JournalEntries (VoucherNo, JournalDate, ReferenceType, ReferenceId, Narration, TotalDebit, TotalCredit, CreatedBy)
        VALUES (@VoucherNo, CAST(SYSDATETIME() AS DATE), N'BOOKING_CANCEL', @BookingId, N'Cancellation reversal for ' + @BookingRef, @TotalDr, @TotalDr, @CreatedBy);

        DECLARE @JId INT = SCOPE_IDENTITY();
        IF @TicketRev > 0
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @RevAcc, @TicketRev, 0, N'Reverse revenue ' + @BookingRef);
        IF @ServiceCharge > 0
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @SvcIncAcc, @ServiceCharge, 0, N'Reverse service charge ' + @BookingRef);
        INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, CustomerId, DebitAmount, CreditAmount, LineNarration)
        VALUES (@JId, @ARAcc, @CustomerId, 0, @TotalAmount, N'Reverse customer billing ' + @BookingRef);

        IF @SupplierId IS NOT NULL AND @SupplierCost > 0
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, SupplierId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @APAcc, @SupplierId, @SupplierCost, 0, N'Reverse supplier payable ' + @BookingRef);
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @CostSalesAcc, 0, @SupplierCost, N'Reverse cost of sales ' + @BookingRef);
        END

        IF @PaidAmount > 0
        BEGIN
            INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, CustomerId, DebitAmount, CreditAmount, LineNarration)
            VALUES (@JId, @ARAcc, @CustomerId, @PaidAmount, 0, N'Refund/credit reversal ' + @BookingRef);

            IF @PaymentMode = N'Bank' AND @BankId IS NOT NULL
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, BankId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JId, @BankAcc, @BankId, 0, @PaidAmount, N'Bank refund for ' + @BookingRef);
                UPDATE dbo.Banks SET CurrentBalance = CurrentBalance - @PaidAmount WHERE BankId = @BankId;
            END
            ELSE
            BEGIN
                INSERT INTO dbo.JournalEntryLines (JournalId, AccountId, DebitAmount, CreditAmount, LineNarration)
                VALUES (@JId, @CashAcc, 0, @PaidAmount, N'Cash refund for ' + @BookingRef);
            END
        END

        DECLARE @AuditDesc NVARCHAR(500) = N'Cancelled booking ' + @BookingRef;
        EXEC dbo.sp_AuditLog_Insert N'Bookings', @BookingId, N'UPDATE', @AuditDesc, N'Confirmed', N'Cancelled', NULL, @CreatedBy;
    COMMIT TRAN;
END
GO

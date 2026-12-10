<%@ Page Title="Booking Details" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="BookingDetails.aspx.cs" Inherits="TravelManagement.Booking.BookingDetailsPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Booking Details</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="tm-card mb-3">
        <div class="tm-card-header">
            <div>
                <h5 class="mb-0 fw-bold">Booking <asp:Literal ID="litBookingRef" runat="server" /></h5>
                <small class="text-muted"><asp:Literal ID="litMeta" runat="server" /></small>
            </div>
            <div class="d-flex gap-2">
                <asp:HyperLink ID="lnkInvoice" runat="server" CssClass="btn btn-primary btn-sm" Target="_blank"><i class="bi bi-printer me-1"></i>Print Invoice</asp:HyperLink>
                <asp:Button ID="btnCancelBooking" runat="server" Text="Cancel &amp; Reverse Booking" CssClass="btn btn-outline-danger btn-sm"
                    OnClientClick="return confirm('Are you sure you want to cancel this booking and post accounting reversal entries?');"
                    OnClick="btnCancelBooking_Click" />
            </div>
        </div>
        <div class="p-4">
            <div class="row g-4">
                <div class="col-md-6">
                    <h6 class="text-uppercase text-muted small fw-bold mb-2">Customer &amp; Supplier</h6>
                    <div class="p-3 bg-light rounded-3 border">
                        <div><strong>Customer:</strong> <asp:Literal ID="litCustomer" runat="server" /></div>
                        <div><strong>Phone:</strong> <asp:Literal ID="litPhone" runat="server" /></div>
                        <div><strong>Supplier:</strong> <asp:Literal ID="litSupplier" runat="server" /></div>
                        <div><strong>Status:</strong> <span class="badge bg-primary"><asp:Literal ID="litStatus" runat="server" /></span></div>
                    </div>
                </div>
                <div class="col-md-6">
                    <h6 class="text-uppercase text-muted small fw-bold mb-2">Financial Summary</h6>
                    <div class="p-3 bg-light rounded-3 border num-tabular">
                        <div class="d-flex justify-content-between"><span>Base Fare:</span><span>₹ <asp:Literal ID="litBase" runat="server" /></span></div>
                        <div class="d-flex justify-content-between"><span>Taxes &amp; Fees:</span><span>₹ <asp:Literal ID="litTax" runat="server" /></span></div>
                        <div class="d-flex justify-content-between"><span>Service Charge:</span><span>₹ <asp:Literal ID="litSvc" runat="server" /></span></div>
                        <div class="d-flex justify-content-between"><span>Discount:</span><span>- ₹ <asp:Literal ID="litDisc" runat="server" /></span></div>
                        <hr class="my-2" />
                        <div class="d-flex justify-content-between fw-bold fs-6"><span>Total Billed:</span><span>₹ <asp:Literal ID="litTotal" runat="server" /></span></div>
                        <div class="d-flex justify-content-between text-success"><span>Paid (<asp:Literal ID="litPayMode" runat="server" />):</span><span>₹ <asp:Literal ID="litPaid" runat="server" /></span></div>
                        <div class="d-flex justify-content-between text-danger fw-bold"><span>Balance Due:</span><span>₹ <asp:Literal ID="litBal" runat="server" /></span></div>
                    </div>
                </div>
                <div class="col-12">
                    <h6 class="text-uppercase text-muted small fw-bold mb-2">Itinerary / Mode Details</h6>
                    <div class="p-3 bg-white rounded-3 border">
                        <asp:Literal ID="litItineraryDetails" runat="server" />
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Booking Invoice" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="BookingInvoice.aspx.cs" Inherits="TravelManagement.Booking.BookingInvoicePage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Printable Booking Invoice</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex justify-content-end gap-2 mb-3 no-print">
        <button type="button" class="btn btn-primary" onclick="window.print()"><i class="bi bi-printer me-2"></i>Print Tax Invoice</button>
        <a href="javascript:history.back()" class="btn btn-outline-secondary">Back</a>
    </div>

    <div class="tm-card p-4 p-md-5 bg-white">
        <div class="row border-bottom pb-4 mb-4">
            <div class="col-7">
                <h4 class="fw-bold text-primary mb-1"><asp:Literal ID="litCompanyName" runat="server" /></h4>
                <div class="text-muted small"><asp:Literal ID="litCompanyAddress" runat="server" /></div>
                <div class="text-muted small">Phone: <asp:Literal ID="litCompanyPhone" runat="server" /> | GSTIN: <asp:Literal ID="litCompanyGST" runat="server" /></div>
            </div>
            <div class="col-5 text-end">
                <h5 class="fw-bold text-uppercase mb-1">TAX INVOICE</h5>
                <div class="small"><strong>Invoice / Ref #:</strong> <asp:Literal ID="litBookingRef" runat="server" /></div>
                <div class="small"><strong>Date:</strong> <asp:Literal ID="litBookingDate" runat="server" /></div>
                <div class="small"><strong>Status:</strong> <asp:Literal ID="litStatus" runat="server" /></div>
            </div>
        </div>

        <div class="row mb-4">
            <div class="col-6">
                <div class="text-uppercase text-muted small fw-bold">Billed To</div>
                <div class="fw-bold fs-6"><asp:Literal ID="litCustName" runat="server" /></div>
                <div class="small text-muted"><asp:Literal ID="litCustAddress" runat="server" /></div>
                <div class="small">Phone: <asp:Literal ID="litCustPhone" runat="server" /></div>
                <div class="small">GSTIN: <asp:Literal ID="litCustGST" runat="server" /></div>
            </div>
            <div class="col-6 text-end">
                <div class="text-uppercase text-muted small fw-bold">Travel Service Summary</div>
                <div class="fw-semibold"><asp:Literal ID="litServiceTitle" runat="server" /></div>
                <div class="small text-muted">Travel Date: <asp:Literal ID="litTravelDate" runat="server" /></div>
                <div class="small">Payment Mode: <asp:Literal ID="litPayMode" runat="server" /></div>
            </div>
        </div>

        <table class="table table-bordered align-middle mb-4">
            <thead class="table-light">
                <tr>
                    <th>Description / Itinerary</th>
                    <th class="text-end" style="width: 140px;">Base Fare</th>
                    <th class="text-end" style="width: 120px;">Taxes</th>
                    <th class="text-end" style="width: 130px;">Service Fee</th>
                    <th class="text-end" style="width: 130px;">Amount (₹)</th>
                </tr>
            </thead>
            <tbody class="num-tabular">
                <tr>
                    <td><asp:Literal ID="litLineDescription" runat="server" /></td>
                    <td class="text-end"><asp:Literal ID="litBase" runat="server" /></td>
                    <td class="text-end"><asp:Literal ID="litTax" runat="server" /></td>
                    <td class="text-end"><asp:Literal ID="litSvc" runat="server" /></td>
                    <td class="text-end fw-semibold"><asp:Literal ID="litGross" runat="server" /></td>
                </tr>
            </tbody>
        </table>

        <div class="row justify-content-end mb-4">
            <div class="col-md-5">
                <table class="table table-sm table-borderless num-tabular">
                    <tr>
                        <td class="text-muted">Discount</td>
                        <td class="text-end">- ₹ <asp:Literal ID="litDiscount" runat="server" /></td>
                    </tr>
                    <tr class="border-top border-bottom">
                        <td class="fw-bold fs-6">Grand Total</td>
                        <td class="text-end fw-bold fs-6 text-primary">₹ <asp:Literal ID="litTotal" runat="server" /></td>
                    </tr>
                    <tr>
                        <td class="text-success">Amount Paid</td>
                        <td class="text-end text-success">₹ <asp:Literal ID="litPaid" runat="server" /></td>
                    </tr>
                    <tr>
                        <td class="fw-bold text-danger">Balance Due</td>
                        <td class="text-end fw-bold text-danger">₹ <asp:Literal ID="litBalance" runat="server" /></td>
                    </tr>
                </table>
            </div>
        </div>

        <div class="border-top pt-3 d-flex justify-content-between small text-muted">
            <div>Terms: Subject to airline/operator cancellation policies. Computer-generated invoice.</div>
            <div>Authorized Signatory</div>
        </div>
    </div>
</asp:Content>

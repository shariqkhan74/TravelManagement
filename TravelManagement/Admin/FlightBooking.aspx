<%@ Page Title="Flight Booking" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="FlightBooking.aspx.cs" Inherits="TravelManagement.Admin.FlightBookingPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">New Flight Ticket Booking</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <asp:HyperLink ID="lnkInvoice" runat="server" Visible="false" CssClass="btn btn-sm btn-light ms-3 fw-semibold" Target="_blank">Print Invoice</asp:HyperLink>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-8">
            <div class="tm-card mb-3">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-airplane me-2 text-primary"></i>Flight Itinerary &amp; Passenger Details</h6></div>
                <div class="p-3">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Customer *</label>
                            <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Airline Consolidator / Supplier</label>
                            <asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">PNR *</label>
                            <asp:TextBox ID="txtPNR" runat="server" CssClass="form-control text-uppercase" placeholder="e.g. A1B2C3" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPNR" ValidationGroup="Flt" ErrorMessage="PNR required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Airline Name *</label>
                            <asp:TextBox ID="txtAirline" runat="server" CssClass="form-control" placeholder="e.g. IndiGo / Air India" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtAirline" ValidationGroup="Flt" ErrorMessage="Airline required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Flight Number *</label>
                            <asp:TextBox ID="txtFlightNo" runat="server" CssClass="form-control text-uppercase" placeholder="e.g. 6E-204" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFlightNo" ValidationGroup="Flt" ErrorMessage="Flight # required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Origin *</label>
                            <asp:TextBox ID="txtOrigin" runat="server" CssClass="form-control text-uppercase" placeholder="DEL" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtOrigin" ValidationGroup="Flt" ErrorMessage="Origin required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Destination *</label>
                            <asp:TextBox ID="txtDest" runat="server" CssClass="form-control text-uppercase" placeholder="BOM" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDest" ValidationGroup="Flt" ErrorMessage="Destination required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Departure Date &amp; Time *</label>
                            <asp:TextBox ID="txtDeparture" runat="server" CssClass="form-control" TextMode="DateTimeLocal" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Arrival Date &amp; Time</label>
                            <asp:TextBox ID="txtArrival" runat="server" CssClass="form-control" TextMode="DateTimeLocal" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Cabin Class</label>
                            <asp:DropDownList ID="ddlCabin" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Economy" Value="Economy" />
                                <asp:ListItem Text="Premium Economy" Value="Premium Economy" />
                                <asp:ListItem Text="Business" Value="Business" />
                                <asp:ListItem Text="First Class" Value="First Class" />
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Passengers</label>
                            <asp:TextBox ID="txtPaxCount" runat="server" CssClass="form-control" TextMode="Number" Text="1" min="1" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Booking Date</label>
                            <asp:TextBox ID="txtBookingDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Passenger Names &amp; Ticket Numbers</label>
                            <asp:TextBox ID="txtPaxDetails" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" placeholder="e.g. Mr. Aarav Sharma (Ticket: 098-1234567890)" />
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-calculator me-2 text-success"></i>Fare &amp; Settlement</h6></div>
                <div class="p-3">
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Base Fare (₹)</label>
                            <asp:TextBox ID="txtBaseFare" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Taxes &amp; Fees (₹)</label>
                            <asp:TextBox ID="txtTaxes" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Service Charge (₹)</label>
                            <asp:TextBox ID="txtServiceCharge" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Discount (₹)</label>
                            <asp:TextBox ID="txtDiscount" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                    </div>

                    <div class="p-2 px-3 bg-light rounded-3 border mb-3 d-flex justify-content-between align-items-center">
                        <span class="fw-semibold small">Total Billed Amount</span>
                        <span class="fs-5 fw-bold text-primary num-tabular">₹ <span id="lblTotalAmount">0.00</span></span>
                    </div>

                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Supplier Net Cost (₹)</label>
                        <asp:TextBox ID="txtSupplierCost" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" />
                    </div>

                    <asp:UpdatePanel ID="upPayment" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Paid Now (₹)</label>
                                    <asp:TextBox ID="txtPaidAmount" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                                </div>
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Payment Mode</label>
                                    <asp:DropDownList ID="ddlPayMode" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlPayMode_SelectedIndexChanged">
                                        <asp:ListItem Text="Credit (Due)" Value="Credit" />
                                        <asp:ListItem Text="Cash" Value="Cash" />
                                        <asp:ListItem Text="Bank" Value="Bank" />
                                    </asp:DropDownList>
                                </div>
                            </div>
                            <asp:Panel ID="pnlBank" runat="server" Visible="false" CssClass="mb-2">
                                <label class="form-label small fw-semibold">Deposit Bank Account</label>
                                <asp:DropDownList ID="ddlBank" runat="server" CssClass="form-select" />
                            </asp:Panel>
                        </ContentTemplate>
                    </asp:UpdatePanel>

                    <div class="p-2 px-3 bg-warning-subtle rounded-3 mb-3 d-flex justify-content-between align-items-center">
                        <span class="small fw-semibold">Customer Balance Due</span>
                        <span class="fw-bold text-danger num-tabular">₹ <span id="lblBalanceAmount">0.00</span></span>
                    </div>

                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Remarks</label>
                        <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control" placeholder="Optional booking notes" />
                    </div>

                    <asp:Button ID="btnSave" runat="server" Text="Confirm Flight Booking" CssClass="btn btn-primary w-100 py-2 fw-semibold" ValidationGroup="Flt" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="ctScripts" ContentPlaceHolderID="ScriptsContent" runat="server">
<script>
    function bindFareCalc() {
        $('.fare-calc').off('input').on('input', function () {
            calcBookingTotals('<%= txtBaseFare.ClientID %>', '<%= txtTaxes.ClientID %>', '<%= txtServiceCharge.ClientID %>', '<%= txtDiscount.ClientID %>', 'lblTotalAmount', '<%= txtPaidAmount.ClientID %>', 'lblBalanceAmount');
        });
        calcBookingTotals('<%= txtBaseFare.ClientID %>', '<%= txtTaxes.ClientID %>', '<%= txtServiceCharge.ClientID %>', '<%= txtDiscount.ClientID %>', 'lblTotalAmount', '<%= txtPaidAmount.ClientID %>', 'lblBalanceAmount');
    }
    $(bindFareCalc);
    Sys.WebForms.PageRequestManager.getInstance().add_endRequest(bindFareCalc);
</script>
</asp:Content>

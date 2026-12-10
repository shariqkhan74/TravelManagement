<%@ Page Title="Bus Booking" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="BusBooking.aspx.cs" Inherits="TravelManagement.Admin.BusBookingPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">New Bus Ticket Booking</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <asp:HyperLink ID="lnkInvoice" runat="server" Visible="false" CssClass="btn btn-sm btn-light ms-3 fw-semibold" Target="_blank">Print Invoice</asp:HyperLink>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-bus-front me-2 text-primary"></i>Bus Route &amp; Seat Details</h6></div>
                <div class="p-3">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Customer *</label>
                            <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Bus Operator / Supplier</label>
                            <asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Ticket Number *</label>
                            <asp:TextBox ID="txtTicketNo" runat="server" CssClass="form-control text-uppercase" placeholder="e.g. RB998811" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTicketNo" ValidationGroup="Bus" ErrorMessage="Ticket # required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Operator Name *</label>
                            <asp:TextBox ID="txtOperator" runat="server" CssClass="form-control" placeholder="VRL / IntrCity SmartBus" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtOperator" ValidationGroup="Bus" ErrorMessage="Operator required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Bus Type</label>
                            <asp:DropDownList ID="ddlBusType" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Volvo AC Sleeper" Value="Volvo AC Sleeper" />
                                <asp:ListItem Text="AC Semi-Sleeper" Value="AC Semi-Sleeper" />
                                <asp:ListItem Text="Non-AC Sleeper" Value="Non-AC Sleeper" />
                                <asp:ListItem Text="Luxury Seater" Value="Luxury Seater" />
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Boarding Point *</label>
                            <asp:TextBox ID="txtBoarding" runat="server" CssClass="form-control" placeholder="Kashmere Gate" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtBoarding" ValidationGroup="Bus" ErrorMessage="Boarding required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Dropping Point *</label>
                            <asp:TextBox ID="txtDropping" runat="server" CssClass="form-control" placeholder="Sindhi Camp, Jaipur" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDropping" ValidationGroup="Bus" ErrorMessage="Dropping required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Journey Date</label>
                            <asp:TextBox ID="txtJourneyDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Seat Numbers *</label>
                            <asp:TextBox ID="txtSeats" runat="server" CssClass="form-control" placeholder="L1, L2" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSeats" ValidationGroup="Bus" ErrorMessage="Seats required." CssClass="text-danger small" Display="Dynamic" />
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
                            <label class="form-label small fw-semibold">Passenger Details</label>
                            <asp:TextBox ID="txtPaxDetails" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" />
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
                            <label class="form-label small fw-semibold">Taxes / GST (₹)</label>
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
                        <span class="fw-semibold small">Total Billed</span>
                        <span class="fs-5 fw-bold text-primary num-tabular">₹ <span id="lblTotalAmount">0.00</span></span>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Supplier Cost (₹)</label>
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
                                <label class="form-label small fw-semibold">Bank Account</label>
                                <asp:DropDownList ID="ddlBank" runat="server" CssClass="form-select" />
                            </asp:Panel>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                    <div class="p-2 px-3 bg-warning-subtle rounded-3 mb-3 d-flex justify-content-between align-items-center">
                        <span class="small fw-semibold">Balance Due</span>
                        <span class="fw-bold text-danger num-tabular">₹ <span id="lblBalanceAmount">0.00</span></span>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Remarks</label>
                        <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control" />
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Confirm Bus Booking" CssClass="btn btn-primary w-100 py-2 fw-semibold" ValidationGroup="Bus" OnClick="btnSave_Click" />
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

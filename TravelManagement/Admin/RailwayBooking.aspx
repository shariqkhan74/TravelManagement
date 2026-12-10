<%@ Page Title="Railway Booking" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="RailwayBooking.aspx.cs" Inherits="TravelManagement.Admin.RailwayBookingPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">New Railway Ticket Booking</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <asp:HyperLink ID="lnkInvoice" runat="server" Visible="false" CssClass="btn btn-sm btn-light ms-3 fw-semibold" Target="_blank">Print Invoice</asp:HyperLink>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-train-front me-2 text-primary"></i>Railway Journey Details</h6></div>
                <div class="p-3">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Customer *</label>
                            <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Railway Partner / Supplier</label>
                            <asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">PNR Number *</label>
                            <asp:TextBox ID="txtPNR" runat="server" CssClass="form-control text-uppercase" placeholder="10-digit PNR" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPNR" ValidationGroup="Rail" ErrorMessage="PNR required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Train Number *</label>
                            <asp:TextBox ID="txtTrainNo" runat="server" CssClass="form-control" placeholder="e.g. 12952" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTrainNo" ValidationGroup="Rail" ErrorMessage="Train # required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Train Name *</label>
                            <asp:TextBox ID="txtTrainName" runat="server" CssClass="form-control" placeholder="Rajdhani Express" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTrainName" ValidationGroup="Rail" ErrorMessage="Train name required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">From Station *</label>
                            <asp:TextBox ID="txtFromStation" runat="server" CssClass="form-control" placeholder="NDLS" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFromStation" ValidationGroup="Rail" ErrorMessage="Origin required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">To Station *</label>
                            <asp:TextBox ID="txtToStation" runat="server" CssClass="form-control" placeholder="MMCT" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtToStation" ValidationGroup="Rail" ErrorMessage="Destination required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Journey Date *</label>
                            <asp:TextBox ID="txtJourneyDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Coach Class</label>
                            <asp:DropDownList ID="ddlClass" runat="server" CssClass="form-select">
                                <asp:ListItem Text="1A (First AC)" Value="1A" />
                                <asp:ListItem Text="2A (Second AC)" Value="2A" />
                                <asp:ListItem Text="3A (Third AC)" Value="3A" />
                                <asp:ListItem Text="CC (Chair Car)" Value="CC" />
                                <asp:ListItem Text="SL (Sleeper)" Value="SL" />
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Quota</label>
                            <asp:DropDownList ID="ddlQuota" runat="server" CssClass="form-select">
                                <asp:ListItem Text="General" Value="General" />
                                <asp:ListItem Text="Tatkal" Value="Tatkal" />
                                <asp:ListItem Text="Premium Tatkal" Value="Premium Tatkal" />
                                <asp:ListItem Text="Ladies / Sr. Citizen" Value="Ladies" />
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Passengers</label>
                            <asp:TextBox ID="txtPaxCount" runat="server" CssClass="form-control" TextMode="Number" Text="1" min="1" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Booking Date</label>
                            <asp:TextBox ID="txtBookingDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Passenger &amp; Berth Details</label>
                            <asp:TextBox ID="txtPaxDetails" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" placeholder="Coach B2, Berth 24 LB - Passenger Name" />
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
                            <label class="form-label small fw-semibold">Ticket Fare (₹)</label>
                            <asp:TextBox ID="txtBaseFare" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">IRCTC / Taxes (₹)</label>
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
                    <asp:Button ID="btnSave" runat="server" Text="Confirm Railway Booking" CssClass="btn btn-primary w-100 py-2 fw-semibold" ValidationGroup="Rail" OnClick="btnSave_Click" />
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

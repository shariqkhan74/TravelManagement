<%@ Page Title="Tour Package Booking" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="TourPackage.aspx.cs" Inherits="TravelManagement.Admin.TourPackagePage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">New Tour Package Booking</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <asp:HyperLink ID="lnkInvoice" runat="server" Visible="false" CssClass="btn btn-sm btn-light ms-3 fw-semibold" Target="_blank">Print Invoice</asp:HyperLink>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-luggage me-2 text-primary"></i>Tour Package &amp; Itinerary Details</h6></div>
                <div class="p-3">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Customer *</label>
                            <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">DMC / Tour Operator Supplier</label>
                            <asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Package Name *</label>
                            <asp:TextBox ID="txtPackageName" runat="server" CssClass="form-control" placeholder="e.g. Dubai Explorer 5N/6D" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPackageName" ValidationGroup="Tour" ErrorMessage="Package name required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Destination *</label>
                            <asp:TextBox ID="txtDestination" runat="server" CssClass="form-control" placeholder="Dubai, UAE" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDestination" ValidationGroup="Tour" ErrorMessage="Destination required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Start Date</label>
                            <asp:TextBox ID="txtStartDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">End Date</label>
                            <asp:TextBox ID="txtEndDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Duration (Days)</label>
                            <asp:TextBox ID="txtDays" runat="server" CssClass="form-control" TextMode="Number" Text="5" min="1" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Booking Date</label>
                            <asp:TextBox ID="txtBookingDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Adults</label>
                            <asp:TextBox ID="txtAdults" runat="server" CssClass="form-control" TextMode="Number" Text="2" min="1" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Children</label>
                            <asp:TextBox ID="txtChildren" runat="server" CssClass="form-control" TextMode="Number" Text="0" min="0" />
                        </div>
                        <div class="col-md-3">
                            <label class="form-label small fw-semibold">Hotel Category</label>
                            <asp:DropDownList ID="ddlHotel" runat="server" CssClass="form-select">
                                <asp:ListItem Text="3 Star" Value="3 Star" />
                                <asp:ListItem Text="4 Star" Value="4 Star" />
                                <asp:ListItem Text="5 Star Luxury" Value="5 Star Luxury" />
                                <asp:ListItem Text="Resort / Villa" Value="Resort / Villa" />
                            </asp:DropDownList>
                        </div>
                        <div class="col-md-3 d-flex align-items-end">
                            <div class="form-check mb-2">
                                <asp:CheckBox ID="chkFlight" runat="server" CssClass="form-check-input" Checked="true" />
                                <label class="form-check-label small fw-semibold" for="<%= chkFlight.ClientID %>">Includes Flight</label>
                            </div>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Itinerary &amp; Inclusions Summary</label>
                            <asp:TextBox ID="txtItinerary" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" placeholder="Hotel stay, breakfast, airport transfers, sightseeing..." />
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-calculator me-2 text-success"></i>Package Pricing &amp; Payment</h6></div>
                <div class="p-3">
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Package Cost (₹)</label>
                            <asp:TextBox ID="txtBaseFare" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">GST / TCS (₹)</label>
                            <asp:TextBox ID="txtTaxes" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Service Fee (₹)</label>
                            <asp:TextBox ID="txtServiceCharge" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Discount (₹)</label>
                            <asp:TextBox ID="txtDiscount" runat="server" CssClass="form-control fare-calc" TextMode="Number" step="0.01" Text="0" />
                        </div>
                    </div>
                    <div class="p-2 px-3 bg-light rounded-3 border mb-3 d-flex justify-content-between align-items-center">
                        <span class="fw-semibold small">Package Total</span>
                        <span class="fs-5 fw-bold text-primary num-tabular">₹ <span id="lblTotalAmount">0.00</span></span>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">DMC / Supplier Cost (₹)</label>
                        <asp:TextBox ID="txtSupplierCost" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" />
                    </div>
                    <asp:UpdatePanel ID="upPayment" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Advance Paid (₹)</label>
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
                    <asp:Button ID="btnSave" runat="server" Text="Confirm Tour Package" CssClass="btn btn-primary w-100 py-2 fw-semibold" ValidationGroup="Tour" OnClick="btnSave_Click" />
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

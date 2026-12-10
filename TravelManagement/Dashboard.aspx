<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Dashboard.aspx.cs" Inherits="TravelManagement.DashboardPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">
    Workspace Dashboard
</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlDenied" runat="server" Visible="false" CssClass="alert alert-warning alert-dismissible fade show">
        <i class="bi bi-shield-exclamation me-2"></i>You do not have permission to access the requested administrative module.
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3 mb-4">
        <div class="col-md-6 col-xl-3">
            <div class="tm-kpi-card">
                <div class="d-flex justify-content-between align-items-start gap-2">
                    <div class="min-w-0">
                        <div class="text-muted small fw-semibold text-truncate">TOTAL BOOKING SALES</div>
                        <h4 class="fw-bold mt-1 mb-0 num-tabular tm-kpi-value">&#8377; <asp:Literal ID="litTotalSales" runat="server" Text="0.00" /></h4>
                        <small class="text-success d-block text-truncate"><asp:Literal ID="litBookingCount" runat="server" Text="0" /> active bookings</small>
                    </div>
                    <div class="tm-kpi-icon bg-primary-subtle text-primary"><i class="bi bi-airplane-engines"></i></div>
                </div>
            </div>
        </div>
        <div class="col-md-6 col-xl-3">
            <div class="tm-kpi-card">
                <div class="d-flex justify-content-between align-items-start gap-2">
                    <div class="min-w-0">
                        <div class="text-muted small fw-semibold text-truncate">FOREX VOLUME</div>
                        <h4 class="fw-bold mt-1 mb-0 num-tabular tm-kpi-value">&#8377; <asp:Literal ID="litForexVolume" runat="server" Text="0.00" /></h4>
                        <small class="text-primary d-block text-truncate">Profit: &#8377; <asp:Literal ID="litForexProfit" runat="server" Text="0.00" /></small>
                    </div>
                    <div class="tm-kpi-icon bg-success-subtle text-success"><i class="bi bi-currency-exchange"></i></div>
                </div>
            </div>
        </div>
        <div class="col-md-6 col-xl-3">
            <div class="tm-kpi-card">
                <div class="d-flex justify-content-between align-items-start gap-2">
                    <div class="min-w-0">
                        <div class="text-muted small fw-semibold text-truncate">CASH &amp; BANK BALANCE</div>
                        <h4 class="fw-bold mt-1 mb-0 num-tabular tm-kpi-value">&#8377; <asp:Literal ID="litLiquidBalance" runat="server" Text="0.00" /></h4>
                        <small class="text-muted d-block text-truncate">Cash: &#8377; <asp:Literal ID="litCashInHand" runat="server" Text="0.00" /></small>
                    </div>
                    <div class="tm-kpi-icon bg-info-subtle text-info"><i class="bi bi-bank"></i></div>
                </div>
            </div>
        </div>
        <div class="col-md-6 col-xl-3">
            <div class="tm-kpi-card">
                <div class="d-flex justify-content-between align-items-start gap-2">
                    <div class="min-w-0">
                        <div class="text-muted small fw-semibold text-truncate">RECEIVABLES</div>
                        <h4 class="fw-bold mt-1 mb-0 num-tabular tm-kpi-value">&#8377; <asp:Literal ID="litReceivables" runat="server" Text="0.00" /></h4>
                        <small class="text-danger d-block text-truncate">Payables: &#8377; <asp:Literal ID="litPayables" runat="server" Text="0.00" /></small>
                    </div>
                    <div class="tm-kpi-icon bg-warning-subtle text-warning"><i class="bi bi-wallet2"></i></div>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-3 mb-4">
        <div class="col-lg-8">
            <div class="tm-card h-100">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold"><i class="bi bi-clock-history me-2 text-primary"></i>Recent Bookings</h6>
                    <a href="<%= ResolveUrl("~/Booking/FlightList.aspx") %>" class="btn btn-sm btn-outline-primary">View All</a>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvRecentBookings" runat="server" AutoGenerateColumns="false"
                        CssClass="table table-hover tm-table" GridLines="None" EmptyDataText="No bookings recorded yet.">
                        <Columns>
                            <asp:BoundField DataField="BookingRef" HeaderText="Ref #" />
                            <asp:BoundField DataField="BookingType" HeaderText="Type" />
                            <asp:BoundField DataField="CustomerName" HeaderText="Customer" />
                            <asp:BoundField DataField="TravelDate" HeaderText="Travel Date" DataFormatString="{0:dd-MMM-yyyy}" />
                            <asp:BoundField DataField="TotalAmount" HeaderText="Total (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-semibold" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="BookingStatus" HeaderText="Status" />
                            <asp:TemplateField HeaderText="Action">
                                <ItemTemplate>
                                    <a href='<%# ResolveUrl("~/Booking/BookingDetails.aspx?id=" + Eval("BookingId")) %>' class="btn btn-sm btn-light border">Details</a>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>

        <div class="col-lg-4">
            <div class="tm-card h-100">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold"><i class="bi bi-safe2 me-2 text-success"></i>Currency Stock On Hand</h6>
                    <a href="<%= ResolveUrl("~/Admin/MoneyExchange.aspx") %>" class="btn btn-sm btn-outline-success">Exchange Desk</a>
                </div>
                <div class="p-3">
                    <asp:Repeater ID="rptCurrencyStock" runat="server">
                        <ItemTemplate>
                            <div class="d-flex justify-content-between align-items-center py-2 border-bottom">
                                <div>
                                    <span class="fw-bold"><%# Eval("CurrencyCode") %></span>
                                    <span class="text-muted small ms-1">Avg ₹<%# Eval("AvgCostRate", "{0:N2}") %></span>
                                </div>
                                <div class="text-end num-tabular">
                                    <div class="fw-semibold"><%# Eval("Symbol") %> <%# Eval("AvailableQty", "{0:N2}") %></div>
                                    <small class="text-muted">₹ <%# Eval("ValuationINR", "{0:N2}") %></small>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

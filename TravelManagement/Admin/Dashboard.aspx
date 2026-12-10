<%@ Page Title="Admin Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Dashboard.aspx.cs" Inherits="TravelManagement.Admin.AdminDashboardPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">
    Executive Admin Dashboard
</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <!-- KPI Row -->
    <div class="row g-3 mb-4">
        <div class="col-md-6 col-xl-3">
            <div class="tm-kpi-card">
                <div class="d-flex justify-content-between align-items-start gap-2">
                    <div class="min-w-0">
                        <span class="text-muted small fw-semibold d-block text-truncate">BOOKING REVENUE</span>
                        <h4 class="fw-bold mt-1 mb-0 num-tabular tm-kpi-value">&#8377; <asp:Literal ID="litSales" runat="server" Text="0.00" /></h4>
                        <small class="text-primary d-block text-truncate"><asp:Literal ID="litCount" runat="server" Text="0" /> total tickets &amp; tours</small>
                    </div>
                    <div class="tm-kpi-icon bg-primary-subtle text-primary"><i class="bi bi-ticket-perforated"></i></div>
                </div>
            </div>
        </div>
        <div class="col-md-6 col-xl-3">
            <div class="tm-kpi-card">
                <div class="d-flex justify-content-between align-items-start gap-2">
                    <div class="min-w-0">
                        <span class="text-muted small fw-semibold d-block text-truncate">FOREX TURNOVER</span>
                        <h4 class="fw-bold mt-1 mb-0 num-tabular tm-kpi-value">&#8377; <asp:Literal ID="litForex" runat="server" Text="0.00" /></h4>
                        <small class="text-success d-block text-truncate">Margin: &#8377; <asp:Literal ID="litForexMargin" runat="server" Text="0.00" /></small>
                    </div>
                    <div class="tm-kpi-icon bg-success-subtle text-success"><i class="bi bi-currency-exchange"></i></div>
                </div>
            </div>
        </div>
        <div class="col-md-6 col-xl-3">
            <div class="tm-kpi-card">
                <div class="d-flex justify-content-between align-items-start gap-2">
                    <div class="min-w-0">
                        <span class="text-muted small fw-semibold d-block text-truncate">POS CARD SWIPES</span>
                        <h4 class="fw-bold mt-1 mb-0 num-tabular tm-kpi-value">&#8377; <asp:Literal ID="litCardSwipe" runat="server" Text="0.00" /></h4>
                        <small class="text-muted d-block text-truncate">Expenses: &#8377; <asp:Literal ID="litExpenses" runat="server" Text="0.00" /></small>
                    </div>
                    <div class="tm-kpi-icon bg-info-subtle text-info"><i class="bi bi-credit-card"></i></div>
                </div>
            </div>
        </div>
        <div class="col-md-6 col-xl-3">
            <div class="tm-kpi-card">
                <div class="d-flex justify-content-between align-items-start gap-2">
                    <div class="min-w-0">
                        <span class="text-muted small fw-semibold d-block text-truncate">TOTAL LIQUIDITY</span>
                        <h4 class="fw-bold mt-1 mb-0 num-tabular tm-kpi-value">&#8377; <asp:Literal ID="litLiquidity" runat="server" Text="0.00" /></h4>
                        <small class="text-muted d-block">Cash: &#8377; <asp:Literal ID="litCash" runat="server" Text="0.00" /> | Bank: &#8377; <asp:Literal ID="litBank" runat="server" Text="0.00" /></small>
                    </div>
                    <div class="tm-kpi-icon bg-warning-subtle text-warning"><i class="bi bi-safe"></i></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Charts Row -->
    <div class="row g-3 mb-4">
        <div class="col-lg-8">
            <div class="tm-card h-100">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold"><i class="bi bi-graph-up me-2 text-primary"></i>Monthly Revenue vs Expenses</h6>
                </div>
                <div class="p-3">
                    <canvas id="revenueExpenseChart" height="115"></canvas>
                </div>
            </div>
        </div>
        <div class="col-lg-4">
            <div class="tm-card h-100">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold"><i class="bi bi-pie-chart me-2 text-info"></i>Sales Mix by Travel Mode</h6>
                </div>
                <div class="p-3 d-flex align-items-center justify-content-center">
                    <canvas id="bookingMixChart" height="220"></canvas>
                </div>
            </div>
        </div>
    </div>

    <!-- Currency Stock & Recent Bookings -->
    <div class="row g-3">
        <div class="col-lg-5">
            <div class="tm-card h-100">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold"><i class="bi bi-coin me-2 text-success"></i>Currency-Wise Stock &amp; Valuation</h6>
                    <a href="<%= ResolveUrl("~/Admin/MoneyExchange.aspx") %>" class="btn btn-sm btn-outline-success">Trade Forex</a>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvStock" runat="server" AutoGenerateColumns="false"
                        CssClass="table table-sm table-hover tm-table" GridLines="None" EmptyDataText="No foreign currency stock.">
                        <Columns>
                            <asp:BoundField DataField="CurrencyCode" HeaderText="Currency" ItemStyle-CssClass="fw-bold" />
                            <asp:BoundField DataField="AvailableQty" HeaderText="Available Qty" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="AvgCostRate" HeaderText="Avg Cost" DataFormatString="{0:N4}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="ValuationINR" HeaderText="Value (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-semibold" HeaderStyle-CssClass="text-end" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>

        <div class="col-lg-7">
            <div class="tm-card h-100">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold"><i class="bi bi-list-check me-2 text-primary"></i>Latest Travel Bookings</h6>
                    <div class="d-flex gap-2">
                        <a href="<%= ResolveUrl("~/Admin/FlightBooking.aspx") %>" class="btn btn-sm btn-primary">+ New Flight</a>
                        <a href="<%= ResolveUrl("~/Admin/TourPackage.aspx") %>" class="btn btn-sm btn-outline-primary">+ Tour</a>
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvBookings" runat="server" AutoGenerateColumns="false"
                        CssClass="table table-sm table-hover tm-table" GridLines="None" EmptyDataText="No bookings found.">
                        <Columns>
                            <asp:BoundField DataField="BookingRef" HeaderText="Ref #" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="BookingType" HeaderText="Mode" />
                            <asp:BoundField DataField="CustomerName" HeaderText="Customer" />
                            <asp:BoundField DataField="TotalAmount" HeaderText="Total (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="BalanceAmount" HeaderText="Balance (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-danger" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="BookingStatus" HeaderText="Status" />
                            <asp:TemplateField HeaderText="Invoice">
                                <ItemTemplate>
                                    <a href='<%# ResolveUrl("~/Booking/BookingInvoice.aspx?id=" + Eval("BookingId")) %>' class="btn btn-sm btn-outline-secondary py-0">Print</a>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>

    <asp:HiddenField ID="hfMonthLabels" runat="server" />
    <asp:HiddenField ID="hfMonthIncome" runat="server" />
    <asp:HiddenField ID="hfMonthExpense" runat="server" />
    <asp:HiddenField ID="hfTypeLabels" runat="server" />
    <asp:HiddenField ID="hfTypeSales" runat="server" />
</asp:Content>

<asp:Content ID="ctScripts" ContentPlaceHolderID="ScriptsContent" runat="server">
<script>
    $(function () {
        var mLabels = JSON.parse($('#<%= hfMonthLabels.ClientID %>').val() || '["No Data"]');
        var mIncome = JSON.parse($('#<%= hfMonthIncome.ClientID %>').val() || '[0]');
        var mExpense = JSON.parse($('#<%= hfMonthExpense.ClientID %>').val() || '[0]');

        new Chart(document.getElementById('revenueExpenseChart'), {
            type: 'bar',
            data: {
                labels: mLabels,
                datasets: [
                    { label: 'Income (₹)', data: mIncome, backgroundColor: '#2563eb', borderRadius: 6 },
                    { label: 'Expense (₹)', data: mExpense, backgroundColor: '#f59e0b', borderRadius: 6 }
                ]
            },
            options: {
                responsive: true,
                plugins: { legend: { position: 'top' } },
                scales: { y: { beginAtZero: true } }
            }
        });

        var tLabels = JSON.parse($('#<%= hfTypeLabels.ClientID %>').val() || '["No Sales"]');
        var tSales = JSON.parse($('#<%= hfTypeSales.ClientID %>').val() || '[1]');

        new Chart(document.getElementById('bookingMixChart'), {
            type: 'doughnut',
            data: {
                labels: tLabels,
                datasets: [{
                    data: tSales,
                    backgroundColor: ['#2563eb', '#0ea5e9', '#10b981', '#f59e0b']
                }]
            },
            options: { responsive: true, plugins: { legend: { position: 'bottom' } } }
        });
    });
</script>
</asp:Content>

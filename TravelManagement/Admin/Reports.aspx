<%@ Page Title="Executive Reports" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Reports.aspx.cs" Inherits="TravelManagement.Admin.ReportsPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Executive Financial &amp; Operations Reports</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row g-3 mb-4 no-print">
        <div class="col-md-4 col-lg-2">
            <a href="<%= ResolveUrl("~/Accounts/CashBook.aspx") %>" class="tm-kpi-card d-block text-decoration-none text-dark">
                <i class="bi bi-cash-stack fs-4 text-primary"></i>
                <div class="fw-bold mt-2">Cash Book</div>
                <small class="text-muted">Running cash ledger</small>
            </a>
        </div>
        <div class="col-md-4 col-lg-2">
            <a href="<%= ResolveUrl("~/Accounts/BankBook.aspx") %>" class="tm-kpi-card d-block text-decoration-none text-dark">
                <i class="bi bi-journal-bookmark fs-4 text-info"></i>
                <div class="fw-bold mt-2">Bank Book</div>
                <small class="text-muted">Bank-wise ledger</small>
            </a>
        </div>
        <div class="col-md-4 col-lg-2">
            <a href="<%= ResolveUrl("~/Accounts/DayBook.aspx") %>" class="tm-kpi-card d-block text-decoration-none text-dark">
                <i class="bi bi-calendar-check fs-4 text-dark"></i>
                <div class="fw-bold mt-2">Day Book</div>
                <small class="text-muted">All double-entry JVs</small>
            </a>
        </div>
        <div class="col-md-4 col-lg-2">
            <a href="<%= ResolveUrl("~/Accounts/ProfitLoss.aspx") %>" class="tm-kpi-card d-block text-decoration-none text-dark">
                <i class="bi bi-graph-up-arrow fs-4 text-success"></i>
                <div class="fw-bold mt-2">Profit &amp; Loss</div>
                <small class="text-muted">Income vs expense</small>
            </a>
        </div>
        <div class="col-md-4 col-lg-2">
            <a href="<%= ResolveUrl("~/Customer/CustomerLedger.aspx") %>" class="tm-kpi-card d-block text-decoration-none text-dark">
                <i class="bi bi-people fs-4 text-warning"></i>
                <div class="fw-bold mt-2">Customer Ledger</div>
                <small class="text-muted">Receivable statements</small>
            </a>
        </div>
        <div class="col-md-4 col-lg-2">
            <a href="<%= ResolveUrl("~/Admin/Suppliers.aspx") %>" class="tm-kpi-card d-block text-decoration-none text-dark">
                <i class="bi bi-building fs-4 text-danger"></i>
                <div class="fw-bold mt-2">Payables</div>
                <small class="text-muted">Supplier dues</small>
            </a>
        </div>
    </div>

    <div class="tm-card">
        <div class="tm-card-header">
            <h6 class="mb-0 fw-bold"><i class="bi bi-currency-exchange me-2 text-success"></i>Currency Stock Movement Ledger</h6>
            <div class="d-flex gap-2">
                <asp:DropDownList ID="ddlCurrency" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="ddlCurrency_SelectedIndexChanged" />
                <button type="button" class="btn btn-sm btn-outline-secondary" onclick="window.print()"><i class="bi bi-printer me-1"></i>Print</button>
            </div>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvStockLedger" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="15"
                CssClass="table table-sm table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                OnPageIndexChanging="gvStockLedger_PageIndexChanging" EmptyDataText="No currency stock movement recorded.">
                <Columns>
                    <asp:BoundField DataField="CreatedDate" HeaderText="Date/Time" DataFormatString="{0:dd-MMM-yyyy HH:mm}" />
                    <asp:BoundField DataField="CurrencyCode" HeaderText="Currency" ItemStyle-CssClass="fw-bold" />
                    <asp:BoundField DataField="TransactionType" HeaderText="Type" />
                    <asp:BoundField DataField="QuantityIn" HeaderText="Qty In" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-success" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="QuantityOut" HeaderText="Qty Out" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-danger" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="Rate" HeaderText="Rate (₹)" DataFormatString="{0:N4}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="BalanceAfter" HeaderText="Stock Balance" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="Remarks" HeaderText="Remarks" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

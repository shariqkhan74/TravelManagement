<%@ Page Title="Profit & Loss Statement" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="ProfitLoss.aspx.cs" Inherits="TravelManagement.Accounts.ProfitLossPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Profit &amp; Loss Statement</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="tm-card mb-3 no-print">
        <div class="p-3">
            <div class="row g-2 align-items-end">
                <div class="col-md-3">
                    <label class="form-label small fw-semibold">From Date</label>
                    <asp:TextBox ID="txtFrom" runat="server" CssClass="form-control" TextMode="Date" />
                </div>
                <div class="col-md-3">
                    <label class="form-label small fw-semibold">To Date</label>
                    <asp:TextBox ID="txtTo" runat="server" CssClass="form-control" TextMode="Date" />
                </div>
                <div class="col-md-6 d-flex gap-2">
                    <asp:Button ID="btnLoad" runat="server" Text="Generate P&amp;L" CssClass="btn btn-primary" OnClick="btnLoad_Click" />
                    <button type="button" class="btn btn-outline-secondary" onclick="window.print()"><i class="bi bi-printer me-1"></i>Print Report</button>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-3 mb-4">
        <div class="col-md-4">
            <div class="tm-kpi-card">
                <div class="text-muted small fw-semibold">TOTAL INCOME</div>
                <h4 class="fw-bold text-success mt-1 mb-0 num-tabular">₹ <asp:Literal ID="litIncome" runat="server" Text="0.00" /></h4>
            </div>
        </div>
        <div class="col-md-4">
            <div class="tm-kpi-card">
                <div class="text-muted small fw-semibold">TOTAL EXPENSES &amp; COGS</div>
                <h4 class="fw-bold text-danger mt-1 mb-0 num-tabular">₹ <asp:Literal ID="litExpense" runat="server" Text="0.00" /></h4>
            </div>
        </div>
        <div class="col-md-4">
            <div class="tm-kpi-card">
                <div class="text-muted small fw-semibold">NET PROFIT / (LOSS)</div>
                <h4 class="fw-bold mt-1 mb-0 num-tabular"><asp:Literal ID="litNetProfit" runat="server" Text="₹ 0.00" /></h4>
            </div>
        </div>
    </div>

    <div class="tm-card">
        <div class="tm-card-header"><h6 class="mb-0 fw-bold">Income &amp; Expense Account Breakdown</h6></div>
        <div class="table-responsive">
            <asp:GridView ID="gvPL" runat="server" AutoGenerateColumns="false"
                CssClass="table table-hover tm-table" GridLines="None" EmptyDataText="No income or expense activity in selected period.">
                <Columns>
                    <asp:BoundField DataField="AccountCode" HeaderText="Code" />
                    <asp:BoundField DataField="AccountName" HeaderText="Account Head" ItemStyle-CssClass="fw-semibold" />
                    <asp:TemplateField HeaderText="Category">
                        <ItemTemplate>
                            <span class='badge <%# Eval("AccountType").ToString() == "Income" ? "bg-success-subtle text-success" : "bg-danger-subtle text-danger" %>'>
                                <%# Eval("AccountType") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="NetAmount" HeaderText="Amount (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold" HeaderStyle-CssClass="text-end" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

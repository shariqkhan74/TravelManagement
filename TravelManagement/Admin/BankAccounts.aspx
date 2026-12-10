<%@ Page Title="Bank Accounts" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="BankAccounts.aspx.cs" Inherits="TravelManagement.Admin.BankAccountsPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Bank Accounts Overview</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h6 class="mb-0 fw-bold text-muted">Active Corporate Bank Accounts</h6>
        <div class="d-flex gap-2">
            <a href="<%= ResolveUrl("~/Admin/BankTransactions.aspx") %>" class="btn btn-sm btn-primary">+ New Bank Transaction</a>
            <a href="<%= ResolveUrl("~/Master/BankMaster.aspx") %>" class="btn btn-sm btn-outline-dark">Manage Bank Master</a>
        </div>
    </div>

    <div class="row g-3 mb-4">
        <asp:Repeater ID="rptBanks" runat="server">
            <ItemTemplate>
                <div class="col-md-6 col-xl-4">
                    <div class="tm-kpi-card">
                        <div class="d-flex justify-content-between align-items-start mb-2">
                            <div>
                                <div class="fw-bold fs-6"><%# Eval("BankName") %></div>
                                <small class="text-muted"><%# Eval("BranchName") %> • <%# Eval("AccountType") %></small>
                            </div>
                            <span class="badge bg-primary-subtle text-primary"><%# Eval("IFSCCode") %></span>
                        </div>
                        <div class="small text-muted mb-2">A/C: <code><%# Eval("AccountNumber") %></code></div>
                        <div class="d-flex justify-content-between align-items-end pt-2 border-top">
                            <div>
                                <small class="text-muted d-block">Current Balance</small>
                                <span class="fs-5 fw-bold text-success num-tabular">₹ <%# Eval("CurrentBalance", "{0:N2}") %></span>
                            </div>
                            <a href='<%# ResolveUrl("~/Accounts/BankBook.aspx?bankId=" + Eval("BankId")) %>' class="btn btn-sm btn-outline-primary">View Bank Book</a>
                        </div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>

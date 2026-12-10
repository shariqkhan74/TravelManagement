<%@ Page Title="Customer Directory" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="CustomerList.aspx.cs" Inherits="TravelManagement.Customer.CustomerListPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Customer Directory</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="tm-card">
        <div class="tm-card-header">
            <h6 class="mb-0 fw-bold">All Customers &amp; Outstanding Balances</h6>
            <div class="d-flex gap-2">
                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Search name, phone, code..." />
                <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" OnClick="btnSearch_Click" />
                <a href="<%= ResolveUrl("~/Admin/Customers.aspx") %>" class="btn btn-sm btn-primary text-nowrap">+ Manage</a>
            </div>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvList" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="15"
                CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                OnPageIndexChanging="gvList_PageIndexChanging" EmptyDataText="No customers found.">
                <Columns>
                    <asp:BoundField DataField="CustomerCode" HeaderText="Code" ItemStyle-CssClass="fw-semibold" />
                    <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                    <asp:BoundField DataField="Phone" HeaderText="Phone" />
                    <asp:BoundField DataField="Email" HeaderText="Email" />
                    <asp:BoundField DataField="PassportNumber" HeaderText="Passport #" />
                    <asp:BoundField DataField="CurrentBalance" HeaderText="Balance (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold" HeaderStyle-CssClass="text-end" />
                    <asp:TemplateField HeaderText="Ledger / Receipt">
                        <ItemTemplate>
                            <a href='<%# ResolveUrl("~/Customer/CustomerLedger.aspx?id=" + Eval("CustomerId")) %>' class="btn btn-sm btn-outline-dark me-1">Ledger</a>
                            <a href='<%# ResolveUrl("~/Accounts/Receipt.aspx?custId=" + Eval("CustomerId")) %>' class="btn btn-sm btn-outline-success">Receive</a>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Manage Suppliers" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Suppliers.aspx.cs" Inherits="TravelManagement.Admin.SuppliersPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Supplier Management</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="tm-card mb-3">
        <div class="tm-card-header">
            <h6 class="mb-0 fw-bold">Suppliers &amp; Payable Balances</h6>
            <div class="d-flex gap-2">
                <asp:DropDownList ID="ddlTypeFilter" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="btnSearch_Click">
                    <asp:ListItem Text="All Types" Value="" />
                    <asp:ListItem Text="Airline" Value="Airline" />
                    <asp:ListItem Text="Railway" Value="Railway" />
                    <asp:ListItem Text="BusOperator" Value="BusOperator" />
                    <asp:ListItem Text="TourOperator" Value="TourOperator" />
                    <asp:ListItem Text="ForexDealer" Value="ForexDealer" />
                    <asp:ListItem Text="General" Value="General" />
                </asp:DropDownList>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Search supplier..." />
                <asp:Button ID="btnSearch" runat="server" Text="Filter" CssClass="btn btn-sm btn-outline-primary" OnClick="btnSearch_Click" />
                <a href="<%= ResolveUrl("~/Master/SupplierMaster.aspx") %>" class="btn btn-sm btn-primary text-nowrap">+ Add Supplier</a>
            </div>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvSuppliers" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="12"
                CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                OnPageIndexChanging="gvSuppliers_PageIndexChanging" EmptyDataText="No suppliers found.">
                <Columns>
                    <asp:BoundField DataField="SupplierCode" HeaderText="Code" ItemStyle-CssClass="fw-semibold" />
                    <asp:BoundField DataField="SupplierName" HeaderText="Supplier Name" />
                    <asp:BoundField DataField="SupplierType" HeaderText="Type" />
                    <asp:BoundField DataField="ContactPerson" HeaderText="Contact" />
                    <asp:BoundField DataField="Phone" HeaderText="Phone" />
                    <asp:BoundField DataField="CurrentBalance" HeaderText="Payable Balance (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold text-danger" HeaderStyle-CssClass="text-end" />
                    <asp:TemplateField HeaderText="Action">
                        <ItemTemplate>
                            <a href='<%# ResolveUrl("~/Accounts/Payment.aspx?supId=" + Eval("SupplierId")) %>' class="btn btn-sm btn-outline-success">Pay Supplier</a>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

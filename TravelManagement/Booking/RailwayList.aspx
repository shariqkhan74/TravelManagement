<%@ Page Title="Railway Bookings Register" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="RailwayList.aspx.cs" Inherits="TravelManagement.Booking.RailwayListPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Railway Bookings Register</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="tm-card mb-3">
        <div class="tm-card-header flex-wrap">
            <h6 class="mb-0 fw-bold"><i class="bi bi-train-front me-2 text-primary"></i>Railway Ticket Register</h6>
            <div class="d-flex flex-wrap gap-2">
                <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Ref, PNR, Customer..." />
                <asp:TextBox ID="txtFrom" runat="server" CssClass="form-control form-control-sm" TextMode="Date" />
                <asp:TextBox ID="txtTo" runat="server" CssClass="form-control form-control-sm" TextMode="Date" />
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select form-select-sm">
                    <asp:ListItem Text="All Status" Value="" />
                    <asp:ListItem Text="Confirmed" Value="Confirmed" />
                    <asp:ListItem Text="Cancelled" Value="Cancelled" />
                </asp:DropDownList>
                <asp:Button ID="btnFilter" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" OnClick="btnFilter_Click" />
                <a href="<%= ResolveUrl("~/Admin/RailwayBooking.aspx") %>" class="btn btn-sm btn-primary text-nowrap">+ New Railway</a>
            </div>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvList" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="12"
                CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                OnPageIndexChanging="gvList_PageIndexChanging" EmptyDataText="No railway bookings found.">
                <Columns>
                    <asp:BoundField DataField="BookingRef" HeaderText="Ref #" ItemStyle-CssClass="fw-semibold" />
                    <asp:BoundField DataField="BookingDate" HeaderText="Booked On" DataFormatString="{0:dd-MMM-yyyy}" />
                    <asp:BoundField DataField="CustomerName" HeaderText="Customer" />
                    <asp:BoundField DataField="ReferenceDetail" HeaderText="PNR" ItemStyle-CssClass="fw-semibold text-primary" />
                    <asp:BoundField DataField="RouteOrDestination" HeaderText="Route" />
                    <asp:BoundField DataField="TravelDate" HeaderText="Journey Date" DataFormatString="{0:dd-MMM-yyyy}" />
                    <asp:BoundField DataField="TotalAmount" HeaderText="Total (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-semibold" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="BalanceAmount" HeaderText="Due (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-danger" HeaderStyle-CssClass="text-end" />
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <span class='badge <%# Eval("BookingStatus").ToString() == "Confirmed" ? "bg-success-subtle text-success" : "bg-danger-subtle text-danger" %>'>
                                <%# Eval("BookingStatus") %>
                            </span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Actions">
                        <ItemTemplate>
                            <a href='<%# ResolveUrl("~/Booking/BookingDetails.aspx?id=" + Eval("BookingId")) %>' class="btn btn-sm btn-outline-dark me-1">View</a>
                            <a href='<%# ResolveUrl("~/Booking/BookingInvoice.aspx?id=" + Eval("BookingId")) %>' class="btn btn-sm btn-outline-primary" target="_blank">Invoice</a>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

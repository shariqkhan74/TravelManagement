<%@ Page Title="Day Book" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="DayBook.aspx.cs" Inherits="TravelManagement.Accounts.DayBookPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Double-Entry Day Book</asp:Content>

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
                <div class="col-md-3">
                    <label class="form-label small fw-semibold">Module Filter</label>
                    <asp:DropDownList ID="ddlType" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Journal Vouchers" Value="" />
                        <asp:ListItem Text="Travel Bookings" Value="BOOKING" />
                        <asp:ListItem Text="Money Exchange" Value="EXCHANGE" />
                        <asp:ListItem Text="POS Card Swipes" Value="CARDSWIPE" />
                        <asp:ListItem Text="Bank Transactions" Value="BANKTXN" />
                        <asp:ListItem Text="Expenses" Value="EXPENSE" />
                        <asp:ListItem Text="Customer Receipts" Value="RECEIPT" />
                        <asp:ListItem Text="Supplier Payments" Value="PAYMENT" />
                    </asp:DropDownList>
                </div>
                <div class="col-md-3 d-flex gap-2">
                    <asp:Button ID="btnLoad" runat="server" Text="Show Day Book" CssClass="btn btn-primary" OnClick="btnLoad_Click" />
                    <button type="button" class="btn btn-outline-secondary" onclick="window.print()"><i class="bi bi-printer"></i></button>
                </div>
            </div>
        </div>
    </div>

    <div class="tm-card">
        <div class="tm-card-header">
            <h6 class="mb-0 fw-bold">Journal Ledger Lines</h6>
            <div class="small num-tabular">
                Total Dr: <strong class="text-primary">₹ <asp:Literal ID="litTotDr" runat="server" Text="0.00" /></strong> |
                Total Cr: <strong class="text-success">₹ <asp:Literal ID="litTotCr" runat="server" Text="0.00" /></strong>
            </div>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvDayBook" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="25"
                CssClass="table table-sm table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                OnPageIndexChanging="gvDayBook_PageIndexChanging" EmptyDataText="No journal entries found.">
                <Columns>
                    <asp:BoundField DataField="JournalDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
                    <asp:BoundField DataField="VoucherNo" HeaderText="Voucher #" ItemStyle-CssClass="fw-semibold" />
                    <asp:BoundField DataField="ReferenceType" HeaderText="Module" />
                    <asp:BoundField DataField="AccountCode" HeaderText="A/C" />
                    <asp:BoundField DataField="AccountName" HeaderText="Ledger Account" ItemStyle-CssClass="fw-semibold" />
                    <asp:BoundField DataField="LineNarration" HeaderText="Narration" />
                    <asp:BoundField DataField="DebitAmount" HeaderText="Debit (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="CreditAmount" HeaderText="Credit (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

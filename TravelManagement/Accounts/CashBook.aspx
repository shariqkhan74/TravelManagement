<%@ Page Title="Cash Book" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="CashBook.aspx.cs" Inherits="TravelManagement.Accounts.CashBookPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Cash Book</asp:Content>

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
                    <asp:Button ID="btnLoad" runat="server" Text="Generate Cash Book" CssClass="btn btn-primary" OnClick="btnLoad_Click" />
                    <button type="button" class="btn btn-outline-secondary" onclick="window.print()"><i class="bi bi-printer me-1"></i>Print</button>
                </div>
            </div>
        </div>
    </div>

    <div class="tm-card">
        <div class="tm-card-header">
            <h6 class="mb-0 fw-bold">Cash in Hand Ledger</h6>
            <div class="d-flex gap-4 small num-tabular">
                <span>Opening: <strong>₹ <asp:Literal ID="litOpening" runat="server" Text="0.00" /></strong></span>
                <span>Closing: <strong class="text-primary">₹ <asp:Literal ID="litClosing" runat="server" Text="0.00" /></strong></span>
            </div>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvCashBook" runat="server" AutoGenerateColumns="false"
                CssClass="table table-hover tm-table" GridLines="None" EmptyDataText="No cash transactions in selected date range.">
                <Columns>
                    <asp:BoundField DataField="JournalDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
                    <asp:BoundField DataField="VoucherNo" HeaderText="Voucher #" ItemStyle-CssClass="fw-semibold" />
                    <asp:BoundField DataField="ReferenceType" HeaderText="Module" />
                    <asp:BoundField DataField="LineNarration" HeaderText="Particulars" />
                    <asp:BoundField DataField="DebitAmount" HeaderText="Cash In (Dr ₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-success" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="CreditAmount" HeaderText="Cash Out (Cr ₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-danger" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="RunningBalance" HeaderText="Balance (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold" HeaderStyle-CssClass="text-end" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

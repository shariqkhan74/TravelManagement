<%@ Page Title="Customer Ledger" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="CustomerLedger.aspx.cs" Inherits="TravelManagement.Customer.CustomerLedgerPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Customer Ledger Statement</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="tm-card mb-3 no-print">
        <div class="p-3">
            <div class="row g-2 align-items-end">
                <div class="col-md-4">
                    <label class="form-label small fw-semibold">Select Customer</label>
                    <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" />
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-semibold">From Date</label>
                    <asp:TextBox ID="txtFrom" runat="server" CssClass="form-control" TextMode="Date" />
                </div>
                <div class="col-md-2">
                    <label class="form-label small fw-semibold">To Date</label>
                    <asp:TextBox ID="txtTo" runat="server" CssClass="form-control" TextMode="Date" />
                </div>
                <div class="col-md-4 d-flex gap-2">
                    <asp:Button ID="btnLoad" runat="server" Text="View Statement" CssClass="btn btn-primary" OnClick="btnLoad_Click" />
                    <button type="button" class="btn btn-outline-secondary" onclick="window.print()"><i class="bi bi-printer me-1"></i>Print</button>
                </div>
            </div>
        </div>
    </div>

    <div class="tm-card">
        <div class="tm-card-header">
            <div>
                <h6 class="mb-0 fw-bold"><asp:Literal ID="litCustomerTitle" runat="server" Text="Select a customer to view ledger" /></h6>
                <small class="text-muted"><asp:Literal ID="litCustomerInfo" runat="server" /></small>
            </div>
            <div class="text-end">
                <small class="text-muted d-block">Current Outstanding</small>
                <span class="fs-5 fw-bold text-primary num-tabular">₹ <asp:Literal ID="litBalance" runat="server" Text="0.00" /></span>
            </div>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvLedger" runat="server" AutoGenerateColumns="false"
                CssClass="table table-hover tm-table" GridLines="None" EmptyDataText="No ledger entries in the selected period.">
                <Columns>
                    <asp:BoundField DataField="JournalDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
                    <asp:BoundField DataField="VoucherNo" HeaderText="Voucher #" ItemStyle-CssClass="fw-semibold" />
                    <asp:BoundField DataField="ReferenceType" HeaderText="Type" />
                    <asp:BoundField DataField="Narration" HeaderText="Particulars" />
                    <asp:BoundField DataField="DebitAmount" HeaderText="Debit (Billed ₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="CreditAmount" HeaderText="Credit (Paid ₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-success" HeaderStyle-CssClass="text-end" />
                    <asp:BoundField DataField="RunningBalance" HeaderText="Balance (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold" HeaderStyle-CssClass="text-end" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>

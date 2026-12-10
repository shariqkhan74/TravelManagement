<%@ Page Title="Bank Transactions" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="BankTransactions.aspx.cs" Inherits="TravelManagement.Admin.BankTransactionsPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Bank Transactions (Deposit / Withdrawal / Transfer)</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-arrow-left-right me-2 text-primary"></i>Post Bank Entry</h6></div>
                <div class="p-3">
                    <asp:UpdatePanel ID="upBankTxn" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="mb-2">
                                <label class="form-label small fw-semibold">Transaction Type</label>
                                <asp:DropDownList ID="ddlType" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlType_SelectedIndexChanged">
                                    <asp:ListItem Text="Cash Deposit into Bank" Value="DEPOSIT" />
                                    <asp:ListItem Text="Cash Withdrawal from Bank" Value="WITHDRAWAL" />
                                    <asp:ListItem Text="Bank-to-Bank Transfer" Value="TRANSFER" />
                                    <asp:ListItem Text="Bank Interest Credited" Value="INTEREST" />
                                    <asp:ListItem Text="Bank Charges Debited" Value="CHARGE" />
                                </asp:DropDownList>
                            </div>
                            <div class="mb-2">
                                <label class="form-label small fw-semibold">Primary / Source Bank *</label>
                                <asp:DropDownList ID="ddlBank" runat="server" CssClass="form-select" />
                            </div>
                            <asp:Panel ID="pnlToBank" runat="server" Visible="false" CssClass="mb-2">
                                <label class="form-label small fw-semibold">Destination Bank *</label>
                                <asp:DropDownList ID="ddlToBank" runat="server" CssClass="form-select" />
                            </asp:Panel>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Amount (₹) *</label>
                            <asp:TextBox ID="txtAmount" runat="server" CssClass="form-control" TextMode="Number" step="0.01" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtAmount" ValidationGroup="BT" ErrorMessage="Amount required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Date</label>
                            <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Cheque / UTR / Ref #</label>
                        <asp:TextBox ID="txtRef" runat="server" CssClass="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Description</label>
                        <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" />
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Post Bank Transaction" CssClass="btn btn-primary w-100 fw-semibold" ValidationGroup="BT" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">Bank Transaction Register</h6>
                    <div class="d-flex gap-2">
                        <asp:DropDownList ID="ddlFilterBank" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_Changed" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvTxns" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvTxns_PageIndexChanging" EmptyDataText="No bank transactions yet.">
                        <Columns>
                            <asp:BoundField DataField="TxnRefNo" HeaderText="Ref #" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="TxnDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
                            <asp:BoundField DataField="TxnType" HeaderText="Type" />
                            <asp:BoundField DataField="BankName" HeaderText="Bank" />
                            <asp:BoundField DataField="ToBankName" HeaderText="To Bank" />
                            <asp:BoundField DataField="Amount" HeaderText="Amount (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="ChequeOrUTR" HeaderText="UTR / Cheque" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

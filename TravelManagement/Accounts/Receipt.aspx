<%@ Page Title="Customer Receipts" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Receipt.aspx.cs" Inherits="TravelManagement.Accounts.ReceiptPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Customer Receipts</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-box-arrow-in-down me-2 text-success"></i>Receive From Customer</h6></div>
                <div class="p-3">
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Customer *</label>
                        <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlCustomer_SelectedIndexChanged" />
                        <small class="text-muted">Outstanding Due: <strong class="text-danger">₹ <asp:Literal ID="litCustDue" runat="server" Text="0.00" /></strong></small>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Amount (₹) *</label>
                            <asp:TextBox ID="txtAmount" runat="server" CssClass="form-control" TextMode="Number" step="0.01" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtAmount" ValidationGroup="Rec" ErrorMessage="Amount required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Receipt Date</label>
                            <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                    </div>
                    <asp:UpdatePanel ID="upPay" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Mode</label>
                                    <asp:DropDownList ID="ddlPayMode" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlPayMode_SelectedIndexChanged">
                                        <asp:ListItem Text="Cash" Value="Cash" />
                                        <asp:ListItem Text="Bank" Value="Bank" />
                                    </asp:DropDownList>
                                </div>
                                <div class="col-6" runat="server" id="divBank" visible="false">
                                    <label class="form-label small fw-semibold">Bank Account</label>
                                    <asp:DropDownList ID="ddlBank" runat="server" CssClass="form-select" />
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Cheque / UTR / Ref #</label>
                        <asp:TextBox ID="txtRef" runat="server" CssClass="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Narration</label>
                        <asp:TextBox ID="txtNarration" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" />
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Save Receipt Voucher" CssClass="btn btn-success w-100 fw-semibold" ValidationGroup="Rec" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">Customer Receipt Register</h6>
                    <div class="d-flex gap-2">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Voucher #, Customer..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvList" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvList_PageIndexChanging" EmptyDataText="No customer receipts yet.">
                        <Columns>
                            <asp:BoundField DataField="VoucherNo" HeaderText="Voucher #" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="VoucherDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
                            <asp:BoundField DataField="PartyName" HeaderText="Customer" />
                            <asp:BoundField DataField="PaymentMode" HeaderText="Mode" />
                            <asp:BoundField DataField="BankName" HeaderText="Bank" />
                            <asp:BoundField DataField="Amount" HeaderText="Received (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold text-success" HeaderStyle-CssClass="text-end" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

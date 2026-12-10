<%@ Page Title="Supplier Payments" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Payment.aspx.cs" Inherits="TravelManagement.Accounts.PaymentPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Supplier Payments</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-box-arrow-up me-2 text-danger"></i>Pay Supplier</h6></div>
                <div class="p-3">
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Supplier *</label>
                        <asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlSupplier_SelectedIndexChanged" />
                        <small class="text-muted">Payable Balance: <strong class="text-danger">₹ <asp:Literal ID="litSupDue" runat="server" Text="0.00" /></strong></small>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Amount (₹) *</label>
                            <asp:TextBox ID="txtAmount" runat="server" CssClass="form-control" TextMode="Number" step="0.01" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtAmount" ValidationGroup="Pay" ErrorMessage="Amount required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Payment Date</label>
                            <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                    </div>
                    <asp:UpdatePanel ID="upPay" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Mode</label>
                                    <asp:DropDownList ID="ddlPayMode" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlPayMode_SelectedIndexChanged">
                                        <asp:ListItem Text="Bank" Value="Bank" />
                                        <asp:ListItem Text="Cash" Value="Cash" />
                                    </asp:DropDownList>
                                </div>
                                <div class="col-6" runat="server" id="divBank" visible="true">
                                    <label class="form-label small fw-semibold">Bank Account</label>
                                    <asp:DropDownList ID="ddlBank" runat="server" CssClass="form-select" />
                                </div>
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">UTR / Cheque #</label>
                        <asp:TextBox ID="txtRef" runat="server" CssClass="form-control" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Narration</label>
                        <asp:TextBox ID="txtNarration" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" />
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Post Supplier Payment" CssClass="btn btn-primary w-100 fw-semibold" ValidationGroup="Pay" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">Supplier Payment Register</h6>
                    <div class="d-flex gap-2">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Voucher #, Supplier..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvList" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvList_PageIndexChanging" EmptyDataText="No supplier payments yet.">
                        <Columns>
                            <asp:BoundField DataField="VoucherNo" HeaderText="Voucher #" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="VoucherDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
                            <asp:BoundField DataField="PartyName" HeaderText="Supplier" />
                            <asp:BoundField DataField="PaymentMode" HeaderText="Mode" />
                            <asp:BoundField DataField="BankName" HeaderText="Bank" />
                            <asp:BoundField DataField="Amount" HeaderText="Paid (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold text-danger" HeaderStyle-CssClass="text-end" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

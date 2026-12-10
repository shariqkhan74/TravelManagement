<%@ Page Title="Card Swipe / POS" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="CardSwipe.aspx.cs" Inherits="TravelManagement.Admin.CardSwipePage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Card Swipe / POS Transactions</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="alert alert-info small py-2 mb-3">
        <i class="bi bi-shield-lock-fill me-2"></i><strong>PCI-DSS Security Notice:</strong> Only record the last 4 card digits, network, and POS terminal RRN. Never enter full card numbers, CVV, PIN, or expiry dates.
    </div>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-credit-card-2-front me-2 text-primary"></i>Record POS Swipe</h6></div>
                <div class="p-3">
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Customer (Optional - settles balance)</label>
                        <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Card Holder Name *</label>
                        <asp:TextBox ID="txtHolder" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHolder" ValidationGroup="POS" ErrorMessage="Card holder name required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-4">
                            <label class="form-label small fw-semibold">Last 4 Digits *</label>
                            <asp:TextBox ID="txtLast4" runat="server" CssClass="form-control" MaxLength="4" placeholder="1234" />
                            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtLast4" ValidationGroup="POS" ValidationExpression="^\d{4}$" ErrorMessage="4 digits only." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-4">
                            <label class="form-label small fw-semibold">Network</label>
                            <asp:DropDownList ID="ddlNetwork" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Visa" Value="Visa" />
                                <asp:ListItem Text="Mastercard" Value="Mastercard" />
                                <asp:ListItem Text="RuPay" Value="RuPay" />
                                <asp:ListItem Text="Amex" Value="Amex" />
                            </asp:DropDownList>
                        </div>
                        <div class="col-4">
                            <label class="form-label small fw-semibold">Card Type</label>
                            <asp:DropDownList ID="ddlCardType" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Credit" Value="Credit" />
                                <asp:ListItem Text="Debit" Value="Debit" />
                            </asp:DropDownList>
                        </div>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Swipe Amount (₹) *</label>
                            <asp:TextBox ID="txtAmount" runat="server" CssClass="form-control pos-calc" TextMode="Number" step="0.01" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtAmount" ValidationGroup="POS" ErrorMessage="Amount required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">MDR Fee (%)</label>
                            <asp:TextBox ID="txtMDR" runat="server" CssClass="form-control pos-calc" TextMode="Number" step="0.01" Text="1.80" />
                        </div>
                    </div>
                    <div class="p-2 px-3 bg-light rounded-3 border mb-2 small d-flex justify-content-between num-tabular">
                        <span>Net Bank Settlement:</span>
                        <strong class="text-success">₹ <span id="lblNetSettle">0.00</span></strong>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Settlement Bank *</label>
                        <asp:DropDownList ID="ddlBank" runat="server" CssClass="form-select" />
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Terminal RRN / Auth *</label>
                            <asp:TextBox ID="txtRRN" runat="server" CssClass="form-control" placeholder="RRN987654" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtRRN" ValidationGroup="POS" ErrorMessage="RRN required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Swipe Date</label>
                            <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date" />
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Remarks</label>
                        <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control" />
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Post Card Swipe" CssClass="btn btn-primary w-100 fw-semibold" ValidationGroup="POS" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">POS Card Swipe Register</h6>
                    <div class="d-flex gap-2">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="RRN, Card Holder, Last 4..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvSwipes" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvSwipes_PageIndexChanging" EmptyDataText="No POS swipe records.">
                        <Columns>
                            <asp:BoundField DataField="TransactionNo" HeaderText="Txn #" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="SwipeDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
                            <asp:BoundField DataField="CardHolderName" HeaderText="Card Holder" />
                            <asp:TemplateField HeaderText="Card">
                                <ItemTemplate>
                                    <span><%# Eval("CardNetwork") %> •••• <%# Eval("CardLast4") %></span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="SwipeAmount" HeaderText="Swiped (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="MDRCharge" HeaderText="MDR (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-danger" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="NetAmount" HeaderText="Net Bank (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold text-success" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="BankName" HeaderText="Bank" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="ctScripts" ContentPlaceHolderID="ScriptsContent" runat="server">
<script>
    $(function () {
        function updateNet() {
            var amt = parseFloat($('#<%= txtAmount.ClientID %>').val()) || 0;
            var mdr = parseFloat($('#<%= txtMDR.ClientID %>').val()) || 0;
            var net = amt - (amt * (mdr / 100));
            $('#lblNetSettle').text(Math.max(0, net).toFixed(2));
        }
        $('.pos-calc').on('input', updateNet);
    });
</script>
</asp:Content>

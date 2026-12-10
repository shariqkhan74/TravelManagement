<%@ Page Title="Money Exchange & Stock" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="MoneyExchange.aspx.cs" Inherits="TravelManagement.Admin.MoneyExchangePage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Money Exchange (Buy/Sell) &amp; Currency Stock</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false" CssClass="no-print">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <!-- Printable Forex Receipt Panel -->
    <asp:Panel ID="pnlReceiptView" runat="server" Visible="false" CssClass="tm-card p-4 mb-4 bg-white">
        <div class="d-flex justify-content-between align-items-center border-bottom pb-3 mb-3">
            <div>
                <h5 class="fw-bold text-success mb-0">FOREIGN EXCHANGE RECEIPT</h5>
                <small class="text-muted"><asp:Literal ID="litRcpCompany" runat="server" /></small>
            </div>
            <div class="text-end">
                <div class="fw-bold">Receipt #: <asp:Literal ID="litRcpNo" runat="server" /></div>
                <div class="small text-muted">Date: <asp:Literal ID="litRcpDate" runat="server" /></div>
            </div>
        </div>
        <div class="row g-3 mb-3">
            <div class="col-md-6">
                <div class="small text-muted">Customer Name</div>
                <div class="fw-bold"><asp:Literal ID="litRcpCust" runat="server" /></div>
                <div class="small">Phone: <asp:Literal ID="litRcpPhone" runat="server" /> | ID/Passport: <asp:Literal ID="litRcpIdNo" runat="server" /></div>
            </div>
            <div class="col-md-6 text-md-end">
                <div class="small text-muted">Transaction Type</div>
                <div class="fw-bold fs-5"><asp:Literal ID="litRcpType" runat="server" /></div>
                <div class="small">Settlement: <asp:Literal ID="litRcpPayMode" runat="server" /></div>
            </div>
        </div>
        <table class="table table-bordered num-tabular mb-3">
            <thead class="table-light">
                <tr>
                    <th>Currency</th>
                    <th class="text-end">Foreign Amount</th>
                    <th class="text-end">Applied Rate (₹)</th>
                    <th class="text-end">Total INR (₹)</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td class="fw-bold"><asp:Literal ID="litRcpCurrency" runat="server" /></td>
                    <td class="text-end"><asp:Literal ID="litRcpForeignAmt" runat="server" /></td>
                    <td class="text-end"><asp:Literal ID="litRcpRate" runat="server" /></td>
                    <td class="text-end fw-bold"><asp:Literal ID="litRcpLocalAmt" runat="server" /></td>
                </tr>
            </tbody>
        </table>
        <div class="d-flex justify-content-between align-items-center pt-2">
            <small class="text-muted">Authorized Forex Counter Receipt</small>
            <div class="no-print d-flex gap-2">
                <button type="button" class="btn btn-success btn-sm" onclick="window.print()"><i class="bi bi-printer me-1"></i>Print Receipt</button>
                <asp:Button ID="btnCloseReceipt" runat="server" Text="Close Receipt" CssClass="btn btn-outline-secondary btn-sm" CausesValidation="false" OnClick="btnCloseReceipt_Click" />
            </div>
        </div>
    </asp:Panel>

    <div class="row g-3 mb-4 no-print">
        <!-- Buy/Sell Form -->
        <div class="col-lg-5">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-currency-exchange me-2 text-success"></i>Currency Exchange Desk</h6></div>
                <div class="p-3">
                    <asp:UpdatePanel ID="upForex" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Transaction Type</label>
                                    <asp:DropDownList ID="ddlExType" runat="server" CssClass="form-select fw-semibold" AutoPostBack="true" OnSelectedIndexChanged="ddlCurrencyOrType_Changed">
                                        <asp:ListItem Text="BUY Foreign Currency" Value="BUY" />
                                        <asp:ListItem Text="SELL Foreign Currency" Value="SELL" />
                                    </asp:DropDownList>
                                </div>
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Currency *</label>
                                    <asp:DropDownList ID="ddlCurrency" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlCurrencyOrType_Changed" />
                                </div>
                            </div>

                            <div class="alert alert-light border py-2 px-3 small mb-2 d-flex justify-content-between">
                                <span>Available Stock: <strong class="text-primary"><asp:Literal ID="litStockAvail" runat="server" Text="0.00" /></strong></span>
                                <span>Std Rate: <strong>₹ <asp:Literal ID="litStdRate" runat="server" Text="0.0000" /></strong></span>
                            </div>

                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Foreign Amount *</label>
                                    <asp:TextBox ID="txtForeignAmt" runat="server" CssClass="form-control fx-calc" TextMode="Number" step="0.01" placeholder="1000" />
                                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtForeignAmt" ValidationGroup="FX" ErrorMessage="Amount required." CssClass="text-danger small" Display="Dynamic" />
                                </div>
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Exchange Rate (₹) *</label>
                                    <asp:TextBox ID="txtRate" runat="server" CssClass="form-control fx-calc" TextMode="Number" step="0.0001" />
                                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtRate" ValidationGroup="FX" ErrorMessage="Rate required." CssClass="text-danger small" Display="Dynamic" />
                                </div>
                            </div>

                            <div class="p-2 px-3 bg-success-subtle rounded-3 mb-2 d-flex justify-content-between align-items-center">
                                <span class="small fw-semibold">INR Equivalent</span>
                                <span class="fs-5 fw-bold text-success num-tabular">₹ <span id="lblLocalTotal">0.00</span></span>
                            </div>

                            <div class="mb-2">
                                <label class="form-label small fw-semibold">Link Existing Customer (Optional)</label>
                                <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlCustomer_SelectedIndexChanged" />
                            </div>
                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Customer Name *</label>
                                    <asp:TextBox ID="txtCustName" runat="server" CssClass="form-control" />
                                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtCustName" ValidationGroup="FX" ErrorMessage="Name required." CssClass="text-danger small" Display="Dynamic" />
                                </div>
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Phone</label>
                                    <asp:TextBox ID="txtCustPhone" runat="server" CssClass="form-control" />
                                </div>
                            </div>
                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Passport / KYC ID</label>
                                    <asp:TextBox ID="txtIdNo" runat="server" CssClass="form-control text-uppercase" />
                                </div>
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Exchange Date</label>
                                    <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date" />
                                </div>
                            </div>
                            <div class="row g-2 mb-2">
                                <div class="col-6">
                                    <label class="form-label small fw-semibold">Settlement Mode</label>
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
                            <div class="mb-3">
                                <label class="form-label small fw-semibold">Remarks</label>
                                <asp:TextBox ID="txtRemarks" runat="server" CssClass="form-control" />
                            </div>
                        </ContentTemplate>
                    </asp:UpdatePanel>

                    <asp:Button ID="btnSave" runat="server" Text="Execute Money Exchange" CssClass="btn btn-success w-100 py-2 fw-semibold" ValidationGroup="FX" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>

        <!-- Currency Stock Table -->
        <div class="col-lg-7">
            <div class="tm-card mb-3">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-safe2 me-2 text-primary"></i>Live Currency-Wise Stock</h6></div>
                <div class="table-responsive">
                    <asp:GridView ID="gvStock" runat="server" AutoGenerateColumns="false"
                        CssClass="table table-sm table-hover tm-table" GridLines="None">
                        <Columns>
                            <asp:BoundField DataField="CurrencyCode" HeaderText="Code" ItemStyle-CssClass="fw-bold" />
                            <asp:BoundField DataField="CurrencyName" HeaderText="Currency" />
                            <asp:BoundField DataField="AvailableQty" HeaderText="Available Qty" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold text-primary" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="AvgCostRate" HeaderText="Weighted Avg Cost" DataFormatString="{0:N4}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="StockValuationINR" HeaderText="Stock Value (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-semibold" HeaderStyle-CssClass="text-end" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>

            <!-- Exchange History -->
            <div class="tm-card">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">Exchange Transactions</h6>
                    <div class="d-flex gap-2">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Receipt #, customer..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvExchanges" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="8"
                        CssClass="table table-sm table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvExchanges_PageIndexChanging" OnRowCommand="gvExchanges_RowCommand"
                        EmptyDataText="No exchange transactions yet.">
                        <Columns>
                            <asp:BoundField DataField="ReceiptNo" HeaderText="Receipt #" ItemStyle-CssClass="fw-semibold" />
                            <asp:TemplateField HeaderText="Type">
                                <ItemTemplate>
                                    <span class='badge <%# Eval("ExchangeType").ToString() == "BUY" ? "bg-primary-subtle text-primary" : "bg-success-subtle text-success" %>'>
                                        <%# Eval("ExchangeType") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="CustomerName" HeaderText="Customer" />
                            <asp:BoundField DataField="CurrencyCode" HeaderText="Curr" ItemStyle-CssClass="fw-bold" />
                            <asp:BoundField DataField="ForeignAmount" HeaderText="Foreign" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="LocalAmount" HeaderText="INR (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-semibold" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="ProfitAmount" HeaderText="Margin (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular text-success" HeaderStyle-CssClass="text-end" />
                            <asp:TemplateField HeaderText="Receipt">
                                <ItemTemplate>
                                    <asp:LinkButton runat="server" CommandName="PrintReceipt" CommandArgument='<%# Eval("ExchangeId") %>'
                                        CssClass="btn btn-sm btn-outline-secondary py-0" CausesValidation="false">Print</asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="ctScripts" ContentPlaceHolderID="ScriptsContent" runat="server">
<script>
    function bindFxCalc() {
        function updateLocal() {
            var amt = parseFloat($('#<%= txtForeignAmt.ClientID %>').val()) || 0;
            var rate = parseFloat($('#<%= txtRate.ClientID %>').val()) || 0;
            $('#lblLocalTotal').text((amt * rate).toFixed(2));
        }
        $('.fx-calc').off('input').on('input', updateLocal);
        updateLocal();
    }
    $(bindFxCalc);
    Sys.WebForms.PageRequestManager.getInstance().add_endRequest(bindFxCalc);
</script>
</asp:Content>

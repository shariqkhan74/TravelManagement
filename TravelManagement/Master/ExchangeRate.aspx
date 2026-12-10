<%@ Page Title="Exchange Rates" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="ExchangeRate.aspx.cs" Inherits="TravelManagement.Master.ExchangeRatePage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Currency Exchange Rates</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold">Set Daily Exchange Rate</h6></div>
                <div class="p-3">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Foreign Currency</label>
                        <asp:DropDownList ID="ddlCurrency" runat="server" CssClass="form-select" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Buy Rate (Agency Buys @ ₹)</label>
                        <asp:TextBox ID="txtBuyRate" runat="server" CssClass="form-control" TextMode="Number" step="0.0001" placeholder="83.2000" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtBuyRate" ValidationGroup="Rate" ErrorMessage="Buy rate required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Sell Rate (Agency Sells @ ₹)</label>
                        <asp:TextBox ID="txtSellRate" runat="server" CssClass="form-control" TextMode="Number" step="0.0001" placeholder="84.5000" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSellRate" ValidationGroup="Rate" ErrorMessage="Sell rate required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Effective Date</label>
                        <asp:TextBox ID="txtEffectiveDate" runat="server" CssClass="form-control" TextMode="Date" />
                    </div>
                    <asp:Button ID="btnSave" runat="server" Text="Publish Rate" CssClass="btn btn-primary w-100" ValidationGroup="Rate" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">Rate History</h6>
                    <div class="d-flex gap-2">
                        <asp:DropDownList ID="ddlFilterCurrency" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="ddlFilterCurrency_SelectedIndexChanged" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvRates" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvRates_PageIndexChanging">
                        <Columns>
                            <asp:BoundField DataField="CurrencyCode" HeaderText="Code" ItemStyle-CssClass="fw-bold" />
                            <asp:BoundField DataField="CurrencyName" HeaderText="Currency" />
                            <asp:BoundField DataField="BuyRate" HeaderText="Buy Rate (₹)" DataFormatString="{0:N4}" ItemStyle-CssClass="text-end num-tabular text-primary" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="SellRate" HeaderText="Sell Rate (₹)" DataFormatString="{0:N4}" ItemStyle-CssClass="text-end num-tabular text-success" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="EffectiveDate" HeaderText="Effective Date" DataFormatString="{0:dd-MMM-yyyy}" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <span class='badge <%# Convert.ToBoolean(Eval("IsActive")) ? "bg-success-subtle text-success" : "bg-light text-muted border" %>'>
                                        <%# Convert.ToBoolean(Eval("IsActive")) ? "Current" : "Archived" %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Currency Master" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="CurrencyMaster.aspx.cs" Inherits="TravelManagement.Master.CurrencyMasterPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Currency Master</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold">Add / Edit Currency</h6></div>
                <div class="p-3">
                    <asp:HiddenField ID="hfCurrencyId" runat="server" Value="0" />
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Currency Code (ISO)</label>
                        <asp:TextBox ID="txtCode" runat="server" CssClass="form-control text-uppercase" MaxLength="10" placeholder="e.g. USD" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtCode" ValidationGroup="Curr" ErrorMessage="Code is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Currency Name</label>
                        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" MaxLength="80" placeholder="e.g. US Dollar" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ValidationGroup="Curr" ErrorMessage="Name is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Symbol</label>
                        <asp:TextBox ID="txtSymbol" runat="server" CssClass="form-control" MaxLength="10" placeholder="e.g. $" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSymbol" ValidationGroup="Curr" ErrorMessage="Symbol is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="form-check mb-2">
                        <asp:CheckBox ID="chkBase" runat="server" CssClass="form-check-input" />
                        <label class="form-check-label small" for="<%= chkBase.ClientID %>">Base Reporting Currency</label>
                    </div>
                    <div class="form-check mb-3">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                        <label class="form-check-label small" for="<%= chkActive.ClientID %>">Active</label>
                    </div>
                    <div class="d-flex gap-2">
                        <asp:Button ID="btnSave" runat="server" Text="Save Currency" CssClass="btn btn-primary" ValidationGroup="Curr" OnClick="btnSave_Click" />
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnClear_Click" />
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold">Configured Currencies &amp; Stock</h6></div>
                <div class="table-responsive">
                    <asp:GridView ID="gvCurrencies" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvCurrencies_PageIndexChanging" OnRowCommand="gvCurrencies_RowCommand">
                        <Columns>
                            <asp:BoundField DataField="CurrencyCode" HeaderText="Code" ItemStyle-CssClass="fw-bold" />
                            <asp:BoundField DataField="CurrencyName" HeaderText="Currency" />
                            <asp:BoundField DataField="Symbol" HeaderText="Symbol" />
                            <asp:BoundField DataField="AvailableQty" HeaderText="Stock Qty" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                            <asp:BoundField DataField="AvgCostRate" HeaderText="Avg Cost" DataFormatString="{0:N4}" ItemStyle-CssClass="text-end num-tabular" HeaderStyle-CssClass="text-end" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <span class='badge <%# Convert.ToBoolean(Eval("IsActive")) ? "bg-success-subtle text-success" : "bg-secondary-subtle text-secondary" %>'>
                                        <%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive" %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Action">
                                <ItemTemplate>
                                    <asp:LinkButton runat="server" CommandName="EditItem" CommandArgument='<%# Eval("CurrencyId") %>'
                                        CssClass="btn btn-sm btn-outline-primary" CausesValidation="false">Edit</asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

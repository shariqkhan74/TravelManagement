<%@ Page Title="Bank Master" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="BankMaster.aspx.cs" Inherits="TravelManagement.Master.BankMasterPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Bank Master</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold">Bank Account Setup</h6></div>
                <div class="p-3">
                    <asp:HiddenField ID="hfBankId" runat="server" Value="0" />
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Bank Name</label>
                        <asp:TextBox ID="txtBankName" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtBankName" ValidationGroup="Bank" ErrorMessage="Bank name required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Branch Name</label>
                        <asp:TextBox ID="txtBranch" runat="server" CssClass="form-control" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Account Number</label>
                        <asp:TextBox ID="txtAccountNo" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtAccountNo" ValidationGroup="Bank" ErrorMessage="Account number required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Account Holder Name</label>
                        <asp:TextBox ID="txtHolder" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHolder" ValidationGroup="Bank" ErrorMessage="Holder name required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">IFSC Code</label>
                            <asp:TextBox ID="txtIFSC" runat="server" CssClass="form-control text-uppercase" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Type</label>
                            <asp:DropDownList ID="ddlType" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Current" Value="Current" />
                                <asp:ListItem Text="Savings" Value="Savings" />
                                <asp:ListItem Text="OD" Value="OD" />
                            </asp:DropDownList>
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Opening Balance (₹)</label>
                        <asp:TextBox ID="txtOpening" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" />
                    </div>
                    <div class="form-check mb-3">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                        <label class="form-check-label small" for="<%= chkActive.ClientID %>">Active Account</label>
                    </div>
                    <div class="d-flex gap-2">
                        <asp:Button ID="btnSave" runat="server" Text="Save Bank" CssClass="btn btn-primary" ValidationGroup="Bank" OnClick="btnSave_Click" />
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnClear_Click" />
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold">Registered Bank Accounts</h6></div>
                <div class="table-responsive">
                    <asp:GridView ID="gvBanks" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvBanks_PageIndexChanging" OnRowCommand="gvBanks_RowCommand">
                        <Columns>
                            <asp:BoundField DataField="BankName" HeaderText="Bank" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="AccountNumber" HeaderText="Account No" />
                            <asp:BoundField DataField="AccountType" HeaderText="Type" />
                            <asp:BoundField DataField="CurrentBalance" HeaderText="Balance (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold" HeaderStyle-CssClass="text-end" />
                            <asp:TemplateField HeaderText="Action">
                                <ItemTemplate>
                                    <asp:LinkButton runat="server" CommandName="EditItem" CommandArgument='<%# Eval("BankId") %>'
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

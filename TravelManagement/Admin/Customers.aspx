<%@ Page Title="Manage Customers" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Customers.aspx.cs" Inherits="TravelManagement.Admin.CustomersPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Customer Management</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold">Add / Edit Customer</h6></div>
                <div class="p-3">
                    <asp:HiddenField ID="hfCustomerId" runat="server" Value="0" />
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Full Name *</label>
                        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ValidationGroup="Cust" ErrorMessage="Full name is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Phone *</label>
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPhone" ValidationGroup="Cust" ErrorMessage="Phone required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Email</label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" />
                        </div>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-4">
                            <label class="form-label small fw-semibold">Passport #</label>
                            <asp:TextBox ID="txtPassport" runat="server" CssClass="form-control text-uppercase" />
                        </div>
                        <div class="col-4">
                            <label class="form-label small fw-semibold">PAN</label>
                            <asp:TextBox ID="txtPAN" runat="server" CssClass="form-control text-uppercase" />
                        </div>
                        <div class="col-4">
                            <label class="form-label small fw-semibold">GSTIN</label>
                            <asp:TextBox ID="txtGST" runat="server" CssClass="form-control text-uppercase" />
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Address</label>
                        <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Opening Receivable (₹)</label>
                        <asp:TextBox ID="txtOpening" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" />
                    </div>
                    <div class="form-check mb-3">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                        <label class="form-check-label small" for="<%= chkActive.ClientID %>">Active Customer</label>
                    </div>
                    <div class="d-flex gap-2">
                        <asp:Button ID="btnSave" runat="server" Text="Save Customer" CssClass="btn btn-primary" ValidationGroup="Cust" OnClick="btnSave_Click" />
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnClear_Click" />
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">Customer Master List</h6>
                    <div class="d-flex gap-2">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Name, phone, passport..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvCustomers" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvCustomers_PageIndexChanging" OnRowCommand="gvCustomers_RowCommand">
                        <Columns>
                            <asp:BoundField DataField="CustomerCode" HeaderText="Code" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                            <asp:BoundField DataField="Phone" HeaderText="Phone" />
                            <asp:BoundField DataField="PassportNumber" HeaderText="Passport" />
                            <asp:BoundField DataField="CurrentBalance" HeaderText="Receivable (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold" HeaderStyle-CssClass="text-end" />
                            <asp:TemplateField HeaderText="Actions">
                                <ItemTemplate>
                                    <asp:LinkButton runat="server" CommandName="EditItem" CommandArgument='<%# Eval("CustomerId") %>'
                                        CssClass="btn btn-sm btn-outline-primary me-1" CausesValidation="false">Edit</asp:LinkButton>
                                    <a href='<%# ResolveUrl("~/Customer/CustomerLedger.aspx?id=" + Eval("CustomerId")) %>' class="btn btn-sm btn-outline-dark">Ledger</a>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Users & Audit Logs" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Users.aspx.cs" Inherits="TravelManagement.Admin.UsersPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Users, Roles &amp; Security Audit Logs</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3 mb-4">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-person-plus me-2 text-primary"></i>Create / Edit User</h6></div>
                <div class="p-3">
                    <asp:HiddenField ID="hfUserId" runat="server" Value="0" />
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Username *</label>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" ValidationGroup="Usr" ErrorMessage="Username required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Password (required for new user)</label>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Min 6 characters" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Full Name *</label>
                        <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName" ValidationGroup="Usr" ErrorMessage="Full name required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Email</label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Phone</label>
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" />
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Role *</label>
                        <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-select" />
                    </div>
                    <div class="form-check mb-3">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                        <label class="form-check-label small" for="<%= chkActive.ClientID %>">Active Account</label>
                    </div>
                    <div class="d-flex gap-2">
                        <asp:Button ID="btnSave" runat="server" Text="Save User" CssClass="btn btn-primary" ValidationGroup="Usr" OnClick="btnSave_Click" />
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnClear_Click" />
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card mb-3">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">System Users</h6>
                    <div class="d-flex gap-2">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Search users..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="8"
                        CssClass="table table-sm table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvUsers_PageIndexChanging" OnRowCommand="gvUsers_RowCommand">
                        <Columns>
                            <asp:BoundField DataField="Username" HeaderText="Username" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="FullName" HeaderText="Full Name" />
                            <asp:BoundField DataField="RoleName" HeaderText="Role" />
                            <asp:BoundField DataField="LastLoginDate" HeaderText="Last Login" DataFormatString="{0:dd-MMM HH:mm}" />
                            <asp:TemplateField HeaderText="Status">
                                <ItemTemplate>
                                    <span class='badge <%# Convert.ToBoolean(Eval("IsActive")) ? "bg-success-subtle text-success" : "bg-danger-subtle text-danger" %>'>
                                        <%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Disabled" %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Action">
                                <ItemTemplate>
                                    <asp:LinkButton runat="server" CommandName="EditItem" CommandArgument='<%# Eval("UserId") %>'
                                        CssClass="btn btn-sm btn-outline-primary py-0" CausesValidation="false">Edit</asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>

            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold"><i class="bi bi-shield-check me-2 text-success"></i>Recent Security &amp; Transaction Audit Logs</h6></div>
                <div class="table-responsive">
                    <asp:GridView ID="gvAudit" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-sm table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvAudit_PageIndexChanging">
                        <Columns>
                            <asp:BoundField DataField="CreatedDate" HeaderText="Timestamp" DataFormatString="{0:dd-MMM HH:mm:ss}" />
                            <asp:BoundField DataField="CreatedByUser" HeaderText="User" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="ActionType" HeaderText="Action" />
                            <asp:BoundField DataField="TableName" HeaderText="Module" />
                            <asp:BoundField DataField="Description" HeaderText="Details" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

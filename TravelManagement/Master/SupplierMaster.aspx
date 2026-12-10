<%@ Page Title="Supplier Master" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="SupplierMaster.aspx.cs" Inherits="TravelManagement.Master.SupplierMasterPage" %>

<asp:Content ID="ctTitle" ContentPlaceHolderID="PageTitleContent" runat="server">Supplier Master</asp:Content>

<asp:Content ID="ctMain" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Panel ID="pnlAlert" runat="server" Visible="false">
        <asp:Literal ID="litAlert" runat="server" />
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </asp:Panel>

    <div class="row g-3">
        <div class="col-lg-4">
            <div class="tm-card">
                <div class="tm-card-header"><h6 class="mb-0 fw-bold">Add / Edit Supplier</h6></div>
                <div class="p-3">
                    <asp:HiddenField ID="hfSupplierId" runat="server" Value="0" />
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Supplier Name</label>
                        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ValidationGroup="Sup" ErrorMessage="Supplier name required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Category</label>
                        <asp:DropDownList ID="ddlType" runat="server" CssClass="form-select">
                            <asp:ListItem Text="Airline" Value="Airline" />
                            <asp:ListItem Text="Railway" Value="Railway" />
                            <asp:ListItem Text="BusOperator" Value="BusOperator" />
                            <asp:ListItem Text="TourOperator" Value="TourOperator" />
                            <asp:ListItem Text="ForexDealer" Value="ForexDealer" />
                            <asp:ListItem Text="General" Value="General" />
                        </asp:DropDownList>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Contact Person</label>
                        <asp:TextBox ID="txtContact" runat="server" CssClass="form-control" />
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Phone</label>
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPhone" ValidationGroup="Sup" ErrorMessage="Phone required." CssClass="text-danger small" Display="Dynamic" />
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">GST Number</label>
                            <asp:TextBox ID="txtGST" runat="server" CssClass="form-control text-uppercase" />
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Email</label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Address</label>
                        <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2" />
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Opening Payable (₹)</label>
                        <asp:TextBox ID="txtOpening" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" />
                    </div>
                    <div class="form-check mb-3">
                        <asp:CheckBox ID="chkActive" runat="server" CssClass="form-check-input" Checked="true" />
                        <label class="form-check-label small" for="<%= chkActive.ClientID %>">Active</label>
                    </div>
                    <div class="d-flex gap-2">
                        <asp:Button ID="btnSave" runat="server" Text="Save Supplier" CssClass="btn btn-primary" ValidationGroup="Sup" OnClick="btnSave_Click" />
                        <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-outline-secondary" CausesValidation="false" OnClick="btnClear_Click" />
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-8">
            <div class="tm-card">
                <div class="tm-card-header">
                    <h6 class="mb-0 fw-bold">Supplier Directory</h6>
                    <div class="d-flex gap-2">
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Search supplier..." />
                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-outline-primary" CausesValidation="false" OnClick="btnSearch_Click" />
                    </div>
                </div>
                <div class="table-responsive">
                    <asp:GridView ID="gvSuppliers" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10"
                        CssClass="table table-hover tm-table" GridLines="None" PagerStyle-CssClass="tm-pager"
                        OnPageIndexChanging="gvSuppliers_PageIndexChanging" OnRowCommand="gvSuppliers_RowCommand">
                        <Columns>
                            <asp:BoundField DataField="SupplierCode" HeaderText="Code" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="SupplierName" HeaderText="Supplier" />
                            <asp:BoundField DataField="SupplierType" HeaderText="Type" />
                            <asp:BoundField DataField="Phone" HeaderText="Phone" />
                            <asp:BoundField DataField="CurrentBalance" HeaderText="Payable (₹)" DataFormatString="{0:N2}" ItemStyle-CssClass="text-end num-tabular fw-bold text-danger" HeaderStyle-CssClass="text-end" />
                            <asp:TemplateField HeaderText="Action">
                                <ItemTemplate>
                                    <asp:LinkButton runat="server" CommandName="EditItem" CommandArgument='<%# Eval("SupplierId") %>'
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

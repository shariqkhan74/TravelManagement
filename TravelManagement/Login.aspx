<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="TravelManagement.LoginPage" %>
    <!DOCTYPE html>
    <html lang="en">

    <head runat="server">
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <title>Sign In | TravelPro ERP &amp; Forex</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"
            rel="stylesheet" />
        <style>
            body {
                min-height: 100vh;
                background: radial-gradient(circle at 20% 20%, #1e3a8a 0%, #0f172a 55%, #020617 100%);
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 1.5rem;
                font-family: 'Inter', 'Segoe UI', sans-serif;
            }

            .login-card {
                max-width: 440px;
                width: 100%;
                border-radius: 16px;
                border: 1px solid rgba(255, 255, 255, 0.12);
                background: rgba(255, 255, 255, 0.98);
                box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5);
                overflow: hidden;
            }

            .login-header {
                background: linear-gradient(135deg, #1d4ed8, #0284c7);
                color: #fff;
                padding: 1.8rem 2rem;
            }
        </style>
    </head>

    <body>
        <form id="form1" runat="server" class="w-100 d-flex justify-content-center">
            <div class="login-card">
                <div class="login-header">
                    <div class="d-flex align-items-center gap-3">
                        <div class="bg-white bg-opacity-25 rounded-3 p-2 px-3">
                            <i class="bi bi-globe-americas fs-3 text-white"></i>
                        </div>
                        <div>
                            <h4 class="mb-0 fw-bold">TravelPro ERP</h4>
                            <small class="text-white-50">Travel Booking, Forex &amp; Accounting</small>
                        </div>
                    </div>
                </div>
                <div class="p-4 p-md-5">
                    <h5 class="fw-bold mb-1 text-dark">Welcome Back</h5>
                    <p class="text-muted small mb-4">Sign in with your authorized staff credentials</p>

                    <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger small py-2">
                        <i class="bi bi-exclamation-triangle-fill me-2"></i>
                        <asp:Literal ID="litError" runat="server" />
                    </asp:Panel>

                    <div class="mb-3">
                        <label class="form-label fw-semibold small">Username</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light"><i class="bi bi-person"></i></span>
                            <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control"
                                placeholder="Enter username" />
                        </div>
                        <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="txtUsername"
                            ErrorMessage="Username is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>

                    <div class="mb-4">
                        <label class="form-label fw-semibold small">Password</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light"><i class="bi bi-lock"></i></span>
                            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control"
                                placeholder="Enter password" />
                        </div>
                        <asp:RequiredFieldValidator ID="rfvPass" runat="server" ControlToValidate="txtPassword"
                            ErrorMessage="Password is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>

                    <asp:Button ID="btnLogin" runat="server" Text="Sign In to Workspace"
                        CssClass="btn btn-primary w-100 py-2 fw-semibold" OnClick="btnLogin_Click" />

                    <!-- <div class="mt-4 pt-3 border-top small text-muted">
                    <div class="fw-semibold text-dark mb-1">Default Accounts (after DB setup):</div>
                    <div><code>admin</code> / <code>Admin@123</code> (Admin)</div>
                    <div><code>accountant</code> / <code>Account@123</code> (Accountant)</div>
                    <div><code>agent</code> / <code>Agent@123</code> (Agent)</div>
                </div> -->
                </div>
            </div>
        </form>
    </body>

    </html>
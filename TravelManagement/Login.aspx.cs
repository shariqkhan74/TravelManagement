using System;
using TravelManagement.BLL;
using TravelManagement.Common;
using TravelManagement.Models;

namespace TravelManagement
{
    public partial class LoginPage : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && SessionManager.IsAuthenticated)
            {
                RedirectByRole();
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            try
            {
                var bll = new AuthBll();
                string err;
                string ip = Request.UserHostAddress ?? string.Empty;
                UserInfo user = bll.Authenticate(txtUsername.Text, txtPassword.Text, ip, out err);

                if (user == null)
                {
                    pnlError.Visible = true;
                    litError.Text = Server.HtmlEncode(err);
                    return;
                }

                SessionManager.SetUserSession(user);
                RedirectByRole();
            }
            catch (Exception ex)
            {
                pnlError.Visible = true;
                litError.Text = Server.HtmlEncode(ValidationHelper.ExtractFriendlyError(ex));
            }
        }

        private void RedirectByRole()
        {
            if (SessionManager.HasRole("Admin", "Manager"))
                Response.Redirect("~/Admin/Dashboard.aspx", true);
            else
                Response.Redirect("~/Dashboard.aspx", true);
        }
    }
}

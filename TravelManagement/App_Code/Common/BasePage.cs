using System;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TravelManagement.Common
{
    public class BasePage : Page
    {
        protected virtual string[] AllowedRoles
        {
            get { return null; } // null = all authenticated roles allowed
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            SessionManager.RequireLogin();

            if (AllowedRoles != null && AllowedRoles.Length > 0 && !SessionManager.HasRole(AllowedRoles))
            {
                Response.Redirect("~/Dashboard.aspx?denied=1", true);
            }
        }

        protected int CurrentUserId
        {
            get { return SessionManager.UserId; }
        }

        protected string CurrentRole
        {
            get { return SessionManager.RoleName; }
        }

        protected void ShowAlert(Panel alertPanel, Literal messageLiteral, string message, bool isSuccess)
        {
            if (alertPanel == null || messageLiteral == null) return;
            alertPanel.Visible = true;
            alertPanel.CssClass = isSuccess
                ? "alert alert-success alert-dismissible fade show shadow-sm"
                : "alert alert-danger alert-dismissible fade show shadow-sm";
            messageLiteral.Text = Server.HtmlEncode(message);
        }

        protected void HideAlert(Panel alertPanel)
        {
            if (alertPanel != null) alertPanel.Visible = false;
        }
    }
}

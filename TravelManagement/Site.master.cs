using System;
using System.Web.UI;
using TravelManagement.Common;

namespace TravelManagement
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (SessionManager.IsAuthenticated)
            {
                litUserName.Text = Server.HtmlEncode(SessionManager.FullName);
                litUserRole.Text = Server.HtmlEncode(SessionManager.RoleName);
                litUsernameMenu.Text = Server.HtmlEncode(SessionManager.Username);

                bool isAdminOrMgr = SessionManager.HasRole("Admin", "Manager");
                bool isFinance = SessionManager.HasRole("Admin", "Manager", "Accountant");

                phAdminNavTop.Visible = isAdminOrMgr;
                phFinanceNav.Visible = isFinance;
                phMasterAdminNav.Visible = isAdminOrMgr;
            }
        }

        protected void lnkLogout_Click(object sender, EventArgs e)
        {
            SessionManager.ClearSession();
            Response.Redirect("~/Login.aspx", true);
        }
    }
}

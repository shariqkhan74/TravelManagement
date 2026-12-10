using System;
using TravelManagement.BLL;
using TravelManagement.Common;

namespace TravelManagement.Admin
{
    public partial class BankAccountsPage : BasePage
    {
        protected override string[] AllowedRoles { get { return new[] { "Admin", "Manager", "Accountant" }; } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var bll = new MasterBll();
                rptBanks.DataSource = bll.GetBanks(true);
                rptBanks.DataBind();
            }
        }
    }
}

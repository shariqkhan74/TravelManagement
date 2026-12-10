using System;
using System.Linq;
using System.Web;
using TravelManagement.Models;

namespace TravelManagement.Common
{
    public static class SessionManager
    {
        private const string KeyUserId = "TM_UserId";
        private const string KeyUsername = "TM_Username";
        private const string KeyFullName = "TM_FullName";
        private const string KeyRoleName = "TM_RoleName";

        public static bool IsAuthenticated
        {
            get
            {
                var ctx = HttpContext.Current;
                return ctx != null && ctx.Session != null && ctx.Session[KeyUserId] != null;
            }
        }

        public static int UserId
        {
            get
            {
                var ctx = HttpContext.Current;
                return (ctx != null && ctx.Session != null && ctx.Session[KeyUserId] != null)
                    ? Convert.ToInt32(ctx.Session[KeyUserId])
                    : 0;
            }
        }

        public static string Username
        {
            get
            {
                var ctx = HttpContext.Current;
                return (ctx != null && ctx.Session != null && ctx.Session[KeyUsername] != null)
                    ? ctx.Session[KeyUsername].ToString()
                    : string.Empty;
            }
        }

        public static string FullName
        {
            get
            {
                var ctx = HttpContext.Current;
                return (ctx != null && ctx.Session != null && ctx.Session[KeyFullName] != null)
                    ? ctx.Session[KeyFullName].ToString()
                    : "Guest";
            }
        }

        public static string RoleName
        {
            get
            {
                var ctx = HttpContext.Current;
                return (ctx != null && ctx.Session != null && ctx.Session[KeyRoleName] != null)
                    ? ctx.Session[KeyRoleName].ToString()
                    : string.Empty;
            }
        }

        public static void SetUserSession(UserInfo user)
        {
            var ctx = HttpContext.Current;
            if (ctx == null || ctx.Session == null || user == null) return;

            ctx.Session[KeyUserId] = user.UserId;
            ctx.Session[KeyUsername] = user.Username;
            ctx.Session[KeyFullName] = user.FullName;
            ctx.Session[KeyRoleName] = user.RoleName;
        }

        public static void ClearSession()
        {
            var ctx = HttpContext.Current;
            if (ctx == null || ctx.Session == null) return;

            ctx.Session.Clear();
            ctx.Session.Abandon();
        }

        public static bool HasRole(params string[] roles)
        {
            if (!IsAuthenticated) return false;
            if (roles == null || roles.Length == 0) return true;
            string current = RoleName;
            return roles.Any(r => string.Equals(r, current, StringComparison.OrdinalIgnoreCase));
        }

        public static void RequireLogin()
        {
            var ctx = HttpContext.Current;
            if (ctx == null) return;
            if (!IsAuthenticated)
            {
                ctx.Response.Redirect("~/Login.aspx", true);
            }
        }
    }
}

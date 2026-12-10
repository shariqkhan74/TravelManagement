using System;
using System.Data;
using TravelManagement.Models;

namespace TravelManagement.DAL
{
    public class AuthDal
    {
        public UserInfo GetUserByUsername(string username)
        {
            return SqlHelper.ExecuteReaderSingle(
                "dbo.sp_User_Authenticate",
                reader => new UserInfo
                {
                    UserId = Convert.ToInt32(reader["UserId"]),
                    Username = reader["Username"].ToString(),
                    Password = reader["Password"].ToString(),
                    FullName = reader["FullName"].ToString(),
                    Email = reader["Email"] == DBNull.Value ? string.Empty : reader["Email"].ToString(),
                    Phone = reader["Phone"] == DBNull.Value ? string.Empty : reader["Phone"].ToString(),
                    RoleId = Convert.ToInt32(reader["RoleId"]),
                    RoleName = reader["RoleName"].ToString(),
                    IsActive = Convert.ToBoolean(reader["IsActive"]),
                    LastLoginDate = reader["LastLoginDate"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(reader["LastLoginDate"])
                },
                SqlHelper.Param("@Username", username)
            );
        }

        public void UpdateLastLogin(int userId, string ipAddress)
        {
            SqlHelper.ExecuteNonQuery(
                "dbo.sp_User_UpdateLastLogin",
                SqlHelper.Param("@UserId", userId),
                SqlHelper.Param("@IPAddress", ipAddress)
            );
        }

        public DataTable GetRoles()
        {
            return SqlHelper.ExecuteDataTable("dbo.sp_Role_GetAll");
        }

        public DataTable GetUsers(string search)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_User_GetAll",
                SqlHelper.Param("@Search", search)
            );
        }

        public int SaveUser(int userId, string username, string password,
            string fullName, string email, string phone, int roleId, bool isActive, int createdBy)
        {
            object result = SqlHelper.ExecuteScalar(
                "dbo.sp_User_Save",
                SqlHelper.Param("@UserId", userId),
                SqlHelper.Param("@Username", username),
                SqlHelper.Param("@Password", password),
                SqlHelper.Param("@FullName", fullName),
                SqlHelper.Param("@Email", email),
                SqlHelper.Param("@Phone", phone),
                SqlHelper.Param("@RoleId", roleId),
                SqlHelper.Param("@IsActive", isActive),
                SqlHelper.Param("@CreatedBy", createdBy)
            );
            return Convert.ToInt32(result);
        }

        public DataTable GetRecentAuditLogs(int topCount, string search)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_AuditLog_GetRecent",
                SqlHelper.Param("@TopCount", topCount),
                SqlHelper.Param("@Search", search)
            );
        }
    }
}

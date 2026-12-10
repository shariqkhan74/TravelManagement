using System;
using System.Data;
using TravelManagement.Common;
using TravelManagement.DAL;
using TravelManagement.Models;

namespace TravelManagement.BLL
{
    public class AuthBll
    {
        private readonly AuthDal _dal = new AuthDal();

        public UserInfo Authenticate(string username, string password, string ipAddress, out string errorMessage)
        {
            errorMessage = string.Empty;
            username = ValidationHelper.Clean(username);

            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                errorMessage = "Please enter both username and password.";
                return null;
            }

            UserInfo user = _dal.GetUserByUsername(username);
            if (user == null)
            {
                errorMessage = "Invalid username or password.";
                return null;
            }

            if (!user.IsActive)
            {
                errorMessage = "Your account has been deactivated. Contact an administrator.";
                return null;
            }

            if (!PasswordHelper.VerifyPassword(password, user.Password))
            {
                errorMessage = "Invalid username or password.";
                return null;
            }

            _dal.UpdateLastLogin(user.UserId, ipAddress);
            return user;
        }

        public DataTable GetRoles()
        {
            return _dal.GetRoles();
        }

        public DataTable GetUsers(string search)
        {
            return _dal.GetUsers(ValidationHelper.Clean(search));
        }

        public int SaveUser(int userId, string username, string plainPassword, string fullName,
            string email, string phone, int roleId, bool isActive, int createdBy)
        {
            username = ValidationHelper.Clean(username);
            fullName = ValidationHelper.Clean(fullName);
            if (string.IsNullOrEmpty(username)) throw new ArgumentException("Username is required.");
            if (string.IsNullOrEmpty(fullName)) throw new ArgumentException("Full name is required.");
            if (roleId <= 0) throw new ArgumentException("Select a valid role.");

            string passwordToSave = null;
            if (userId == 0)
            {
                if (string.IsNullOrEmpty(plainPassword) || plainPassword.Length < 6)
                    throw new ArgumentException("Password must be at least 6 characters for new users.");
                passwordToSave = plainPassword;
            }
            else if (!string.IsNullOrEmpty(plainPassword))
            {
                if (plainPassword.Length < 6)
                    throw new ArgumentException("New password must be at least 6 characters.");
                passwordToSave = plainPassword;
            }

            return _dal.SaveUser(userId, username, passwordToSave, fullName,
                ValidationHelper.Clean(email), ValidationHelper.Clean(phone), roleId, isActive, createdBy);
        }

        public DataTable GetRecentAuditLogs(int topCount, string search)
        {
            return _dal.GetRecentAuditLogs(topCount, ValidationHelper.Clean(search));
        }
    }
}

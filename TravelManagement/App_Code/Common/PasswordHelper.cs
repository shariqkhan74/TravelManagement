using System;

namespace TravelManagement.Common
{
    public static class PasswordHelper
    {
        public static bool VerifyPassword(string password, string storedPassword)
        {
            if (string.IsNullOrEmpty(password) || string.IsNullOrEmpty(storedPassword))
                return false;

            return string.Equals(password, storedPassword, StringComparison.Ordinal);
        }
    }
}

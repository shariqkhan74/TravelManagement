using System;
using System.Data.SqlClient;
using System.Globalization;
using System.Text.RegularExpressions;

namespace TravelManagement.Common
{
    public static class ValidationHelper
    {
        public static string Clean(string value)
        {
            return string.IsNullOrWhiteSpace(value) ? string.Empty : value.Trim();
        }

        public static int ParseInt(string value, int defaultVal = 0)
        {
            int result;
            return int.TryParse(Clean(value), out result) ? result : defaultVal;
        }

        public static decimal ParseDecimal(string value, decimal defaultVal = 0m)
        {
            decimal result;
            return decimal.TryParse(Clean(value), NumberStyles.Any, CultureInfo.InvariantCulture, out result)
                ? decimal.Round(result, 4)
                : defaultVal;
        }

        public static DateTime ParseDate(string value, DateTime defaultVal)
        {
            DateTime result;
            if (DateTime.TryParse(Clean(value), CultureInfo.InvariantCulture, DateTimeStyles.None, out result))
                return result.Date;
            if (DateTime.TryParse(Clean(value), out result))
                return result.Date;
            return defaultVal.Date;
        }

        public static bool IsValidLast4Digits(string value)
        {
            return !string.IsNullOrWhiteSpace(value) && Regex.IsMatch(value.Trim(), @"^\d{4}$");
        }

        public static string ExtractFriendlyError(Exception ex)
        {
            if (ex == null) return "An unexpected error occurred.";
            var sqlEx = ex as SqlException;
            if (sqlEx != null)
            {
                if (sqlEx.Number >= 50000)
                    return sqlEx.Message;
                if (sqlEx.Number == 2627 || sqlEx.Number == 2601)
                    return "A record with the same unique code or number already exists.";
                if (sqlEx.Number == 547)
                    return "This record cannot be modified or deleted because it is referenced by existing transactions.";
                return "Database error: " + sqlEx.Message;
            }
            return ex.Message;
        }
    }
}

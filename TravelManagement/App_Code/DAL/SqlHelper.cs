using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace TravelManagement.DAL
{
    public static class SqlHelper
    {
        public static string ConnectionString
        {
            get { return ConfigurationManager.ConnectionStrings["TravelManagementDB"].ConnectionString; }
        }

        public static SqlParameter Param(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        public static SqlParameter DecimalParam(string name, decimal value, byte precision = 18, byte scale = 2)
        {
            var p = new SqlParameter(name, SqlDbType.Decimal);
            p.Precision = precision;
            p.Scale = scale;
            p.Value = value;
            return p;
        }

        public static DataTable ExecuteDataTable(string spName, params SqlParameter[] parameters)
        {
            var dt = new DataTable();
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                conn.Open();
                using (var reader = cmd.ExecuteReader())
                {
                    dt.Load(reader);
                }
            }
            return dt;
        }

        public static DataSet ExecuteDataSet(string spName, params SqlParameter[] parameters)
        {
            var ds = new DataSet();
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                conn.Open();
                using (var reader = cmd.ExecuteReader())
                {
                    do
                    {
                        var dt = ReadResultSet(reader);
                        ds.Tables.Add(dt);
                    } while (reader.NextResult());
                }
            }
            return ds;
        }

        private static DataTable ReadResultSet(SqlDataReader reader)
        {
            var dt = new DataTable();
            for (int i = 0; i < reader.FieldCount; i++)
            {
                string colName = reader.GetName(i);
                if (dt.Columns.Contains(colName))
                    colName = colName + "_" + i;
                Type colType = reader.GetFieldType(i) ?? typeof(object);
                dt.Columns.Add(colName, colType);
            }

            object[] values = new object[reader.FieldCount];
            while (reader.Read())
            {
                reader.GetValues(values);
                dt.Rows.Add(values);
            }
            return dt;
        }

        public static object ExecuteScalar(string spName, params SqlParameter[] parameters)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                conn.Open();
                return cmd.ExecuteScalar();
            }
        }

        public static int ExecuteNonQuery(string spName, params SqlParameter[] parameters)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                conn.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        public static T ExecuteReaderSingle<T>(string spName, Func<SqlDataReader, T> mapper, params SqlParameter[] parameters)
            where T : class
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                conn.Open();
                using (var reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                        return mapper(reader);
                    return null;
                }
            }
        }
    }
}

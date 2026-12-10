using System;
using System.Data;

namespace TravelManagement.DAL
{
    public class PartyDal
    {
        public DataTable GetCustomers(string search, bool onlyActive)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Customer_GetAll",
                SqlHelper.Param("@Search", search),
                SqlHelper.Param("@OnlyActive", onlyActive)
            );
        }

        public DataTable GetCustomerById(int customerId)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Customer_GetById",
                SqlHelper.Param("@CustomerId", customerId)
            );
        }

        public int SaveCustomer(int customerId, string fullName, string phone, string email, string address,
            string passport, string pan, string gst, decimal openingBalance, bool isActive, int createdBy)
        {
            return Convert.ToInt32(SqlHelper.ExecuteScalar(
                "dbo.sp_Customer_Save",
                SqlHelper.Param("@CustomerId", customerId),
                SqlHelper.Param("@FullName", fullName),
                SqlHelper.Param("@Phone", phone),
                SqlHelper.Param("@Email", email),
                SqlHelper.Param("@Address", address),
                SqlHelper.Param("@PassportNumber", passport),
                SqlHelper.Param("@PANNumber", pan),
                SqlHelper.Param("@GSTNumber", gst),
                SqlHelper.DecimalParam("@OpeningBalance", openingBalance, 18, 2),
                SqlHelper.Param("@IsActive", isActive),
                SqlHelper.Param("@CreatedBy", createdBy)
            ));
        }

        public DataTable GetCustomerLedger(int customerId, DateTime? fromDate, DateTime? toDate)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Customer_GetLedger",
                SqlHelper.Param("@CustomerId", customerId),
                SqlHelper.Param("@FromDate", fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@ToDate", toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value)
            );
        }

        public DataTable GetSuppliers(string search, string supplierType, bool onlyActive)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Supplier_GetAll",
                SqlHelper.Param("@Search", search),
                SqlHelper.Param("@SupplierType", supplierType),
                SqlHelper.Param("@OnlyActive", onlyActive)
            );
        }

        public DataTable GetSupplierById(int supplierId)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Supplier_GetById",
                SqlHelper.Param("@SupplierId", supplierId)
            );
        }

        public int SaveSupplier(int supplierId, string supplierName, string supplierType, string contactPerson,
            string phone, string email, string address, string gst, decimal openingBalance, bool isActive, int createdBy)
        {
            return Convert.ToInt32(SqlHelper.ExecuteScalar(
                "dbo.sp_Supplier_Save",
                SqlHelper.Param("@SupplierId", supplierId),
                SqlHelper.Param("@SupplierName", supplierName),
                SqlHelper.Param("@SupplierType", supplierType),
                SqlHelper.Param("@ContactPerson", contactPerson),
                SqlHelper.Param("@Phone", phone),
                SqlHelper.Param("@Email", email),
                SqlHelper.Param("@Address", address),
                SqlHelper.Param("@GSTNumber", gst),
                SqlHelper.DecimalParam("@OpeningBalance", openingBalance, 18, 2),
                SqlHelper.Param("@IsActive", isActive),
                SqlHelper.Param("@CreatedBy", createdBy)
            ));
        }

        public DataTable GetSupplierLedger(int supplierId, DateTime? fromDate, DateTime? toDate)
        {
            return SqlHelper.ExecuteDataTable(
                "dbo.sp_Supplier_GetLedger",
                SqlHelper.Param("@SupplierId", supplierId),
                SqlHelper.Param("@FromDate", fromDate.HasValue ? (object)fromDate.Value.Date : DBNull.Value),
                SqlHelper.Param("@ToDate", toDate.HasValue ? (object)toDate.Value.Date : DBNull.Value)
            );
        }
    }
}

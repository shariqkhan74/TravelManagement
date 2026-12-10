using System;
using System.Data;
using TravelManagement.Common;
using TravelManagement.DAL;

namespace TravelManagement.BLL
{
    public class PartyBll
    {
        private readonly PartyDal _dal = new PartyDal();

        public DataTable GetCustomers(string search = "", bool onlyActive = false)
        {
            return _dal.GetCustomers(ValidationHelper.Clean(search), onlyActive);
        }

        public DataTable GetCustomerById(int customerId)
        {
            return _dal.GetCustomerById(customerId);
        }

        public int SaveCustomer(int customerId, string fullName, string phone, string email, string address,
            string passport, string pan, string gst, decimal openingBalance, bool isActive, int createdBy)
        {
            fullName = ValidationHelper.Clean(fullName);
            phone = ValidationHelper.Clean(phone);
            if (string.IsNullOrEmpty(fullName)) throw new ArgumentException("Customer full name is required.");
            if (string.IsNullOrEmpty(phone)) throw new ArgumentException("Phone number is required.");

            return _dal.SaveCustomer(customerId, fullName, phone, ValidationHelper.Clean(email),
                ValidationHelper.Clean(address), ValidationHelper.Clean(passport).ToUpperInvariant(),
                ValidationHelper.Clean(pan).ToUpperInvariant(), ValidationHelper.Clean(gst).ToUpperInvariant(),
                decimal.Round(openingBalance, 2), isActive, createdBy);
        }

        public DataTable GetCustomerLedger(int customerId, DateTime? fromDate, DateTime? toDate)
        {
            if (customerId <= 0) throw new ArgumentException("Select a valid customer.");
            return _dal.GetCustomerLedger(customerId, fromDate, toDate);
        }

        public DataTable GetSuppliers(string search = "", string supplierType = "", bool onlyActive = false)
        {
            return _dal.GetSuppliers(ValidationHelper.Clean(search), ValidationHelper.Clean(supplierType), onlyActive);
        }

        public DataTable GetSupplierById(int supplierId)
        {
            return _dal.GetSupplierById(supplierId);
        }

        public int SaveSupplier(int supplierId, string supplierName, string supplierType, string contactPerson,
            string phone, string email, string address, string gst, decimal openingBalance, bool isActive, int createdBy)
        {
            supplierName = ValidationHelper.Clean(supplierName);
            phone = ValidationHelper.Clean(phone);
            if (string.IsNullOrEmpty(supplierName)) throw new ArgumentException("Supplier name is required.");
            if (string.IsNullOrEmpty(phone)) throw new ArgumentException("Supplier phone is required.");

            return _dal.SaveSupplier(supplierId, supplierName, supplierType, ValidationHelper.Clean(contactPerson),
                phone, ValidationHelper.Clean(email), ValidationHelper.Clean(address),
                ValidationHelper.Clean(gst).ToUpperInvariant(), decimal.Round(openingBalance, 2), isActive, createdBy);
        }

        public DataTable GetSupplierLedger(int supplierId, DateTime? fromDate, DateTime? toDate)
        {
            if (supplierId <= 0) throw new ArgumentException("Select a valid supplier.");
            return _dal.GetSupplierLedger(supplierId, fromDate, toDate);
        }
    }
}

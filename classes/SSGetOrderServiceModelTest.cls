@isTest
public class SSGetOrderServiceModelTest {
	@isTest
    public static void mainTest(){
        SSGetOrderServiceModel m = new SSGetOrderServiceModel();
        m.xRefId = '';
        m.id = '';
        m.orderNumber = '';
        m.status = '';
        m.createdDate = Date.today();
        m.orderType = '';
        m.recordType = '';
        m.salesRepEmail = '';
        m.shipToLegalEntity = '';
        m.businessUnit = '';
        m.quoteName = '';
        m.quoteSource = '';
        m.quoteType = '';
        m.additionalEmail = '';
        m.internalComment = '';
        m.poNumber = '';
        m.contractId = '';
        m.orderSubTotal = 0;
        m.tax = 0;
        m.discountAmount = 0;
        m.currencyISOCode = '';
        m.items = new List<SSGetOrderServiceModel.SSOrderItemModel>();
        m.billTo = new SSGetOrderServiceModel.BillToShipToModel();
        m.shipTo = new SSGetOrderServiceModel.BillToShipToModel();
        m.endUser = new SSGetOrderServiceModel.BillToShipToModel();
        
        SSGetOrderServiceModel.SSOrderItemModel abc = new SSGetOrderServiceModel.SSOrderItemModel();
        abc.orderItemId = '';
        abc.entitlementId = '';
        abc.orderItemNumber = '';
        abc.lineNumber = 0;
        abc.lineType = '';
        abc.serviceDate = DateTime.now();
        abc.endDate = DateTime.now();
        abc.quantity = 0;
        abc.entitlementQuantity = 0;
        abc.altQuantity = '';
        abc.timsEmailRequired = true;
        abc.timsFulfillmentRequired = true;
        abc.productName = '';
        abc.productCode = '';
        abc.productType = '';
        abc.description = '';
        abc.requiredByItemId = '';
        abc.deliveryMethod = '';
        abc.revisedOrderLineId = '';
        abc.revisedOrderId = '';
        abc.contractAction = '';
        abc.timsLicenseNumber = '';
        abc.typeOfSKU = '';
        abc.chargeType = '';
        
        m.items.add(abc);
        
        SSGetOrderServiceModel.BillToShipToModel dt = new SSGetOrderServiceModel.BillToShipToModel();
        dt.contactId = '';
        dt.contactUniversalId = '';
        dt.contactEmail = '';
        dt.contactFirstName = '';
        dt.contactLastName = '';
        dt.contactSiebelRowId = '';
        dt.accountId = '';
        dt.accountUniversalId = '';
        dt.accountName = '';
        dt.accountStreet = '';
        dt.accountCity = '';
        dt.accountState = '';
        dt.accountZip = '';
        dt.accountCountry = '';
        dt.accountSiebelRowId = '';
        
        m.billTo = dt;
        m.shipTo = dt;
        m.endUser = dt;
    }
}
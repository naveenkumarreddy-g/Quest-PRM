@isTest
public class PRVEntitlementModelTest {

    @isTest
    public static void SSEntitlementModelTestMethod(){
        PRVEntitlementModel mod = new PRVEntitlementModel();
        PRVEntitlementModel.CustomObjectModel pvrmodel = new PRVEntitlementModel.CustomObjectModel();
        pvrmodel.accountId = 'accountId';
        pvrmodel.assetId ='';
        pvrmodel.ccSubscriptionId='';
        pvrmodel.contractId ='';
        pvrmodel.cpqSubscriptionId ='';
        pvrmodel.endDate=system.today();
        pvrmodel.entType='';
        pvrmodel.evalRequestId ='';
        pvrmodel.fulfillmentStatus ='';
        pvrmodel.isMigrated =true;
        pvrmodel.opportunityId ='';
        pvrmodel.licenseConfig ='';
        pvrmodel.parentAccountId ='';
        pvrmodel.unitOfMeasure ='';
        pvrmodel.startDate=system.today();
        pvrmodel.salesOrderId ='';
        pvrmodel.relatedEntitlement ='';
    }
    
}
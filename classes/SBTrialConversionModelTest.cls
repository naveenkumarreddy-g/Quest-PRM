@isTest
public class SBTrialConversionModelTest {
    @isTest
    static void testmodel(){
        SBTrialConversionModel n = new SBTrialConversionModel();
        n.name='tr';
        n.id='453';
        n.productId='654';
        n.productCode='657';
        n.productGroup='543';
        n.productType='654';
        n.serialNumber='543';
        n.tenantId='765';
        n.opportunityId='321';
        n.accountId='788';
        n.evalRequest='899';
        n.evalRequestName='tre';
        n.evalRequestStatus='yu';
        n.status='ready';
        n.entitlementGroupId='543';
        n.startDate=Date.Today();
        n.endDate=Date.Today();
        n.quantity=9;
        n.selectedEntitlement=True;
        n.email='truename';
        n.subscriptionId='654';
        n.subscriptionName='nme';
       
    }
     @isTest
    static void testmodel1(){
        SBTrialConversionModel.EntitlementProductLicenseFeatures m = new SBTrialConversionModel.EntitlementProductLicenseFeatures();
        m.workloads=98;
        m.quantity=88;
        m.unit_of_measure='quant';

    } 
     @isTest
    static void testmodel2(){
        SBTrialConversionModel.EntitlementWrapper p = new SBTrialConversionModel.EntitlementWrapper();
        p.entitlementId='654';
        p.sku='765';
        p.productGroup='876';
        p.cspId='432';
        p.entGroupId ='333';
        p.tenantId ='231';
        p.instanceUrl='tre';
        p.serialNumber='55';
        p.email='true@yahoo.com';
    }

}
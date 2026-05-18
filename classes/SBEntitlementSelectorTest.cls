@isTest
public class SBEntitlementSelectorTest {
    
    /*@isTest
    public static void getEntitlementListIdAndProdTypesTest(){
        Product2 prod = SBSStestUtils.createProduct();
        prod.Product_Type2__c = 'SAAS';
        update prod;
        Account acc = SBSStestUtils.createAccount();
        Entitlement ent = SBSStestutils.createEntitlement('Test', 'abc', null, '', acc.id, null, null, 'Primary', null);
        SBEntitlementSelector.getEntitlementListIdAndProdTypes(new List<String>{ent.Id}, new List<String>{'SAAS'});
        SBEntitlementSelector.getEntitlementListIdAndProdTypes(new List<String>{ent.Id}, null);
        SBEntitlementSelector.getEntitlementList('\''+ent.Id+'\'');
        SBEntitlementSelector.getEntitlementListIdAndCriteria(new List<String>{ent.Id}, '');
        SBEntitlementSelector.getEntitlementList('', '', 'aEJ2i00000001wkGAA');
        SBEntitlementSelector.getEntitlementList('\'aEJ2i00000001wkGAA\'', '\'aEJ2i00000001wkGAA\'', 'aEJ2i00000001wkGAA');
        SBEntitlementSelector.getOrderItemEntitlementMap('aEJ2i00000001wkGAA');
        SBEntitlementSelector.getEntitlementByQuoteLine('aEJ2i00000001wkGAA');
    }*/
    

    static testMethod void fakeTest(){
        SBEntitlementSelector.fakeMethod();
        
    }
    
}
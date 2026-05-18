/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class TestPricebookEntry {

    static testMethod void testPricebookentryfortrigger() {
        
        Pricebook2 pb1 = new Pricebook2();
        pb1.IsActive =true;
        //pb1.IsStandard=true;
        pb1.Name = 'Standard';
        
        Pricebook2 pb2 = new Pricebook2();
        pb2.IsActive =true;
        //pb2.IsStandard=true;
        pb2.Name = 'Custom';
        
        List<Pricebook2> lstPb = new list<Pricebook2>();
        lstPb.add(pb1);
        lstPb.add(pb2);
        
        insert lstPb;
        
        //Pricebook2 pb3 = [select id, name from Pricebook2 where isStandard=true];
       Id pb3 = Test.getStandardPricebookId();
        
                /*
        Priceb__c P1 = new Priceb__c();
        p1.isStandard__c=true;
        p1.CurrencyISOCode__c='USD';
        p1.Pricebook_ID__c = pb1.Id;
        p1.Pricebook_Name__c=pb1.Name;
        
        
        Priceb__c P2 = new Priceb__c();
        p2.isStandard__c=false;
        p2.CurrencyISOCode__c='USD';
        p2.Pricebook_ID__c = pb1.Id;
        p2.Pricebook_Name__c=pb1.Name;
        
         Priceb__c P3 = new Priceb__c();
        p3.isStandard__c=true;
        p3.CurrencyISOCode__c='USD';
        p3.Pricebook_ID__c = pb2.Id;
        p3.Pricebook_Name__c=pb2.Name;
        
        
        Priceb__c P4 = new Priceb__c();
        p4.isStandard__c=false;
        p4.CurrencyISOCode__c='USD';
        p4.Pricebook_ID__c = pb2.Id;
        p4.Pricebook_Name__c=pb2.Name;
        
        list<priceb__c> lstPBC = new list<priceb__C>();
        lstPBC.add(p1);
        lstPBC.add(p2);
        lstPBC.add(p3);
        lstPBC.add(p4);
        
        //insert lstPBC;
        */
        Product2 prod = new Product2(name='testproduct1',family='License');
        insert prod;
    }
}
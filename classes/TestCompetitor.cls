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
private class TestCompetitor {
    
    static testMethod void myUnitTest() {
        // Generate test data using TestGenerateData utility
        Account testAcc = TestGenerateData.createAccount2(null);  
        Contact testCon = TestGenerateData.createContact(testAcc.Id);
        Opportunity testMasterOpp = TestGenerateData.createOpportunity(testAcc.Id);
        
        // Create and insert a Competitor__c record
        Competitor__c c = new Competitor__c();
        c.Competitor__c = testAcc.Id;
        c.Opportunity__c = testMasterOpp.Id; 
        c.CurrencyIsoCode = 'USD';
        insert c;
        
        // Assert that the Competitor__c record was successfully inserted
        Competitor__c insertedCompetitor = [SELECT Competitor__c, Opportunity__c, CurrencyIsoCode FROM Competitor__c WHERE Id = :c.Id];
        System.assertNotEquals(null, insertedCompetitor, 'Competitor__c record should have been inserted.');
        System.assertEquals(testAcc.Id, insertedCompetitor.Competitor__c, 'Competitor__c should reference the correct Account.');
        System.assertEquals(testMasterOpp.Id, insertedCompetitor.Opportunity__c, 'Competitor__c should reference the correct Opportunity.');
        System.assertEquals('USD', insertedCompetitor.CurrencyIsoCode, 'CurrencyIsoCode should be USD.');
        
        // Create and insert a Reference__c record
        Reference__c testRef = new Reference__c();
        testRef.Opportunity__c = testMasterOpp.Id;
        testRef.Opportunity_Stage__c = testMasterOpp.StageName;
        testRef.ReferenceContact__c = testCon.Id;
        testRef.Status__c = 'Happy';
        insert testRef;
        System.debug('testRef ' + testRef);
        
        // Assert that the Reference__c record was successfully inserted
        Reference__c insertedReference = [SELECT Opportunity__c, Opportunity_Stage__c, ReferenceContact__c, Status__c FROM Reference__c WHERE Id = :testRef.Id];
        System.assertNotEquals(null, insertedReference, 'Reference__c record should have been inserted.');
        System.assertEquals(testMasterOpp.Id, insertedReference.Opportunity__c, 'Reference__c should reference the correct Opportunity.');
        System.assertEquals(testCon.Id, insertedReference.ReferenceContact__c, 'Reference Contact should be the correct value.');
        System.assertEquals('Happy', insertedReference.Status__c, 'Status should be "Happy".');
    }
}
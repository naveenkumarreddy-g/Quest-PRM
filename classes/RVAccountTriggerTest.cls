/****************************************

User Story 8410: Apex Triggers: Update API Version to 62 - New Class Introduced to improve code coverage for RVAccountTrigger by ETG

*****************************************/

@IsTest
public class RVAccountTriggerTest {

    @isTest
    private static void testCreateRVAccounts() {
            
        //Create test data for RV Account using RVTestDefines
        	rvpe__RVAccount__c rvAccount = new rvpe__RVAccount__c(
                Name = 'Test Account',
                rvpe__ExtAccountId__c = 1001
            );
            
                rvAccount.rvpe__Address1__c = RVTestDefines.TstValAddress1;
                rvAccount.rvpe__City__c = RVTestDefines.TstValCity;
                rvAccount.rvpe__StateProvince__c = RVTestDefines.TstValStateProvince;
                rvAccount.rvpe__ZipPostal__c = RVTestDefines.TstValZipPostal;
                rvAccount.rvpe__Country__c = RVTestDefines.TstValCountry;
                rvAccount.rvpe__Phone1__c = RVTestDefines.TstValPhone;
                rvAccount.rvpe__Fax1__c = RVTestDefines.TstValFax;
                rvAccount.rvpe__WebSite__c = RVTestDefines.TstValWebSite;
        
        Test.startTest();
        
        //Insert the RvAccount and validate the data
        insert rvAccount;
        
        rvpe__RVAccount__c InsertedRvAccount = [Select id , rvpe__City__c from rvpe__RVAccount__c where id = :rvAccount.Id];
        System.assertequals(InsertedRvAccount.rvpe__City__c , rvAccount.rvpe__City__c , 'City does not match');
        
        //Update the inserted RVAccount and Validate the Data
        InsertedRvAccount.rvpe__Phone1__c = '3453453453';
        update InsertedRvAccount;
        
        rvpe__RVAccount__c updatedRvAccount = [Select id , rvpe__City__c from rvpe__RVAccount__c where id = :InsertedRvAccount.Id];
        System.assertequals(InsertedRvAccount.rvpe__Phone1__c , '3453453453' , 'Phone does not match');

        Test.StopTest();
    }
}
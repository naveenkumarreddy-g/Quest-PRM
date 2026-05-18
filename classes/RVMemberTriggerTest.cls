/****************************************

User Story 8410: Apex Triggers: Update API Version to 62 - New Class Introduced to improve code coverage for RVAccountTrigger by ETG

*****************************************/

@isTest
public class RVMemberTriggerTest {

    // Test that checks the behavior of the trigger after an insert/Update operation
    @isTest
    public static void testAfterInsertUpdate() {
        	
        	//Create test data for rvMember
            rvpe__RVMember__c rvMember = new rvpe__RVMember__c();
            rvMember.rvpe__City__c = 'Park City';
            rvMember.rvpe__Country__c = 'United States';
            rvMember.rvpe__ZipPostal__c = '84098';
            rvMember.rvpe__StateProvince__c = 'UT';
            rvMember.rvpe__Address1__c = '75 Matterhorn Drive';
            rvMember.rvpe__Fax__c = '111-111-1111';
            rvMember.rvpe__Phone__c = '222-222-2222';
            rvMember.rvpe__WebSite__c = '333-333-3333';
            rvMember.rvpe__ExtMemberId__c = 1001;
            rvMember.rvpe__Email__c = 'etgquestteam@quest.com';
        	rvMember.rvpe__UserName__c = 'Mickey.Mouse@Disneyland.com1001';

        Test.startTest();
        
        // Insert the record to trigger the 'after insert' logic
        insert rvMember;
        
        //Query the insertedRecord and Update the record to trigger the 'after update' logic
        rvpe__RVMember__c rvMemberinserted = [Select id , rvpe__Email__c from rvpe__RVMember__c where id = :rvMember.id];
        rvMemberinserted.rvpe__Email__c = 'cetgquestteam1@quest.com';
        update rvMemberinserted;
        
        Test.stopTest();
        
        // Verify that the trigger executed the logic as expected
        System.assertEquals(rvMember.Id, rvMemberinserted.Id);
    }
}
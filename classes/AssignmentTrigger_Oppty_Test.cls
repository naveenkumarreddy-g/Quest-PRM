@isTest
public class AssignmentTrigger_Oppty_Test {
    @testsetup
    private static void setup()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskBeforeSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskAfterSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Account_Group_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('MergeLogicInResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CampaignMemberLogicInResponseTrigger', false));
        upsert switches;
    }

    @isTest static void testValidEvent() {
        Country__c c = TestGenerateData.createCountryNull('United States');
        Account a = testGenerateData.createAccount();
		Opportunity o = testGenerateData.createOpportunity(a.id);
        
        // Create a test event instance
        OpportunityAssignment__e evt = new OpportunityAssignment__e(oppty_id__c = o.id);
        
        Test.startTest();
        
        // Publish test event
        Database.SaveResult sr = EventBus.publish(evt);
            
        Test.stopTest();
                
        // Verify SaveResult value
        System.assertEquals(true, sr.isSuccess());
    }
}
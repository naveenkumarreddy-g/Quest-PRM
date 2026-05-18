/**
 * Auto Generated and Deployed by the Declarative Lookup Rollup Summaries Tool package (dlrs)
 **/
@IsTest
private class dlrs_SBQQ_SubscriptionTest
{

    //
   @testSetup static void setup() {
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{  
            new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = true),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false)
        };
        insert triggerSwitch;
    }
 
    @IsTest
    private static void testTrigger()
    {
        // Force the dlrs_SBQQ_SubscriptionTrigger to be invoked, fails the test if org config or other Apex code prevents this.
        dlrs.RollupService.testHandler(new SBQQ__Subscription__c(sbqq__quantity__c = 1));
    }
}
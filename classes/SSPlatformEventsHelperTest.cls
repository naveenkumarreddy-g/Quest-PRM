@isTest
global class SSPlatformEventsHelperTest {
    
    @testSetup
    static void setup(){
        
    }
    
    @isTest
    static void createProvisioningEventTest(){
        SSPlatformEventsHelper.createProvisioningEvent('Test', 'Test', 'Test', 'Test', 'Test', 'Test');
    }
    
    @isTest
    static void publishEventsTest(){
        Provisioning_Event__e evnt = SSPlatformEventsHelper.createProvisioningEvent('Test', 'Test', 'Test', 'Test', 'Test', 'Test');
        SSPlatformEventsHelper.publishEvents(new List<SObject>{evnt});
        SSPlatformEventsHelper.publishEventsToSalesforceEventBus(new List<SObject>{evnt});
        SSPlatformEventsHelper.publishEventsToSalesforceEventBus(evnt);
    }

}
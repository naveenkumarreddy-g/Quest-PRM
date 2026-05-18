@isTest
global class SBProvisioningHelperTest {
    
    @isTest
    static void publishAzureServiceBusEventTest(){
        Test.startTest(); 
        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201, 'Complete', '{}', null);
        Test.setMock(HttpCalloutMock.class, fakeResponse);
        SBProvisioningService.ProvisioningEventModel eventModel = new SBProvisioningService.ProvisioningEventModel('', '', '', new List<Entitlement>(), null, false);
        SBProvisioningHelper.publishAzureServiceBusEvent(JSON.serialize(eventModel), null);
        Test.stopTest();
    }
    
    @isTest
    static void publishAzureServiceBusEventSyncTest(){
        Test.startTest();
        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                 'Complete',
                                                 '{}',
                                                 null);
        Test.setMock(HttpCalloutMock.class, fakeResponse);
        SBProvisioningService.ProvisioningEventModel eventModel = new SBProvisioningService.ProvisioningEventModel('', '', '', new List<Entitlement>(), null, false);
        SBProvisioningHelper.publishAzureServiceBusEventSync(new List<SBProvisioningService.ProvisioningEventModel>{eventModel});
        Test.stopTest();
    }
    
    
    @isTest
    static void publishAzureServiceBusEventViaQueueTest(){
        Test.startTest();
        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,
                                                 'Complete',
                                                 '{}',
                                                 null);
        Test.setMock(HttpCalloutMock.class, fakeResponse);
        SBProvisioningService.ProvisioningEventModel eventModel = new SBProvisioningService.ProvisioningEventModel('', '', '', new List<Entitlement>(), null, false);
        SBProvisioningHelper.publishAzureServiceBusEventViaQueue(new List<SBProvisioningService.ProvisioningEventModel>{eventModel});
        SBProvisioningService st = new SBProvisioningService();
        st.publishRequest('', '', '', new List<Entitlement>(), true);
        SBProvisioningService.ProvisioningEventModel eventModel2 = new SBProvisioningService.ProvisioningEventModel('', '', '', '', '', '');
        Test.stopTest();
    }

}
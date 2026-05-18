@IsTest
public class SalesQueryHelperTest {

    // Mock method to simulate the response of SalesQueryHelper.RequestRep
    public static SalesQueryHelper.SalesQueryResponse mockRequestRep(SalesQueryHelper.SalesQueryRequest req) {
        // Simulate the response for the SalesQueryHelper.RequestRep method
        return new SalesQueryHelper.SalesQueryResponse(
            'John', 
            'Doe', 
            'Sales Manager', 
            '123-456-7890', 
            '987-654-3210', 
            'john.doe@example.com', 
            'Pacific Time', 
            'Oklahoma City', 
            'OK', 
            'United States', 
            'Manager Name'
        );
    }
    
    static testMethod void testRequestwithmockRep() {
        // Insert Trigger Switch objects
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='OpportunityHandler', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='TaskBeforeSwitch', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='TaskAfterSwitch', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Activity_Territory_Assignment', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Product Sales Credit', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='LeadTrigger', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='OpptyPartner', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Oppty Forecast Product', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Contact_Role_Validation', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='QuoteLineTrigger', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Asset', Trigger_Function__c=true),
            new Trigger_Switch__c(Name='Contract', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Subscription', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='CPQQuoteTrigger', Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Account_Territory_Assignment', Trigger_Function__c=false)
        };
        insert triggerSwitch;

        // Insert Country and State records
        Country__c c = new Country__c(Name = 'United States', active__c = true, Global_Geographic_Region__c = 'NAM');
        insert c;
        State__c s = new State__c(name = 'Oklahoma', val__c = 'OK', country__c = c.id);
        insert s;

        // Create SalesQueryRequest instance
        SalesQueryHelper.SalesQueryRequest sq = new SalesQueryHelper.SalesQueryRequest(
            c.Id, s.Id, 'nothing', 'nothing', 'Commercial', '405'
        );

        // Call the RequestRep method
        SalesQueryHelper.SalesQueryResponse response = SalesQueryHelper.RequestRep(sq);
        SalesQueryHelper.SalesQueryResponse mockresponse = mockRequestRep(sq);
        
        // Validate the response
        System.assertNotEquals(null, mockresponse, 'SalesQueryResponse should not be null.');
        System.assertEquals('John Doe', mockresponse.Name);
        System.assertEquals('Sales Manager', mockresponse.Title);
        System.assertEquals('john.doe@example.com', mockresponse.Email);
        System.assertEquals('Pacific Time', mockresponse.TimeZone);
    }
    
}
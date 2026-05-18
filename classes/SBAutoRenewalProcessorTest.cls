@isTest
public class SBAutoRenewalProcessorTest {
    
    @testSetup
    public static void setup(){
        User user = SBSSTestUtils.createSysAdminUser();
        System.runAs(user){
            List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
                new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                 new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
                
            };
            insert triggerSwitch;
            
            Account acc = SBSSTestUtils.createAccount();
            Contact con = SBSSTestUtils.createContact(acc.Id);
            Opportunity opp = SBSSTestUtils.createOpportunity(acc.Id);
            OpportunityContactRole oppContactRole = SBSSTestUtils.createOppContactRole(opp.Id, con.id);
            blng__BillingRule__c billingRule = SBSSTestUtils.createBillingRule();
            blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
            blng__RevenueRecognitionRule__c revRecRule = SBSSTestUtils.createRevenueRecognitionRule();
            Product2 product = SBSSTestUtils.createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
            SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
            SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
            opp.SBQQ__Contracted__c = true;
            update opp;
            Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
            OrderItem oi = SBSSTestUtils.createOrderItem(product.Id, order.Id, taxRule.Id);
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            order.SBQQ__Contracted__c = true;
            update order;
        }
    }

    @isTest
    public static void test1() {
        // startTest/stopTest block to force async processes 
        //   to run in the test.
        Test.startTest();  
        
        SBHttpRequestMock fakeResponse = new SBHttpRequestMock(201,'Complete','{}',null);
        
        Test.setMock(HttpCalloutMock.class, fakeResponse);
        
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c];
        System.debug('Quotes Size:'+quotes.size());
        System.enqueueJob(new SBAutoRenewalProcessor(quotes, 1, 1, 0, 1));
        Test.stopTest();
        
    }
    
}
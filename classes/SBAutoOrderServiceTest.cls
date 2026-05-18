@isTest
public class SBAutoOrderServiceTest {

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
    public static void processAutoOrderTest(){
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/subscription/trial';
        req.httpMethod = 'POST';
        List<String> quoteIds = new List<String>();
        SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        quoteIds.add(quote.Id);
        req.requestBody = Blob.valueOf(JSON.serialize(quoteIds));
        RestContext.request = req;
        RestContext.response = res;
        SBAutoOrderService.processAutoOrder();
        Test.stopTest();
    }
    
    @isTest
    public static void processAutoOrderExceptionTest(){
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/subscription/trial';
        req.httpMethod = 'POST';
        List<String> quoteIds = new List<String>();
        quoteIds.add('a4m2i000000k7BDAAY');
        req.requestBody = Blob.valueOf(JSON.serialize(quoteIds));
        RestContext.request = req;
        RestContext.response = res;
        SBAutoOrderService.processAutoOrder();
        Test.stopTest();
    }
    
    @isTest
    public static void processAutoOrderExceptionTestV1(){
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/order/create';
        req.httpMethod = 'POST';
        List<String> quoteIds = new List<String>();
        req.requestBody = Blob.valueOf(JSON.serialize(quoteIds));
        RestContext.request = req;
        RestContext.response = res;
        SBAutoOrderService.processAutoOrder();
        
        res = null;
         RestContext.response = res;
        SBAutoOrderService.processAutoOrder();
        
        Test.stopTest();
    }
    

    
}
@isTest
public class SBAssetServiceTestTwo {

    public static String TEST_ACC_NAME = 'TEST ACC NAME';
    public static String ASSET_NAME = 'ASSET_NAME';
    
    @testSetup
    public static void setup(){
         
        User user = TestBillingFactory.createSysAdminUser();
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
                 new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false),
                 new Trigger_Switch__c (Name = 'Asset ', Trigger_Function__c = false)
                
            };
            insert triggerSwitch;
             
            Contact con = SBSSTestUtils.createDummyContact(SBSSTestUtils.TEST_EMAIL);
            Account acc = SBSSTestUtils.createAccount(TEST_ACC_NAME, con.Id);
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
            
            Test.startTest();
            Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
            OrderItem oi = SBSSTestUtils.createOrderItem(product.Id, order.Id, taxRule.Id);
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            order.SBQQ__Contracted__c = true;
            update order;
            Asset asset = new Asset(
                Name = ASSET_NAME,
                Quantity = 2,
                Product2Id = product.Id,
                AccountId = acc.Id,
                SBQQ__OrderProduct__c = oi.Id
            );
            insert asset;
            ql.ELA_Subsumed_Asset_Ids__c = asset.Id;
            update ql;
            Test.stopTest();
        }
    }
    
    @isTest
    public static void subsumeAssetsTest(){
        Test.startTest();
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACC_NAME];
        Order order = [SELECT Id, CreatedDate, OrderCreatedDate__c, SBQQ__Quote__c, Quote_Number__c, Sales_Rep__c  FROM Order WHERE AccountId =: acc.Id];
        SBAssetService.subsumeAssets(order.Id);
        Test.stopTest();
    }
    
}
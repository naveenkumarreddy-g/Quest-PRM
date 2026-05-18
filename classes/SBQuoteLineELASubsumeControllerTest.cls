@isTest
public class SBQuoteLineELASubsumeControllerTest {

    public static String ASSET_NAME = 'TEST ASSET';
    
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
                    new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = true)
                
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
            Asset asset = new Asset(
                Name = ASSET_NAME,
                Quantity = 2,
                Product2Id = product.Id,
                AccountId = acc.Id,
                SBQQ__OrderProduct__c = oi.Id
            );
            insert asset;
        }
    }
    
    @isTest
    public static void getProductFamiliesTest(){
        Test.startTest();
        SBQuoteLineELASubsumeController abc = new SBQuoteLineELASubsumeController(); 
        SBQuoteLineELASubsumeController.getProductFamilies();
        Test.stopTest();
    }
    
    @isTest
    public static void getQuoteDetailsTest(){
        Test.startTest();
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        if(quotes.size() > 0){
            SBQuoteLineELASubsumeController.getQuoteDetails(quotes.get(0).Id);
        }
        Test.stopTest();
    }
    
    @isTest
    public static void getAssetsListTest(){
        Test.startTest();
        Account acc = [SELECT Id FROM Account WHERE Name = 'Billing Account'];
        SBQuoteLineELASubsumeController.getAssetsList(acc.Id, 'a', '', false, '','');
        Test.stopTest();
    }
    
    @isTest
    public static void subsumeAssetsSelectedTest(){
        Test.startTest();
        List<SBQQ__QuoteLine__c> qls = [SELECT Id FROM SBQQ__QuoteLine__c LIMIT 1];
        if(qls.size() > 0){
            String assetIds = '';
            List<Asset> assets = [SELECT Id FROM Asset LIMIT 1];
            if(assets.size() > 0){
                assetIds = assets.get(0).Id;
            }
            SBQuoteLineELASubsumeController.subsumeAssetsSelected(String.join(assets, ','), qls.get(0).Id);
        }
        Test.stopTest();
    }
    
}
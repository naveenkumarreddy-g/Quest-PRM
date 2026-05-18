@isTest
public class SBUpdatePOOnOrderControllerTest {
	@testSetup
    static void setup(){
        User user = SBSSTestUtils.createSysAdminUser();

        System.runAs(user){
            List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
                new Trigger_Switch__c(Name='CPQQuoteTrigger', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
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
            product.Product_Type2__c = 'MAINTENANCE RENEWAL';
            product.Product_Group__c = 'ON DEMAND MIGRATION ADVANCED SUITE';
            update product;
            SBQQ__Dimension__c dimension = new SBQQ__Dimension__c(SBQQ__Type__c='Custom', SBQQ__Product__c=product.Id, Name='Custom');
            insert dimension;
            SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
            SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
            Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
            OrderItem oi = SBSSTestUtils.createOrderItem(product.Id, order.Id, taxRule.Id);
            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
        }
    }
    
    @isTest
    public static void updatePOOnOrderComponentInitTest(){
        Order order = [SELECT Id FROM Order];
        SBUpdatePOOnOrderController.updatePOOnOrderComponentInit('8011O0000014VWDQA2');
        SBUpdatePOOnOrderController.updatePOOnOrderComponentInit(order.Id);
        SBQQ__QuoteLine__c ql = [SELECT Id, SBQQ__SegmentLabel__c FROM SBQQ__QuoteLine__c];
        SBQQ.TriggerControl.disable();
        ql.SBQQ__SegmentLabel__c = 'Year  1';
        update ql;
        SBUpdatePOOnOrderController.updatePOOnOrderComponentInit(order.Id);
        ql.SBQQ__SegmentLabel__c = 'Year  2';
        update ql;
        SBUpdatePOOnOrderController.updatePOOnOrderComponentInit(order.Id);
        SBUpdatePOOnOrderController.updatePOOnOrder(order.Id, 'Test');  
        SBQQ.TriggerControl.enable();
    }
}
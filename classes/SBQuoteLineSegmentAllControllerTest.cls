@isTest
public class SBQuoteLineSegmentAllControllerTest {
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
            Contract ct = new Contract(
                AccountId = acc.Id,
                StartDate = Date.today(),
                Status    = 'Draft'
            );
            ct.SBQQ__RenewalUpliftRate__c = 5;
            insert ct;
    
            SBQQ__Subscription__c sub = new SBQQ__Subscription__c();
            sub.SBQQ__Contract__c = ct.Id;
            sub.SBQQ__RenewalUpliftRate__c = 1;
            sub.SBQQ__Product__c = product.Id;
            sub.SBQQ__Quantity__c = 1;
            sub.SBQQ__SegmentStartDate__c = Date.today();
            sub.SBQQ__SegmentEndDate__c = Date.today().addYears(1);
            sub.SBQQ__SegmentIndex__c = 1;
            insert sub;
        }
    }
    
    @isTest
    public static void segmentOrDesegmentAllTest(){
        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        SBQuoteLineSegmentAllController.QuoteSegmentStatus resp = SBQuoteLineSegmentAllController.quoteSegmentationStatus(q.Id);
        resp.performSegmentation = true;
        SBQuoteLineSegmentAllController.segmentOrDesegmentAll(resp);
        resp.performSegmentation = false;
        SBQuoteLineSegmentAllController.segmentOrDesegmentAll(resp);
    }
    
    @isTest
    public static void segmentOrDesegmentAllTest3(){
        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        SBQuoteLineSegmentAllController.isQuoteCalculationDone(q.Id);
        SBQuoteLineSegmentAllController.isQuoteCalculationDone(null);
        try{SBQuoteLineSegmentAllController.isQuoteCalculationDone('wrongid');}catch(Exception e){}
        SBQuoteLineSegmentAllController.calculateQuote(q.Id, true);
        SBQuoteLineSegmentAllController.calculateYearOffset(Date.today(), Date.today().addDays(20));
        List<SBQQ__QuoteLine__c> kids = [SELECT Id, SBQQ__SegmentLabel__c FROM SBQQ__QuoteLine__c];
        SBQuoteLineSegmentAllController.SegmentComparator c = new SBQuoteLineSegmentAllController.SegmentComparator();
		c.compare(kids.get(0), kids.get(0));
        SBQuoteLineSegmentAllController.prorateAmount(Date.today(), Date.today().addDays(10), 10, Date.today(), Date.today().addDays(5));
    }
    
    @isTest
    public static void segmentOrDesegmentAllTest4(){
        SBQQ.TriggerControl.disable();
        SBQQ__QuoteLine__c ql = [SELECT Id, SBQQ__StartDate__c, SBQQ__EndDate__c FROM SBQQ__QuoteLine__c LIMIT 1];
        ql.SBQQ__StartDate__c = Date.today();
        ql.SBQQ__EndDate__c = Date.today().addYears(2).addDays(-1);
        update ql;
        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        try{
            SBQuoteLineSegmentAllController.QuoteSegmentStatus resp = SBQuoteLineSegmentAllController.quoteSegmentationStatus(q.Id);
            resp.performSegmentation = true;
            SBQuoteLineSegmentAllController.segmentOrDesegmentAll(resp);
        }catch(Exception e){}
        SBQQ.TriggerControl.enable();
    }
    
    @isTest
    public static void fixAmendSegmentDatesForQLBeforeInsertTest(){
        SBQQ.TriggerControl.disable();
        SBQQ__Subscription__c sub = [SELECT Id FROM SBQQ__Subscription__c LIMIT 1];
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__StartDate__c = null;
        ql.SBQQ__EndDate__c = null;
        ql.SBQQ__UpgradedSubscription__c = sub.Id;
        ql.SBQQ__SegmentIndex__c = 1;
        SBQuoteLineSegmentAllController.fixAmendSegmentDatesForQLBeforeInsert(new List<SBQQ__QuoteLine__c>{ql});
        SBQQ.TriggerControl.enable();
    }
}
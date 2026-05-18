@IsTest
private class SBQuoteTriggerHandlerTest {
    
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
            Country__c ctry = new Country__c(Name = 'United States', active__c = true, Global_Geographic_Region__c = 'NAM', Sales_Region_lvl1__c = 'NAM', sales_region_lvl2__c = 'US');
        	insert ctry;
            acc.Type = 'Government Contractor';
            acc.Country__c = ctry.Id;
            update acc;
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
            q.End_User_Account__c = acc.Id;
            update q;
            SBQQ__Quote__c q2 = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
            q2.SB_Is_Segmented_Quote__c = true;
            update q2;
            SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
            Contract testContract = new Contract(AccountId = acc.Id, Type__c = 'Other', 
                                             StartDate = Date.today(), ContractTerm = 10,
                                            SBQQ__Quote__c=q2.Id);
        	insert testContract;
            opp.SBQQ__AmendedContract__c = testContract.Id;
            update opp;
        }
    }

    @IsTest
    static void setRenewalTermAndUpliftsTest() {
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.SBQQ__StartDate__c = Date.newInstance(2026, 1, 1);
        q.SBQQ__EndDate__c   = Date.newInstance(2026, 12, 31);

        q.Business_Unit__c = SBConstants.BusinessUnit_Quest;

        Map<Id, SBQQ__Quote__c> oldMap = new Map<Id, SBQQ__Quote__c>();

        Test.startTest();
        SBQuoteTriggerHandler.setRenewalTermAndUplifts(new List<SBQQ__Quote__c>{ q }, oldMap);
        Test.stopTest();

        System.assertEquals(12, q.SBQQ__RenewalTerm__c, 'Quest BU should set RenewalTerm to 12');
    }
    
    @IsTest
    static void checkAndSetSegmentedMultiYearBooleanBasedOnOriginalTest() {
        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c WHERE SB_Is_Segmented_Quote__c = false];
        q.SBQQ__StartDate__c = Date.newInstance(2026, 1, 1);
        q.SBQQ__EndDate__c = Date.newInstance(2026, 12, 31);
		q.SBQQ__Type__c = SBConstants.QUOTE_TYPE_AMENDMENT;
        q.Business_Unit__c = SBConstants.BusinessUnit_Quest;
        q.SB_Is_Segmented_Quote__c = false;
		
        Test.startTest();
        SBQuoteTriggerHandler.checkAndSetSegmentedMultiYearBooleanBasedOnOriginal(new List<SBQQ__Quote__c>{ q });
        Test.stopTest();
    }

    @IsTest
    static void subscriptionTermMonthsTest() {
        Decimal term = SBQuoteTriggerHandler.subscriptionTermMonths(
            Date.newInstance(2026, 1, 1),
            Date.newInstance(2026, 12, 31)
        );
        System.assertEquals(12.02, term, 'Expected CPQ-style months calculation');
        System.assertEquals(null, SBQuoteTriggerHandler.subscriptionTermMonths(null, Date.today()));
        System.assertEquals(null, SBQuoteTriggerHandler.subscriptionTermMonths(Date.today(), null));
        System.assertEquals(null,SBQuoteTriggerHandler.subscriptionTermMonths(Date.newInstance(2026, 2, 1), Date.newInstance(2026, 1, 31)));
    }
    
    @IsTest
    static void updateSBQQOptionTypeAfterOrderItemCreationForFedGovTest() {
        SBQQ__QuoteLine__c ql = [SELECT Id FROM SBQQ__QuoteLine__c LIMIT 1];
        List<OrderItem> ois = new List<OrderItem>();
        ois.add(new OrderItem(SBQQ__QuoteLine__c = ql.Id));
        SBQuoteTriggerHandler.updateSBQQOptionTypeAfterOrderItemCreationForFedGov(ois);
    }
    
    @IsTest
    static void updateSBQQOptionTypeBeforeOrderingForFedGovTest() {
        SBQQ__Quote__c quote = [SELECT Id, Is_USFED__c, SB_Is_Segmented_Quote__c, SB_Split_Into_Year_Wise_Orders__c FROM SBQQ__Quote__c LIMIT 1];
        List<SBQQ__Quote__c> quotes = new List<SBQQ__Quote__c>();
        quote.SB_Is_Segmented_Quote__c = true;
        quotes.add(quote);
        SBQuoteTriggerHandler.updateSBQQOptionTypeBeforeOrderingForFedGov(quotes);
    }
}
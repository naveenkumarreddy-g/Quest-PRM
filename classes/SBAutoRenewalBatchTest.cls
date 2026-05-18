@isTest
public class SBAutoRenewalBatchTest {

    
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
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contract ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription ', Trigger_Function__c = false)
            };
            insert triggerSwitch;
            
            OrderItemTriggerHandler.triggerEnabled = false;
            
            Account acc = SBSSTestUtils.createAccount();
            Contact con = SBSSTestUtils.createContact(acc.Id);
            
            Contract ct = new Contract();
            ct.AccountId = acc.Id;
            ct.EndDate = Date.today().addDays(300);
            ct.Non_Automatic_Renewal__c = true;
            insert ct;
            
            Opportunity opp = SBSSTestUtils.createOpportunity(acc.Id);
            opp.SBQQ__RenewedContract__c = ct.Id;
            update opp;
            
            OpportunityContactRole oppContactRole = SBSSTestUtils.createOppContactRole(opp.Id, con.id);
            blng__BillingRule__c billingRule = SBSSTestUtils.createBillingRule();
            blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
            blng__RevenueRecognitionRule__c revRecRule = SBSSTestUtils.createRevenueRecognitionRule();
            Product2 product = SBSSTestUtils.createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
            SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
            SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
            opp.SBQQ__Contracted__c = true;
            update opp;
            
            q.Auto_Renewal__c = true;
            q.SBQQ__Type__c = 'Renewal';
            q.TaxCalculated__c = true;
            q.SBQQ__StartDate__c = (Date.today()).addDays(-1);
            q.SBQQ__Ordered__c = false;
            q.Initiate_Order_Creation__c = false;
            q.SBQQ__Primary__c = true;
            q.SBQQ__Status__c = 'Draft';
            q.lock_maintenance_start_end_date__c = true;
            q.SBQQ__TargetCustomerAmount__c = 200;
            q.SBQQ__Partner__c = null;
            update q;
        }
    }
    
    @isTest
    public static void testMethodMain(){
        Test.startTest();
        String qSql = 'SELECT Id FROM SBQQ__Quote__c WHERE ';
        String defaultCrieria = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_CRITERIA_DEFAULT);
        String dateRange = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_CRITERIA_DATE_RANGE);
        String quoteStatus = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_CRITERIA_QUOTE_STATUS);
        String optionalCriteria = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_CRITERIA_OPTIONAL);
        String limitRows = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_BATCH_JOB_LIMIT_RECORDS);
        
        qSql += defaultCrieria;
        if (!String.isBlank(dateRange))
            qSql += ' AND ' + dateRange;
        if (!String.isBlank(quoteStatus))
            qSql += ' AND ' + quoteStatus;
        if (!String.isBlank(optionalCriteria))
            qSql += ' AND ' + optionalCriteria;
        
        qSql += ' ORDER BY SBQQ__Account__c ';
        if (!String.isBlank(limitRows))
            qSql += limitRows;
        
        List<SBQQ__Quote__c> qts = Database.query(qSql);
		System.debug('SBAutoRenewalBatch: start: query to fetch records ' + qts.size());
        
        SBAutoRenewalBatch b = new SBAutoRenewalBatch();
        Database.executeBatch(b);
        Test.stopTest();
    }
    
}
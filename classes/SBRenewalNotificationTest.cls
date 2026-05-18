@isTest
global class SBRenewalNotificationTest {
    

    

    @testSetup
    static void setup(){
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
            
            OrderItemTriggerHandler.triggerEnabled = false;
            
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
        
        EmailTemplate validEmailTemplate = new EmailTemplate();
        validEmailTemplate.isActive = true;
        validEmailTemplate.Name = 'Contract Renewal Notification 30';
        validEmailTemplate.DeveloperName = 'Contract_Renewal_Notification_30';
        validEmailTemplate.TemplateType = 'text';
        validEmailTemplate.FolderId = UserInfo.getUserId();
        insert validEmailTemplate;
    }
    
    @isTest
    static void mainTestMethod(){
        Test.startTest();
        List<Contract> contracts = [SELECT Id, EndDate FROM Contract];
        for(Contract contract: contracts){
            contract.ContractTerm = 1;

            contract.endDate  = (Date.today()).addDays(30);
            contract.Non_Automatic_Renewal__c = true;
        }
        update contracts;

        SBRenewalNotification.mapConstants.put('AUTO_RENEWAL_NOTI_DATES', '30,60,90');
        SBRenewalNotification.mapConstants.put('AUTO_RENEWAL_NOTI_MIN_RECHECK_DAYS', '7');
        SBRenewalNotification sbRenNoti = new SBRenewalNotification();
        String sch = '0 0 23 * * ?'; 
        System.schedule('Test Territory Check', sch, sbRenNoti);
        Test.stopTest();
    }
    
   

}
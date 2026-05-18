@IsTest
private class SBRenewalNotificationBatchTest {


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
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                 new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
                
            };
            insert triggerSwitch;
            
            OrderItemTriggerHandler.triggerEnabled = false;
            
            Account acc = SBSSTestUtils.createAccount();
            acc.Contract_Renewal_Notification_Emails__c = 'Testststststststs';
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
            
            SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
            q.SBQQ__Ordered__c = false;
            update q;
            SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
            opp.SBQQ__Contracted__c = true;
            opp.SBQQ__PrimaryQuote__c = q.id;
            update opp;
            Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
            OrderItem oi = SBSSTestUtils.createOrderItem(product.Id, order.Id, taxRule.Id);


            oi.SBQQ__QuoteLine__c = ql.Id;
            oi.SBQQ__DefaultSubscriptionTerm__c=12;
            update oi;
            order.SBQQ__Contracted__c = true;
            update order;
            
            //Create Contract
            Contract contract = SBTestDataFactory.createContract(opp.id,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
            insert contract;
            
            opp.SBQQ__PrimaryQuote__c = q.Id;
            update opp;
            
            contract.SBQQ__Order__c = order.Id;
            contract.SBQQ__RenewalOpportunity__c = opp.Id;
            update contract;
        }
         
        
        /*EmailTemplate validEmailTemplate = new EmailTemplate();
        validEmailTemplate.isActive = true;
        validEmailTemplate.Name = 'Renewal Notification 30 Days Auto Renew';
        validEmailTemplate.DeveloperName = 'Renewal_Notification_30_Days_Auto_Renew';
        validEmailTemplate.TemplateType = 'html';
        validEmailTemplate.FolderId = UserInfo.getUserId();
        //validEmailTemplate.BrandTemplateId = '';
        insert validEmailTemplate;*/
    }
    
    @isTest
    static void mainTestMethod(){
        SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
            'NO_REPLY_EMAILS' => new List<SB_Constant__mdt>{
                new SB_Constant__mdt(
                    MasterLabel = 'NO_REPLY_EMAIL_OI',
                    Value__c = 'no-reply@oneidentity.com'
                ),
                    new SB_Constant__mdt(
                        MasterLabel = 'NO_REPLY_EMAIL_QUEST',
                        Value__c = 'no-reply@quest.com'
                    )
            }
        };
        Map<String, String> mapConstants = new Map<String, String>();
        mapConstants.put('AUTO_RENEWAL_NOTI_SW_MAINT_PROD_TYPES', 'MAINTENANCE RENEWAL');
        mapConstants.put('AUTO_RENEWAL_NOTI_CRITERIA', 'Id != null');
        mapConstants.put('AUTO_RENEWAL_NOTI_EMAIL_TEMPLATE_AUTO', 'Renewal Notification {days} Days{type}Auto Renew');
        mapConstants.put('AUTO_RENEWAL_NOTI_EMAIL_SUBJECT', '{days} Day {type}Renewal Notification');
        mapConstants.put('AUTO_RENEWAL_NOTIFICATION_QUEST_LOGO', 'https://www.quest.com/ecard/36951/61768/top/logo.png');
        SBRenewalNotificationBatch.mapConstants = mapConstants;
        Test.startTest();
        SBQQ__QuoteLine__c obQl = [Select id, SBQQ__Product__r.Product_Type2__c,SBQQ__Product__r.Product_Group__c from SBQQ__QuoteLine__c limit 1];
        List<Contract> contracts = [SELECT Id, EndDate FROM Contract where status = 'Draft'];
        for(Contract contract: contracts){
            contract.ContractTerm = 1;

            contract.endDate  = (Date.today()).addDays(30);
            contract.Non_Automatic_Renewal__c = true;
        }
        update contracts;
        Date endDateFrom = Date.today();
        Date endDateTo = endDateFrom.addDays(365);
        Date minLastRunDate = endDateFrom.addDays(1);
        Integer daysPriorToEnd = 30;
        
        List<String> sendEmailToEndUserForAccount = new List<String>();
        SBRenewalNotificationBatch batch = new SBRenewalNotificationBatch(endDateFrom, endDateTo, minLastRunDate, 
                                      daysPriorToEnd,
                                      sendEmailToEndUserForAccount);
        Database.executeBatch(batch);
        Contract contt = [SELECT Id, EndDate,SBQQ__Order__r.SBQQ__Quote__r.Business_Unit__c FROM Contract where status = 'Draft' limit 1];
        Set<String> productGroups = new Set<String>();
        Product2 pro = [Select id, Product_Group__c,Product_Type2__c from Product2 limit 1];
        productGroups.add(pro.Product_Group__c);
        batch.sendEmailNotification(contt,'Renewal Notification','Renewal Notification Subject',productGroups);
        //SBRenewalNotificationBatch.emailBodyBasedOnCompany('body','Quest');
        //SBRenewalNotificationBatch.emailBodyBasedOnCompany('body','One Identity');
        Test.stopTest();
        
    }
    
    @isTest
    static void mainTestMethod2(){
        
        Test.startTest();
        SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
            'NO_REPLY_EMAILS' => new List<SB_Constant__mdt>{
                new SB_Constant__mdt(
                    MasterLabel = 'NO_REPLY_EMAIL_OI',
                    Value__c = 'no-reply@oneidentity.com'
                ),
                    new SB_Constant__mdt(
                        MasterLabel = 'NO_REPLY_EMAIL_QUEST',
                        Value__c = 'no-reply@quest.com'
                    )
            }
        };
        SBQQ__QuoteLine__c obQl = [Select id, SBQQ__Product__r.Product_Type2__c,SBQQ__Product__r.Product_Group__c from SBQQ__QuoteLine__c limit 1];
        List<Contract> contracts = [SELECT Id, EndDate FROM Contract where status = 'Draft'];
        for(Contract contract: contracts){
            contract.ContractTerm = 1;

            contract.endDate  = (Date.today()).addDays(30);
            contract.Non_Automatic_Renewal__c = true;
        }
        update contracts;
        Date endDateFrom = Date.today();
        Date endDateTo = endDateFrom.addDays(365);
        Date minLastRunDate = endDateFrom.addDays(1);
        Integer daysPriorToEnd = 30;
        
        List<String> sendEmailToEndUserForAccount = new List<String>();
        SBRenewalNotificationBatch batch = new SBRenewalNotificationBatch(endDateFrom, endDateTo, minLastRunDate, 
                                      daysPriorToEnd,
                                      sendEmailToEndUserForAccount);
        Database.executeBatch(batch);
        Contract contt = [SELECT Id, EndDate,SBQQ__Order__r.SBQQ__Quote__r.Business_Unit__c FROM Contract where status = 'Draft' limit 1];
        Set<String> productGroups = new Set<String>();
        Product2 pro = [Select id, Product_Group__c,Product_Type2__c from Product2 limit 1];
        productGroups.add(pro.Product_Group__c);
        batch.sendEmailNotification(contt,'Renewal Notification','Renewal Notification Subject',productGroups);
        //SBRenewalNotificationBatch.emailBodyBasedOnCompany('body','Quest');
        //SBRenewalNotificationBatch.emailBodyBasedOnCompany('body','One Identity');
        Test.stopTest();
    }
    
     @isTest
    static void mainTestMethod3(){
    	SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
            'NO_REPLY_EMAILS' => new List<SB_Constant__mdt>{
                new SB_Constant__mdt(
                    MasterLabel = 'NO_REPLY_EMAIL_OI',
                    Value__c = 'no-reply@oneidentity.com'
                ),
                    new SB_Constant__mdt(
                        MasterLabel = 'NO_REPLY_EMAIL_QUEST',
                        Value__c = 'no-reply@quest.com'
                    )
            }
        };
		Map<String, String> mapConstants = new Map<String, String>();
        mapConstants.put('AUTO_RENEWAL_NOTI_SW_MAINT_PROD_TYPES', 'MAINTENANCE RENEWAL');
        mapConstants.put('AUTO_RENEWAL_NOTI_CRITERIA', 'Id != null');
        mapConstants.put('AUTO_RENEWAL_NOTI_EMAIL_TEMPLATE_AUTO', 'Renewal Notification {days} Days{type}Auto Renew');
        mapConstants.put('AUTO_RENEWAL_NOTI_EMAIL_SUBJECT', '{days} Day {type}Renewal Notification');
        mapConstants.put('AUTO_RENEWAL_NOTI_SUBSC_PROD_TYPES', 'SAAS');
        mapConstants.put('AUTO_RENEWAL_NOTI_SUBSC_PROD_TYPES2', 'SAAS');
        mapConstants.put('AUTO_RENEWAL_NOTIFICATION_OI_LOGO', 'https://support.oneidentity.com/Images/LogoOID.png');
        mapConstants.put('AUTO_RENEWAL_NOTIFICATION_QUEST_LOGO', 'https://support.oneidentity.com/Images/LogoOID.png');
        SBRenewalNotificationBatch.mapConstants = mapConstants;
        Test.startTest();
         SBQQ__Quote__c squote = [select id,Business_Unit__c from SBQQ__Quote__c limit 1];
        squote.Business_Unit__c ='One Identity';
        update squote;
        SBQQ__QuoteLine__c obQl = [Select id, SBQQ__Product__r.Product_Type2__c,SBQQ__Product__r.Product_Group__c from SBQQ__QuoteLine__c limit 1];
        List<Contract> contracts = [SELECT Id, EndDate FROM Contract where status = 'Draft'];
        for(Contract contract: contracts){
            contract.ContractTerm = 1;

            contract.endDate  = (Date.today()).addDays(30);
            contract.Non_Automatic_Renewal__c = true;
        }
        update contracts;
        Date endDateFrom = Date.today();
        Date endDateTo = endDateFrom.addDays(365);
        Date minLastRunDate = endDateFrom.addDays(1);
        Integer daysPriorToEnd = 30;
        
        List<String> sendEmailToEndUserForAccount = new List<String>();
        SBRenewalNotificationBatch batch = new SBRenewalNotificationBatch(endDateFrom, endDateTo, minLastRunDate, 
                                      daysPriorToEnd,
                                      sendEmailToEndUserForAccount);
        Database.executeBatch(batch);
        Contract contt = [SELECT Id, EndDate,SBQQ__Order__r.SBQQ__Quote__r.Business_Unit__c FROM Contract where status = 'Draft' limit 1];
        Set<String> productGroups = new Set<String>();
        Product2 pro = [Select id, Product_Group__c,Product_Type2__c from Product2 limit 1];
        productGroups.add(pro.Product_Group__c);
        batch.sendEmailNotification(contt,'Renewal Notification','Renewal Notification Subject',productGroups);
        //SBRenewalNotificationBatch.emailBodyBasedOnCompany('body','Quest');
        //SBRenewalNotificationBatch.emailBodyBasedOnCompany('body','One Identity');
        Test.stopTest();
    }
    
    @isTest
    static void mainTestMethod4(){
    	SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
            'NO_REPLY_EMAILS' => new List<SB_Constant__mdt>{
                new SB_Constant__mdt(
                    MasterLabel = 'NO_REPLY_EMAIL_OI',
                    Value__c = 'no-reply@oneidentity.com'
                ),
                    new SB_Constant__mdt(
                        MasterLabel = 'NO_REPLY_EMAIL_QUEST',
                        Value__c = 'no-reply@quest.com'
                    )
            }
        };
		Map<String, String> mapConstants = new Map<String, String>();
        mapConstants.put('AUTO_RENEWAL_NOTI_SW_MAINT_PROD_TYPES', 'MAINTENANCE RENEWAL');
        mapConstants.put('AUTO_RENEWAL_NOTI_CRITERIA', 'Id != null');
        mapConstants.put('AUTO_RENEWAL_NOTI_EMAIL_TEMPLATE_AUTO', 'Renewal Notification {days} Days{type}Auto Renew');
        mapConstants.put('AUTO_RENEWAL_NOTI_EMAIL_SUBJECT', '{days} Day {type}Renewal Notification');
        mapConstants.put('AUTO_RENEWAL_NOTI_SUBSC_PROD_TYPES', 'SAAS');
        mapConstants.put('AUTO_RENEWAL_NOTI_SUBSC_PROD_TYPES2', 'SAAS');
        mapConstants.put('AUTO_RENEWAL_NOTIFICATION_OI_LOGO', 'https://support.oneidentity.com/Images/LogoOID.png');
        mapConstants.put('AUTO_RENEWAL_NOTIFICATION_QUEST_LOGO', 'https://support.oneidentity.com/Images/LogoOID.png');
        SBRenewalNotificationBatch.mapConstants = mapConstants;
        Test.startTest();
         SBQQ__Quote__c squote = [select id,Business_Unit__c from SBQQ__Quote__c limit 1];
        squote.Business_Unit__c ='One Identity';
        update squote;
        SBQQ__QuoteLine__c obQl = [Select id, SBQQ__Product__r.Product_Type2__c,SBQQ__Product__r.Product_Group__c from SBQQ__QuoteLine__c limit 1];
        List<Contract> contracts = [SELECT Id, EndDate FROM Contract where status = 'Draft'];
        for(Contract contract: contracts){
            contract.ContractTerm = 1;

            contract.endDate  = (Date.today()).addDays(30);
            contract.Non_Automatic_Renewal__c = true;
        }
        update contracts;
        Date endDateFrom = Date.today();
        Date endDateTo = endDateFrom.addDays(365);
        Date minLastRunDate = endDateFrom.addDays(1);
        Integer daysPriorToEnd = 30;
        
        List<String> sendEmailToEndUserForAccount = new List<String>();
        SBRenewalNotificationBatch batch = new SBRenewalNotificationBatch(endDateFrom, endDateTo, minLastRunDate, 
                                      daysPriorToEnd,
                                      sendEmailToEndUserForAccount);
        Database.executeBatch(batch);
        Contract contt = [SELECT Id, EndDate,SBQQ__Order__r.SBQQ__Quote__r.Business_Unit__c FROM Contract where status = 'Draft' limit 1];
        Set<String> productGroups = new Set<String>();
        Product2 pro = [Select id, Product_Group__c,Product_Type2__c from Product2 where Product_Type2__c='MAINTENANCE RENEWAL' limit 1];
        pro.Product_Type2__c='SAAS';
        update pro;
        productGroups.add(pro.Product_Group__c);
        batch.sendEmailNotification(contt,'Renewal Notification','Renewal Notification Subject',productGroups);
        //SBRenewalNotificationBatch.emailBodyBasedOnCompany('body','Quest');
        //SBRenewalNotificationBatch.emailBodyBasedOnCompany('body','One Identity');
        Test.stopTest();
    }
 
    public static testmethod void testing_emailtemplatesubstitute_Quest()
    {
        test.starttest();

        string body = '{{CompanyName}}<br>' +
            '{{CompanyNameFooter}}<br>' +
            '{{CompanyNameFooter2}}<br>' +
            '{{CompanyUrl}}<br>' +
            '{{logoImageSrc}}<br>' +
            '{{FBID}}<br>' +
            '{{LinkedInId}}<br>' +
            '{{TwitterId}}<br>' +
            '{{InstagramId}}<br>';
        system.debug('body: ' + body);
        
        string ret = SBRenewalNotificationBatch.emailBodyBasedOnCompany(body,SBRenewalNotificationBatch.QUEST_COMPANY);
        system.debug('ret: ' + ret);
        
        test.stoptest();

        system.assert(ret.contains(SBRenewalNotificationBatch.QUEST_COMPANY), 'Missing quest company');
    }
   
    public static testmethod void testing_emailtemplatesubstitute_oi1()
    {
        test.starttest();

        string body = '{{CompanyName}}<br>' +
            '{{CompanyNameFooter}}<br>' +
            '{{CompanyNameFooter2}}<br>' +
            '{{CompanyUrl}}<br>' +
            '{{logoImageSrc}}<br>' +
            '{{FBID}}<br>' +
            '{{LinkedInId}}<br>' +
            '{{TwitterId}}<br>' +
            '{{InstagramId}}<br>';
        system.debug('body: ' + body);
        
        string ret = SBRenewalNotificationBatch.emailBodyBasedOnCompany(body,SBRenewalNotificationBatch.OI_COMPANY);
        system.debug('ret: ' + ret);
        
        test.stoptest();

        system.assert(ret.contains(SBRenewalNotificationBatch.OI_COMPANY), 'Missing OI company');
    }
    
    public static testmethod void testing_emailtemplatesubstitute_oi2()
    {
        test.starttest();

        string body = '{{CompanyName}}<br>' +
            '{{CompanyNameFooter}}<br>' +
            '{{CompanyNameFooter2}}<br>' +
            '{{CompanyUrl}}<br>' +
            '{{logoImageSrc}}<br>' +
            '{{FBID}}<br>' +
            '{{LinkedInId}}<br>' +
            '{{TwitterId}}<br>' +
            '{{InstagramId}}<br>';
        system.debug('body: ' + body);
        
        string ret = SBRenewalNotificationBatch.emailBodyBasedOnCompany(body,SBRenewalNotificationBatch.OI_COMPANY_NOSP);
        system.debug('ret: ' + ret);
        
        test.stoptest();

        system.assert(ret.contains(SBRenewalNotificationBatch.OI_COMPANY), 'Missing oi company');
    }    
}
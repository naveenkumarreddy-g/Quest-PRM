@isTest(seealldata=false)
public class DeleteSupportCaseAttachments_BatchTest {
     
    @TestSetup
    static void setupData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('ContentDocument',new Trigger_Switch__c(Name='ContentDocument',Trigger_Function__c=true));
        triggerSwitchMap.put('ContentDocumentLink',new Trigger_Switch__c(Name='ContentDocumentLink',Trigger_Function__c=true));

        SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);
        
        List<Support_Product__c> supportProducts = new List<Support_Product__c>();
        Support_Product__c supportProduct = new Support_Product__c();
        supportProduct.Name = 'TEST PRODUCT 1';
        supportProduct.Support_Offering__c = 'Business Critical Mandatory';
        supportProduct.Active__c = true;
        supportProduct.Siebel_Row_Id__c = 'abc123ldw';
        supportProduct.Commercial__c = true;
        supportProduct.Licensing__c = true;
        supportProduct.Product_Family__c = 'Family';
        supportProduct.Product_Group__c = 'Platform Management';
        supportProduct.Product_Line__c = 'Line';
        supportProduct.Portfolio__c = 'Quest';
		supportProducts.add(supportProduct);
        insert supportProducts;
        
        SCP_TestDataFactory.createSupportProducts(supportProducts);

        List<Account> accounts = SCP_TestDataFactory.getAccounts('Entitlement API Test', 2, true);
        Account acct = accounts[0];

        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'EntitlementAPI', 'Case Contact', 'EntitlementAPI.requestor@email.trash', '800111222', 1, true);
        Contact cnt = contacts[0];
        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, cnt.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);
        delete ts;
        
        Case cse = cases[0];
        
        system.debug('case: ' + cse);
        
        EmailMessage msg = new EmailMessage(
            FromAddress = 'test@email.junk',
            FromName = 'Junk Mail',
            Incoming = true,
            ParentId = cse.Id,
            RelatedToId = cse.Id,
            Status = '0', //new
            Subject = 'Test Email',
            TextBody = 'Test Email',
            ToAddress = 'test@junk.trash',
            IsClientManaged = true
        );
        insert msg;
       
        system.debug('emailMessage ' + msg);
        
        ContentVersion version = new ContentVersion(
            Title = 'test email',
            PathOnClient = 'testAttach.jpg',
            VersionData = Blob.valueOf('this is the test attachment')
        );
        insert version;
        
        ContentDocument cdoc = [SELECT Id, ContentSize, FileType, ParentId, PublishStatus FROM ContentDocument LIMIT 1];
		system.debug('contentDoc: ' + cdoc);
        
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId = msg.Id;  
        contentlink.ShareType= 'V';               
        contentlink.ContentDocumentId=cdoc.Id;
        contentlink.Visibility = 'AllUsers';
        insert contentlink;      
        
        system.debug('contentLink: ' + contentLink);
        
        msg = [select id, hasAttachment, parent.recordtype.developername, parent.closeddate from emailmessage];
        system.debug('emailMessage: ' + msg);
        system.debug('emailMessage recType: ' + msg.parent.recordtype.developername);
        system.debug('emailMessage closeDate: ' + msg.parent.closeddate);
    }

    public static testmethod void test_scheduler() {
        Test.startTest();
        
        // Ensure it is always a future year
        Integer year = Date.today().year() + 1; 
        String CRON_EXP = '0 0 0 3 9 ? ' + String.valueOf(year);
        
        String jobId = System.schedule('DeleteSupportCaseAttachments_Schedule', CRON_EXP, new DeleteSupportCaseAttachments_Schedule());
        
        // Get the information from the CronTrigger API object  
        CronTrigger ct = [SELECT id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        
        // Verify the expressions are the same  
        System.assertEquals(CRON_EXP, ct.CronExpression);
        
        // Verify the job has not run  
        System.assertEquals(0, ct.TimesTriggered);
        
        // Verify the next time the job will run  
        DateTime expectedDateTime = DateTime.newInstance(year, 9, 3, 0, 0, 0);
        System.assertEquals(expectedDateTime.format(), ct.NextFireTime.format());
        
        //System.assertEquals('2024-09-03 00:00:00', String.valueOf(ct.NextFireTime));
        Test.stopTest();
    }        

    public static testmethod void test_caseNotClosed() {
        DeleteSupportCaseAttachmentsBatch apBatch = new DeleteSupportCaseAttachmentsBatch(1);
        Id batchInstanceId = database.executeBatch(apBatch);
        system.debug('QSFT:AutoPurgeGenericClass:Batch Instance ID : '+ batchInstanceId);

        //These should not error out since nothing was deleted.
        Case cse = [SELECT Id, ContactId FROM Case LIMIT 1];
        EmailMessage em = [select id from emailmessage where parentId = :cse.id];
        ContentDocumentLink cm = [select id, contentDocumentId from ContentDocumentLink where linkedentityId = :em.id];
        ContentVersion cv = [select id, contentDocumentId from ContentVersion where title = 'test email'];        
        ContentDocument cd = [select id from ContentDocument where title = 'test email'];
    }
 
    public static testmethod void test_caseClosed() {

        Case cse = [SELECT Id, status, closeddate FROM Case LIMIT 1];
        cse.status = 'Closed';
        cse.Resolution__c = 'test';
        cse.SCP_Root_Cause__c = 'Testing';
        update cse;
    
        cse = [SELECT Id, status, closeddate, recordtype.developername FROM Case LIMIT 1];
        system.debug('case after: ' + cse);
        
        List<contentDocumentLink> recs = [select id, linkedentityid, contentdocumentid, sharetype, visibility
                                          from contentdocumentlink
                                          where LinkedEntityId in (select id from emailmessage 
                                                                   where parent.recordtype.developername like 'SCP%' 
                                                                   and parent.closeddate <= LAST_N_DAYS:1)];
    	system.debug('contentdocumentlink records: ' + recs);
        
        //parameter = cases have been closed for x number of days
        DeleteSupportCaseAttachmentsBatch apBatch = new DeleteSupportCaseAttachmentsBatch(1);
        Id batchInstanceId = database.executeBatch(apBatch);
        system.debug('QSFT:AutoPurgeGenericClass:Batch Instance ID : '+ batchInstanceId);
    }    
    
    public static testmethod void test_caseClosed2() {

        Case cse = [SELECT Id, status, closeddate FROM Case LIMIT 1];
        cse.status = 'Closed';
        cse.Resolution__c = 'test';
        cse.SCP_Root_Cause__c = 'Testing';
        update cse;
    
        cse = [SELECT Id, status, closeddate, recordtype.developername FROM Case LIMIT 1];
        system.debug('case after: ' + cse);
        
        List<contentDocumentLink> recs = [select id, linkedentityid, contentdocumentid, sharetype, visibility
                                          from contentdocumentlink
                                          where LinkedEntityId in (select id from emailmessage 
                                                                   where parent.recordtype.developername like 'SCP%' 
                                                                   and parent.closeddate <= LAST_N_DAYS:1)];
    	system.debug('contentdocumentlink records: ' + recs);
        
        //parameter = cases have been closed for x number of days
		Database.BatchableContext bc;
		DeleteSupportCaseAttachmentsBatch sbatch = new DeleteSupportCaseAttachmentsBatch(1);
		sbatch.execute(bc, recs);
        
        //These should not error out since nothing was deleted.
        cse = [SELECT Id, ContactId FROM Case LIMIT 1];
        EmailMessage em = [select id from emailmessage where parentId = :cse.id];
        
        //These should return nothing
        list<ContentDocumentLink> cm = [select id, contentDocumentId from ContentDocumentLink where linkedentityId = :em.id];
        system.assert(cm == null || cm.size() == 0, 'should not find document link');
        
        list<ContentVersion> cv = [select id, contentDocumentId from ContentVersion where title = 'test email'];        
        system.assert(cv == null || cv.size() == 0, 'should not find document version');
        
        list<ContentDocument> cd = [select id from ContentDocument where title = 'test email'];
        system.assert(cd == null || cd.size() == 0, 'should not find document');
    }     
    
    public static testmethod void test_caseClosed_error() {

        Case cse = [SELECT Id, status, closeddate FROM Case LIMIT 1];
        cse.status = 'Closed';
        cse.Resolution__c = 'test';
        cse.SCP_Root_Cause__c = 'Testing';
        update cse;
    
        cse = [SELECT Id, status, closeddate, recordtype.developername FROM Case LIMIT 1];
        system.debug('case after: ' + cse);
        
        List<contentDocumentLink> recs = [select id, linkedentityid, contentdocumentid, sharetype, visibility
                                          from contentdocumentlink
                                          where LinkedEntityId in (select id from emailmessage 
                                                                   where parent.recordtype.developername like 'SCP%' 
                                                                   and parent.closeddate <= LAST_N_DAYS:1)];
    	system.debug('contentdocumentlink records: ' + recs);
        
        //parameter = cases have been closed for x number of days
		Database.BatchableContext bc;
		DeleteSupportCaseAttachmentsBatch sbatch = new DeleteSupportCaseAttachmentsBatch(1);
        sbatch.fakeDeleteError = true;
		sbatch.execute(bc, recs);
        
		//Shouldn't error out         
        errorlog__c x = [select id from errorlog__c where Source__c = 'DeleteSupportCaseAttachmentsBatch:Delete' limit 1];        
    }    
    
    public static testmethod void test_caseClosed_exception() {

        Case cse = [SELECT Id, status, closeddate FROM Case LIMIT 1];
        cse.status = 'Closed';
        cse.Resolution__c = 'test';
        cse.SCP_Root_Cause__c = 'Testing';
        update cse;
    
        cse = [SELECT Id, status, closeddate, recordtype.developername FROM Case LIMIT 1];
        system.debug('case after: ' + cse);
        
        List<contentDocumentLink> recs = [select id, linkedentityid, contentdocumentid, sharetype, visibility
                                          from contentdocumentlink
                                          where LinkedEntityId in (select id from emailmessage 
                                                                   where parent.recordtype.developername like 'SCP%' 
                                                                   and parent.closeddate <= LAST_N_DAYS:1)];
    	system.debug('contentdocumentlink records: ' + recs);
        
        //parameter = cases have been closed for x number of days
		Database.BatchableContext bc;
		DeleteSupportCaseAttachmentsBatch sbatch = new DeleteSupportCaseAttachmentsBatch(1);
        sbatch.fakeException = true;
		sbatch.execute(bc, recs);

		//Shouldn't error out         
        errorlog__c x = [select id from errorlog__c where Source__c = 'DeleteSupportCaseAttachmentsBatch:Exception' limit 1];
    }     
}
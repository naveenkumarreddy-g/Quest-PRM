@isTest (seealldata=false)
public class EmailMessageTriggerHelper_Test {

    @testSetup static void setup() 
    {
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
                new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='Asset',Trigger_Function__c  =false)
                };
                    insert triggerSwitch;
        
        Account a = TestGenerateData.createAccount();
        Contact c = TestGenerateData.createContact(a.id);
        
        List<case> toIns = new list<case>();
        
        for (Schema.RecordTypeInfo rt : Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfos())
        {
            system.debug('*** ldw testSetup rt ' + rt.getDeveloperName() + ' ' + rt.getRecordTypeId());
            
            if (rt.getDeveloperName() == 'SCP_Technical_Support')
            {
                List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
                SCP_TestDataFactory.createSupportProductAttributes(supportProducts);
                
                Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
                insert ts;
                toIns.addall(SCP_TestDataFactory.getTechnicalSupportCases(a.Id, c.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 1, true));
                delete ts;
            }
            else if (rt.getDeveloperName() == 'PSO_Ops')
            {
                toIns.add(new Case(AccountId = a.id, ContactId = c.id, Status = 'New', Type = 'Order', recordtypeid = rt.getRecordTypeId()));
            }
            else
            {
                toIns.add(new Case(AccountId = a.id, ContactId = c.id, Status = 'New', recordtypeid = rt.getRecordTypeId()));
            }
        }
        
        if (toIns != null && toIns.size() > 0)
            database.insert(toIns, false);
    }
    
    static testMethod void test_RecordTypeValid()
    {
        List<RecordType> rtList = [select Id, developername from RecordType 
                         where SobjectType = 'Case' 
                         and (NOT developername like 'SCP_%') limit 1];
       
        if (rtList == null || rtList.size() == 0) return;
        
        system.debug('*** ldw test 1 record type ' + rtList[0].developername);
        
        List<case> caseList = [select id, E2CP__Case_Thread_id__c from case where recordtypeid = :rtList[0].id limit 1];
        
        if (caseList != null && caseList.size() > 0)
        {
            test.startTest();
            
            EmailMessage em = new EmailMessage();
            em.ToAddress = 'linnae.wright@quest.com';
            em.RelatedToid = caseList[0].id;
            em.HtmlBody = 'This is a test body';
            em.Subject = 'This is a test email';
            insert em;
            
            EmailMessageTriggerHelper.testcoverage();
            
            test.stopTest();
            
            em = [select id, subject, parentid, parent.e2cp__case_thread_id__c 
                  from emailmessage
                  where parentid = :caseList[0].id];
            
            system.debug('*** ldw email msg: ' + em.parentid + ' ' + em.parent.e2cp__case_thread_id__c + ' ' + em.subject);
            
            system.assert(em.subject.contains(em.parent.e2cp__case_thread_id__c), 'Thread id is missing');
        }
    }

    static testMethod void test_RecordTypeFSL()
    {
        List<RecordType> rtList = [select Id, developername from RecordType 
                         where SobjectType = 'Case' 
                         and developername = 'FSL_Scheduling' limit 1];
       
        if (rtList == null || rtList.size() == 0) return;
        
        system.debug('*** ldw test 2 record type ' + rtList[0].developername);
        
        List<case> caseList = [select id, E2CP__Case_Thread_id__c from case where recordtypeid = :rtList[0].id limit 1];
        
        if (caseList != null && caseList.size() > 0)
        {
            test.startTest();
            
            EmailMessage em = new EmailMessage();
            em.ToAddress = 'linnae.wright@quest.com';
            em.RelatedToid = caseList[0].id;
            em.HtmlBody = 'This is a test body';
            em.Subject = 'This is a test email';
            insert em;
            
            test.stopTest();
            
            em = [select id, subject, parentid, parent.e2cp__case_thread_id__c 
                  from emailmessage
                  where parentid = :caseList[0].id];
            
            system.debug('*** ldw email msg: ' + em.parentid + ' ' + em.parent.e2cp__case_thread_id__c + ' ' + em.subject);
            
            system.assert(em.subject.contains(em.parent.e2cp__case_thread_id__c), 'Thread id should be there');
        }
    }

    static testMethod void test_RecordTypeSCP()
    {
        List<RecordType> rtList = [select Id, developername from RecordType 
                         where SobjectType = 'Case' 
                         and developername like 'SCP_%' limit 1];
       
        if (rtList == null || rtList.size() == 0) return;
        
        system.debug('*** ldw test 3 record type ' + rtList[0].developername);
        
        List<case> caseList = [select id, E2CP__Case_Thread_id__c from case where recordtypeid = :rtList[0].id limit 1];
        
        if (caseList != null && caseList.size() > 0)
        {
            test.startTest();
            
            EmailMessage em2 = new EmailMessage();
            em2.ToAddress = 'linnae.wright@quest.com';
            em2.RelatedToid = caseList[0].id;
            em2.HtmlBody = 'This is a test body';
            em2.Subject = 'This is a test email';
            insert em2;
            
            test.stopTest();
            
            for (EmailMessage em : [select id, subject, parentid, parent.e2cp__case_thread_id__c 
                  from emailmessage
                  where parentid = :caseList[0].id])
            {
                system.debug('*** ldw email msg: ' + em.parentid + ' ' + em.parent.e2cp__case_thread_id__c + ' ' + em.subject);
                system.assert(!em.subject.contains(em.parent.e2cp__case_thread_id__c), 'Thread id should be missing');
            }
        }
    }

    static testMethod void test_TriggerSwitchOn()
    {
        List<RecordType> rtList = [select Id, developername from RecordType 
                         where SobjectType = 'Case' 
                         and (NOT developername like 'SCP_%') limit 1];
       
        if (rtList == null || rtList.size() == 0) return;
        
        system.debug('*** ldw test 1 record type ' + rtList[0].developername);
       
        insert new Trigger_Switch__c (Name='EmailMessage',Trigger_Function__c = true);
            
        List<case> caseList = [select id, E2CP__Case_Thread_id__c from case where recordtypeid = :rtList[0].id limit 1];
        
        if (caseList != null && caseList.size() > 0)
        {
            test.startTest();
            
            EmailMessage em = new EmailMessage();
            em.ToAddress = 'linnae.wright@quest.com';
            em.RelatedToid = caseList[0].id;
            em.HtmlBody = 'This is a test body';
            em.Subject = 'This is a test email';
            insert em;
            
            EmailMessageTriggerHelper.testcoverage();
            
            test.stopTest();
            
            em = [select id, subject, parentid, parent.e2cp__case_thread_id__c 
                  from emailmessage
                  where parentid = :caseList[0].id];
            
            system.debug('*** ldw email msg: ' + em.parentid + ' ' + em.parent.e2cp__case_thread_id__c + ' ' + em.subject);
            
            system.assert(em.subject.contains(em.parent.e2cp__case_thread_id__c), 'Thread id is missing');
        }
    }

    static testMethod void test_TriggerSwitchOff()
    {
        List<RecordType> rtList = [select Id, developername from RecordType 
                         where SobjectType = 'Case' 
                         and (NOT developername like 'SCP_%') limit 1];
       
        if (rtList == null || rtList.size() == 0) return;
        
        system.debug('*** ldw test 1 record type ' + rtList[0].developername);
       
        insert new Trigger_Switch__c (Name='EmailMessage',Trigger_Function__c = false);
            
        List<case> caseList = [select id, E2CP__Case_Thread_id__c from case where recordtypeid = :rtList[0].id limit 1];
        
        if (caseList != null && caseList.size() > 0)
        {
            test.startTest();
            
            EmailMessage em = new EmailMessage();
            em.ToAddress = 'linnae.wright@quest.com';
            em.RelatedToid = caseList[0].id;
            em.HtmlBody = 'This is a test body';
            em.Subject = 'This is a test email';
            insert em;
            
            EmailMessageTriggerHelper.testcoverage();
            
            test.stopTest();
            
            em = [select id, subject, parentid, parent.e2cp__case_thread_id__c 
                  from emailmessage
                  where parentid = :caseList[0].id];
            
            system.debug('*** ldw email msg: ' + em.parentid + ' ' + em.parent.e2cp__case_thread_id__c + ' ' + em.subject);
            
            system.assert(!em.subject.contains(em.parent.e2cp__case_thread_id__c), 'Thread id should be missing - bypass trigger');
        }
    }

    static testMethod void test_threadIdExistsInSubject()
    {
        List<RecordType> rtList = [select Id, developername from RecordType 
                         where SobjectType = 'Case' 
                         and (NOT developername like 'SCP_%') limit 1];
       
        if (rtList == null || rtList.size() == 0) return;
        
        system.debug('*** ldw test 1 record type ' + rtList[0].developername);
        
        List<case> caseList = [select id, E2CP__Case_Thread_id__c from case where recordtypeid = :rtList[0].id limit 1];
        
        if (caseList != null && caseList.size() > 0)
        {
            test.startTest();
            
            EmailMessage em = new EmailMessage();
            em.ToAddress = 'linnae.wright@quest.com';
            em.RelatedToid = caseList[0].id;
            em.HtmlBody = 'This is a test body';
            em.Subject = 'This is a test email with thread id already ' + caseList[0].e2cp__Case_Thread_Id__c + ';';
            insert em;
            
            EmailMessageTriggerHelper.testcoverage();
            
            test.stopTest();
            
            em = [select id, subject, parentid, parent.e2cp__case_thread_id__c 
                  from emailmessage
                  where parentid = :caseList[0].id];
            
            system.debug('*** ldw email msg: ' + em.parentid + ' ' + em.parent.e2cp__case_thread_id__c + ' ' + em.subject);
            
            system.assert(em.subject.contains(em.parent.e2cp__case_thread_id__c), 'Thread id is missing');
            system.assert(em.subject.countMatches(em.parent.e2cp__case_thread_id__c) == 1, 'Thread id only appears once');
        }
    }

    static testMethod void test_blankSubject()
    {
        List<RecordType> rtList = [select Id, developername from RecordType 
                         where SobjectType = 'Case' 
                         and (NOT developername like 'SCP_%') limit 1];
       
        if (rtList == null || rtList.size() == 0) return;
        
        system.debug('*** ldw test 1 record type ' + rtList[0].developername);
        
        List<case> caseList = [select id, E2CP__Case_Thread_id__c from case where recordtypeid = :rtList[0].id limit 1];
        
        if (caseList != null && caseList.size() > 0)
        {
            test.startTest();
            
            EmailMessage em = new EmailMessage();
            em.ToAddress = 'linnae.wright@quest.com';
            em.RelatedToid = caseList[0].id;
            em.HtmlBody = 'This is a test body';
            em.Subject = '';
            insert em;
            
            EmailMessageTriggerHelper.testcoverage();
            
            test.stopTest();
            
            em = [select id, subject, parentid, parent.e2cp__case_thread_id__c 
                  from emailmessage
                  where parentid = :caseList[0].id];
            
            system.debug('*** ldw email msg: ' + em.parentid + ' ' + em.parent.e2cp__case_thread_id__c + ' ' + em.subject);
            
            system.assert(em.subject == em.parent.e2cp__case_thread_id__c, 'Subject should equal thread id');
        }
    }


}
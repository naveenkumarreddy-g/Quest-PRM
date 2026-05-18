/***********************************************************************
* Copyright (C) 2014
* DELL
* All Rights Reserved
* Name: TaskAfterTriggerTest.Cls
* History:
-----------------------------------------------------------------------
* Version    Date            Author                Description
-----------------------------------------------------------------------
* 1.0        06/09/2014      Prakash Mimmaraju     Intial creation
***********************************************************************/

/**
* This is a test class for 'TaskAfterTrigger.Tgr'
*/
@isTest
public class TaskAfterTriggerTest
{
    ////
    // Used to initialize the custom settings data and initialization
    @testsetup
    static void setup()
    {
        List<Trigger_Switch__c> customSettingsOfTriggerSwitch = new List<Trigger_Switch__c>();
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Lead_Account_Group_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Lead_Territory_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Response_Account_Group_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Response_Territory_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='MergeLogicInResponseTrigger', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='CampaignMemberLogicInResponseTrigger', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Activity_Territory_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='TaskAfterSwitch', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='TaskBeforeSwitch', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='LeadTrigger', Trigger_Function__c=false) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Account', Trigger_Function__c=false) );
        insert customSettingsOfTriggerSwitch;
        
        List<NumberSetting__c> customSettingsOfNumberSetting = new List<NumberSetting__c>();
        customSettingsOfNumberSetting.add( new NumberSetting__c(Name='ResponseAssignmentBatchSize',ConfigNumber__c=21) );
        customSettingsOfNumberSetting.add( new NumberSetting__c(Name='ResponseUpdateAssignmentBatchSize',ConfigNumber__c=7) );
        insert customSettingsOfNumberSetting; 
        
       	System.runAs ( new User(Id = UserInfo.getUserId()) ) {
            User testU = [select id, Receive_Inbound_Lead_Notification__c from user where id = :userinfo.getuserid()];
            testU.Receive_Inbound_Lead_Notification__c = true;
            update testU;
        }
    }
    
    public static testMethod void testTask_Lead()
    {
        
        Product_Group__c  pgrp = TestGenerateData.createProductGroup ('Testpgrp');
        Product_Interest__c pint = TestGenerateData.createProductInterest('Testpint');
        List<country__c> Countries = TestGenerateData.createCountries();
        List<State__c> states = TestGenerateData.createStates(Countries[0]);
        //Lead testLead = TestGenerateData.createLeadUnassigned(pgrp.Id,pint.Id,'testacttype','Dell.com',Countries[0].Id,states[0].Id,'95132','96132');
        Id recid = Schema.SObjectType.Lead.RecordTypeInfosByName.get('Default Lead Record Type').RecordTypeId;
        Lead testLead = new Lead();
        testLead.RecordtypeId = recid;
        testLead.FirstName = 'Test FName';
        testLead.LastName = 'Test LName';
        testLead.Company = 'companyName';
        testLead.email = 's@test.com';
        testLead.Run_Territory_Assignment__c = true;
        testLead.Country__c = Countries[0].Id;
        testLead.State__c = states[0].Id;
        testLead.PostalCode = '95132';
        testLead.Zip_Postal_Code__c = '95132';
        testLead.Assignment_Area_Code__c = '95132';
        testLead.Account_Type_2__c = 'Commercial';
        testLead.Product_Group__c = pgrp.Id;
        testLead.Product_Interest__c = pint.Id;
        insert testLead;
        
        system.debug('leadID : ' + testLead.id);
        
        //Lead testLead = new Lead(FirstName='Test First', LastName='Test last', Company='Test Company', Email='test@dell.com');
        
        Task testTask = new Task(Subject='Test Subject', whoId=testLead.Id, Run_Activity_Assignment__c = true,
                                 recordtypeid = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Quest_Lead_Response_Task').getRecordTypeId());
        
        insert testTask;
        
        system.debug('testTask : ' + testTask);
    }
    
    public static testMethod void testTask_Case()
    {
        Product_Group__c  pgrp = TestGenerateData.createProductGroup ('Testpgrp');
        Product_Interest__c pint = TestGenerateData.createProductInterest('Testpint');
        List<country__c> Countries = TestGenerateData.createCountries();
        List<State__c> states = TestGenerateData.createStates(Countries[0]);

        Account ac = new Account();
        ac.Name = 'accName';
        ac.Street__c ='Test Street';
        ac.City__c = 'Test City';
        ac.State__c = states[0].Id;
        ac.Country__c = Countries[0].Id;
        ac.Zip_Postal_Code__c = '123';
        ac.Siebel_Row_Id__c = 'testJJ';
        insert ac;

        contact con = new contact(firstname = 'test', lastname = 'contact', accountid = ac.id);
        insert con;
        
        Case c = new Case(AccountId = ac.id, Type = 'POC', Status = 'New', ownerid = userinfo.getuserid(), recordtypeid = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByName().get('Rebills').getRecordTypeId());
        insert c;
        
        Task testTask = new Task(Subject='Test Subject 2', whatId=c.Id, whoId = con.id, CallObject='Test Call Object for Case', ownerid = userinfo.getuserid());
        insert testTask;
        
        TaskHelper.SendEmailToCaseOwner(new List<Task>{testTask}, new List<ID>{c.id});
        TaskHelper.UpdateCase(new List<Task>{testTask}, new List<ID>{c.id});
        
        TA_Default_Activity_Owner__c settings = TA_Default_Activity_Owner__c.getInstance('Default Owner');
        if(settings == null) {
            settings = new TA_Default_Activity_Owner__c();
            settings.Name = 'Default Owner';
            insert settings;
        }
        settings.Owner__c = userinfo.getUserId();
        update settings;        
    }   

}
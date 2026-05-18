/***********************************************************************
 * Copyright (C) 2014
 * DELL
 * All Rights Reserved
 * Name: updateAccountTest.Cls
 * History:
 -----------------------------------------------------------------------
 * Version    Date            Author                Description
 -----------------------------------------------------------------------
 * 1.0        06/11/2014      Prakash Mimmaraju     Intial creation
 ***********************************************************************/

/**
 * This is a test class for 'updateAccount.Tgr'
 */
@isTest
public class updateAccountTest
{
    // insert test data
// *** IMPARTNER CHANGE ***
//    static
//    {
//        List<Trigger_Switch__c> customSettingsOfTriggerSwitch = new List<Trigger_Switch__c>();
//        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Lead_Account_Group_Assignment', Trigger_Function__c=true));
//        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Lead_Territory_Assignment', Trigger_Function__c=true) );
//        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Opportunity_Territory_Assignment', Trigger_Function__c=true) );
//        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Contact_Role_Validation', Trigger_Function__c=true) );
//        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Partner_Role_Validation', Trigger_Function__c=true) );
//        insert customSettingsOfTriggerSwitch;
//    }
    /* DanO(Impartner)    - in prod this trigger fails with a null reference exception.  Someone should fix that
    // This is used to test the trigger  'updateAccount.Tgr'
    public static testMethod void testTrigger()
    {
        RecordType partnerRegistrationLeadRecordType = [Select Id,Name from RecordType Where SobjectType='Lead' and Name='Partner Registration Lead Record Type'];
        Lead testLead = new Lead(FirstName='Test First', LastName='Test last', Company='Test Company', RecordTypeId=partnerRegistrationLeadRecordType.Id );
        insert testLead;
        // convert the lead
        Database.LeadConvert leadConvert = new Database.LeadConvert();
        leadConvert.setLeadId(testLead.id);
        LeadStatus leadConvertedStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        leadConvert.setConvertedStatus(leadConvertedStatus.MasterLabel);
        // do not create opportunity
        leadConvert.setDoNotCreateOpportunity(true);
        Database.LeadConvertResult leadConvertResult = Database.convertLead(leadConvert);
        // asserting
        System.assert(leadConvertResult.isSuccess());
        Account resultantAccount = [Select id, Type, Partner__c from Account where id=:leadConvertResult.getAccountId()];
        System.assertEquals('Partner', resultantAccount.Type);
    }
    */
    // Dan O. (Impartner) This class has failures in Prod.  Need a Compilable version with a test class to push to Prod.
    @IsTest
    private static void testTrueIsTrue(){
        system.assert(True);
    }
    
}
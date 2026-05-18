/***********************************************************************
 * Copyright (C) 2014
 * DELL
 * All Rights Reserved
 * Name: TestAttachment.Cls
 * History:
 -----------------------------------------------------------------------
 * Version    Date            Author                Description
 -----------------------------------------------------------------------
 * 1.0        06/13/2014      Prakash Mimmaraju     Intial creation
 ***********************************************************************/

/**
 * This is a test class for 'Attachment.Tgr'
 */
@isTest
private class TestAttachment 
{
   // This is used to test the trigger  'Attachment.Tgr'
    static testMethod void myUnitTest() 
    {
        // John Magana 2016.04.06 PO Number is required to create or edit a Case to be your own, per OE team Email-to-Case requirements.
        Case testCase = new Case(Subject='Test Case',PO_Number__c='TestPONumber');
        insert testCase;
        Attachment testAttachment = new Attachment();
        testAttachment.Name='Test Name';
        testAttachment.Body = Blob.valueOf('Test Body');
        testAttachment.parentId = testCase.Id;
        insert testAttachment;
        String testId = testAttachment.parentId;
        testCase = [Select id, attachmentEmail__c, attachmentName__c from Case where Id=:testId ];
        System.assertEquals(testCase.attachmentEmail__c, testAttachment.Id);
        System.assertEquals(testCase.attachmentName__c, testAttachment.Name);
        delete testAttachment;
        testCase = [Select id, attachmentEmail__c, attachmentName__c from Case where Id=:testId ];
        System.assertEquals(testCase.attachmentEmail__c, null);
        System.assertEquals(testCase.attachmentName__c, null);
        
    }
}
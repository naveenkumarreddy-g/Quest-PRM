@isTest(seealldata=true) //Need to see the survey record
public class SurveyInvitationController_Test {

    private static testmethod void test1() {
        test.startTest();
        
        Account acct = new account(name = 'test account');
        insert acct;
        
        Contact con = new Contact(LastName='test lastName',FirstName='test firstName', email='linnaekw@gmail.com', phone='4055551212');
        insert con;
        
        // create support proudcts
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        // get any needed cases
        Case cse = new case();
        cse.AccountId = acct.id;
        cse.ContactId = con.id;
        cse.Description = 'HI';
        cse.Language = 'en_US';
        cse.Origin = 'Test Case Created In API';
        cse.Priority = 'Level 1';
        cse.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('SCP_Technical_Support').getRecordTypeId();
        cse.Subject = 'API Test Case';
        cse.SCP_Entitlement_Level__c = 'Standard';
        //cse.SCP_Support_Product__c = sp.Id;
        //cse.Support_Product_Version__c = version.Id;
        //cse.Support_Sub_Product__c = subproduct.Id;
        //cse.Support_Sub_Product_Module__c = module.Id;
        insert cse;
        
        Survey s = [select id, ActiveVersionId from survey where name = 'One Identity - Support Survey on Case Closure' limit 1];
		Network n = [select id from network where name = 'Support Surveys'];
        
        SurveyInvitation inv = new surveyInvitation();
        inv.surveyid = s.id;
        inv.SCP_SurveyInvitationCompany__c = 'Quest';
        inv.name = 'Test Invite';
        inv.ParticipantId = con.id;
        inv.CommunityId = n.id;
        inv.SCP_SourceObjectAPI__c = 'Case';
        inv.SCP_SourceObjectRecordId__c = cse.id;
        insert inv;
        
        
        SurveyInvitationController c = new SurveyInvitationController();
        c.setInviteId(inv.id);
        c.setSurveyURL('www.cnn.com');
        c.getInviteId();
        c.GetQuestionChoices();
        c.getSurveyURL();
        c.getTheCase();
        
        test.stopTest();
    }
}
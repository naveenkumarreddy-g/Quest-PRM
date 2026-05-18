@isTest(seealldata=true)
public class PSOCustomerSurvey_ProjectControllerTest {

    private static testMethod void test1() {
        
        QSI_TestDataHelper.init();

        Contact con = new Contact(LastName='test lastName',FirstName='test firstName', email='linnaekw@gmail.com', phone='4055551212');
        insert con;
        
        pse__Proj__c proj = QSI_TestDataHelper.createProject(true, 'Time and Materials');
        Survey s = [select id, ActiveVersionId from survey where name = 'PSO Project Satisfaction Survey' limit 1];
		Network n = [select id from network where name = 'Support Surveys'];
        
        SurveyInvitation inv = new surveyInvitation();
        inv.surveyid = s.id;
        inv.SCP_SurveyInvitationCompany__c = 'Quest';
        inv.name = 'Test Invite';
        inv.ParticipantId = con.id;
        inv.CommunityId = n.id;
        inv.SCP_SourceObjectAPI__c = 'pse__Proj__c';
        inv.SCP_SourceObjectRecordId__c = proj.id;
        inv.SourceObject_Project__c = proj.id;
        insert inv;
        
        inv = [select id, InvitationLink, SCP_InvitationLinkCopy__c from surveyInvitation where id = :inv.id limit 1];
        inv.SCP_InvitationLinkCopy__c = inv.InvitationLink + '&guestUserLang=en_US';
        update inv;
        
        surveySubject subj = new SurveySubject();
        subj.name = 'some name';
        subj.ParentId = inv.id;
        subj.subjectId = proj.id;
        insert subj;

        //Cannot create survey response :-(

        test.startTest();
        
        PSOCustomerSurvey_ProjectController.getProject();
        PSOCustomerSurvey_ProjectController.Project p1 = new PSOCustomerSurvey_ProjectController.Project(null);
        PSOCustomerSurvey_ProjectController.Project p2 = new PSOCustomerSurvey_ProjectController.Project(new pse__Proj__c());
        PSOCustomerSurvey_ProjectController.projectId = proj.id;
        PSOCustomerSurvey_ProjectController.getProject();
        
        PSOCustomerSurvey_ProjectController.getResponse();
        
        PSOCustomerSurvey_ProjectController.invitationId = inv.id;
        PSOCustomerSurvey_ProjectController.getResponse();
        PSOCustomerSurvey_ProjectController.Response r = new PSOCustomerSurvey_ProjectController.Response(new SurveyQuestionResponse());
        
        test.stopTest();
    }
}
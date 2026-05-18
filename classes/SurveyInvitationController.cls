public class SurveyInvitationController {
    public id inviteId;
    public void setInviteId (id s) {
        inviteId = s;
    }
    public id getInviteId () {
    	return inviteId;
    }
    
    public string surveyURL;
    public void setSurveyURL (string s) {
        surveyURL = s;
    }
    public string getSurveyURL () {
    	return surveyURL;
    }
    
    // ********* for the survey question *********
    public map<integer, QuestionChoice> questionChoices; 
    
    public class QuestionChoice {
        public string surveyURL {get;set;}
        public string question {get;set;}
        public string questionId {get;set;}
        public string choice {get;set;}
        public string choiceId {get;set;}
    }

    // ********* for the case detail *********
    public CaseDetail theCase;
    
    public class CaseDetail {
        public string CaseNumber {get; set;}
        public string Subject {get; set;}
        public string SupportProductName {get; set;}
        public DateTime ClosedDate {get; set;}
        public string OwnerName {get; set;}
    }
    
	// ******************************************
	    
    public Map<integer, QuestionChoice> GetQuestionChoices() {
    	questionChoices = new map<integer, QuestionChoice>();

        system.debug('inviteId ' + inviteId);
        system.debug('inviteURL ' + surveyURL);
        
        if (!string.isBlank(inviteId)) {            
            //Need the survey invitation to get the survey ID
            SurveyInvitation inv = [select id, surveyid from surveyInvitation where id = :inviteId];
            Survey s = [select id, activeVersionId from Survey where id = :inv.surveyId];
            
            system.debug('survey ' + s);
            
            //Get the first question for the active version of that survey
            SurveyQuestion q = [select id, name, developername 
                                from SurveyQuestion where SurveyVersionId = :s.activeVersionId
                               order by PageDisplayOrder, QuestionOrder limit 1];
            
            system.debug('question ' + q);
            
            //Get the response choices
            integer iCt = 0;
            for (SurveyQuestionChoice c : [select id, name, developername 
                                           from SurveyQuestionChoice where QuestionId = :q.id
                                          order by name])
            {
                QuestionChoice ret = new QuestionChoice();
		        ret.surveyURL = surveyURL;
                ret.question = q.Name;
                ret.questionId = q.developerName;
                
                string val = c.name;
                if (!string.isblank(val)) val = val.removeEnd('.0');
                ret.choice = val;
                
                ret.choiceId = c.developerName;
                questionChoices.put(iCt, ret);
                
                iCt++;
                system.debug('found ' + ret);
            }
    	}
    
        system.debug('leaving');
        return questionChoices;
    }

    public CaseDetail getTheCase() {
        theCase = new CaseDetail();
        
        if (!string.isBlank(inviteId)) {            
            //Need the survey invitation to get the survey ID
            SurveyInvitation inv = [select id, SCP_SourceObjectAPI__c, SCP_SourceObjectRecordId__c 
                                    from surveyInvitation where id = :inviteId 
                                         and SCP_SourceObjectAPI__c = 'Case' and SCP_SourceObjectRecordId__c != '' limit 1];
            
            string caseId = inv.SCP_SourceObjectRecordId__c;
            Case c = [select id, CaseNumber, Subject, SCP_Support_Product__r.Name, ClosedDate, Owner.Name from case where id = :caseId limit 1];
			
            theCase.CaseNumber = c.CaseNumber;
            theCase.Subject = c.Subject;
            theCase.SupportProductName = c.SCP_Support_Product__r.Name;
            theCase.ClosedDate = c.ClosedDate;
            theCase.OwnerName = c.Owner.Name;     
        }
        
        return theCase;
    }
}
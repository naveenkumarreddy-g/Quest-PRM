public class PSOCustomerSurvey_ProjectController {
    
    //********** Project Output **********
    public static String projectId {get;set;}
    public static Boolean isInternal {get;set;}

    public static Project getProject()
    {
        //projectId = 'aJ58I000000CmJxSAK';  //<--for testing layout on email template
        system.debug('in getProject: ' + projectId + ', ' + isInternal);
        
        Project ret = new Project(null);
        for (pse__Proj__c proj : [SELECT Id, pse__Project_ID__c, pse__Account__r.Name, QSI_Ship_To_Contact__c, 
                                  pse__Project_Manager__r.Name, pse__Practice__r.Name, pse__End_Date__c,
                                  pse__region__r.name
                                  FROM pse__Proj__c 	
                                  WHERE id =: projectId limit 1]) 
                                  
        {
            ret = new Project(proj);
        }
        
        return ret;
    }
    
    public class Project {
        public string projectNum {get;set;}
        public string account {get;set;}
        public string contact {get;set;}
        public string manager {get;set;}
        public string practice {get;set;}
        public date endDate {get;set;}
        public string region {get;set;}
        
        public Project(pse__Proj__c p) {
            if (p == null) return;
            
            this.projectNum = p.pse__Project_ID__c;
            this.account = p.pse__Account__r.name;
            this.contact = p.QSI_Ship_To_Contact__c;
            this.manager = p.pse__Project_Manager__r.Name;
            this.practice = p.pse__Practice__r.Name;
            this.endDate = p.pse__End_Date__c;
            this.region = p.pse__Region__r.Name;
        }
    }
    
    //********** Response Output **********
    public static Id responseId {get;set;}
    public static Id invitationId {get;set;}
    public static string projectURL {get;set;}
    public static string responseURL {get;set;}
    
    public static List<Response> getResponse()
    {
        //invitationId = '0Ki8I0000000Gc2SAE';  //<--for testing layout on email template
        system.debug('in getResponse: ' + invitationId);

        list<Response> ret = new list<Response>();

		if (invitationId == null) 
        {
            //provide sample question / answer for the email template viewer
            ret.add(new Response('sample question 1', 'simple answer', 'Choice'));
            ret.add(new Response('sample question 2', 'multiline answer\nline 2\n\nline 3', 'String'));
            ret.add(new Response('sample question 3', 'true', 'Boolean'));
            ret.add(new Response('sample question 4', 'false', 'Boolean'));
            ret.add(new Response('sample question 5', 'single line answer', 'String'));
            return ret;
        }
        
        //Need the project ID for the links
        for (SurveyInvitation inv : [select id, SourceObject_Project__c from SurveyInvitation where id = :invitationId limit 1]) 
        {
        	projectId = inv.SourceObject_Project__c;
        }
        
        //Get the survey response, apparently there is only one "completed" one per invitation because it tells you you can't take it twice
        for (SurveyResponse sr : [select id from surveyResponse where InvitationId = :invitationId and Status = 'Completed' limit 1])
        {
        	responseId = sr.id;
        }
        
        //Get the questions & responses
        for (SurveyQuestionResponse qr : [SELECT Id, Question.QuestionName, ResponseValue, Datatype, QuestionChoiceId
                                  		FROM SurveyQuestionResponse WHERE responseId =: responseId
                                         order by Question.PageDisplayOrder, Question.QuestionOrder]) {
            ret.add(new Response(qr));
        }
        
        //need URL links for email template.  Since this is being called when the user finishes the survey, the "org" is actually
        //the survey site.  Need to slightly modify the URL to be our instance.
        //		https://questsoftware--svcdev1.sandbox.lightning.force.com/		<-- should be
		//		https://questsoftware--svcdev1.sandbox.my.site.com/				<-- is

        string baseURL = URL.getOrgDomainURL().toExternalForm();
        baseURL = baseURL.replace('my.site.com', 'my.salesforce.com');
        responseURL = baseURL + '/' + responseId;
        projectURL = baseURL + '/' + projectId;
        
        return ret;
    }
    
    public class Response {
        public string question {get;set;}
        public string answer {get;set;}
        public string choices {get;set;}
        public list<string> multiLine {get;set;}
        public string dataType {get;set;}
        
        public Response(string q, string a, string t)
        {
            this.question = q;
            this.answer = a;
            this.dataType = t;
			translateAnswer();
        }
        public Response(SurveyQuestionResponse qr) {
            if (qr == null) return;
            
            this.question = qr.Question.QuestionName;
            this.answer = qr.ResponseValue;
            this.dataType = qr.Datatype;
            this.choices = qr.QuestionChoiceId;
            translateAnswer();
        }
        
        private void translateAnswer() {
            if (this.Datatype == 'Boolean') this.answer = (this.answer == 'true' ? 'Yes' : 'No');
            if (this.Datatype == 'String' && string.isblank(this.choices)) {
            	this.Datatype = 'LongText';
                this.multiLine = new list<string>();
                this.answer = '"' + this.answer + '"';
                this.multiLine.addall(this.answer.split('\n'));
            }
        }
    }    

}
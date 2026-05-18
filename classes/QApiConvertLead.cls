/***************************************************************************************************************
 * Created By   : Hanh Tong
 * Created Date : 05/05/2020
 * Description	: Use in Quest Api (https://api.quest.com/lead) to convert a lead to a contact in the subscription workflow
 ***************************************************************************************************************/
@RestResource(urlMapping='/qapiconvertlead/*')
global class QApiConvertLead{
     
    global class QApiLeadConvertResult
	{
        public boolean success {get;set;}
        public string id {get;set;}
        public List<string> errors {get;set;}
	}
    
     @HttpPost
	global static QApiLeadConvertResult convertLeadforSubscription(string leadId, string placeHolderAccountId)
    {
        Lead lead = [select Id from Lead where Id = :leadId];
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(lead.Id);
        lc.setAccountId(placeHolderAccountId);
        lc.setConvertedStatus('Converted');
		lc.setDoNotCreateOpportunity(true);
        Database.LeadConvertResult lcr = Database.convertLead(lc, true);
		string contactId = lcr.getContactId();
        QApiLeadConvertResult result = new QApiLeadConvertResult();
        if (lcr.isSuccess())
        {  
            result.success = true;
            result.id = contactId;        }
        else
        {
            result.success = false;
        }
        return result;
    }
      
}
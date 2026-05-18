global without sharing class LeadHelper {
	
	public class LeadConvertException extends Exception {}
    
	/**
	 * @description: get Account by MDM Id - used by the LeadConvert LWC 
	 * @return: Account - account matching the MDM id
	 */
	@AuraEnabled(cacheable=true)
	public static Account getAccountByMDMId(String mdmAccountId) {

		Account a;
		List<Account> accts = [SELECT Id, Name, MDM_ID__c from Account where MDM_ID__c=: mdmAccountId LIMIT 1];
		if (accts.size() == 1) {
			a = accts[0];
		}
		return a;
	}

	/**
	 * @description: convert lead
	 * @return: leadConvertResonse, contact id and opp id if opp creation was enabled.
	 */
	@AuraEnabled(cacheable=false)
	public static leadConvertResonse convertLead(String leadId, String accountId, String contactId, String oppId, Boolean noOpp) {

		leadConvertResonse res = new leadConvertResonse();

        try {
            LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
    
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(leadId);
            lc.setAccountId(accountId);
            if (contactId != null)
                lc.setContactId(contactId);
            if (noOpp==true)
                lc.setDoNotCreateOpportunity(true);
            else if (oppId != null)
                lc.setOpportunityId(oppId);
            lc.setConvertedStatus(convertStatus.MasterLabel);
            
            Database.LeadConvertResult lcr = Database.convertLead(lc);
    
            res.success = lcr.isSuccess();
            res.contactId = lcr.getContactId();
            res.oppId = lcr.getOpportunityId();
            res.msg = '';
        } catch (Exception ex)
        {
            //ADO 18193 cannot just show generic error then have dev do debug logs to figure out it's something
            // the user could have fixed themselves.  Show an actual error message.  
            system.debug('LeadConver error: ' + ex.getMessage() + ' ' + ex.getStackTraceString());
            string msg = ex.getMessage();
            if (!string.isblank(msg) && msg.contains('RECORD_IN_USE_BY_WORKFLOW'))
                msg = 'There is a pending workflow action on this lead, please wait and try again.';
            res.success = false;
            res.msg = msg;
            res.contactId = '';
            res.oppId = '';
        }
        
		return res;
	}


	public class leadConvertResonse{
		@AuraEnabled
		public Boolean success {set;get;}
		@AuraEnabled
		public String contactId {set;get;}
		@AuraEnabled
		public String oppId {set;get;}
        @AuraEnabled
        public String msg {set;get;}
	}
}
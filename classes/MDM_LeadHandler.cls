public without sharing class MDM_LeadHandler {
	
	/**
	 * Lead autoconversion test - LeadTriggerTest
	 */
	/*public static void autoConvert(List<Lead> newLeads, Map<Id, Lead> oldLeads) {
		
		if(newLeads.size()>0){
			list<Database.LeadConvert> leadConverts = new List<Database.LeadConvert>();
			User u = [select Id, Name from User where Id =: UserInfo.getUserId()];
			LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
			for (Lead l : newLeads){

				if ((l.Status=='EDQ Qualified' || l.Status=='EDQ Qualification') && (l.MDM_Account_Id__c!=NULL && l.MDM_Account_Id__c != oldLeads.get(l.Id).MDM_Account_Id__c)) {
					System.debug('AutoConverting Lead in EDQ Qualification');
					List<Account> Acct = [SELECT id, MDM_ID__c from Account where MDM_ID__c=: l.MDM_Account_Id__c];
					if(Acct.size()>0){
						Database.LeadConvert lc = new Database.LeadConvert();
						lc.setLeadId(l.id);
						lc.setAccountId(Acct[0].id);
						lc.setConvertedStatus(convertStatus.MasterLabel);
						string Owner= l.OwnerId;
						if(Owner.startsWith('00G'))
						lc.setOwnerId(u.id);
						else
						lc.setOwnerId(l.OwnerId); 
						leadConverts.add(lc);
						//	Database.LeadConvertResult lcr = Database.convertLead(lc);  
					}
				}
			}

			if (!leadConverts.isEmpty()) {
				List<Database.LeadConvertResult> lcr = Database.convertLead(leadConverts);
			}
		}
	}*/
	
   //Call MDM service with Lead Account details
	public static void CalloutMDM(set<id> newLeads){
	   if(newLeads.size()>0) {
		   CallMDMService(newLeads);
			
	   }
		  
	}
	@future(callout=true)
	public static void CallMDMService(Set<Id> LeadIds){
		string Response;
		list<Lead> UpdLeads= new List<Lead>();
		list<Lead> LeadRecs=[select id,Company,city__c,Industry__c,Industry, Website,Street__c,Country_Name__c,PostalCode,Zip_Postal_Code__c, Phone,State_Name__c,MDM_Service_Status__c,Federal_Account__c from lead where id =:LeadIds];
		if(LeadRecs.size()>0){
		  for (Lead LdRec: LeadRecs){
				AccountSearchInMDM.SearchDTO params= new AccountSearchInMDM.SearchDTO();
				params.companyName = LdRec.Company;
				params.city= LdRec.city__c;
				params.street= LdRec.Street__c;
				params.country= LdRec.Country_Name__c;
				params.postalCode= LdRec.Zip_Postal_Code__c;
				params.phone= LdRec.Phone;
				params.state= LdRec.State_Name__c;
				params.securityGroup= LdRec.Federal_Account__c? 'Federal':'Non-Federal';
				params.sourceID = LdRec.Id;
				params.sourceSystem = 'SFDC';
				params.sourceObject= 'Lead';
              	if(LdRec.Industry!='' && LdRec.Industry!= null)
                   params.industry = LdRec.Industry;
              	else
              	params.industry = LdRec.Industry__c;
              	params.website	= LdRec.Website;
			  System.debug('Call Parameters: ' +  params);
			  Response = AccountSearchInMDM.CallMDMService(params);
				if(string.isNotEmpty(Response)){
				   LdRec.MDM_Service_Status__c= Response; 
					if(Response.contains('|')){
						System.debug('MDM_ID: ' + response.substringBetween('|', '|')); 
					   LdRec.MDM_Account_Id__c= response.substringBetween('|', '|');
					}
					UpdLeads.add(LdRec); 
				}
			}  
			if(UpdLeads.size()>0)
				update UpdLeads;
		}
	}
	

}
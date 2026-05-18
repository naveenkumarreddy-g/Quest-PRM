/***************************************************************************************************************
Name : ValidateAddress 
Created By : Abhishek (Appirio Offshore)
Created Date : 1st March, 2011
Related PR   : PR-08498
Description : Used to validate Lead address fields.
***************************************************************************************************************/

global class ValidateAddress 
{
	@InvocableMethod(label='Validation Address for Lead')
	global static List<ValidateAddressForLeadResponse> validateAddressForLead(List<ValidateAddressForLeadRequest> request) {
		ValidateAddressForLeadRequest req = request[0];

		List<ValidateAddressForLeadResponse> responses = new List<ValidateAddressForLeadResponse>();
		
		ValidateAddressForLeadResponse res = new ValidateAddressForLeadResponse();
		res.message = ValidateAddress.validateAddressForLead(req.leadId, req.profileName);
		responses.add(res);
		
		return responses;
	}

	global class ValidateAddressForLeadRequest {
		@InvocableVariable(label='Lead Id' required=true)
		global ID leadId;

		@InvocableVariable(label='Profile Name' required=true)
		global String profileName;
	}

	global class ValidateAddressForLeadResponse {
		@InvocableVariable(label='Message')
		global String message;
	}






    WebService static string validateAddressForLead(Id leadId, String profileName) {
    	String message = 'SUCCESS';
    	
		List<Lead> leadList = [Select Zip_Postal_Code__c, Street__c, State__r.VAL__c, State__r.Name, State__c, Country__r.Name, Country__c, City__c From Lead where Id =: leadId ];
//		System.debug('leadList[0].Country__r.Name:::'+leadList[0].Country__r.Name);
//		System.debug('leadList[0].Zip_Postal_Code__c:::'+leadList[0].Zip_Postal_Code__c);
		
		try{
			if(leadList.size()>0 && profileName!='Quest Integration Only' && leadList[0].Country__r.Name != null){
				List<CountryNames__c> listCountries = CountryNames__c.getall().values();
				System.debug('listCountries:::'+listCountries);
				for(Integer i=0;i<listCountries.size();i++){
					System.debug('listCountries[i]:::outer::'+listCountries[i]);
					List<String> listSpittedCountries = listCountries[i].CountryNames__c.split(';',0);
					for(Integer j=0;j<listSpittedCountries.size();j++){
						System.debug('listSpittedCountries[j]:::'+listSpittedCountries[j]);
						if(listSpittedCountries[j].equals(leadList[0].Country__r.Name) && listCountries[i].Condition__c && leadList[0].Zip_Postal_Code__c != null){
						//System.debug('listCountries[i]:::inner if'+listCountries[i]);
						return listCountries[i].ErrorMessage__c;
						
					}
					else if(listSpittedCountries[j].equals(leadList[0].Country__r.Name) && !listCountries[i].Condition__c && (leadList[0].Zip_Postal_Code__c == null || !Pattern.matches(listCountries[i].Regex__c+((listCountries[i].Regex2__c) == null ? '' : listCountries[i].Regex2__c),leadList[0].Zip_Postal_Code__c))){
						//System.debug('listCountries[i]:::inner if'+listCountries[i]);
						return listCountries[i].ErrorMessage__c;
					}
					}
					
				}
				return message;
				
			}else if (leadList.size() == 0){
				message = 'Lead list size is 0';
			}else if (profileName == 'Quest Integration Only'){
				message = 'Profile is \'Quest Integration Only\'';
			}
            else
            {
				message = 'Country and/or State is required.';
			}
		}catch (Exception ex){
			message = ex.getMessage();
		}
		
		return message;
}             

}
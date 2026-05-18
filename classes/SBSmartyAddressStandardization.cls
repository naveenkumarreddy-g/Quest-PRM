public class SBSmartyAddressStandardization {
    public static final List<String> UNITED_STATES_CODES = new List<String>{'USA', 'US', 'United States'};
    public class SBSmartyAddressModel{
        @AuraEnabled
        public String street{set;get;}
        @AuraEnabled
        public String street2{set;get;}
        @AuraEnabled
        public String city{set;get;}
        @AuraEnabled
        public String state{set;get;}
        @AuraEnabled
        public String zipcode{set;get;}
        @AuraEnabled
        public String country{set;get;}
        @AuraEnabled
        public String address_text{set;get;}
        @AuraEnabled
        public String validationStatus{set;get;}
        @AuraEnabled
        public Map<String, String> components{set;get;}
    }
    public static String getValidatedString(String add){
        return String.isNotBlank(add) ? EncodingUtil.urlEncode(add, 'UTF-8') : '';
    }
    public static String getNonNullString(String add){
        return String.isNotBlank(add) ? add : '';
    }
	public static HttpResponse addressVerificationAPICallout(String street, String street2, String city, String state, String zipCode, String country, Boolean isUS) {
        Http http = new Http();
        HttpRequest httpRequest = new HttpRequest();
        HttpResponse httpResponse = new HttpResponse();
       	String masterLabel = isUS ? 'SB_Smarty_Address_Verify_API_US' : 'SB_Smarty_Address_Verify_International';
        List<SB_Rest_Service_Setting__mdt> sbRestServices = [SELECT End_Point__c, HttpMethod__c, Access_Key_Name__c, Access_Key__c, 
            Base_Domain__c FROM SB_Rest_Service_Setting__mdt WHERE MasterLabel = :masterLabel];
       if(sbRestServices.size() > 0){
            SB_Rest_Service_Setting__mdt sbRestService = sbRestServices.get(0);
            String sharedAccessKeyName = sbRestService.Access_Key_Name__c;
            String sharedAccessKey = sbRestService.Access_Key__c;
            String getUrl = sbRestService.Base_Domain__c+sbRestService.End_Point__c+'&auth-id='+sharedAccessKeyName+'&auth-token='+sharedAccessKey;
            if(isUS){
                getUrl += '&street='+getValidatedString(street)+'&street2='+getValidatedString(street2)+'&city='+getValidatedString(city)+'&state='+getValidatedString(state)+'&zipcode='+getValidatedString(zipCode)+'&candidates=10&match=enhanced';
            }else{
                getUrl += '&country='+getValidatedString(country)+'&address1='+getValidatedString(street)+'&locality='+getValidatedString(city)+'&administrative_area='+getValidatedString(state)+'&postal_code='+getValidatedString(zipCode)+'&geocode=true';
            }
            httpRequest.setEndpoint(getUrl);
            httpRequest.setMethod(sbRestService.HttpMethod__c);
            // sending a string, and content type doesn't seem to matter here
            httpRequest.setHeader('Content-Type', 'application/json');
            if(!Test.isRunningTest()){
                httpResponse = http.send(httpRequest);
                system.debug(httpResponse);
            }else{
                httpResponse = new HttpResponse();
               // httpResponse.setBody('[{"delivery_line_1": "1","last_line": "S","address1": "", "address2": "", "components": {}}]');
                httpResponse.setBody('[{"delivery_line_1": "100 Ashford Gables","last_line": "Georgia","address1": "Test1", "address2": "Test2", "components": {"primary_number":"100","street_name":"Ashford","street_suffix":"Gables","city_name":"Dunwoody","default_city_name":"Dunwoody","state_abbreviation":"GA","zipcode":"30338"},"analysis":{"dpv_match_code":"D","dpv_footnotes":"AAN1","dpv_cmra":"N","dpv_vacant":"N","dpv_no_stat":"Y","active":"Y","footnotes":"H#","enhanced_match":"postal-match,missing-secondary"}}]');
                httpResponse.setStatusCode(200);
            }
            System.debug(httpResponse.getStatusCode());
            System.debug(httpResponse.getBody());
        }
        return httpResponse;
    }
    @AuraEnabled
    public static SBSmartyAddressModel verifyAddressForLead(String street, String street2, String city, String state, String zipCode, String country) {
        Boolean isUS = false;
         map<string, string> SFToSmartyMap= new Map<string, string>();
        map<string, string> SmartyToSFMap= new map<string, string>();
        if(String.isNotBlank(country)){
            for(String cntry: UNITED_STATES_CODES){
                if(country.equalsIgnoreCase(cntry)){
                    isUS = true;
                    break;
                }
            }
        }
       
    
        if(!isUS ){
            list<SFDC_Smarty_Int_Countries_Mapping__mdt> SFDCSMartyMapping= [select DeveloperName,MasterLabel,Smarty_Country_Name__c from SFDC_Smarty_Int_Countries_Mapping__mdt];
            
            if(SFDCSMartyMapping.size()>0){
                for(SFDC_Smarty_Int_Countries_Mapping__mdt rec: SFDCSMartyMapping){
                SFToSmartyMap.put(rec.MasterLabel, rec.Smarty_Country_Name__c);
                SmartyToSFMap.put(rec.Smarty_Country_Name__c, rec.MasterLabel);
            }
            } 
        }
         if(SFToSmartyMap.size()>0 && SFToSmartyMap.get(country)!='' && SFToSmartyMap.get(country)!=null)
                 country= SFToSmartyMap.get(country);
        HttpResponse httpResponse = addressVerificationAPICallout(street, street2, city, state, zipCode, country, isUS);
        if(httpResponse != null && httpResponse.getStatusCode() == 200){
            String respString = httpResponse.getBody();
            SBSmartyAddressModel address = new SBSmartyAddressModel();
            List<Object> smartyResponse = (List<Object>)JSON.deserializeUntyped(respString);
            if(!smartyResponse.isEmpty()){
                Map<String, Object> responseModel = (Map<String, Object>)smartyResponse.get(0);
                if(isUS){
                    String address1 = (String)responseModel.get('delivery_line_1');
                    String address2 = (String)responseModel.get('last_line');
                    address.address_text = (String.isNotBlank(address1) ? address1 : '')+' '+(String.isNotBlank(address2) ? address2 : '');
                    Map<String, String> components = (Map<String, String>)JSON.deserialize(JSON.serialize(responseModel.get('components')), Map<String, String>.class);
                    Set<String> streetKeys = new Set<String>{'urbanization', 'primary_number', 'street_name', 'street_predirection', 
                        'street_postdirection', 'street_suffix', 'secondary_number', 'secondary_designator'};
                    List<String> addressStreetDetails = new List<String>();
                    for(String key: streetKeys){
                        String localVal = getNonNullString(components.get(key));
                        if(String.isNotBlank(localVal)){
                            addressStreetDetails.add(localVal);
                        }
                    }
                    address.street = String.isNotBlank(address1) ? address1 : String.join(new List<String>{getNonNullString(components.get('primary_number')), getNonNullString(components.get('street_predirection')), 
                        getNonNullString(components.get('street_name')), getNonNullString(components.get('street_postdirection')), getNonNullString(components.get('street_suffix')),
                        getNonNullString(components.get('secondary_number')), getNonNullString(components.get('secondary_designator'))}, ' ');
                    address.street2 = '';
                    address.city = getNonNullString(components.get('city_name'));
                    if(String.isBlank(address.city)){
                        address.city = getNonNullString(components.get('default_city_name'));
                    }
                    address.state = getNonNullString(components.get('state_abbreviation'));
                    address.zipcode = getNonNullString(components.get('zipcode'));
                    address.country = 'USA';
                    address.components = components;
                    Map<String, Object> analysis = (Map<String, Object>)responseModel.get('analysis');
                    String validationCode = getNonNullString((String)analysis.get('dpv_match_code'));
                    address.validationStatus = validationCode.equalsIgnoreCase('Y') ? 'Validated' : ((String.isBlank(validationCode) || validationCode.equalsIgnoreCase('N')) ? 'Invalid' : 'Partially Validated');
                }else{
                    String address1 = (String)responseModel.get('address1');
                    String address2 = (String)responseModel.get('address2');
                    address.address_text = (String.isNotBlank(address1) ? address1 : '')+' '+(String.isNotBlank(address2) ? address2 : '');
                    Map<String, String> components = (Map<String, String>)JSON.deserialize(JSON.serialize(responseModel.get('components')), Map<String, String>.class);
                    address.street = String.isNotBlank(address1) ? address1 : String.join(new List<String>{getNonNullString(components.get('sub_building')), getNonNullString(components.get('premise')), getNonNullString(components.get('dependent_locality')), getNonNullString(components.get('thoroughfare'))}, ' ');
                    address.street2 = getNonNullString(components.get('dependent_locality'));
                   // address.city = getNonNullString(components.get('sub_administrative_area'));
                    address.city = getNonNullString(components.get('locality'));
                    address.state = getNonNullString(components.get('administrative_area'));
                    address.zipcode = getNonNullString(components.get('postal_code'));
                    address.country = getNonNullString(components.get('country_iso_3'));
                    address.components = components;
                    Map<String, Object> analysis = (Map<String, Object>)responseModel.get('analysis');
                    String validationCode = getNonNullString((String)analysis.get('verification_status'));
                    address.validationStatus = validationCode.equalsIgnoreCase('Verified') ? 'Validated' : ((String.isBlank(validationCode) || validationCode.equalsIgnoreCase('None')) ? 'Invalid' : (validationCode.equalsIgnoreCase('Partial') ? 'Partially Validated' : 'Ambiguous'));
                }
                Country__c countryObj= new Country__c();
             	countryObj = getCountry(address.country);
                State__c stateObj = countryObj != null ? getState(countryObj.Id, address.state) : null;
                if(countryObj != null){
                    address.country = countryObj.Name;
                }
                if(stateObj != null){
                    address.state = stateObj.Name;
                }
                return address;
            }
        }
        return null;
    }
    @AuraEnabled
    public static SBSmartyAddressModel getLeadAddressDetails(String leadId) {
        SBSmartyAddressModel address = new SBSmartyAddressModel();
        Lead lead = [SELECT id, Street__c, Street, City__c, City, State_Name__c, State, State_Code__c, Zip_Postal_Code__c, PostalCode, Country_Name__c, Country from Lead WHERE id =: leadId];
		address.street = String.isNotBlank(lead.Street__c) ? lead.Street__c : lead.Street;
        address.city = String.isNotBlank(lead.City__c) ? lead.City__c : lead.City;
        address.state = String.isNotBlank(lead.State_Name__c) ? lead.State_Name__c : (String.isNotBlank(lead.State) ? lead.State : lead.State_Code__c);
        address.zipcode = String.isNotBlank(lead.Zip_Postal_Code__c) ? lead.Zip_Postal_Code__c : lead.PostalCode;
        address.country = String.isNotBlank(lead.Country_Name__c) ? lead.Country_Name__c : lead.Country;
        return address;
    }
    public static Country__c getCountry(String country){
        Country__c countryId = null;
        State__c stateId = null;
        List<Country__c> contries = [SELECT Id, Name FROM Country__c WHERE ISO3__c = :country]; 
        if(!contries.isEmpty()){
            countryId = contries.get(0);
        }else{
            contries = [SELECT Id, Name FROM Country__c WHERE ISO2__c = :country]; 
            if(!contries.isEmpty()){
                countryId = contries.get(0);
            }else{
                contries = [SELECT Id, Name FROM Country__c WHERE Name = :country]; 
                if(!contries.isEmpty()){
                    countryId = contries.get(0);
                }
            }
        }
        return countryId;
    }
    public static State__c getState(String countryId, String state){
        State__c stateId = null;
        if(String.isNotBlank(countryId)){
            List<State__c> states = [select Id, Name from State__c WHERE Country__c = :countryId AND VAL__c = :state];
            if(!states.isEmpty()){
                stateId = states.get(0);
            }else{
                states = [select Id, Name from State__c WHERE Country__c = :countryId AND Name = :state];
                if(!states.isEmpty()){
                    stateId = states.get(0);
                }
            }
        }
        return stateId;
    }
    @AuraEnabled
    public static String saveAddressForLead(String leadId, String street, String street2, String city, String state, String zipCode, String country, String validationStatus) {
        Lead lead = new Lead(
        	Id = leadId,
            Street__c = street,
            Street = street,
            City__c = city,
            City = city,
            Zip_Postal_Code__c = zipCode,
            PostalCode = zipCode,
            SB_Smarty_Validation_Status__c = validationStatus,
            SB_Smarty_Address_Validation_On__c = DateTime.now()
        );
        Country__c countryId = getCountry(country);
        State__c stateId = countryId != null ? getState(countryId.Id, state) : null;
        if(countryId != null){
            lead.Country__c = countryId.Id;
            lead.Country = countryId.Name;
        }
        if(stateId != null){
            lead.State__c = stateId.Id;
            lead.State = stateId.Name;
        }
        update lead;
        return 'Saved';
    }
    @AuraEnabled
    public static String saveLeadWithValidationStatus(String leadId, String validationStatus) {
        Lead lead = new Lead(
            SB_Smarty_Validation_Status__c = validationStatus,
            SB_Smarty_Address_Validation_On__c = DateTime.now(),
            Id = leadId
        );
        update lead;
        return 'Saved';
    }
}
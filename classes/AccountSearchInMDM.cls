/*
 * Name: AccountSearchInMDM
 * Type: Apex Class
 * Test Class: AccountSearchInMDM_Test
 * Description:  Class to get Account MDM ID from external system
 * Change History:
 *================================================================================ */

public class AccountSearchInMDM {
	
	public class SearchDTO {

		private Map<String, String> m = new Map<String, String>();

		public String get(String key) {
			return m.get(key);
		}
		public void put(String key, String value) {
            if(string.isNotEmpty(value))
			m.put(key, value);
		}
		
		public String companyName   {get{ return get('companyName');} 	set{put('companyName', value);}}
		public String city 			{get{ return get('city');} 			set{put('city', value);}}
		public String country 		{get{ return get('country');} 		set{put('country', value);}}
		public String street 		{get{ return get('street');} 		set{put('street', value);}}
		public String phone 		{get{ return get('phone');} 		set{put('phone', value);}}
		public String postalCode 	{get{ return get('postalCode');} 	set{put('postalCode', value);}}
		public String securityGroup {get{ return get('securityGroup');} set{put('securityGroup', value);}}
		public String state 		{get{ return get('state');} 		set{put('state', value);}}
        public String sourceID 		{get{ return get('sourceID');} 		set{put('sourceID', value);}}
        public String sourceSystem 	{get{ return get('sourceSystem');} 		set{put('sourceSystem', value);}}
        public String sourceObject 	{get{ return get('sourceObject');} 		set{put('sourceObject', value);}}
        public String industry 		{get{ return get('Industry');} 		set{put('Industry', value);}}
        public String website 		{get{ return get('Website');} 		set{put('Website', value);}}

		public Map<String, String> toMap () {
			return m;
		}

		public Boolean isValid() {
			return (m.size() > 0 && (street!=null && city!=null && country !=null && companyName!=null ));
		}
	}
	
	public static String CallMDMService(SearchDTO requestParams) {
		//String endpoint = 'https://stage-api.quest.com/api/mdm/searchaccounts?';
		Map<String, String> params = requestParams.toMap();
		Rest_Service_Setting__mdt MDMDetails= Rest_Service_Setting__mdt.getinstance('MDM_Account_Search');
		String endpoint= MDMDetails.Endpoint__c;
        string xAPIKey= MDMDetails.Token__c;
        System.debug('Is Valid: ' +requestParams.isValid()); 
        if (!requestParams.isValid()){
			return 'Required Fields missing. Please make sure CompanyName/Street/City/Country are not null';
        }else{
       // Map<String, String> params = requestParams.toMap();
		List<String> qsList = new List<String>();
		for (String param : params.keySet()) {
			qsList.add(param + '=' + EncodingUtil.urlEncode(params.get(param), 'UTF-8'));
		}
		String qs = String.join(qsList, '&');
		System.debug('qs = ' + qs);
		HttpRequest req = new HttpRequest();
		req.setEndpoint(endpoint + qs);
		req.setMethod('GET');
		req.setTimeout(120000);
        if(!Test.isRunningTest()){
		req.setHeader('X-ApiKey', xAPIKey);
        }
		Http http = new Http();
        HttpResponse res = new HttpResponse();
        if (Test.isRunningTest()) {
         res = AccountSearchInMDM.getTestResponse();
        } else{
          res = http.send(req);
        }
   		if (res.getStatusCode() == 200) {
            Boolean isSuccessful=false;
            string message ;
            Boolean MDMIdFound=false;
			System.debug(res.getBody());
            JSONParser parser = JSON.createParser(res.getBody());
            while (parser.nextToken() != null) {
                    if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'message')) {
                        parser.nextToken();
                        message =parser.getText();
                }
                if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'MDM ID')){
                   parser.nextToken();
                   message =  parser.getText();
                   MDMIdFound=true;
                }
            }
            if(string.isNotEmpty(message) && !MDMIdFound){
                return 'Search Result:- ' + message;
            }else if(string.isNotEmpty(message) && MDMIdFound){
                return '|'+ message+'|';
            }else
            	return res.getBody();
		} else {
			return 'Error: ' + res.getStatusCode() + ' - ' + res.getStatus();
		}     
        
		
        }
	
	}
	public static HttpResponse getTestResponse() {
        HttpResponse response = new HttpResponse();
        response.setStatusCode(200);
        response.setStatus('SUCCESS');
       // response.setBody();

        return response;


    }

}
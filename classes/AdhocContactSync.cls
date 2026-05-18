public class AdhocContactSync {
    
    public static boolean invokedByTestClass = false;
    
    public class adhocContactSyncResponseDto {
        public String errorcode {get;set;}   
        public String errormessage {get;set;}         
        public String sfdcid {get;set;}   
        public String result {get;set;}     
        public String siebelrowid {get; set;}
        public String Status {get; set;}
        public integer StatusCode {get; set;}
        public adhocContactSyncResponseDto(){}   
    }
    @InvocableMethod(label='Adhoc Contact Sync')
    public static List<string> ContactSync (List<Id> ContactId){
        system.debug('LDW : '+ ContactId);
        list<string> responses = new list<string>();
        string httpFailresp = '';
        adhocContactSyncResponseDto syncResponse;
        
        List<Contact> contacts = [select id, firstname, lastname, phone, email, Siebel_Row_Id__c, Account_Siebel_Row_Id__c,
                                  account.name, account.phone, account.billingstreet, account.billingcity,
                                  account.billingstate, account.billingcountry,
                                  account.billingpostalcode
                                  from Contact 
                                  where id in :ContactId limit 1];
        
        if(contacts == null || contacts.size() == 0)
        {
            //Query fail
            httpFailresp = 'Cannot find contact with id ' + contactId;
            system.debug('adhocContactSync query error : ' + httpFailResp);
            responses.add(httpFailresp);
            return responses;
        }
        
        Contact c = contacts[0];
            
        string msg = validate(c);
        if (!string.isblank(msg))
        {
         	//Validation fail   
            system.debug('adhocContactSync validation error : ' + msg);
            responses.add(msg);
            return responses;
        }

		//Build and send request        
        string reqString = BuildContRequestString(c.id);
        
        try {
            
            syncResponse = callBoomiContactSync (reqString, syncResponse);
            
        } catch (Exception ex) {
            //Most likely "read time out"
            
            system.debug('adhocContactSync unexpected error: ' + ex.getMessage() + ' ' + ex.getStackTraceString());
            httpFailResp = ex.getMessage();
            httpFailResp += '\r\n\r\nPlease check the contact integration logs for additional information and/or try your request again.';
            
            httpFailResp += logError(c.id, ex.getMessage(), reqString, ex.getStackTraceString(), 'Adhoc Contact Sync', ServerUrl__c.getValues('AdhocContactSyncToSiebel').ServerUrl__c);
            
            responses.add(httpFailResp);
            return responses;
        }
        
        //Process return
        if (syncResponse.statusCode == 200)
        {
            //Success, see if siebel row id was returned though.  sometimes she's returning success but contact doesn't get the row_id populated
            Contact check = [select id, Siebel_Row_Id__c from contact where id = :c.id limit 1];
            if (check != null && string.isBlank(check.Siebel_Row_Id__c))
            {
            	responses.add('Contact sync did not return a Siebel Row Id value for the contact. Please check the contact integration logs and/or try the sync again.');    
            }
            else
            {
                responses.add('Contact interface completed successfully, Siebel Row Id ' + check.Siebel_Row_Id__c);
            }
        }
        else
        {
            httpFailresp +='Error syncing Contact to Siebel. \r\n';			 
            if (!string.isblank(syncResponse.errorMessage)) httpFailResp += syncResponse.errorMessage + '\r\n';
            
            system.debug('adhocContactSync return status ' + syncResponse.statusCode);
            system.debug('adhocContactSync return msg ' + syncResponse.errormessage);
            system.debug('adhocContactSync return ' + syncResponse);
            
            responses.add(httpFailresp);
        }
        
        return responses;
    }
    
    public static string logError(id contactId, string msg, string reqString, string stacktrace, string area, string endpoint) {
        string ret = '';
        
        try {
            IntegrationLogService.createIntegrationLogRecordAsync(
                contactId, null, null, null, null,
                -1,
                msg,
                reqString,
                stackTrace,
                area,
                endpoint,
                true);
        } catch (exception ex2)
        {
            ret = 'Integration Log error - adhoc Contact Sync : ' + ex2.getMessage();
        }
        return ret;
    }

    public static string validate(Contact c) {
        string ret = '';
        
        if (string.isBlank(c.firstname) || string.isblank(c.lastname)) ret += 'Contact First and Last Name are required.\r\n';
        if (string.isBlank(c.phone)) ret +=  'Contact Phone is required. \r\n';
        if (string.isBlank(c.email)) ret +=  'Contact Email is required. \r\n';
        if (string.isBlank(c.account.phone)) ret +=  'Account Phone is required. \r\n';
        if (string.isBlank(c.account.billingStreet)) ret +=  'Account Street is required. \r\n';
        if (string.isBlank(c.account.billingCity)) ret +=  'Account City is required. \r\n';
        if (string.isBlank(c.account.billingCountry)) ret +=  'Account Country is required. \r\n';
        if (string.isBlank(c.account.billingPostalCode)) ret +=  'Account Postal Code is required. \r\n';
        
        if (string.isBlank(c.account.billingState) &&
            !string.isBlank(c.account.billingCountry) &&
            (c.account.billingCountry.equalsIgnoreCase('United States') ||
             c.account.billingCountry.equalsIgnoreCase('Canada') ||
             c.account.billingCountry.equalsIgnoreCase('Mexico'))
           ) 
            ret += 'Account State is required when Country = ' + c.account.billingCountry + '. \r\n';
        
        return ret;
    }
    
    public static string BuildContRequestString (String conId){
        XmlStreamWriter r = new XmlStreamWriter();
        r.writeStartElement(null, 'Contact', null);
        r.writeStartElement(null,'Id',null);
        r.writeCharacters(conId);
        r.writeEndElement();
        r.writeEndElement();        
        return r.getXmlString();
    }
    
    public static adhocContactSyncResponseDto callBoomiContactSync(string reqString, adhocContactSyncResponseDto syncResponse){
        http h = new http();
        httprequest req = new httprequest();
        integer timeout = 10000;	//default timeout value
        
        req.setEndpoint(ServerUrl__c.getValues('AdhocContactSyncToSiebel').ServerUrl__c);
        if(ServerUrl__c.getValues('AdhocContactSyncToSiebel').APIKey__c != null)
            timeout = integer.valueOf(ServerUrl__c.getValues('AdhocContactSyncToSiebel').APIKey__c);
        
        req.setMethod('POST');
        req.setBody(reqString);
        req.setTimeout(timeout);
        system.debug('LDW callBoomiContactSync: Timeout from custom settings: '+timeout);
        
        httpresponse res = new httpresponse();
        
        system.debug('callBoomiContactSync::Request : '+req+ ' , Request body: '+ req.getBody());
        
        if (AdhocContactSync.invokedByTestClass == false) {		
            res = h.send(req);            
        } else {			
            res.setStatusCode(200);
            res.setBody('<response><siebelrowid>1-ABCDE</siebelrowid><sfdcid>0038D0000000000000</sfdcid><result>success</result></response>');
        }
        
        system.debug('callBoomiContactSync Response: '+ res);
        system.debug('callBoomiContactSync Response status: '+res.getStatus()+ ', Response statuscode: '+ res.getStatusCode());        
        system.debug('callBoomiContactSync Response body: '+res.getBody());        
        
        adhocContactSyncResponseDto retDto = parseBody(res);
        retDto.StatusCode = res.getStatusCode();
        retDto.status =  res.getStatus();
        
        return retDto;
    }
    
    public static adhocContactSyncResponseDto parseBody(httpResponse res)
    {
        adhocContactSyncResponseDto retDto = new adhocContactSyncResponseDto();
        
        Map<String, String> sMap = new Map<String, String>();
        DOM.Document doc=new DOM.Document();
        doc.load(res.getBody());
        DOM.XmlNode rootNode=doc.getRootElement();
        parseXML(rootNode , sMap);
        for (String key : sMap.keySet()) {
            System.debug('key ' + key + ' value ' + sMap.get(key));
            if (key.equalsignorecase('errorcode')) retDto.errorCode = sMap.get(key);
            if (key.equalsignorecase('errormessage')) retDto.errormessage = sMap.get(key);
            if (key.equalsignorecase('sfdcid')) retDto.sfdcid = sMap.get(key);
            if (key.equalsignorecase('result')) retDto.result = sMap.get(key);
            if (key.equalsignorecase('siebelrowid')) retDto.siebelrowid = sMap.get(key);
        }
        
        return retDto;
    }
    
    private static void parseXML(DOM.XMLNode node , Map<String , String> sMap) {
        //System.debug('node.getNodeType() = '+node.getNodeType());
        if (node.getNodeType() == DOM.XMLNodeType.ELEMENT) {
            if(sMap.get(node.getName()) == null){
                //system.debug('node.getName() = '+node.getName());
                //System.debug('node.getText() = '+node.getText());
                sMap.put(node.getName() , node.getText());
            }
        }
        for (Dom.XMLNode child: node.getChildElements()) {
            parseXML(child , sMap);
        }
    }     
}
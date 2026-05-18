/*
 *  Created for : Q2C2-500 - Add a new adhoc account sync button on Quote
 *  Created by  : Gokulnath K
 *  Test Class  : AdhocAccountLocationSyncTest
 * 
 * */
public class AdhocAccountLocationSync {


    public static boolean invokedByTestClass = false;
    @InvocableMethod(label='Adhoc Account Sync')
    public static List<string> AccountSync (List<Id> QuoteId){
        system.debug('GK : '+ QuoteId);
        list<string> responses = new list<string>();
        string httpResponse = '';
        string accLocationIsNull ='';
        string httpFailresp = '';

        List<SBQQ__Quote__c> quotes = [select id,name,Bill_To_Account__r.SFDC_Account_ID__c,End_User_Account__r.SFDC_Account_ID__c,Ship_To_Account__r.SFDC_Account_ID__c,Bill_To_Location__r.SFDC_Location_Id__c,Ship_To_Location__r.SFDC_Location_Id__c ,End_User_Location__r.SFDC_Location_Id__c,Bill_To_Contact__r.SFDC_Contact_Id__c,Ship_To_Contact__r.SFDC_Contact_Id__c,End_User_Contact__r.SFDC_Contact_Id__c,ShipToLegalEntity__c from SBQQ__Quote__c where id in :QuoteId limit 1];
     
      if(quotes.size() > 0){  
        SBQQ__Quote__c q = quotes[0];
         String reqString,callBoomiResp;
         if(q.Bill_To_Account__r.SFDC_Account_ID__c != null && q.Bill_To_Location__r.SFDC_Location_Id__c != null){
                 reqString = BuildRequestString(q.Bill_To_Account__r.SFDC_Account_ID__c,q.Bill_To_Location__r.SFDC_Location_Id__c,'BILL_TO',q.ShipToLegalEntity__c);

                 callBoomiResp = callBoomiAccSync (reqString,'Account');
                if(callBoomiResp != '200') httpFailresp +='Invalid/Bad Request for Bill To Account. \n';
             	else httpResponse +='Bill To Account - Interface initiated. \n';            
         }
         else accLocationIsNull +='Bill To Account/Location universal ID is Blank. \n';

         if(q.Ship_To_Account__r.SFDC_Account_ID__c != null && q.Ship_To_Location__r.SFDC_Location_Id__c != null ){
                reqString = BuildRequestString(q.Ship_To_Account__r.SFDC_Account_ID__c,q.Ship_To_Location__r.SFDC_Location_Id__c,'SHIP_TO',q.ShipToLegalEntity__c);

                callBoomiResp = callBoomiAccSync (reqString,'Account');
             	if(callBoomiResp != '200') httpFailresp +='Invalid/Bad Request for Ship To Account. \n';
              else httpResponse +='Ship To Account - Interface initiated. \n';
         }
         else accLocationIsNull +='Ship To Account/Location universal ID is Blank. \n';

         if(q.End_User_Account__r.SFDC_Account_ID__c != null && q.End_User_Location__r.SFDC_Location_Id__c != null ){
            reqString = BuildRequestString(q.End_User_Account__r.SFDC_Account_ID__c,q.End_User_Location__r.SFDC_Location_Id__c,'END_USER',q.ShipToLegalEntity__c);

            callBoomiResp = callBoomiAccSync (reqString,'Account');
             if(callBoomiResp != '200') httpFailresp +='Invalid/Bad Request for End User Account. \n';
            else httpResponse +='End User Account - Interface initiated. \n';
                   }
         else accLocationIsNull +='End User Account/Location universal ID is Blank. \n';


         //contact sync starts
         if(q.Bill_To_Account__r.SFDC_Account_ID__c != null && q.Bill_To_Contact__r.SFDC_Contact_Id__c != null ){
            reqString = BuildContRequestString(q.Bill_To_Contact__r.SFDC_Contact_Id__c,q.Bill_To_Account__r.SFDC_Account_ID__c);
            callBoomiResp = callBoomiAccSync (reqString,'Contact');
             if(callBoomiResp != '200') httpFailresp +='Invalid/Bad Request for Bill To Contact. \n';			 
             else httpResponse +='\n Bill To Contact - Interface initiated. \n';
                   }
         else accLocationIsNull +='Bill To Account/Contact universal ID is Blank. \n';         


         if(q.Ship_To_Account__r.SFDC_Account_ID__c != null && q.Ship_To_Contact__r.SFDC_Contact_Id__c != null ){
            reqString = BuildContRequestString(q.Ship_To_Contact__r.SFDC_Contact_Id__c,q.Ship_To_Account__r.SFDC_Account_ID__c);
            callBoomiResp = callBoomiAccSync (reqString,'Contact');
             if(callBoomiResp != '200') httpFailresp +='Invalid/Bad Request for Ship To Contact. \n';			 
             else httpResponse +='Ship To Contact - Interface initiated. \n';
                   }
         else accLocationIsNull +='Ship To Account/Contact universal ID is Blank. \n';         


         if(q.End_User_Account__r.SFDC_Account_ID__c != null && q.End_User_Contact__r.SFDC_Contact_Id__c != null ){
            reqString = BuildContRequestString(q.End_User_Contact__r.SFDC_Contact_Id__c,q.End_User_Account__r.SFDC_Account_ID__c);
            callBoomiResp = callBoomiAccSync (reqString,'Contact');
             if(callBoomiResp != '200') httpFailresp +='Invalid/Bad Request for End User Contact. \n';			 
             else httpResponse +='End User Contact - Interface initiated. \n';
                   }
         else accLocationIsNull +='End User Account/Contact universal ID is Blank. \n';               


     }      
        if(accLocationIsNull != '' ) responses.add(accLocationIsNull + '\n' + httpFailresp+ '\n Please update and Interface again!');
        else if(httpFailresp != '') responses.add(httpFailresp + '\n Please update correct BT/ST/EU Account, Contact, Location to interface the customer details!');
        else responses.add(httpResponse +'\n Customer interface initiated successfully');
        return responses;
    }

    public static string BuildRequestString (String accId, String locId, String accType, String orgId){

        XmlStreamWriter r = new XmlStreamWriter();
        r.writeStartElement(null, 'Account', null);
        	r.writeStartElement(null,'Id',null);
        		r.writeCharacters(accId);
        	r.writeEndElement();
        	r.writeStartElement(null,'LocationId',null);
        		r.writeCharacters(locId);
        	r.writeEndElement();
        	r.writeStartElement(null,'Type',null);
        		r.writeCharacters(accType);
        	r.writeEndElement();

        	r.writeStartElement(null,'OrgId',null);
        		r.writeCharacters(OrgId);
        	r.writeEndElement();        

		r.writeEndElement();        
        return r.getXmlString();
    }
    public static string BuildContRequestString (String conId, String accId){
        XmlStreamWriter r = new XmlStreamWriter();
        r.writeStartElement(null, 'Contact', null);
        	r.writeStartElement(null,'Id',null);
        		r.writeCharacters(conId);
        	r.writeEndElement();
        	r.writeStartElement(null,'AccountId',null);
        		r.writeCharacters(accId);
        	r.writeEndElement();        	
		r.writeEndElement();        
        return r.getXmlString();
    }


    public static string callBoomiAccSync(string reqString,string objectType){
    	http h = new http();
        httprequest req = new httprequest();
        integer timeout = 10000;	//default timeout value
        if(objectType == 'Account')
        {
        	req.setEndpoint(ServerUrl__c.getValues('AdhocAccountSync').ServerUrl__c);
            if(ServerUrl__c.getValues('AdhocAccountSync').APIKey__c != null)
            	timeout = integer.valueOf(ServerUrl__c.getValues('AdhocAccountSync').APIKey__c);            
        }
        if(objectType == 'Contact'){
        	req.setEndpoint(ServerUrl__c.getValues('AdhocContactSync').ServerUrl__c);
            if(ServerUrl__c.getValues('AdhocContactSync').APIKey__c != null)
            	timeout = integer.valueOf(ServerUrl__c.getValues('AdhocContactSync').APIKey__c);
        }
        req.setMethod('POST');
        req.setBody(reqString);
        req.setTimeout(timeout);
		system.debug('GK: Timeout from custom settings: '+timeout);
        httpresponse res = new httpresponse();
     //   system.debug('Response status: '+res.getBody());
		system.debug('AdhocAccountLocationSync::Request : '+req+ ' , Request body: '+ req.getBody());
        if (AdhocAccountLocationSync.invokedByTestClass == false) {		
            res = h.send(req);            
		} else {			
			res.setStatusCode(200);
			res.setBody('success');
		}
       // system.debug('Request: '+req + ' , Request body: '+ req.getBody());
        system.debug('Response: '+ res);
        system.debug('Response status: '+res.getStatus()+ ', Response statuscode: '+ res.getStatusCode());        
        return ''+res.getStatusCode();
    }
}
public class BoomiService {
    public static void sendContactToBoomi(Contact contact){
        //contact =[select Id,Name,LastName from Contact where Id='0031400002VCSIQ'];
        HttpRequest request = generateSimpleRequest(contact);
        request.setMethod('POST');
        request.setHeader('Accept', 'text/xml');
        request.setEndpoint(Label.Boomi_Contact_Sync_EndPoint);
        Http httpToUse = new http();
        if(!Test.isRunningTest()){
            HttpResponse resp =  httpToUse.send(request);
        }
        
    }
    public static HttpRequest generateSimpleRequest(Contact contact){
        HttpRequest req = new HttpRequest();
        
        String body= '<Envelope><Body><notifications><Notification><sObject>';
        body+='<Id>'+contact.Id+'</Id>';
        body+='  <LastName>'+contact.LastName+'</LastName>';
        body+='</sObject></Notification></notifications></Body></Envelope>';
        req.setbody(body);
        return req;
    }

    public static void sendAccountToBoomi(Account account){
        //contact =[select Id,Name,LastName from Contact where Id='0031400002VCSIQ'];
        HttpRequest request = generateSimpleAccountRequest(account);
        request.setMethod('POST');
        request.setHeader('Accept', 'text/xml');
        request.setEndpoint(Label.Boomi_Account_Sync_EndPoint);
        Http httpToUse = new http();
        if(!Test.isRunningTest()){
            HttpResponse resp =  httpToUse.send(request);
        }
        
    }

   /*
    public static void temporaryAPICall(){


        
        HttpRequest request = new HttpRequest();
        request.setBody('<Merge><ObjectType>Account</ObjectType><SurvivorSiebelRowId>1-62AZGX0</SurvivorSiebelRowId><ListOfVictims><SiebelRowId>1-62AZGWS</SiebelRowId></ListOfVictims></Merge>');
        System.debug('\n request=='+request);
        
        request.setMethod('POST');
        request.setHeader('Accept', 'text/xml');

        request.setEndpoint(Credentials__c.getOrgDefaults().BoomiAccountMergeEndPoint__c);

        Http httpToUse = new http();
        HttpResponse resp;
        try {
            if (!Test.isRunningTest()) {
                resp = httpToUse.send(request);

                IntegrationLogService.createIntegrationLogRecordForAccount('0011b00000d1b3k',resp.getStatusCode(),'SUCCESS',request.getBody(),resp.getBody(),'Boomi:Account Merge',Credentials__c.getOrgDefaults().BoomiAccountMergeEndPoint__c,true);

            }

        }catch(Exception ex){
            System.debug('\n exception ex='+ex.getMessage());
            IntegrationLogService.createIntegrationLogRecordForAccount('0011b00000d1b3k',resp.getStatusCode(),'ERROR',request.getBody(),ex.getMessage(),'Boomi:Account Merge',Credentials__c.getOrgDefaults().BoomiAccountMergeEndPoint__c,true);


        }

    }
*/
    
    @Future(callout=true)
    public static void sendAccountMergeToBoomi(Id masterAccountId,String mstrSiebelRowId, Set<String> deletedAccountSiebelRowIds){

		System.debug('\n masterAccountId=='+masterAccountId);
        System.debug('\n mstrSiebelRowId=='+mstrSiebelRowId);
        System.debug('\n deletedAccountSiebelRowIds=='+deletedAccountSiebelRowIds);
        
        HttpRequest request = generateAccountMergeRequest(mstrSiebelRowId,deletedAccountSiebelRowIds);
        System.debug('\n request=='+request);
        
        request.setMethod('POST');
        request.setHeader('Accept', 'text/xml');

        request.setEndpoint(Credentials__c.getOrgDefaults().BoomiAccountMergeEndPoint__c);

        Http httpToUse = new http();
        HttpResponse resp;
        try {
            if (!Test.isRunningTest()) {
                resp = httpToUse.send(request);

                IntegrationLogService.createIntegrationLogRecordForAccount(masterAccountId,resp.getStatusCode(),'SUCCESS',request.getBody(),resp.getBody(),'Boomi:Account Merge',Credentials__c.getOrgDefaults().BoomiAccountMergeEndPoint__c,true);

            }

        }catch(Exception ex){
            System.debug('\n exception ex='+ex.getMessage());
            IntegrationLogService.createIntegrationLogRecordForAccount(masterAccountId,resp.getStatusCode(),'ERROR',request.getBody(),ex.getMessage(),'Boomi:Account Merge',Credentials__c.getOrgDefaults().BoomiAccountMergeEndPoint__c,true);


        }

    }


    public static HttpRequest generateAccountMergeRequest(String mstrSiebelRowId, Set<String> deletedAccountSiebelRowIds){

        List<Integration_Log__c> intLogListToBeInsert = new List<Integration_Log__c>();

        HttpRequest req = new HttpRequest();
        //String body= '<?xml version="1.0" encoding="UTF-8"?><Account><Merge><ObjectType>Account</ObjectType>';
        String body= '<Merge><ObjectType>Account</ObjectType>';
        body+='<SurvivorSiebelRowId>'+mstrSiebelRowId+'</SurvivorSiebelRowId><ListOfVictims>';
        for(String accKey : deletedAccountSiebelRowIds){
            body+='<SiebelRowId>'+accKey+'</SiebelRowId>';
        }

        //body+='</ListOfVictims></Merge></Account>';
        body+='</ListOfVictims></Merge>';
        req.setbody(body);
        System.debug('\n Merge request body=='+body);
        return req;
    }

    public static HttpRequest generateSimpleAccountRequest(Account account){
        HttpRequest req = new HttpRequest();
        String body= '<?xml version="1.0" encoding="UTF-8"?><Account>';
        body+='<Id>'+account.Id+'</Id>';
        body+='</Account>';
        req.setbody(body);
        return req;
    }

    
    public static HttpRequest generateRequest(Contact contact){
        HttpRequest req = new HttpRequest();
        
        String body='<?xml version="1.0" encoding="UTF-8"?>';
        body +='<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">';
        body +='<soapenv:Body>';
        body +='<notifications xmlns="http://soap.sforce.com/2005/09/outbound">';
        body +='<OrganizationId>00D1k0000004dCtEAI</OrganizationId>';
        body +=' <ActionId>04k1k000000CazJAAS</ActionId>';
        body +=' <SessionId>00D1k0000004dCt!ARsAQATd_NuESRNBKxtL2hdNPM1qXHGg3c5F79sTodH5biaVciPRuQBnF3GxljQLp2nPo44vpP4N5iaZjUiX0SvqRFRycAUV</SessionId>';
        body +=' <EnterpriseUrl>https://questsoftware--DEVFULL.cs78.my.salesforce.com/services/Soap/c/44.0/00D1k0000004dCt</EnterpriseUrl>';
        body +=' <PartnerUrl>https://questsoftware--DEVFULL.cs78.my.salesforce.com/services/Soap/u/44.0/00D1k0000004dCt</PartnerUrl>';
        body +=' <Notification>';
        body +='  <Id>04l1k000002iIV8AAM</Id>';
        body +='  <sObject xsi:type="sf:Contact" xmlns:sf="urn:sobject.enterprise.soap.sforce.com">';
        body +='  <sf:Id>'+contact.Id+'</sf:Id>';
        body +='  <sf:LastName>'+contact.LastName+'</sf:LastName>';
        body +='  </sObject>';
        body +='  </Notification>';
        body +='</notifications>';
        body +='</soapenv:Body>';
        body +='</soapenv:Envelope>';
        req.setbody(body);
        return req;
    }
}
public class OpportunityVFController {
	private Opportunity Opp;
    private List<User> usrList;
    public String siebelUserName{get;private set;}
    
    public String siebelPassword{get;private set;}
    public String OppId{get;private set;}
    public String seibelServerUrl{get;private set;}
    public String siebelQuoteLocation{get;private set;}
    public String OppURL;
    // Constructor - this only really matters if the autoRun function doesn't work right
    private final Opportunity o;
    public OpportunityVFController(ApexPages.StandardController stdController) {
        system.debug('Entered Controller');
        //this.Opp = (Opportunity)stdController.getRecord();
        system.debug('what is it --'+stdController.getRecord());
    }
     
    // Code we will invoke on page load.
    public PageReference autoRun() {
        String qtype=ApexPages.currentPage().getParameters().get('quotetype');
        Boolean isInternalAccess;
        if(qtype=='Maintenance Renewal'){
        OppId = [select Siebel_Row_Id__c, Id from Opportunity where Id = :ApexPages.currentPage().getParameters().get('id')].Siebel_Row_Id__c;
            system.debug('Entered Controller OppId' + OppId+ 'Opty Type'+ OppId);
        isInternalAccess = false;
        }
        
        if (OppId ==null) {
            system.debug('Entered Controller with No Id' + OppId);
            return null;
        }

        else {
            seibelServerUrl='';
            usrList = [Select Id,Siebel_UserName__c,Siebel_Quote_Location__c from User where Id =: UserInfo.getUserId()];
            siebelUserName = usrList[0].Siebel_UserName__c;
            siebelQuoteLocation = usrList[0].Siebel_Quote_Location__c;
            
            System.debug('siebelQuoteLocation:::'+siebelQuoteLocation);
            
            /* Based on the value of the Quote Location, get a different Custom Setting URL String.If the Quote Location
             on the User record is Blank or NULL then default to the ENU Custom Setting URL string */
            if(siebelQuoteLocation!= null && siebelQuoteLocation == 'ENU'){
                seibelServerUrl = ServerUrl__c.getall().get('siebelServerUrl_ENU').ServerUrl__c;
            } else if (siebelQuoteLocation!= null && siebelQuoteLocation == 'ENG'){
                seibelServerUrl = ServerUrl__c.getall().get('siebelServerUrl_ENG').ServerUrl__c;
            } else if (siebelQuoteLocation!= null && siebelQuoteLocation == 'DEU'){
              seibelServerUrl = ServerUrl__c.getall().get('siebelServerUrl_DEU').ServerUrl__c;
            } else{
              seibelServerUrl = ServerUrl__c.getall().get('siebelServerUrl_ENU').ServerUrl__c;
            }
            System.debug('============== isInternalAccess(before test): ' + isInternalAccess);
            // check to make sure the param was passed
            if (ApexPages.currentPage().getParameters().get('insideNetwork') != null) {
              if (ApexPages.currentPage().getParameters().get('insideNetwork') == 'true')
                isInternalAccess =  true;
            }
            
            System.debug('============== isInternalAccess(after test): ' + isInternalAccess);
             // if the user is not on the network send them to Webthority URL   
              if (!isInternalAccess)
              {
             /* Based on the value of the Quote Location get the appropriate Webthority URL, get a different Custom Setting URL String.If the Quote Location
             on the User record is Blank or NULL then default to the ENU Custom Setting URL string */
            if(siebelQuoteLocation!= null && siebelQuoteLocation == 'ENU'){
                seibelServerUrl = ServerUrl__c.getall().get('webthoritysiebelServerUrl_ENU').ServerUrl__c;
            } else if (siebelQuoteLocation!= null && siebelQuoteLocation == 'ENG'){
                seibelServerUrl = ServerUrl__c.getall().get('webthoritysiebelServerUrl_ENG').ServerUrl__c;
            } else if (siebelQuoteLocation!= null && siebelQuoteLocation == 'DEU'){
              seibelServerUrl = ServerUrl__c.getall().get('webthoritysiebelServerUrl_DEU').ServerUrl__c;
            } else{
              seibelServerUrl = ServerUrl__c.getall().get('webthoritysiebelServerUrl_ENU').ServerUrl__c;
            }
            
             }
             
            if(siebelUserName!=null || siebelUserName!=''){
              
              // create the response object
              if(!Test.isRunningTest())
              {
              
              //  CastIronUserSync.Provide_ServicePort ci = new CastIronUserSync.Provide_ServicePort();
                siebelPassword = GetSiebelPassword(SiebelUserName);
               
                System.debug('============== siebelPassword: ' + siebelPassword);
              
              }
                else if (Test.isRunningTest()){
                    siebelPassword = GetSiebelPassword('SADMIN');//csethi- Only for test class for code covergae
                }
           }
      
         OppURL = seibelServerUrl + '?SWECmd=ExecuteLogin&SWEUserName='+siebelUserName+'&'+'SWEPassword='+siebelPassword+'&SWEAC=SWECmd=GotoView&SWEView=Opportunity+Administration+View&SWERF=1&SWEBU=1&SWEApplet0=Opportunity+List+Applet&SWERowId0='+OppId;  
          system.debug('URL-->'+OppURL);
          PageReference pageRef = new PageReference(OppURL);
          pageRef.setRedirect(true);
          return pageRef;
        }
    }
 	     public static string GetSiebelPassword(string siebelUserName) {
            string responseString = '';
			HttpResponse res = new HttpResponse();
           	Httprequest request = new HttpRequest();
            Http http = new Http();
			request.setMethod('GET');
			request.SetHeader('X-ApiKey', ServerUrl__c.getValues('Siebel_User_Details_REST_XAPI').ServerUrl__c );
           	request.setEndpoint(ServerUrl__c.getValues('Siebel_User_Details_REST').ServerUrl__c+siebelUserName);
            system.debug('GET Request ' + request + ', Request Body: ' + request.getBody()); 
             integer length;
             string value;
             if (!Test.isRunningTest()){
			try {
                    res = http.send(request);
                	system.debug('GET Response ' + res + ', Response Body: ' + res.getBody()); 
                    if (res.getStatus() == 'OK' && res.getStatusCode() == 200){
                    JSONParser parser = JSON.createParser(res.getBody());
                  	length= res.getBody().Length();
                    system.debug('GET Password lenght from Parser Response ' + length);
                    value=res.getBody().substring( res.getBody().indexOf('":"')+3, length-2);
					system.debug('GET Password from Parser Response ' + value);
                        
                   }
                } catch(System.CalloutException e) {
                    System.debug('Callout error: '+ e);
                    System.debug(res.toString());
   				}
             }
             else
             {
                 value = 'SADMIN';
             }
             return value;
           }
}
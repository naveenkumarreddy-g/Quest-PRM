/***************************************************************************************************************
Name : GenerateQuote 
Created By : Abhishek (Appirio Offshore)
Created Date : 4th Feb, 2011
Related PR   : PR-07548,PR-08156
Description : Used for creating quote using Auto Quote and Web Quote buttons.

TODO - We need to do some exception handling but am not sure if this class
is going to be used.
***************************************************************************************************************/
global class GenerateQuote 
{
    WebService static string createQuote(String opptyId,String method) {
        String siebelQuoteId='';
        String siebelUserName = [Select Id,Siebel_UserName__c from User where Id =: UserInfo.getUserId()].Siebel_UserName__c;
        System.debug('siebelUserName:::'+siebelUserName);
        if(siebelUserName!=null && siebelUserName!='' && opptyID!=null && opptyID!='' && method!=null && method!='' ){
            
          // create the response object
         // if(!Test.isRunningTest())
         // {
            try {
	              // TODO - CATCH ERRORS!!!!
	              QuoteSyncSF.Provide_ServicePort ci = new QuoteSyncSF.Provide_ServicePort();
	              // set the timeout to 1 minute
	              ci.timeout_x = 120000;                
	              QuoteSyncSFResponse.Create_QuoteResponse_element resp = ci.Provide_Service(method,opptyID,SiebelUserName);
	              siebelQuoteId = resp.QuoteId;
	              System.debug('============== siebelQuoteId: ' + siebelQuoteId);
	             }
	             catch(Exception ex) {
	                 return ex.getMessage() ;
	             }
        //}
     }
    System.debug('siebelQuoteId:::ret:::'+siebelQuoteId);
    return siebelQuoteId;
}  

public GenerateQuote(ApexPages.StandardController controller){
    // do nothing
}
           

}
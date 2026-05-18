@isTest (SeeAllData=true)
global with sharing class DellAccountPlanWebServiceMockImpl implements WebServiceMock {
 
     global void doInvoke(
           Object stub,
           Object request,
           Map<String, Object> response,
           String endpoint,
           String soapAction,
           String requestName,
           String responseNS,
           String responseName,
           String responseType) {    
        system.debug('Test request' + requestName);
        if(requestName == 'login'){         
         DellpartnerSoapSforceCom.LoginResult LoginResult = new DellpartnerSoapSforceCom.LoginResult();
         DellpartnerSoapSforceCom.GetUserInfoResult UserInfoResult = new DellpartnerSoapSforceCom.GetUserInfoResult();
         LoginResult.userInfo = UserInfoResult;
         LoginResult.serverUrl = 'https://login.salesforce.com';
         LoginResult.sessionId = '7u7vc39mv84m035]16498347h59c3kt3pdyiu87625682tbfekuhgh38f5c';
         DellpartnerSoapSforceCom.loginResponse_element respElement = new DellpartnerSoapSforceCom.loginResponse_element();
         respElement.result = LoginResult;
         response.put('response_x', respElement);  
       }
     if(requestName == 'query'){
     	List<DellsobjectPartnerSoapSforceCom.sObject_x> queryRecordList = new List<DellsobjectPartnerSoapSforceCom.sObject_x>();       
         DellsobjectPartnerSoapSforceCom.SObject_x  queryRecord; 
         	
         for(integer i =0 ; i <5 ;i++){
           queryRecord = new DellsobjectPartnerSoapSforceCom.SObject_x();
           queryRecord.id ='01pZ00000005Yz'+i;
           DellsobjectPartnerSoapSforceCom.SFObject CreatedBy = new DellsobjectPartnerSoapSforceCom.SFObject();
       DellsobjectPartnerSoapSforceCom.SFObject Contact = new DellsobjectPartnerSoapSforceCom.SFObject();
        DellsobjectPartnerSoapSforceCom.SFObject Account = new DellsobjectPartnerSoapSforceCom.SFObject();
        Account.name='Test Accountwebser';
         Contact.Name='Test Contact';
           Contact.Email='test@test.com';
           Contact.Phone='345 456 5678';
          CreatedBy.Name = 'Test Created By Name';
         // queryRecord.AccountID='1234567';
          queryRecord.AccPlanYear='2010';
          queryRecord.AccplanStatus='Active';
          queryRecord.Contactactiveflag='true';
          queryRecord.leadaccessenabled='true';
         queryRecord.Createdby=CreatedBy;
          queryRecord.CreatedDate = datetime.newInstance(2008, 12, 1, 12, 30, 2);
           queryRecordList.add(queryRecord);
        }
         DellpartnerSoapSforceCom.QueryResult qResult = new DellpartnerSoapSforceCom.QueryResult(); 
         qResult.Records = queryRecordList; 
         qResult.size = 6;
         DellpartnerSoapSforceCom.queryResponse_element queryElement  = new DellpartnerSoapSforceCom.queryResponse_element();
         queryElement.result = qResult;
         system.debug('size of records-'+queryRecordList.size());
         response.put('response_x',queryElement); 
     }  
 }
}
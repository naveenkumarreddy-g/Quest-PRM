@isTest(SeeAllData=true)
global class DellAPIWebServiceMockImpl implements WebServiceMock {
   global static void doInvoke(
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
         List<DellsobjectPartnerSoapSforceCom.sObject_x> SQRecords = new List<DellsobjectPartnerSoapSforceCom.sObject_x>();
           for(integer i =0 ; i <4 ;i++){
               DellsobjectPartnerSoapSforceCom.SObject_x  SQRecord = new DellsobjectPartnerSoapSforceCom.SObject_x ();
               SQRecord.id ='testrecord'+i;
               DellsobjectPartnerSoapSforceCom.SFObject Parent = new DellsobjectPartnerSoapSforceCom.SFObject();
               DellsobjectPartnerSoapSforceCom.SFObject CreatedBy = new DellsobjectPartnerSoapSforceCom.SFObject();
               DellsobjectPartnerSoapSforceCom.SFObject Owner = new DellsobjectPartnerSoapSforceCom.SFObject();
               DellsobjectPartnerSoapSforceCom.SFObject What = new DellsobjectPartnerSoapSforceCom.SFObject();
               DellsobjectPartnerSoapSforceCom.SFObject Who = new DellsobjectPartnerSoapSforceCom.SFObject();
               Parent.Name = 'Test Parent Name';               
               CreatedBy.Name = 'Test Created By Name';
               Owner.Name = 'Test Owner Name';
               SQRecord.Parent = Parent;
               SQRecord.CreatedBy = CreatedBy;
               SQRecord.Owner = Owner;
               SQRecord.What = What;
               SQRecord.Who = Who;
               SQRecord.CreatedDate = datetime.newInstance(2008, 12, 1, 12, 30, 2);
               SQRecords.add(SQRecord);
           }
           DellPartnerSoapSforceCom.QueryResult SQResult= new DellpartnerSoapSforceCom.QueryResult(); 
           SQResult.Records = SQRecords;
           SQResult.size = 5;
           
         List<DellsobjectPartnerSoapSforceCom.sObject_x> queryRecordList = new List<DellsobjectPartnerSoapSforceCom.sObject_x>();       
         DellsobjectPartnerSoapSforceCom.SObject_x  queryRecord;
         for(integer i =0 ; i <11 ;i++){
           queryRecord = new DellsobjectPartnerSoapSforceCom.SObject_x();
           queryRecord.id ='01pZ00000005Yz'+i;
           DellsobjectPartnerSoapSforceCom.SFObject CreatedBy = new DellsobjectPartnerSoapSforceCom.SFObject();
           DellsobjectPartnerSoapSforceCom.SFObject Opportunity = new DellsobjectPartnerSoapSforceCom.SFObject();
           DellsobjectPartnerSoapSforceCom.SFObject What = new DellsobjectPartnerSoapSforceCom.SFObject();
           DellsobjectPartnerSoapSforceCom.SFObject Who = new DellsobjectPartnerSoapSforceCom.SFObject();
           DellsobjectPartnerSoapSforceCom.SFObject Owner = new DellsobjectPartnerSoapSforceCom.SFObject();
           DellsobjectPartnerSoapSforceCom.SFObject TripReportAccount = new DellsobjectPartnerSoapSforceCom.SFObject();
           DellsobjectPartnerSoapSforceCom.SFObject LastModifiedBy = new DellsobjectPartnerSoapSforceCom.SFObject();
           CreatedBy.Name = 'Test Created By Name';
           Opportunity.Name = 'Test Opportunity Name';
           What.Name = 'Test What Name';
           Owner.Name = 'Test Owner Name';
           TripReportAccount.Name = 'Test Trip Report Account Name';
           LastModifiedBy.Name = 'Test Last Modified By Name';
           queryRecord.CreatedBy = CreatedBy;
           queryRecord.Opportunity = Opportunity;
           queryRecord.What = What;
           queryRecord.Who = Who;
           queryRecord.Owner = Owner;
           queryRecord.TripReportAccount = TripReportAccount;
           queryRecord.LastModifiedBy = LastModifiedBy;
           queryRecord.CreatedDate = datetime.newInstance(2008, 12, 1, 12, 30, 2);
           queryRecord.LastModifiedDate = datetime.newInstance(2008, 12, 1, 12, 30, 2);
           queryRecord.IsAllDayEvent = 'true';
           //queryRecord.SendNotification = true;
           queryRecord.IsPrivate = 'true';
           queryRecord.Field = 'Created';
           if(i == 1){queryRecord.Field = 'Changed'; queryRecord.OldValue = 'Old Value';}
           else if(i == 2){queryRecord.Field = 'Changed'; queryRecord.NewValue = 'New Value';}
           else if(i == 3){queryRecord.Field = 'Changed'; queryRecord.OldValue = 'Old Value'; queryRecord.NewValue = 'New Value';}
           queryRecord.ActivityHistories = SQResult;
           queryRecord.OpenActivities = SQResult;
           queryRecord.NotesAndAttachments = SQResult;
           queryRecordList.add(queryRecord);
           }    
 
         DellpartnerSoapSforceCom.QueryResult qResult = new DellpartnerSoapSforceCom.QueryResult(); 
         qResult.Records = queryRecordList; 
         qResult.size = 12;
         DellpartnerSoapSforceCom.queryResponse_element queryElement  = new DellpartnerSoapSforceCom.queryResponse_element();
         queryElement.result = qResult;
         response.put('response_x',queryElement); 
       }
       /*if(requestName == 'convertLead'){
           DellpartnerSoapSforceCom.convertLeadResponse_element ConvertLeadResponseElement = new DellpartnerSoapSforceCom.convertLeadResponse_element();
           response.put('response_x', ConvertLeadResponseElement); 
       } */
   }
}
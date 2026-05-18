/* 
####################################
Developer Name : Quest
Description: Read the signed attachment associated to a quote document and upload into AWS
Test Class Name: CloudAttachmentService_Test
####################################
*/
global class CloudAttachmentService {
    
    global  enum method {POST, PUT, GET, DEL}

    @future(callout=true)    
    public static void processQuoteDocument(Set<Id> quoteDocIds){
        processCloudAttachment(quoteDocIds);
    }
    
    public static void processCloudAttachment(Set<Id> quoteDocIds){
        
        List<Integration_Log__c> intLogListToBeInsert = new List<Integration_Log__c>();
        set<Id> sExistQuoteIDs = new Set<Id>();
        List<Id> listQuoteDocIds = new List<Id>(quoteDocIds);
        String firstQuoteDocId = listQuoteDocIds != null && !listQuoteDocIds.isEmpty() ? listQuoteDocIds.get(0) : null;
        
        
        //Start of Webservice call #1
        String returnedToken;
        //End point for the encryption service URL to get TOKEN
        String endPointEncSrv = (ServerUrl__c.getall().get('cmsURL').ServerUrl__c)+'/encryptionservice';
        String requestBody = createTokenBody(null);
        
        HttpResponse tokenResponse = null;
        
        if(Test.isRunningTest()){
            returnedToken = CloudAttachmentUtil.tokenResponse;
        }else{
            try{
                tokenResponse = sendRequest(CloudAttachmentService.method.GET,requestBody,endPointEncSrv);
                if(tokenResponse.getStatusCode() == 200){
                    returnedToken = CloudAttachmentUtil.getTokenBetQuotes(tokenResponse.getBody());
                    //Store the success to a log record
                    intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,null,firstQuoteDocId,null,null,tokenResponse.getStatusCode(),'SUCCESS',null,tokenResponse.getBody(),'CMS: Token',endPointEncSrv,false));
                    
                }else{
                    //Store the failure to a log record
                    intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,null,firstQuoteDocId,null,null,tokenResponse.getStatusCode(),'ERROR',requestBody,tokenResponse.getBody(),'CMS: Token',endPointEncSrv,false));
                    
                }
            }
            catch(Exception e){
                System.debug('\n exception getting the token='+e.getMessage());
                //Store the exception to a log record
                intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,null,firstQuoteDocId,null,null,null,'ERROR',requestBody,e.getMessage(),'CMS: Token',endPointEncSrv,false));
                
            }
        }
        
        //End of first web service call 
        //IF successful you should have the token
        
  
        System.debug('\n returnToken from webservice='+returnedToken);
        //System.debug('\n processQuoteDocument returned token ='+returnedToken);
        
        List<SBQQ__QuoteDocument__c> qDocsToProcess = new List<SBQQ__QuoteDocument__c>();
        set<Id> sQuoteId = new Set<Id>();
        set<Id> sQuoteDocId = new Set<Id>();
        Set<Id> sAggrementProcIds = new set<Id>();
        //TEsting quote document : a4g140000008tQq
        
        //TODO Uncomment this line for production - testing does not include the Doc_Cloud_Upload_Status__c = false condition
        //for(SBQQ__QuoteDocument__c quoteDoc : [SELECT Id,Name,SBQQ__Quote__c, SBQQ__SignatureStatus__c,SBQQ__Quote__r.Name,SBQQ__Quote__r.Siebel_Row_Id__c, SBQQ__Quote__r.Doc_Cloud_Upload_Status__c FROM SBQQ__QuoteDocument__c WHERE Id IN :quoteDocIds AND SBQQ__SignatureStatus__c ='Signed' And SBQQ__Quote__r.Doc_Cloud_Upload_Status__c=false AND SBQQ__Quote__r.Siebel_Row_Id__c != null])
        for(SBQQ__QuoteDocument__c quoteDoc : [SELECT Id,Name,CreatedBy.Name,SBQQ__Quote__c, SBQQ__SignatureStatus__c,SBQQ__Quote__r.Name,SBQQ__Quote__r.Siebel_Row_Id__c, SBQQ__Quote__r.Doc_Cloud_Upload_Status__c FROM SBQQ__QuoteDocument__c WHERE Id IN :quoteDocIds AND SBQQ__Quote__r.Siebel_Row_Id__c != null])
        {   
            sQuoteId.add(quoteDoc.SBQQ__Quote__c);
            sQuoteDocId.add(quoteDoc.Id);
        }
        
        //XML Profile - SF_SBQQ__Quote__c_QUERY_Response - Id (SBQQ__Quote__c/SBQQ__R00N70000001lX7YEAU__r/SBQQ__QuoteDocument__c/SBES__Agreement__r/Id)
        List<SBQQ__Quote__c> lQuotes = [select Id,CreatedBy.Name,(select Id,Name,ParentId from Attachments),(select Id,Name,SBQQ__Quote__c,SBQQ__AttachmentId__c,SBQQ__DocumentId__c,SBQQ__SignatureStatus__c,SBES__Agreement__c from SBQQ__R00N70000001lX7YEAU__r where Name != null),OwnerId,CurrencyIsoCode,LastModifiedDate,Name,Quote_Name__c,Quote_Number__c,Siebel_Row_Id__c,Siebel_Sub_Status__c,Doc_Cloud_Upload_Status__c from SBQQ__Quote__c where Id=:sQuoteId];
        Map<Id,SBQQ__Quote__c> mQuote = new Map<Id,SBQQ__Quote__c>(lQuotes);
        Map<Id,List<SBQQ__QuoteDocument__c>> mQuoteDocs = new Map<Id,List<SBQQ__QuoteDocument__c>>();
        for(SBQQ__Quote__c myQuote: lQuotes){
            //Store quote documents of each quote
            SBQQ__QuoteDocument__c[] qDocs = myQuote.getSObjects('SBQQ__R00N70000001lX7YEAU__r');
            mQuoteDocs.put(myQuote.Id,qDocs);
        }
        Set<Id> sQuoteAggrementIds = new set<Id>();
        Set<Id> sAgreementIds;
        //Store the  quote document corresponding to each agreement
        Map<Id,SBQQ__QuoteDocument__c> mAggrementQDocId = new Map<Id,SBQQ__QuoteDocument__c>();
        for(Id myQuoteId : mQuoteDocs.keySet()){
            for(SBQQ__QuoteDocument__c myQD : mQuoteDocs.get(myQuoteId)){
                mAggrementQDocId.put(myQD.SBES__Agreement__c,myQD);
                sQuoteAggrementIds.add(myQD.SBES__Agreement__c);
            }
        }
        
        //Get all agreements details that are in scope
        //TODO-uncomment below line
        List<echosign_dev1__SIGN_Agreement__c> lAggrements = [select Id,Name,SBES__Quote_Document__c,Amazon_Upload_Status__c from echosign_dev1__SIGN_Agreement__c  where Id =:sQuoteAggrementIds AND Amazon_Upload_Status__c=false];
        //List<echosign_dev1__SIGN_Agreement__c> lAggrements = [select Id,Name,SBES__Quote_Document__c,Amazon_Upload_Status__c from echosign_dev1__SIGN_Agreement__c  where Id =:sQuoteAggrementIds];
        
        Map<Id,echosign_dev1__SIGN_Agreement__c> mAggrements = new Map<Id,echosign_dev1__SIGN_Agreement__c>(lAggrements);    
        Set<Id> sAggrementIds = mAggrements != null ? mAggrements.keySet() : null;
        
        //Get attachments for the agreement
        //TODO - uncomment
        List<Attachment> lAttachments = [select Id,Name,ParentId,Body, BodyLength, Description   from Attachment where ParentId =:sAggrementIds and Name like '%signed.pdf%'];
        
        //TODO-TEST attachment
        //List<Attachment> lAttachments =[select Id,Name,ParentId,Body, BodyLength, Description From Attachment where ParentID='0013000000jckxu'];
        //end
        
        List<SBQQ__Quote__c> lQuoteToUpdate = new List<SBQQ__Quote__c>();
        List<echosign_dev1__SIGN_Agreement__c> lAgreementToUpdate = new List<echosign_dev1__SIGN_Agreement__c>();
        
        //If no token is available then ignore the whole submit process
        if(returnedToken !=null && returnedToken !=''){
            //For each document that meets the criteria, upload into AWS
            for(Attachment attach : lAttachments){
                
                //Start work for the 2nd web service call
                
                echosign_dev1__SIGN_Agreement__c myAggrement = mAggrements.get(attach.ParentId);
                
                //TODO
                //myAggrement = mAggrements.get('a2a14000001KGkZ');
                //END TODO
                //Get the quote document for the agreement
                SBQQ__QuoteDocument__c quoteD = mAggrementQDocId.get(attach.ParentId);
                //TODO
                //quoteD = mAggrementQDocId.get('a2a14000001KGkZ');
                //END TODO
                
                
                //Get the quote for the quote document
                SBQQ__Quote__c myQuote = mQuote.get(quoteD.SBQQ__Quote__c);
                
                //Generate the request object for the web service call
                AWSCloudAttachURLRequest cmfDocReq = CloudAttachmentUtil.createURLRequest(myQuote,attach);
                
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                String endPoint= ServerUrl__c.getall().get('cmsURL').ServerUrl__c +'/cloudfiles/upload/'+returnedToken;
                request.setEndpoint(endPoint);
                request.setTimeout(120000);
                request.setMethod('POST');
                request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
                request.setBody(JSON.serialize(cmfDocReq));
                System.debug('\n cmfDocReq.toString()='+JSON.serialize(cmfDocReq));
                HttpResponse response = null;
                AWSCloudAttachURLResponse resp;
                try{
                    if(Test.isRunningTest()){
                        response = AWSCloudAttachURLResponse.testResponse();
                    }else{
                        response = http.send(request);
                    }
                    //System.debug('\n 2nd call response--'+response);
                    System.debug('\n 2nd call respString response--'+response.getBody());
                    
                    String responseMsg = response != null ? response.getBody() : null;
                    System.debug('\n 2nd call responseMsg--'+responseMsg);
                    if(response.getStatusCode() == 200){
                        intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,myQuote.Id,quoteD.Id,myAggrement.Id,attach.Id,response.getStatusCode(),'SUCCESS',cmfDocReq.toString(),response.getBody(),'CMS: Get Document URL',endPoint,false));
                        String respString = Test.isRunningTest() ?  response.getBody() : response.getBody().substringBetween('[',']');
                        
                        System.debug('\n 2nd call  respString--'+respString);
                        
                        resp = AWSCloudAttachURLResponse.parse(respString);
                        System.debug('\n 2nd call resp--='+resp);
                        System.debug('\n 2nd call resp.UploadUrl--'+resp.UploadUrl);
                    }else{
                        //Request is not successful
                        intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,myQuote.Id,quoteD.Id,myAggrement.Id,attach.Id,response.getStatusCode(),'ERROR',cmfDocReq.toString(),responseMsg,'CMS: Get Document URL',endPoint,false));
                        System.debug('\n 2nd call resp FAILED--='+resp);
                        //System.debug('\n FAILED intLogListToBeInsert--='+intLogListToBeInsert);
                        System.debug('\n FAILED intLogListToBeInsert size--='+intLogListToBeInsert.size());
                        //Go to the next attachment
                        continue;                 
                    }
                }
                catch(Exception e){
                    System.debug('\n exception e=='+e.getMessage());
                    Integer errorCode = response != null ? response.getStatusCode() : null;
                    System.debug('\n 2nd call exception FAILED--='+e);
                    intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,myQuote.Id,quoteD.Id,myAggrement.Id,attach.Id,errorCode,'ERROR',cmfDocReq.toString(),e.GetMessage(),'CMS: Get Document URL',endPoint,false));
                    //Go to the next attachment
                    continue;
                }
                //End of 2nd Call
                //You should have the successful URL to upload now
                
                //TODO
                //comment below lines of code
               
                //
                //End of comment
                
                //Start of third call
                HttpRequest requestAWS = new HttpRequest();
                requestAWS.setEndpoint(resp.UploadUrl);
                requestAWS.setMethod('PUT');
                requestAWS.setTimeout(120000);
                
                requestAWS.setBodyAsBlob(attach.body);
                
                
                System.debug('\n attach byte='+EncodingUtil.base64Encode(attach.body));
                requestAWS.setHeader('Content-Type', 'binary/octet-stream');
                requestAWS.setHeader('x-amz-server-side-encryption', 'AES256');
                
                //System.debug('\n requestAWS='+requestAWS);
                System.debug('\n requestAWS body ='+requestAWS.getBody());
                
                boolean awsCallSuccess= false;
                String respAWSString;    
                try{
                    if(Test.isRunningTest()){
                        response  = CloudAttachmentUtil.sendTestSuccessResponse();
                    }else{
                        response = http.send(requestAWS);
                    }
                    System.debug('\n AWS 3rd call respStringresponse--'+response.getBody());
                    respAWSString = response.getBody();
                    System.debug('\n AWS 3rd call  respString--'+respAWSString);
                    if(response.getStatusCode() == 200){
                        System.debug('\n AWS Call is successfull');
                        awsCallSuccess = true;
                        intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,myQuote.Id,quoteD.Id,myAggrement.Id,attach.id,response.getStatusCode(),'SUCCESS','Attachment Body',response.getBody(),'AWS: Send Document',resp.UploadUrl,false));
                        
                    }else{
                        System.debug('\n AWS 3rd call Failed '); 
                        intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,myQuote.Id,quoteD.Id,myAggrement.Id,attach.id,response.getStatusCode(),'ERROR','Attachment Body',response.getBody(),'AWS: Send Document',resp.UploadUrl,false));
                        
                    }
                }catch(Exception e){
                    Integer erroCode = response != null ? response.getStatusCode() : null;
                    intLogListToBeInsert.add(IntegrationLogService.createIntegrationLogRecord(null,myQuote.Id,quoteD.Id,myAggrement.Id,attach.id,erroCode,'ERROR','Attachment Body',e.getMessage(),'AWS: Send Document',resp.UploadUrl,false));
                    
                    System.debug('\n AWS 3rd call Failed with exception ex=--'+e.getMessage());  
                    continue;
                }
                if(awsCallSuccess && !sAggrementProcIds.contains(myAggrement.Id)){
                    echosign_dev1__SIGN_Agreement__c agrmnt = new echosign_dev1__SIGN_Agreement__c();
                    agrmnt.Id=myAggrement.Id;
                    agrmnt.Amazon_Upload_Status__c  = true;
                    lAgreementToUpdate.add(agrmnt);
                    sAggrementProcIds.add(myAggrement.Id); 
                }
                //You need to update unique quote records 
                if(awsCallSuccess && !sExistQuoteIDs.contains(myQuote.Id)){
                    SBQQ__Quote__c q = new SBQQ__Quote__c();
                    q.Id=myQuote.Id;
                    q.Doc_Cloud_Upload_Status__c = true;
                    lQuoteToUpdate.add(q);
                    sExistQuoteIDs.add(myQuote.Id);
                }
            }
        }
        //Quote update
        if(!lQuoteToUpdate.isEmpty()){
            update lQuoteToUpdate;
        }
        //Agreement update
        if(!lAgreementToUpdate.isEmpty()){
            update lAgreementToUpdate;
        }
        //Insert the log records
        if(!intLogListToBeInsert.isEmpty()){
            insert intLogListToBeInsert;
        }
    }
      
    /**
     * Method to create body for the token request web service call
     * 
     **/ 
    public static String createTokenBody(SBQQ__QuoteDocument__c inDoc){
        //TODO review the client id
        //String reqBody ='{\"ClientId\" : \"'+Label.cloudattachment_ClientID+'\"}';
        //END
        String reqBody ='{\"ClientId\" : \"'+Label.CMF_Cloud_Attachment_ClientId+'\"}';
        System.debug('\n reqBody=='+reqBody);
        return reqBody;
    }
    
    /**
     * Method to make web service call to get the token
     * 
     **/    
    public static HttpResponse sendRequest(CloudAttachmentService.method m,String sBody,String endPoint){
        
        HttpRequest caRequest = new HttpRequest();
        caRequest.setTimeout(120000);
        caRequest.setEndpoint(endPoint);
        
        if(m == method.GET){
            caRequest.setMethod('GET');
        }else if(m == method.PUT){
             caRequest.setMethod('PUT');
        }else if(m == method.POST){
             caRequest.setMethod('POST');
        }
        if(String.isNotBlank(sBody)){
           //caRequest.setBody(sBody);
        }
        
        
        HttpResponse response;
        try{
            if(Test.isRunningTest()){
                response = CloudAttachmentUtil.sendTestSuccessResponse();
            }else{
                response = new Http().send(caRequest);
            }
            System.debug('\n GET response=='+response);
            System.debug('\n GET response.getStatusCode=='+response.getStatusCode());
            System.debug('\n GET response.getStatus=='+response.getStatus());
            System.debug('\n GET response.getBody=='+response.getBody());
        }catch(Exception ex){
            System.debug('\n ex=='+ex);
            throw ex;
        }
        return response;
    }
    
       
}
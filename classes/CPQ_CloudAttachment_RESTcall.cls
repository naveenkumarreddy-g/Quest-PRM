/* 
####################################
Developer Name : Rajesh Thumu
Description: To open Amazon Cloud Attachements we need to get a token from CFM (webportal).
Earlier we use castiron to get the token,now we are quering the webportal directly to get the token.
ITSM#/Project Name:DSG447530 - Update Cloud attachments iframe URL to work outside VPN
Test Class Name: CPQ_CloudAttachment_RESTcall_Test
Referenced in :   
Reviewed By:
####################################
*/

global class CPQ_CloudAttachment_RESTcall {

    class file {
        String createdBy;
        public file(String s) {
            createdBy = s;
        }
    }
    class MetadataQuoteOrder {
        string docId;
        String DocType;
        String DocIds;
        String DocTypes;
        public MetadataQuoteOrder(String did, string dtype, string dids, String dtypes) {
            docId = did;
            DocType = dtype;
            DocIds = dids;
            DocTypes = dtypes;
        }

    }

    webService static String getToken(String QuoteID) {

        String objectName = 'QUOTE';
        if (QuoteID != null && QuoteID.substring(0, 3) == '801') {
            objectName = 'ORDER';
        } else if (QuoteID != null && QuoteID.substring(0, 3) == 'aJ5') {
            objectName = 'PROJECT';
        }
        String QuoteStatus='';
        if(objectName == 'QUOTE'){
            List<SBQQ__Quote__c> qteList = [select id,SBQQ__Status__c from SBQQ__Quote__c where Id=:QuoteID limit 1];
            if(qteList.size()>0)
                QuoteStatus = qteList[0].SBQQ__Status__c;
        }
        system.debug('GK:Quote Status is: '+ QuoteStatus);
        
        MetadataQuoteOrder mqo = new MetadataQuoteOrder(quoteid, objectName, '', '');
        String currentUserEmailAddress = UserInfo.getUserEmail();
        if (currentUserEmailAddress == null) {
            currentUserEmailAddress = 'integration.user@quest.com';
        }
        file file1 = new file(currentUserEmailAddress);

        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeStringField('ClientId', Label.cloudattachment_ClientID);
        
        if(QuoteStatus != '6 - Created Order')
        	gen.writeStringField('Level', 'Admin');
        else
            gen.writeStringField('Level', 'Reader');

        gen.writeFieldName('File');
        gen.writeObject(file1);
        gen.writeFieldName('MetadataQuoteOrder');
        gen.writeObject(mqo);
        gen.writeEndObject();

        String reqBody = gen.getAsString();
        system.debug('ReqBody--' + reqBody);


        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(ServerUrl__c.getall().get('Webportal_CloudAttachment').ServerUrl__c);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');

        request.setBody(reqBody);
        HttpResponse response = http.send(request);
        System.debug('response--' + response.getBody());
        return response.getBody().substringBetween('"', '"');

    }
}
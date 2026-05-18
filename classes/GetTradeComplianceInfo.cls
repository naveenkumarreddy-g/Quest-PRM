/*
 * Name: GetTradeComplianceInfo
 * Type: Apex Class
 * Test Class: GetTradeComplianceInfo_Test
 * Description:  Controller class to get Trade Compliance info
 * Change History:
 *=========================================================================================================
 * Version     Author               Date  Modified             	Description
 * 1.0         Quest          	 	01/10/2019       		1. Initial Version created
 * 2.0 		   Gokulnath K			10/May/2019				2. Modified it as part of ITQTC-3880 Trade compliance integration from SFDC
 */
global class GetTradeComplianceInfo {
    /*
    @future
    global static void GetTradeComplianceInfoAsync(Id orderId) {
        GetTradeComplianceDetails(orderId);
    }
    */
    global static TradeComplianceResponse GetTradeComplianceDetails(Id orderId) {
		List<Order> orders = [select Id,Siebel_Row_Id__c,SBQQ__Quote__c,SBQQ__Quote__r.Name,Bill_To_Account__r.Country__r.Country_Code__c,Ship_To_Account__r.Country__r.Country_Code__c,End_User_Account__r.Country__r.Country_Code__c,CreatedBy.Name,CreatedById,CreatedDate,Bill_To_Account__c,Bill_To_Account__r.Name,Bill_To_Account__r.Siebel_Row_Id__c,Bill_To_Account__r.SiebelAccountId__c,Ship_To_Account__r.Siebel_Row_Id__c,Ship_To_Account__r.Name,Ship_To_Account__r.SiebelAccountId__c,Bill_To_Account__r.Zip_Postal_Code__c,Bill_To_Account__r.Street__c,Bill_To_Account__r.City__c,Bill_To_Account__r.State__r.Name,Bill_To_Account__r.BillingState,Bill_To_Account__r.BillingStreet,Bill_To_Account__r.BillingCity,Bill_To_Account__r.BillingCountry,Bill_To_Account__r.BillingPostalCode,Ship_To_Account__r.Zip_Postal_Code__c,Ship_To_Account__r.Street__c,Ship_To_Account__r.City__c,Ship_To_Account__r.State__r.Name,Ship_To_Account__r.BillingStreet,Ship_To_Account__r.BillingState,Ship_To_Account__r.BillingCity,Ship_To_Account__r.BillingCountry,Ship_To_Account__r.BillingPostalCode,End_User_Account__c,End_User_Account__r.Name,End_User_Account__r.SiebelAccountId__c,End_User_Account__r.Zip_Postal_Code__c,End_User_Account__r.Street__c,End_User_Account__r.City__c,End_User_Account__r.State__r.Name,End_User_Account__r.BillingStreet,End_User_Account__r.BillingState,End_User_Account__r.BillingCity,End_User_Account__r.BillingCountry,End_User_Account__r.BillingPostalCode,End_User_Account__r.Siebel_Row_Id__c,Bill_To_Location__r.Street__c,Bill_To_Location__r.City__c,Bill_To_Location__r.Country__r.Country_Code__c,Bill_To_Account__r.SFDC_Account_ID__c,Bill_To_Location__r.State_Province__r.VAL__c,
Ship_To_Location__r.Street__c,Ship_To_Location__r.City__c,Ship_To_Location__r.Country__r.Country_Code__c,Ship_To_Account__r.SFDC_Account_ID__c,Ship_To_Location__r.State_Province__r.VAL__c,
End_User_Location__r.Street__c,End_User_Location__r.City__c,End_User_Location__r.Country__r.Country_Code__c,End_User_Account__r.SFDC_Account_ID__c,End_User_Location__r.State_Province__r.VAL__c from Order where Id=:orderId];
        Order order = orders != null ? orders[0] : null;
        String siebelRowId = order != null ? order.Bill_To_Account__r.SFDC_Account_ID__c : null;
        TradeComplianceResponse interfaceResponse;
        //String retVat ='Unable to retrieve trade compliance information';
        if(order != null){
            TradeComplianceRequest interfaceRequest = new TradeComplianceRequest();
            interfaceRequest.created_by = order.CreatedBy.Name;
            interfaceRequest.created_date = string.valueOfGmt(order.CreatedDate);
       		interfaceRequest.export_date = string.valueOfGmt(order.CreatedDate);	
        	interfaceRequest.exptx_num = order.SBQQ__Quote__r.Name;
        	interfaceRequest.exptx_type=0;
        	interfaceRequest.sub_org='SBLORD101';
        	interfaceRequest.export_date_Field=string.valueOfGmt(order.CreatedDate);
        	interfaceRequest.created_date_Field=string.valueOfGmt(order.CreatedDate);
        

			TradeComplianceRequest.Ems_exptx_itm ems_exptx_itm = new  TradeComplianceRequest.Ems_exptx_itm();
        	ems_exptx_itm.item_num ='1.1';
        	interfaceRequest.ems_exptx_itm = ems_exptx_itm;
        
            List<TradeComplianceRequest.Partners> partners = new List<TradeComplianceRequest.Partners>();
            if(order.Bill_To_Account__c != null && order.Bill_To_Location__c != null){
                //TradeComplianceRequest.Partners partner = populatePartner( order.Bill_To_Account__r.BillingStreet,order.Bill_To_Account__r.BillingCity,order.Bill_To_Account__r.Country__r.Country_Code__c,order.Bill_To_Account__r.Name,order.Bill_To_Account__r.Siebel_Row_Id__c,order.Bill_To_Account__r.BillingState, 0);
                TradeComplianceRequest.Partners partner = populatePartner( order.Bill_To_Location__r.Street__c,order.Bill_To_Location__r.City__c,order.Bill_To_Location__r.Country__r.Country_Code__c,order.Bill_To_Account__r.Name,order.Bill_To_Account__r.SFDC_Account_ID__c,order.Bill_To_Location__r.State_Province__r.VAL__c, 0);
                partners.add(partner);
            }
            if(order.Ship_To_Account__c != null && order.Ship_To_Location__c != null){
                //TradeComplianceRequest.Partners partner = new TradeComplianceRequest.Partners();
                //TradeComplianceRequest.Partners partner = populatePartner( order.Ship_To_Account__r.BillingStreet,order.Ship_To_Account__r.BillingCity,order.Ship_To_Account__r.Country__r.Country_Code__c,order.Ship_To_Account__r.Name,order.Ship_To_Account__r.Siebel_Row_Id__c,order.Ship_To_Account__r.BillingState, 2);
                TradeComplianceRequest.Partners partner = populatePartner( order.Ship_To_Location__r.Street__c,order.Ship_To_Location__r.City__c,order.Ship_To_Location__r.Country__r.Country_Code__c,order.Ship_To_Account__r.Name,order.Ship_To_Account__r.SFDC_Account_ID__c,order.Ship_To_Location__r.State_Province__r.VAL__c, 2);
                partners.add(partner);
            }
            if(order.End_User_Account__c != null && order.End_User_Location__c != null){
                //TradeComplianceRequest.Partners partner = populatePartner( order.End_User_Account__r.BillingStreet,order.End_User_Account__r.BillingCity,order.End_User_Account__r.Country__r.Country_Code__c,order.End_User_Account__r.Name,order.End_User_Account__r.Siebel_Row_Id__c,order.End_User_Account__r.BillingState, 3);
				TradeComplianceRequest.Partners partner = populatePartner( order.End_User_Location__r.Street__c,order.End_User_Location__r.City__c,order.End_User_Location__r.Country__r.Country_Code__c,order.End_User_Account__r.Name,order.End_User_Account__r.SFDC_Account_ID__c,order.End_User_Location__r.State_Province__r.VAL__c, 3);
                partners.add(partner);
            }
            
            //GK
             
            List<Account> qstAccounts = new List<Account>();
                qstAccounts = [select Id,Name,Primary_Bill_To_Location__r.Street__c, Primary_Bill_To_Location__r.City__c,Primary_Bill_To_Location__r.Country__r.Country_Code__c,SFDC_Account_ID__c,Primary_Bill_To_Location__r.State_Province__r.VAL__c ,Siebel_Row_Id__c,SiebelAccountId__c,Zip_Postal_Code__c,Street__c,City__c,State__r.Name,BillingState,BillingStreet,BillingCity,Country__r.Country_Code__c,BillingPostalCode from Account where Name='QUEST SOFTWARE INC' and Primary_Bill_To_Location__r.Country__r.Country_Code__c='US' and Primary_Bill_To_Location__r.City__c='Aliso Viejo' and Primary_Bill_To_Location__c != null limit 1];
        	   		
            if(qstAccounts.size() > 0 ){
                Account qstAccount = qstAccounts[0]; 
                //TradeComplianceRequest.Partners partner = populatePartner(qstAccount.BillingStreet,qstAccount.BillingCity,qstAccount.Country__r.Country_Code__c,qstAccount.Name,qstAccount.Siebel_Row_Id__c,qstAccount.BillingState, 4);
                TradeComplianceRequest.Partners partner = populatePartner(qstAccount.Primary_Bill_To_Location__r.Street__c,qstAccount.Primary_Bill_To_Location__r.City__c,qstAccount.Primary_Bill_To_Location__r.Country__r.Country_Code__c,qstAccount.Name,qstAccount.SFDC_Account_ID__c,qstAccount.Primary_Bill_To_Location__r.State_Province__r.VAL__c, 4);
                partners.add(partner);
                system.debug('GK-Dynamic: '+partner);
            }
            else{
                TradeComplianceRequest.Partners partner = populatePartner('4 Polaris Way','Aliso Viejo','US','Quest Software Inc.','1-7D8UQY','CA', 4);
                partners.add(partner);
                system.debug('GK-Static: '+partner);
            }
            
          
            //GK
             interfaceRequest.Partners = partners;

            try{
                interfaceResponse = GetTradeComplianceInfo.getTradeComplianceInformation(interfaceRequest,orderId);
            }catch(Exception ex){
                interfaceResponse = reProcessTradeCompliance(interfaceRequest,orderId, ex);
                /*
                interfaceResponse = new TradeComplianceResponse();
                interfaceResponse.message = ex.getMessage();
                interfaceResponse.statusCode =500;
                System.debug('\n error processing tax='+ex.getMessage());
                //resultmsg ='Unable to process tax calculation. Please try again';
                
                interfaceResponse = GetTradeComplianceInfo.getTradeComplianceInformation(interfaceRequest);
                */
            }
            System.debug('\n interfaceResponse=='+interfaceResponse);
          
            //retVat = 'Trade compliance status is success';

        }
        return interfaceResponse;
    }
    public static TradeComplianceResponse reProcessTradeCompliance(TradeComplianceRequest interfaceRequest, String orderId, Exception ex) {
        TradeComplianceResponse interfaceResponse;
        interfaceResponse = new TradeComplianceResponse();
        interfaceResponse.message = ex != null ? ex.getMessage() :'';
        interfaceResponse.statusCode =500;
        //System.debug('\n error processing tax='+ex.getMessage());
        //resultmsg ='Unable to process tax calculation. Please try again';

        interfaceResponse = GetTradeComplianceInfo.getTradeComplianceInformation(interfaceRequest,orderId);

        return interfaceResponse;
    }
    public static TradeComplianceResponse getTradeComplianceInformation(TradeComplianceRequest interfaceRequest,String orderId) {
        TradeComplianceResponse interfaceResponse = new TradeComplianceResponse();

        HttpResponse response = new HttpResponse();

        Http http = new Http();

        HttpRequest request = new HttpRequest();
        String tradeAPIURL = Credentials__c.getOrgDefaults().TRADE_COMPLIANCE_URL__c;
        String tradeAPIToken = Credentials__c.getOrgDefaults().TRADE_COMPLIANCE_TOKEN__c;
       


        //String endpointURL = Label.VAT_API_URL + Label.VAT_API_TOKEN;
        String endpointURL =tradeAPIURL + tradeAPIToken;

//String endpointURL ='';
        System.debug('\n endpointURL=' + endpointURL);

        request.setEndpoint(endpointURL);
        request.setMethod('POST');
        request.setHeader('Content-type', 'application/json');
        request.setHeader('Accept', 'application/json');
        //request.setHeader('X-ApiKey', Label.VAT_API_TOKEN);
       
		if(!Test.isRunningTest()){
        	request.setHeader('X-ApiKey', tradeAPIToken);     
        }
        

        request.setBody(JSON.serialize(interfaceRequest));

        System.debug('\n request==' + JSON.serialize(interfaceRequest));
        if (Test.isRunningTest()) {
            response = GetTradeComplianceInfo.getTestResponse();
        } else {
            response = http.send(request);
            //GK Code start
            Boolean isCompliancePassed = false;
            if (response.getStatusCode() == 200){
                JSONParser parser = JSON.createParser(response.getBody());
                while (parser.nextToken() != null) {
                    if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'OrderIsOpen')) {
                        parser.nextToken();
                        isCompliancePassed=parser.getBooleanValue();
                        system.debug('-GK-from webmethod class: OrderIsOpen from trade compliance check value is='+ isCompliancePassed);
                    }
                }
            }
           
            //GK Code End
            if(!isCompliancePassed || (response.getStatusCode() != 200))
            	IntegrationLogService.createIntegrationLogRecordForOrder(orderId,response.getStatusCode(),'SUCCESS',request.getBody(),response.getBody(),'TradeComplianceCheck',endpointURL,true);

        }
        System.debug('\n response=='+response);

        string jsonResponseString = response!= null ? response.getBody() : null;


        System.debug('\n jsonResponseString==' + jsonResponseString);
        interfaceResponse = TradeComplianceResponse.parse(jsonResponseString);
        interfaceResponse.statusCode = response!=null ? response.getStatusCode() : null;
        interfaceResponse.message = response != null ? response.getBody() : null;
        return interfaceResponse;
    }
    public static TradeComplianceRequest.Partners populatePartner(String street, String city, String country, String accountName, String siebelRowId, String state, Integer partnerType){
        TradeComplianceRequest.Partners partner = new TradeComplianceRequest.Partners();
        partner.address_1 =street;
        partner.city =city;
        partner.ctry_code =country;
        partner.name_1 =accountName;
        partner.ptnr_id =siebelRowId;
        partner.state_code =state;
        partner.PartnerType = partnerType;

        return partner;
    }
    global static HttpResponse getTestResponse() {
        HttpResponse response = new HttpResponse();
        response.setStatusCode(200);
        response.setStatus('SUCCESS');
        response.setBody(TradeComplianceResponse_Test.json);

        return response;


    }
}
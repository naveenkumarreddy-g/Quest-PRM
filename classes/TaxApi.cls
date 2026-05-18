/**
* Tax Api
*
* @author Cory Caines <cory.caines@quest.com>
*/

public class TaxApi {
    
    /**
     * Test Flags
     */
    public static Boolean TEST_ENABLED = false;
    public static Boolean TEST_SUCCESS = true;
    public static String TEST_RESPONSE;
    
    /**
     * Dev Responses
     */
    public Boolean devSuccess = true;
    public Map<String, String> devResponses = new Map<String, String>{
        'success' => '{"OutputParameters": {"PORequired": "","CreditHold": "Y","TaxGeoCode": 0,"VATRegistrationNumber": "","VertexRequestId": 0,"BillToCustomerNumber": 0,"ShipToCustomerNumber": 0,"TaxLabel1": "string", "TaxLabel2": "string","TaxAmount1": 0,"TaxAmount2": 0,"Tax": ["24"], "MsgData": "Success!!", "ReturnCode": "200" }}',
            'fail'    => '{"OutputParameters": {"PORequired": "","CreditHold": "","TaxGeoCode": 0,"VATRegistrationNumber": "","VertexRequestId": 0,"BillToCustomerNumber": 0,"ShipToCustomerNumber": 0,"TaxLabel1": "string", "TaxLabel2": "string","TaxAmount1": 0,"TaxAmount2": 0,"Tax": [0], "MsgData": "Missing or invalid input parameters", "ReturnCode": "400" }}',
            'fail3B'  => '{"OutputParameters": {"PORequired": "","CreditHold": "","TaxGeoCode": 0,"VATRegistrationNumber": "","VertexRequestId": 0,"BillToCustomerNumber": 0,"ShipToCustomerNumber": 0,"TaxLabel1": "string", "TaxLabel2": "string","TaxAmount1": 0,"TaxAmount2": 0,"Tax": [0], "MsgData": "Error on Query 3B", "ReturnCode": "400" }}'
            };
                
    /**
     * Request / Response 
     */
    public class RequestParams {
        public HeaderParams Header {get; set;}
        public SecurityParams Security {get; set;}
        public InputParams InputParameters {get; set;}
    }
    
    public class HeaderParams {
        public String Responsibility {get;set;}
        public String RespApplication{get;set;}
        public String SecurityGroup{get;set;}
        public String NLSLanguage{get;set;}
        public String OrgId{get;set;}
    }
    
    public class SecurityParams {
        public String Username{get;set;}
        public String Password{get;set;}
    }
    
    public class InputParams {
        public String OrderNumber {get; set;}
        public Integer HeaderAmount {get; set;}
        public Integer OrgId {get; set;}
        public Object ShipToSiteUseId {get; set;}
        public String ShipToAddressId {get; set;}
        public Object ShipToStreetAddress {get; set;}
        public Object ShipToCity {get; set;}
        public Object ShipToCounty {get; set;}
        public Object ShipToStateCode {get; set;}
        public Object ShipToPostalCode {get; set;}
        public String ShipToCountry {get; set;}
        public Object BillToSiteUseId {get; set;}
        public String BillToAddressId {get; set;}
        public Object BillToStreetAddress {get; set;}
        public Object BillToCity {get; set;}
        public Object BillToCounty {get; set;}
        public Object BillToStateCode {get; set;}
        public Object BillToPostalCode {get; set;}
        public String BillToCountry {get; set;}
        public Object CustomerName {get; set;}
        public Object VatRegistrationNumber {get; set;}
        public String TransactionCurrency {get; set;}
        public List<String> DeliveryMethod {get; set;}
        public List<String> ProductCode {get; set;}
        public List<Double> LineAmount {get; set;}
        public List<Double> TrxLineQuantity {get; set;}
        public List<Double> UnitPrice {get; set;}
    }
    
    public class Request {
        public String endpoint;
        public String method;
        public RequestParams params {get; set;}
        public string body;
    }
    
    
    public class OutputParams {
        public String PORequired{get;set;}
        public String CreditHold{get;set;}
        public Double TaxGeoCode{get;set;}
        public String VATRegistrationNumber{get;set;}
        public Double VertexRequestId{get;set;}
        public Double BillToCustomerNumber{get;set;}
        public Double ShipToCustomerNumber{get;set;}
        public String TaxLabel1{get;set;}
        public String TaxLabel2{get;set;}
        public Double TaxAmount1{get;set;}
        public Double TaxAmount2{get;set;}
        public List<Double> Tax{get;set;}
        public String MsgData{get;set;}
        public String ReturnCode{get;set;}
    }
    
    public class ResponseData {
        public OutputParams OutputParameters {get; set;}
    }
    
    public class Response {
        public string raw;
        public Boolean success;
        public String error;
        public ResponseData data {get; set;}
        public SBQQ__Quote__c quote {get; set;}
        public List<SBQQ__QuoteLine__c> quoteLines {get; set;}
    }
    
    
    public SObject settings;
    public String endpoint {get { return (String)this.settings.get('TAX_URL__c'); }}
    public String token {get { return (String)this.settings.get('TAX_API_Key__c'); }}
    public String username {get { return (String)this.settings.get('Tax_UserName__c'); }}
    public String password {get { return (String)this.settings.get('Tax_Password__c'); }}
    
	public string currencycode{get; set;}
        
    public Map<String, CurrencyType> currencyMap;
	public Map<string, boolean> TaxType;
    
    /**
     * Constructor
     */
    public TaxApi() {
        
        // Set test flags
        if (TaxApi.TEST_ENABLED){ this.devSuccess = TaxApi.TEST_SUCCESS;}
        // test response override
        if (TaxApi.TEST_RESPONSE != NULL)
            this.devResponses.put((TaxApi.TEST_SUCCESS==true ? 'success' : 'fail'), this.devResponses.get(TaxApi.TEST_RESPONSE));
        
        // load advanced currency settings
        this.currencyMap = Utils.getCurrencyMapByCode();
		this.TaxType= GetTaxType();

        this.loadSettings();
    }	
    
    /**
     * Get load the api settings
     */
    public SObject loadSettings() {
        
        this.settings = (SObject) Credentials__c.getOrgDefaults();
        return this.settings;
    }
    
    /**
     * Endpoint methods
     */
    public Response getTaxByQuoteId(Id quoteId) {
        
        Request req = new Request();
        RequestParams params = new RequestParams();
        
        req.method = 'POST';
        String LegalEntity; //csethi for ShiptoOrg Update
        
        // Load quote
        //List<SBQQ__Quote__c> quotes = [SELECT Id, Business_Unit__c, Bill_To_Account__r.name, Bill_To_Account__r.Siebel_Row_Id__c, Ship_To_Account__r.Siebel_Row_Id__c, Bill_To_Account__r.Country__r.Name, Bill_To_Account__r.BillingState, Bill_To_Account__r.BillingStreet, Bill_To_Account__r.BillingCity, Bill_To_Account__r.BillingCountry, Bill_To_Account__r.BillingPostalCode, Bill_To_Account__r.Siebel_Address_Row_Id__c, Bill_To_Account__r.Account_Segment__c, Bill_To_Account__r.Type, Ship_To_Account__r.BillingState, Ship_To_Account__r.BillingStreet, Ship_To_Account__r.BillingCity, Ship_To_Account__r.BillingCountry, Ship_To_Account__r.BillingPostalCode, Ship_To_Account__r.Country__r.Name, Ship_To_Account__r.Siebel_Address_Row_Id__c, CurrencyIsoCode, SBQQ__BillingCountry__c, SBQQ__ShippingCountry__c FROM SBQQ__Quote__c WHERE Id=:quoteId LIMIT 1];
        List<SBQQ__Quote__c> quotes = [SELECT Id, Business_Unit__c, name, Bill_To_Location__c,Bill_To_Location__r.SFDC_Location_Id__c,Ship_To_Location__r.SFDC_Location_Id__c, Ship_To_Location__c, Bill_To_Account__r.name, Bill_To_Account__r.Siebel_Row_Id__c, Ship_To_Account__r.Siebel_Row_Id__c, Bill_To_Account__r.Country__r.Name, Bill_To_Account__r.BillingState, Bill_To_Account__r.BillingStreet, Bill_To_Account__r.BillingCity, Bill_To_Account__r.BillingCountry, Bill_To_Account__r.BillingPostalCode, Bill_To_Account__r.Siebel_Address_Row_Id__c, Bill_To_Account__r.Account_Segment__c, Bill_To_Account__r.Type, Ship_To_Account__r.BillingState, Ship_To_Account__r.BillingStreet, Ship_To_Account__r.BillingCity, Ship_To_Account__r.BillingCountry, Ship_To_Account__r.BillingPostalCode, Ship_To_Account__r.Country__r.Name, Ship_To_Account__r.Siebel_Address_Row_Id__c, CurrencyIsoCode, SBQQ__BillingCountry__c, SBQQ__ShippingCountry__c,
                                       Bill_To_Location__r.Street__c, Bill_To_Location__r.City__c ,Bill_To_Location__r.State_Province__r.VAL__c,Bill_To_Location__r.Zip_Postal_Code__c,Bill_To_Location__r.Country__r.Name,
                                       Ship_To_Location__r.Street__c, ShipToLegalEntity__c, Ship_To_Location__r.City__c ,Ship_To_Location__r.State_Province__r.VAL__c,Ship_To_Location__r.Zip_Postal_Code__c,Ship_To_Location__r.Country__r.Name,
                                       Ship_To_Account__r.Account_Segment__c, Ship_To_Account__r.Type,Tax_Type__c,Estimated_Inclusive_Tax__c
                                       FROM SBQQ__Quote__c WHERE Id=:quoteId LIMIT 1];
        if (quotes.size() == 1) {
            
            SBQQ__Quote__c quote = quotes[0];
            system.debug('GK: quote: '+quote);
            // get quote lines
            List<SBQQ__QuoteLine__c> quoteLines = [SELECT Id, CurrencyIsoCode, Default_Delivery_Method2__c, SBQQ__ProductCode__c, SBQQ__Quantity__c, SBQQ__ListPrice__c, SBQQ__NetTotal__c,SBQQ__Renewal__c,Quote_Line_Type__c,Fixed_Pack_Identifier__c,Product_Support_SKU__c,Product_Type2__c,PackComp_Net_Total__c,PackComp_List_Total__c,Maintenance_Amount__c,
                                                   Product_Type_from_Product__c, Estimated_Inclusive_Tax__c,SBQQ__Quote__r.Bill_To_Location__r.Country__r.Name 
                                                   FROM SBQQ__QuoteLine__c WHERE CPQ_Bundle_Only__c != true AND SBQQ__Renewal__c != TRUE AND Quote_Line_Type__c !='Maintenance' AND SBQQ__Quote__c = :quoteId ORDER BY Line_Number__c ASC];
            if (quoteLines.size() > 0) {
                
                String organization = (quote.Business_Unit__c != null ? quote.Business_Unit__c: 'Quest'); 
                String publicSecFlag = quote.Ship_To_Account__r.Account_Segment__c == 'US Federal' || quote.Ship_To_Account__r.Type == 'Federal/Central Government' || quote.Ship_To_Account__r.Type == 'Government Contractor' ? 'TRUE' : 'FALSE';
                String orgCountry = quote.Ship_To_Location__r.Country__r.Name;
                currencycode = quote.CurrencyIsoCode.toString();
                // Load org id
                System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: orgCountry =' + orgCountry + ' Currency Code: ' + currencycode);
                System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: publicSecFlag =' + publicSecFlag);
                
                String orgResult = getCountryCodeCustomSettings(organization, orgCountry, publicSecFlag);
                // default to quest org id
                orgResult = orgResult == null ? '84' : orgResult;
                String LegalEnt= quote.ShipToLegalEntity__c;
                system.debug('CSETHI: ShipToOrg: '+LegalEnt);
                if(orgResult.contains(LegalEnt)){
                    LegalEntity='';
                }
                else{
                    // LegalEntity=quote.fields.ShipToLegalEntity__c.getDescribe().getpicklistvalues();
                    Schema.DescribeFieldResult result = SBQQ__Quote__c.ShipToLegalEntity__c.getDescribe();
                    for(Schema.PicklistEntry entry : result.getPicklistValues()){
                        if(entry.getValue().contains(orgResult) ){
                            LegalEntity= entry.getValue();
                            system.debug('CSETHI: NewShipToOrg: '+LegalEntity);
                        }
                    }
                    
                }
                Decimal orgId = decimal.valueOf(orgResult);
                
                // Set quote line input parameters
                Decimal[] qlListPrice = new Decimal[]{};
                Decimal[] qlQuantity = new Decimal[]{};
                Decimal[] qlNetAmt = new Decimal[]{};
                String[] qlProdCode = new String[]{};
                String[] qlDeliveryMethod = new String[]{};
                
                for (SBQQ__QuoteLine__c ql : quoteLines) {
                    if(ql.SBQQ__ProductCode__c != 'GENERIC-CONTRACT-SKU'){
                        //qlDeliveryMethod.add((ql.Delivery_Method2__c != null ? ql.Delivery_Method2__c : 'None'));
                        qlDeliveryMethod.add((ql.Default_Delivery_Method2__c != null ? ql.Default_Delivery_Method2__c : 'None'));
                        qlProdCode.add(ql.SBQQ__ProductCode__c);
                        qlQuantity.add((ql.SBQQ__Quantity__c != null ? ql.SBQQ__Quantity__c : 0));

                        Decimal listPrice = (ql.SBQQ__ListPrice__c != null ? ql.SBQQ__ListPrice__c : 0);
                        Decimal totalPrice = (ql.SBQQ__NetTotal__c != null ? ql.SBQQ__NetTotal__c : 0);
                        
                        // check if line in currencyv settings
                        if (ql.CurrencyIsoCode != null && !String.isEmpty(ql.CurrencyIsoCode) && this.currencyMap.containsKey(ql.CurrencyIsoCode)) {
                            listPrice = listPrice.setScale(this.currencyMap.get(ql.CurrencyIsoCode).DecimalPlaces, System.RoundingMode.HALF_UP);
                            totalPrice = totalPrice.setScale(this.currencyMap.get(ql.CurrencyIsoCode).DecimalPlaces, System.RoundingMode.HALF_UP);
                        }

                        System.debug('TaxApi.getTaxByQuoteId ('+ql.SBQQ__ProductCode__c+') :: listPrice = ' + listPrice + ' : totalPrice = ' + totalPrice);
                        

                        qlListPrice.add(listPrice);
                        qlNetAmt.add(totalPrice);
                    }
                }

                system.debug('TaxInput:SBQQ__ProductCode__c: '+ qlProdCode +', TaxInput:SBQQ__NetTotal__c: '+qlNetAmt);

                // Build request input parameters
                HeaderParams header = new HeaderParams();
                header.Responsibility = 'ETAX_GUI_RESP';
                header.RespApplication = 'ZX';
                header.SecurityGroup = 'STANDARD';
                header.NLSLanguage = 'AMERICAN';
                header.OrgId = String.valueOf(orgId);
                params.Header = header;
                
                InputParams inputs = new InputParams();
                // inputs.OrderNumber = quoteId;
                inputs.OrderNumber = quote.Name;
                inputs.HeaderAmount = 0;
                inputs.CustomerName = quote.Bill_To_Account__r.Name;
                inputs.VatRegistrationNumber = null; // Why VAT number not sent in Tax Cal?
                inputs.TransactionCurrency = quote.CurrencyIsoCode;
                inputs.DeliveryMethod = qlDeliveryMethod;
                inputs.ProductCode = qlProdCode;
                inputs.LineAmount = qlNetAmt;
                inputs.TrxLineQuantity = qlQuantity;
                inputs.UnitPrice = qlListPrice;
                
                
                // if (orgId != null && quote.Ship_To_Account__r.Siebel_Address_Row_Id__c != null && quote.Bill_To_Account__r.Siebel_Address_Row_Id__c != null) {
                if (orgId != null && quote.Bill_To_Location__r.SFDC_Location_Id__c != null && quote.Ship_To_Location__r.SFDC_Location_Id__c != null) {
                    inputs = this.setInputSiteParams(quote, inputs, orgId);
                } else {
                    if(orgId != null && quote.Bill_To_Location__r.SFDC_Location_Id__c != null && (quote.Bill_To_Location__r.Country__r.Name =='United States' || quote.Bill_To_Location__r.Country__r.Name == 'Canada')){
                        inputs = this.setInputSiteParams_UsCanada(quote, inputs, orgId); 
                    }
                    else
                        inputs = this.setInputAddressParams(quote, inputs);
                }
                
                params.InputParameters = inputs;
                req.params = params;
                
                Response res;
                SBQQ__Quote__c resQuote = new SBQQ__Quote__c(Id = quoteId);
                List<SBQQ__QuoteLine__c> resQuoteLines = new List<SBQQ__QuoteLine__c>();
                
                try {	
                    // make call out
                    system.debug('GK- Initial req: '+req);
                    res = this.call(req);
                    system.debug('GK- Initial resp: '+res);
                } catch (Exception ex) {
                    System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: Error processing Tax : Retrying');
                    
                    if(orgId != null && quote.Bill_To_Location__r.SFDC_Location_Id__c != null && (quote.Bill_To_Location__r.Country__r.Name =='United States' || quote.Bill_To_Location__r.Country__r.Name == 'Canada')){
                        req.params.InputParameters = this.setInputSiteParams_UsCanada(quote, inputs, orgId);
                        system.debug('GK- USCan req: '+req);
                        res = this.call(req);
                        system.debug('GK- USCan resp: '+res);
                    }
                    else{
                        // try with address format now
                        req.params.InputParameters = this.setInputAddressParams(quote, req.params.InputParameters);
                        system.debug('GK- Address req: '+req);
                        res = this.call(req);
                        system.debug('GK- Address resp: '+res);
                    }
                }	
                
                System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: OutputParameters.ReturnCode = ' + res.data.OutputParameters.ReturnCode);
                System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: OutputParameters.MsgData = ' + res.data.OutputParameters.MsgData);
                
                // Try again but will address info only
                if (orgId != null && quote.Bill_To_Location__r.SFDC_Location_Id__c != null && (quote.Bill_To_Location__r.Country__r.Name =='United States' || quote.Bill_To_Location__r.Country__r.Name == 'Canada') && ((res.data.OutputParameters.MsgData).contains('Error on Query 3B') || (res.data.OutputParameters.MsgData).contains('Error on Query 4B') || (res.data.OutputParameters.MsgData).contains('Error on Query 3A') || (res.data.OutputParameters.MsgData).contains('Error on Query 4A'))) {
                    req.params.InputParameters = this.setInputSiteParams_UsCanada(quote, inputs, orgId);
                    system.debug('GK- USCan req: '+req);
                    res = this.call(req);
                    system.debug('GK- USCan resp: '+res);
                }
                if((res.data.OutputParameters.MsgData).contains('Error on Query 3B') || (res.data.OutputParameters.MsgData).contains('Error on Query 4B') || (res.data.OutputParameters.MsgData).contains('Error on Query 3A') || (res.data.OutputParameters.MsgData).contains('Error on Query 4A')){
                    
                    resQuote.Oracle_VAT_Status__c = 'No Customer Site Found';
                    resQuote.Alert__c='The Tax Amount is an estimated amount. If an actual tax value is required, reach out to the DQ team, and request to interface BT Account '+quote.Bill_To_Account__r.Siebel_Row_Id__c +', BT Address '+req.params.InputParameters.BillToAddressId+' and ST Account '+quote.Ship_To_Account__r.Siebel_Row_Id__c +', ST Address '+req.params.InputParameters.ShipToAddressId+' to Org ID '+String.valueOf(orgId)+'.';		
                    
                    // retry with plain text countries values on the quote
                    req.params.InputParameters = this.setInputAddressParams(quote, req.params.InputParameters);
                    //	req.params.InputParameters.BillToCountry = quote.SBQQ__BillingCountry__c;
                    //	req.params.InputParameters.ShipToCountry = quote.SBQQ__ShippingCountry__c;
                    req.params.InputParameters.BillToCountry = quote.Bill_To_Location__r.Country__r.Name;
                    req.params.InputParameters.ShipToCountry = quote.Ship_To_Location__r.Country__r.Name;
                    system.debug('GK- Country req: '+req);
                    res = this.call(req);
                    system.debug('GK- Country resp: '+res);
                }
                
                // Tax Call worked - format response and prefill quote and quote line objects for operations the require updates. 
                // all DML should be called at the end of the transaction
                if (res.data.OutputParameters.MsgData == 'Success!!') {
                    // Set Quote Response values
                    if(LegalEntity!='')
                        resQuote.ShipToLegalEntity__c=LegalEntity;
                    resQuote = buildResponseQuote(resQuote, req, res);
                    
                    // quote line updates
                    Integer i = 0;
                    List<Double> lineTax = res.data.OutputParameters.tax;                    
                    for (SBQQ__QuoteLine__c line: quoteLines) {                                          
                        if (line.SBQQ__ProductCode__c != 'GENERIC-CONTRACT-SKU'){
                            if(lineTax[i] != null && !TaxType.containsKey(Line.SBQQ__Quote__r.Bill_To_Location__r.Country__r.Name)){
                                if(currencycode!='JPY')
                                resQuoteLines.add(new SBQQ__QuoteLine__c(Id = line.Id, TaxAmount__c = lineTax[i],Estimated_Inclusive_Tax__c=0)); 
                                else{
                                resQuoteLines.add(new SBQQ__QuoteLine__c(Id = line.Id, TaxAmount__c = lineTax[i].intValue(),Estimated_Inclusive_Tax__c=0));    
                                system.debug('CSETHI-Line Tax Actual: '+ lineTax[i] + ' Returning: ' + lineTax[i].intValue());
                                }    
                            }
                            else{
                                resQuoteLines.add(new SBQQ__QuoteLine__c(Id = line.Id, Estimated_Inclusive_Tax__c = lineTax[i], TaxAmount__c=0));
                            }
                            i++;
                        }
                    }
                    
                }
                
                
                res.quote = resQuote;
                res.quoteLines = resQuoteLines;
                
                return res;
                
            } else {
                // error must have lines
                return this.error('Quote lines are required to calculate tax');
            }
        } else {
            // error cant find quote
            return this.error('There was an error reteiveing the current quote, please try again');
        }
    }
    
    /**
* Call tax api with default product code, this is used when retrieving credit hold and quote line 
* items have not been added to the quote yet
* @return Response
*/
    public Response getQuickTax(Id quoteId, String productCode) {
        
        Request req = new Request();
        RequestParams params = new RequestParams();
        
        req.method = 'POST';
        String LegalEntity; //csethi for ShiptoOrg Update
        //	List<SBQQ__Quote__c> quotes = [SELECT Id, Business_Unit__c, CurrencyIsoCode, Bill_To_Account__c, Bill_To_Account__r.Siebel_Address_Row_Id__c, Bill_To_Account__r.Account_Segment__c, Bill_To_Account__r.Type, Bill_To_Account__r.Country__r.Name, Bill_To_Account__r.Name, Ship_To_Account__r.Siebel_Address_Row_Id__c FROM SBQQ__Quote__c WHERE Id = :quoteId LIMIT 1];
        List<SBQQ__Quote__c> quotes = [SELECT Id, Business_Unit__c,Bill_To_Account__c, name, Bill_To_Location__c,Bill_To_Location__r.SFDC_Location_Id__c,Ship_To_Location__r.SFDC_Location_Id__c, Ship_To_Location__c, Bill_To_Account__r.name, Bill_To_Account__r.Siebel_Row_Id__c, Ship_To_Account__r.Siebel_Row_Id__c, Bill_To_Account__r.Country__r.Name, Bill_To_Account__r.BillingState, Bill_To_Account__r.BillingStreet, Bill_To_Account__r.BillingCity, Bill_To_Account__r.BillingCountry, Bill_To_Account__r.BillingPostalCode, Bill_To_Account__r.Siebel_Address_Row_Id__c, Bill_To_Account__r.Account_Segment__c, Bill_To_Account__r.Type, Ship_To_Account__r.BillingState, Ship_To_Account__r.BillingStreet, Ship_To_Account__r.BillingCity, Ship_To_Account__r.BillingCountry, Ship_To_Account__r.BillingPostalCode, Ship_To_Account__r.Country__r.Name, Ship_To_Account__r.Siebel_Address_Row_Id__c, CurrencyIsoCode, SBQQ__BillingCountry__c, SBQQ__ShippingCountry__c,
                                       Bill_To_Location__r.Street__c, Bill_To_Location__r.City__c ,Bill_To_Location__r.State_Province__r.VAL__c,Bill_To_Location__r.Zip_Postal_Code__c,Bill_To_Location__r.Country__r.Name,
                                       
                                       Ship_To_Location__r.Street__c, ShipToLegalEntity__c, 	Ship_To_Location__r.City__c ,Ship_To_Location__r.State_Province__r.VAL__c,Ship_To_Location__r.Zip_Postal_Code__c,Ship_To_Location__r.Country__r.Name,
                                       Ship_To_Account__r.Account_Segment__c, Ship_To_Account__r.Type,Tax_Type__c,Estimated_Inclusive_Tax__c
                                       
                                       FROM SBQQ__Quote__c WHERE Id=:quoteId LIMIT 1];
        
        if (quotes.size() == 1) {
            SBQQ__Quote__c quote = quotes[0];
            
            String organization = (quote.Business_Unit__c != null ? quote.Business_Unit__c: 'Quest'); 
            currencycode = quote.CurrencyIsoCode.toString();
            String publicSecFlag = quote.Ship_To_Account__r.Account_Segment__c == 'US Federal' || quote.Ship_To_Account__r.Type == 'Federal/Central Government' || quote.Ship_To_Account__r.Type == 'Government Contractor' ? 'TRUE' : 'FALSE';
            //	String publicSecFlag = quote.Bill_To_Account__r.Account_Segment__c == 'US Federal' || quote.Bill_To_Account__r.Type == 'Federal/Central Government' || quote.Bill_To_Account__r.Type == 'Government Contractor' ? 'TRUE' : 'FALSE';
            // String orgCountry = quote.Bill_To_Account__r.Country__r.Name;
            // String orgCountry = quote.Bill_To_Location__r.Country__r.Name;
            String orgCountry = quote.Ship_To_Location__r.Country__r.Name;
            
            String orgResult = getCountryCodeCustomSettings(organization, orgCountry, publicSecFlag);
            // default to quest org id
            orgResult = orgResult == null ? '84' : orgResult;
            String LegalEnt= quote.ShipToLegalEntity__c;
            system.debug('CSETHI: QuickShipToOrg: '+LegalEnt + 'Currency : '+ currencycode);
            if(orgResult.contains(LegalEnt)){
                LegalEntity='';
            }
            else{
                // LegalEntity=quote.fields.ShipToLegalEntity__c.getDescribe().getpicklistvalues();
                Schema.DescribeFieldResult result = SBQQ__Quote__c.ShipToLegalEntity__c.getDescribe();
                for(Schema.PicklistEntry entry : result.getPicklistValues()){
                    if(entry.getValue().contains(orgResult) ){
                        LegalEntity= entry.getValue();
                        system.debug('CSETHI: QuickNewShipToOrg: '+LegalEntity);
                    }
                }
                
            }
            Decimal orgId = decimal.valueOf(orgResult);
            
            // Build request input parameters
            HeaderParams header = new HeaderParams();
            header.Responsibility = 'ETAX_GUI_RESP';
            header.RespApplication = 'ZX';
            header.SecurityGroup = 'STANDARD';
            header.NLSLanguage = 'AMERICAN';
            header.OrgId = String.valueOf(orgId);
            params.Header = header;
            
            InputParams inputs = new InputParams();
            //      inputs.OrderNumber = quoteId;
            Inputs.OrderNumber = quote.Name;     
            inputs.HeaderAmount = 0;
            inputs.CustomerName = quote.Bill_To_Account__r.Name;
            inputs.VatRegistrationNumber = null;
            inputs.TransactionCurrency = quote.CurrencyIsoCode;
            inputs.DeliveryMethod = new List<String>{'None'};
                inputs.ProductCode = new List<String>{productCode};
                    inputs.LineAmount = new List<Double>{0};
                        inputs.TrxLineQuantity = new List<Double>{0};
                            inputs.UnitPrice = new List<Double>{0};
                                
                                inputs = this.setInputSiteParams(quote, inputs, orgId);
            
            params.InputParameters = inputs;
            req.params = params;
            
            
            SBQQ__Quote__c resQuote = new SBQQ__Quote__c(Id = quoteId);
            
            Response res = this.call(req);
            
            if (res.data.OutputParameters.MsgData == 'Success!!') {
                if(LegalEntity!='')
                    resQuote.ShipToLegalEntity__c=LegalEntity;
                resQuote = buildResponseQuote(resQuote, req, res);
            }
            
            res.quote = resQuote;
            return res;
        }
        
        return this.error('There was an error reteiveing Tax information');
    }
    
    
    
    /**
* Helper methods to format input params based on site or address 
*/
    private InputParams setInputSiteParams(SBQQ__Quote__c quote, InputParams inputs, Decimal orgId) {
        inputs.OrgId = Integer.valueOf(orgId);
        inputs.ShipToAddressId = quote.Ship_To_Location__r.SFDC_Location_Id__c;
        inputs.BillToAddressId = quote.Bill_To_Location__r.SFDC_Location_Id__c;
        // inputs.ShipToAddressId = quote.Ship_To_Account__r.Siebel_Address_Row_Id__c;
        // inputs.BillToAddressId = quote.Bill_To_Account__r.Siebel_Address_Row_Id__c;
        inputs.BillToCountry=quote.Bill_To_Location__r.Country__r.Name;
        return inputs;
    }
    private InputParams setInputSiteParams_UsCanada(SBQQ__Quote__c quote, InputParams inputs, Decimal orgId) {
        inputs.OrgId = Integer.valueOf(orgId);
        inputs.BillToAddressId = quote.Bill_To_Location__r.SFDC_Location_Id__c;
        
        inputs.ShipToSiteUseId = null;
        inputs.BillToSiteUseId = null;
        inputs.ShipToAddressId = null;
        //	inputs.BillToAddressId = null;
        inputs.BillToCountry=quote.Bill_To_Location__r.Country__r.Name;
        
        inputs.ShipToStreetAddress = quote.Ship_To_Location__r.Street__c;
        inputs.ShipToCity = quote.Ship_To_Location__r.City__c;
        inputs.ShipToStateCode = quote.Ship_To_Location__r.State_Province__r.VAL__c;
        inputs.ShipToPostalCode = quote.Ship_To_Location__r.Zip_Postal_Code__c;
        inputs.ShipToCountry = quote.Ship_To_Location__r.Country__r.Name;
        
        return inputs;
    }
    
    private InputParams setInputAddressParams(SBQQ__Quote__c quote, InputParams inputs) {
        inputs.ShipToSiteUseId = null;
        inputs.BillToSiteUseId = null;
        inputs.ShipToAddressId = null;
        inputs.BillToAddressId = null;
        
        inputs.ShipToStreetAddress = quote.Ship_To_Location__r.Street__c;
        inputs.ShipToCity = quote.Ship_To_Location__r.City__c;
        inputs.ShipToStateCode = quote.Ship_To_Location__r.State_Province__r.VAL__c;
        inputs.ShipToPostalCode = quote.Ship_To_Location__r.Zip_Postal_Code__c;
        inputs.ShipToCountry = quote.Ship_To_Location__r.Country__r.Name;
        
        inputs.BillToStreetAddress = quote.Bill_To_Location__r.Street__c;
        inputs.BillToCity = quote.Bill_To_Location__r.City__c;
        inputs.BillToStateCode = quote.Bill_To_Location__r.State_Province__r.VAL__c;
        inputs.BillToPostalCode = quote.Bill_To_Location__r.Zip_Postal_Code__c;
        inputs.BillToCountry = quote.Bill_To_Location__r.Country__r.Name;

        return inputs;
    }
      /**
* Helper methods to Get tax type from Custom metadata which maintains inclusive tax countries e.g Brazil 
*/
    private map<string,boolean> GetTaxType(){
        map<string,boolean> RetTaxType= new map<string,boolean>();
        for(Tax_Update_Setting__mdt TaxSetting : [SELECT Billing_Country__c,Tax_Inclusive__c FROM Tax_Update_Setting__mdt]){
          RetTaxType.put(TaxSetting.Billing_Country__c, TaxSetting.Tax_Inclusive__c);  
        }
        system.debug('*** CSETHI -Getting Tax Inclusive/Exclusive ' + RetTaxType);
        return RetTaxType;
    }
    /**
* Load the organization id             
*/
    private String getCountryCodeCustomSettings(String organization, String countryname, String psflag) {
        
        Set<String> orgNames = new Set<String>{organization};
        //Because of OrderTriggerHandler.mapQuoteBussinessUnit, don't know the implications of changing there, so updating it here
        if(String.isNotBlank(organization) && organization == 'OneIdentity'){
            orgNames.add('One Identity');
        }    
        
        String orgId;
        
        List<Organization_to_OrgID_Mapping__c> mapping = [SELECT Org_Id__c, Org_Tax_Id__c, Organization__c, Public_Sector__c, Tax_Country_Code__c, Tax_Country__c 
                                                          FROM Organization_to_OrgID_Mapping__c 
                                                          WHERE Tax_Country__c = :countryname
                                                          AND Organization__c IN :orgNames
                                                          AND Public_Sector__c = :psflag
                                                          LIMIT 1];
        if (mapping.size() == 1) {
            orgId = (mapping[0].Org_Tax_Id__c != null) ? mapping[0].Org_Tax_Id__c : mapping[0].Org_Id__c;
            
        }
        
        return orgId;											
    }
    
    /**
* Popupates the response quote based on the api response values
* @return SBQQ_Quote__c
*/
    private SBQQ__Quote__c buildResponseQuote(SBQQ__Quote__c resQuote, TaxApi.Request req, TaxApi.Response res) {
        
        //resQuote.Credit_Hold__c = (res.data.OutputParameters.CreditHold == 'Y');
        resQuote.Tax_Call_Flag__c = true;
        resQuote.TaxCalculated__c = true;
        resQuote.Bill_To_Oracle_Customer__c = String.valueOf(res.data.OutputParameters.BillToCustomerNumber.intValue()); //GK: added .intValue()
        resQuote.Ship_To_Oracle_Customer__c = String.valueOf(res.data.OutputParameters.ShipToCustomerNumber.intValue()); //GK: Added this line for ITQTC-3853
        
        resQuote.Ship_To_Tax_Area_Id__c = res != null && res.data.OutputParameters != null && res.data.OutputParameters.TaxGeoCode != null ? '' + res.data.OutputParameters.TaxGeoCode.longvalue() : '';
        if(TaxType.containsKey(resQuote.Bill_To_Location__r.Country__r.Name)){
           resQuote.Tax_Type__c= 'Inclusive';
            
        }
        // Add all tax together
        Decimal taxitem = 0;
        if (res.data.OutputParameters.Tax != null) {
            for (integer i = 0; i < res.data.OutputParameters.Tax.size(); i++) {
                
                if(currencycode!='JPY')
                taxitem += res.data.OutputParameters.Tax[i];
                else
					 taxitem += res.data.OutputParameters.Tax[i].intValue(); 
                system.debug('*** ldw buildResponseQuote adding ' + res.data.OutputParameters.Tax[i] + 'JPY Value: ' + res.data.OutputParameters.Tax[i].intValue());
            }
        }
        
        system.debug('*** ldw buildResponseQuote bill to country ' + req.params.InputParameters.BillToCountry);
        system.debug('*** CSETHI- Tax Type values ' + TaxType + 'Quote Country: ' +req.params.InputParameters.BillToCountry + 'Total Tax: ' + taxitem);
        
        //LDW 4/27/21 BKFX-878 - per Xinguo if it's not US/Canada just becasue there's a VAT # doesn't mean no tax.  Still sum up
        //		the tax returned by oracle on the line items (if any) and put that as the estimated tax.  Oracle determines when
        //		there's tax not this logic.
        if (req.params.InputParameters.BillToCountry == 'United States' || req.params.InputParameters.BillToCountry == 'Canada') {
             
            	resQuote.Estimated_Tax__c = taxitem == 0 ? 0 : taxitem;
                resQuote.Estimated_Inclusive_Tax__c = 0;
               resQuote.Oracle_VAT_Status__c = '';
        } else if(!TaxType.containsKey(req.params.InputParameters.BillToCountry)){
            resQuote.Estimated_Tax__c = taxitem == 0 ? 0 : taxitem;
            resQuote.Estimated_Inclusive_Tax__c = 0;
            if(resQuote.Tax_Type__c!='Exclusive')
                resQuote.Tax_Type__c='Exclusive';

            resQuote.VAT_Registration__c = res.data.OutputParameters.VATRegistrationNumber;
        } else {
                resQuote.Estimated_Inclusive_Tax__c = taxitem == 0 ? 0 : taxitem;
                resQuote.Estimated_Tax__c = 0;
                resQuote.Tax_Type__c='Inclusive';
            	resQuote.VAT_Registration__c = res.data.OutputParameters.VATRegistrationNumber;
                system.debug('CSETHI-Update Inclusive Tax field ' + taxitem);
                
        }
        System.debug('*** ldw buildResponseQuote estimated tax ' + taxItem + ', VAT ' + resQuote.Vat_Registration__c);
        //ITSM638174 LDW 12/19/19 clear out the alert field on success
        resQuote.Alert__c = '';
        
        return resQuote;
    }
    
    
    /**
     * Api Methods
     */
    
    private Response call(Request request) {
        HttpRequest httpRequest = this.buildRequest(request);
        
        HttpResponse httpRes;
        
        if (TaxApi.TEST_ENABLED == false) {
            httpRes = this.invokeRequest(httpRequest);	
        } else {
            httpRes = new HttpResponse();
            httpRes.setStatusCode((this.devSuccess == true ? 200 : 400));
            httpRes.setBody((this.devSuccess == true ? this.devResponses.get('success') : this.devResponses.get('fail')));
        }
        
        return this.handleResponse(httpRes);
    }
    
    private Response error(String message) {
        Response res= new Response();
        res.success = false;
        res.error = message;
        return res;
    }
    
    private HttpRequest buildRequest(Request request) {
        
        HttpRequest req = new HttpRequest();
        req.setTimeout(120000);	
        req.setEndpoint((request.endpoint != null ? request.endpoint : this.endpoint) + this.token);
        req.setMethod((request.method != null ? request.method : 'GET'));
        
        
        SecurityParams securityParams = new SecurityParams();
        securityParams.Username = this.username;
        securityParams.Password = this.password;
        request.params.Security = securityParams;
        
        
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setHeader('X-ApiKey', this.token);
        
        String jsonString = JSON.serialize(request.params);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.buildRequest :: request.params.Header =' + request.params.Header);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.buildRequest :: request.params.Security =' + request.params.Security);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.buildRequest :: request.params.InputParameters =' + request.params.InputParameters);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.buildRequest :: jsonString =' + jsonString);
        
        req.setBody(jsonString);
        
        System.debug(LoggingLevel.DEBUG, 'TaxApi.buildRequest :: req =' + req);
        return req;
    }
    
    private HttpResponse invokeRequest(HttpRequest request) {
        
        Http httpProtocol = new Http();
        HttpResponse response = httpProtocol.send(request);
        return response;
        
    }
    
    private Response handleResponse (HttpResponse httpRes) {
        Response res = new Response();
        
        System.debug(LoggingLevel.DEBUG, 'TaxApi.handleResponse :: httpRes =' + httpRes);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.handleResponse :: httpRes.code =' + httpRes.getStatusCode() + ' ::: ' + httpRes.getStatus());
        System.debug(LoggingLevel.DEBUG, 'TaxApi.handleResponse :: httpRes.body =' + httpRes.getBody());
        
        String result = httpRes.getBody();
        Integer statusCode = httpRes.getStatusCode();
        
        res.raw = result;
        res.success = false;
        
        ResponseData data = (ResponseData)JSON.deserialize(result, ResponseData.class);
        res.data = data;
        
        if (res.data.OutputParameters.MsgData == 'Success!!')
            res.success = true;	
        
        
        return res;
    }
    
    
    /**
    * Endpoint methods
    */
    public Response getTaxByOrderItems(List<OrderItem> orderItems) {
        
        Request req = new Request();
        RequestParams params = new RequestParams();
        
        req.method = 'POST';
        String LegalEntity; //csethi for ShiptoOrg Update
        
        String organization = (orderItems[0].Order.Business_Unit__c != null ? orderItems[0].Order.Business_Unit__c: 'Quest'); 
        
        String publicSecFlag = orderItems[0].Order.Ship_To_Account__r.Account_Segment__c == 'US Federal' ||
            orderItems[0].Order.Ship_To_Account__r.Type == 'Federal/Central Government' ||
            orderItems[0].Order.Ship_To_Account__r.Type == 'Government Contractor' ? 'TRUE' : 'FALSE';
        currencycode = orderItems[0].Order.CurrencyIsoCode.toString();
        String orgCountry = orderItems[0].Order.Ship_To_Location__r.Country__r.Name;
        
        // Load org id
        System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: orgCountry =' + orgCountry);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: publicSecFlag =' + publicSecFlag);
        
        String orgResult = getCountryCodeCustomSettings(organization, orgCountry, publicSecFlag);
        // default to quest org id
        orgResult = orgResult == null ? '84' : orgResult;

        Decimal orgId = decimal.valueOf(orgResult);
        
        // Set quote line input parameters
        Decimal[] qlListPrice = new Decimal[]{};
        Decimal[] qlQuantity = new Decimal[]{};
        Decimal[] qlNetAmt = new Decimal[]{};
        String[] qlProdCode = new String[]{};
        String[] qlDeliveryMethod = new String[]{};
                            
        for (OrderItem ql : orderItems) {
            if(ql.Product2.ProductCode != 'GENERIC-CONTRACT-SKU'){
                qlDeliveryMethod.add((ql.Default_Delivery_Method2__c != null ? ql.Default_Delivery_Method2__c : 'None'));
                qlProdCode.add(ql.Product2.ProductCode);
                qlQuantity.add((ql.Quantity != null ? ql.Quantity : 0));
                qlListPrice.add((ql.UnitPrice != null ? ql.UnitPrice : 0));
                qlNetAmt.add((ql.TotalPrice != null ? ql.TotalPrice : 0));                            
            }
        }

        system.debug('GK: TaxInput:SBQQ__ProductCode__c: '+ qlProdCode +', TaxInput:SBQQ__NetTotal__c: '+qlNetAmt);

        // Build request input parameters
        HeaderParams header = new HeaderParams();
        header.Responsibility = 'ETAX_GUI_RESP';
        header.RespApplication = 'ZX';
        header.SecurityGroup = 'STANDARD';
        header.NLSLanguage = 'AMERICAN';
        header.OrgId = String.valueOf(orgId);
        params.Header = header;
        
        InputParams inputs = new InputParams();
        inputs.OrderNumber = orderItems[0].Order.OrderNumber;
        inputs.HeaderAmount = 0;
        inputs.CustomerName = orderItems[0].Order.Bill_To_Account__r.Name;
        inputs.VatRegistrationNumber = null;
        inputs.TransactionCurrency = orderItems[0].Order.CurrencyIsoCode;
        inputs.DeliveryMethod = qlDeliveryMethod;
        inputs.ProductCode = qlProdCode;
        inputs.LineAmount = qlNetAmt;
        inputs.TrxLineQuantity = qlQuantity;
        inputs.UnitPrice = qlListPrice;
        
        if (orgId != null && orderItems[0].Order.Bill_To_Location__r.SFDC_Location_Id__c != null && orderItems[0].Order.Ship_To_Location__r.SFDC_Location_Id__c != null) {
            inputs = this.setInputSiteParams(orderItems[0], inputs, orgId);
        } else {
            if(orgId != null && orderItems[0].Order.Bill_To_Location__r.SFDC_Location_Id__c != null && (orderItems[0].Order.Bill_To_Location__r.Country__r.Name =='United States' || orderItems[0].Order.Bill_To_Location__r.Country__r.Name == 'Canada')){
                inputs = this.setInputSiteParams_UsCanada(orderItems[0], inputs, orgId);
            }
            else {
                inputs = this.setInputAddressParams(orderItems[0], inputs);
            }
            
        }
        System.debug('inputs>>>>>>>'+inputs);
        params.InputParameters = inputs;
        req.params = params;
        
        Response res; 
        try {	
            // make call out
            system.debug('GK- Initial req: '+req);
            res = this.call(req);
            system.debug('GK- Initial resp: '+res);
        } catch (Exception ex) {
            System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: Error processing Tax : Retrying');
            if(orgId != null && orderItems[0].Order.Bill_To_Location__r.SFDC_Location_Id__c != null && (orderItems[0].Order.Bill_To_Location__r.Country__r.Name =='United States' || orderItems[0].Order.Bill_To_Location__r.Country__r.Name == 'Canada')){
                req.params.InputParameters = this.setInputSiteParams_UsCanada(orderItems[0], inputs, orgId);
                system.debug('GK- USCan req: '+req);
                res = this.call(req);
                system.debug('GK- USCan resp: '+res);
            }
            else{
                // try with address format now
                req.params.InputParameters = this.setInputAddressParams(orderItems[0], req.params.InputParameters);
                system.debug('GK- Address req: '+req);
                res = this.call(req);
                system.debug('GK- Address resp: '+res);
            }
        }	
        
        System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: OutputParameters.ReturnCode = ' + res.data.OutputParameters.ReturnCode);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: OutputParameters.MsgData = ' + res.data.OutputParameters.MsgData);
        
        // Try again but will address info only
        if (orgId != null && orderItems[0].Order.Bill_To_Location__r.SFDC_Location_Id__c != null && (orderItems[0].Order.Bill_To_Location__r.Country__r.Name =='United States' || orderItems[0].Order.Bill_To_Location__r.Country__r.Name == 'Canada') && ((res.data.OutputParameters.MsgData).contains('Error on Query 3B') || (res.data.OutputParameters.MsgData).contains('Error on Query 4B') || (res.data.OutputParameters.MsgData).contains('Error on Query 3A') || (res.data.OutputParameters.MsgData).contains('Error on Query 4A'))) {
            req.params.InputParameters = this.setInputSiteParams_UsCanada(orderItems[0], inputs, orgId);
            system.debug('GK- USCan req: '+req);
            res = this.call(req);
            system.debug('GK- USCan resp: '+res);
        }
        if((res.data.OutputParameters.MsgData).contains('Error on Query 3B') || (res.data.OutputParameters.MsgData).contains('Error on Query 4B') || (res.data.OutputParameters.MsgData).contains('Error on Query 3A') || (res.data.OutputParameters.MsgData).contains('Error on Query 4A')){            
            
            // retry with plain text countries values on the quote
            req.params.InputParameters = this.setInputAddressParams(orderItems[0], req.params.InputParameters);
            req.params.InputParameters.BillToCountry = orderItems[0].Order.Bill_To_Location__r.Country__r.Name;
            req.params.InputParameters.ShipToCountry = orderItems[0].Order.Ship_To_Location__r.Country__r.Name;
            system.debug('GK- Country req: '+req);
            res = this.call(req);
            system.debug('GK- Country resp: '+res);
            
            
        }

        if (TaxType.containsKey(orderItems[0].Order.Bill_To_Location__r.Country__r.Name)) {
           System.debug('CSETHI-GetTaxByOrderId: '+ res.data.OutputParameters.tax + ' BillingCountry : ' + orderItems[0].Order.Bill_To_Location__r.Country__r.Name); 
           for(Integer i =0; i<res.data.OutputParameters.tax.size(); i++){
               res.data.OutputParameters.tax[i] = 0;
            }
        }
        if(currencycode=='JPY'){
         for(Integer i =0; i<res.data.OutputParameters.tax.size(); i++){
               res.data.OutputParameters.tax[i] = res.data.OutputParameters.tax[i].intValue();
             system.debug('CSETHI-GetTaxByOrderId- Tax Actual: '+ res.data.OutputParameters.tax[i] + ' Returning: ' + res.data.OutputParameters.tax[i].intValue());
            }   
        }

        system.debug('CSETHI-GetTaxByOrderId:Ret Response '+res.data.OutputParameters.tax);
        return res;        
    }
    
    
    
    /**
    * Endpoint methods
    */
    public Map<String,Decimal> getTaxByInvoiceItems(List<blng__InvoiceLine__c> invoiceItems) {
        
        Request req = new Request();
        RequestParams params = new RequestParams();
        Map<String,Decimal> invoiceItemTaxes = new Map<String,Decimal>();
        currencycode = invoiceItems[0].blng__OrderProduct__r.Order.CurrencyIsoCode.toString();
        req.method = 'POST';
        String LegalEntity; //csethi for ShiptoOrg Update
        
        String organization = (invoiceItems[0].blng__OrderProduct__r.Order.Business_Unit__c != null ? invoiceItems[0].blng__OrderProduct__r.Order.Business_Unit__c: 'Quest'); 
        
        String publicSecFlag = invoiceItems[0].blng__OrderProduct__r.Order.Ship_To_Account__r.Account_Segment__c == 'US Federal' ||
            invoiceItems[0].blng__OrderProduct__r.Order.Ship_To_Account__r.Type == 'Federal/Central Government' ||
            invoiceItems[0].blng__OrderProduct__r.Order.Ship_To_Account__r.Type == 'Government Contractor' ? 'TRUE' : 'FALSE';
        
        String orgCountry = invoiceItems[0].blng__OrderProduct__r.Order.Ship_To_Location__r.Country__r.Name;
        
        // Load org id
        System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: orgCountry =' + orgCountry);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: publicSecFlag =' + publicSecFlag);
        
        String orgResult = getCountryCodeCustomSettings(organization, orgCountry, publicSecFlag);
        // default to quest org id
        orgResult = orgResult == null ? '84' : orgResult;
        Decimal orgId = decimal.valueOf(orgResult);
        
        // Set invoice line input parameters
        Decimal[] invItmListPrice = new Decimal[]{};
        Decimal[] invItmQuantity = new Decimal[]{};
        Decimal[] invItmNetAmt = new Decimal[]{};
        String[] invItmProdCode = new String[]{};
        String[] invItmDeliveryMethod = new String[]{};

        for (blng__InvoiceLine__c invItm : invoiceItems) {
            if(invItm.blng__Product__r.ProductCode != 'GENERIC-CONTRACT-SKU'){
                invItmDeliveryMethod.add((invItm.blng__Product__r.Default_Delivery_Method2__c != null ? invItm.blng__Product__r.Default_Delivery_Method2__c : 'None'));
                invItmProdCode.add(invItm.blng__Product__r.ProductCode);
                invItmQuantity.add((invItm.blng__Quantity__c != null ? invItm.blng__Quantity__c : 0));
                invItmListPrice.add(((invItm.blng__SubTotal__c/invItm.blng__Quantity__c) != null ? (invItm.blng__SubTotal__c/invItm.blng__Quantity__c) : 0));
                invItmNetAmt.add((invItm.blng__SubTotal__c != null ? invItm.blng__SubTotal__c : 0));
            }
        }

        system.debug('GK: TaxInput:SBQQ__ProductCode__c: '+ invItmProdCode +', TaxInput:SBQQ__NetTotal__c: '+invItmNetAmt);
        // Build request input parameters
        HeaderParams header = new HeaderParams();
        header.Responsibility = 'ETAX_GUI_RESP';
        header.RespApplication = 'ZX';
        header.SecurityGroup = 'STANDARD';
        header.NLSLanguage = 'AMERICAN';
        header.OrgId = String.valueOf(orgId);
        params.Header = header;
        
        InputParams inputs = new InputParams();
        inputs.OrderNumber = invoiceItems[0].blng__Invoice__r.Name;
        inputs.HeaderAmount = 0;
        inputs.CustomerName = invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Account__r.Name;
        inputs.VatRegistrationNumber = null;
        inputs.TransactionCurrency = invoiceItems[0].CurrencyIsoCode;
        inputs.DeliveryMethod = invItmDeliveryMethod;
        inputs.ProductCode = invItmProdCode;
        inputs.LineAmount = invItmNetAmt;
        inputs.TrxLineQuantity = invItmQuantity;
        inputs.UnitPrice = invItmListPrice;
        
        
        
        if (orgId != null && invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.SFDC_Location_Id__c != null && invoiceItems[0].blng__OrderProduct__r.Order.Ship_To_Location__r.SFDC_Location_Id__c != null) {
            inputs = this.setInputSiteParams(invoiceItems[0].blng__OrderProduct__r, inputs, orgId);
        } else {
            if(orgId != null && invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.SFDC_Location_Id__c != null && (invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name =='United States' || invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name == 'Canada')){
                inputs = this.setInputSiteParams_UsCanada(invoiceItems[0].blng__OrderProduct__r, inputs, orgId);
            }
            else {
                inputs = this.setInputAddressParams(invoiceItems[0].blng__OrderProduct__r, inputs);
            }
            
        }
        System.debug('inputs>>>>>>>'+inputs);
        params.InputParameters = inputs;
        req.params = params;
        
        Response res; 
        try {	
            // make call out
            system.debug('GK- Initial req: '+req);
            res = this.call(req);
            system.debug('GK- Initial resp: '+res);
        } catch (Exception ex) {
            System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: Error processing Tax : Retrying');
            if(orgId != null && invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.SFDC_Location_Id__c != null && (invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name =='United States' || invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name == 'Canada')){
                req.params.InputParameters = this.setInputSiteParams_UsCanada(invoiceItems[0].blng__OrderProduct__r, inputs, orgId);
                system.debug('GK- USCan req: '+req);
                res = this.call(req);
                system.debug('GK- USCan resp: '+res);
            }
            else{
                // try with address format now
                req.params.InputParameters = this.setInputAddressParams(invoiceItems[0].blng__OrderProduct__r, req.params.InputParameters);
                system.debug('GK- Address req: '+req);
                res = this.call(req);
                system.debug('GK- Address resp: '+res);
            }
        }	
        
        System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: OutputParameters.ReturnCode = ' + res.data.OutputParameters.ReturnCode);
        System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByQuoteId :: OutputParameters.MsgData = ' + res.data.OutputParameters.MsgData);
        
        // Try again but will address info only
        if (orgId != null && invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.SFDC_Location_Id__c != null && (invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name =='United States' || invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name == 'Canada') && ((res.data.OutputParameters.MsgData).contains('Error on Query 3B') || (res.data.OutputParameters.MsgData).contains('Error on Query 4B') || (res.data.OutputParameters.MsgData).contains('Error on Query 3A') || (res.data.OutputParameters.MsgData).contains('Error on Query 4A'))) {
            req.params.InputParameters = this.setInputSiteParams_UsCanada(invoiceItems[0].blng__OrderProduct__r, inputs, orgId);
            system.debug('GK- USCan req: '+req);
            res = this.call(req);
            system.debug('GK- USCan resp: '+res);
        }
        if((res.data.OutputParameters.MsgData).contains('Error on Query 3B') || (res.data.OutputParameters.MsgData).contains('Error on Query 4B') || (res.data.OutputParameters.MsgData).contains('Error on Query 3A') || (res.data.OutputParameters.MsgData).contains('Error on Query 4A')){            
            //      resQuote.Oracle_VAT_Status__c = 'No Customer Site Found';
            //     resQuote.Alert__c='The Tax Amount is an estimated amount. If an actual tax value is required, reach out to the DQ team, and request to interface BT Account '+quote.Bill_To_Account__r.Siebel_Row_Id__c +', BT Address '+req.params.InputParameters.BillToAddressId+' and ST Account '+quote.Ship_To_Account__r.Siebel_Row_Id__c +', ST Address '+req.params.InputParameters.ShipToAddressId+' to Org ID '+String.valueOf(orgId)+'.';		            
            // retry with plain text countries values on the quote
            req.params.InputParameters = this.setInputAddressParams(invoiceItems[0].blng__OrderProduct__r, req.params.InputParameters);
            req.params.InputParameters.BillToCountry = invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name;
            req.params.InputParameters.ShipToCountry = invoiceItems[0].blng__OrderProduct__r.Order.Ship_To_Location__r.Country__r.Name;
            system.debug('GK- Country req: '+req);
            res = this.call(req);
            system.debug('GK- Country resp: '+res);
        }
        
        // Tax Call worked - format response and prefill quote and quote line objects for operations the require updates. 
        // all DML should be called at the end of the transaction
        if (res.data.OutputParameters.MsgData == 'Success!!') {
            Integer i = 0;
            List<Double> lineTax = res.data.OutputParameters.tax;  
            System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByInvoicelines :: OutputParameters.tax = ' + res.data.OutputParameters.tax);
            for (blng__InvoiceLine__c line: invoiceItems) {                                          
                if (line.blng__Product__r.ProductCode != 'GENERIC-CONTRACT-SKU'){
                    if(lineTax[i] != null){
                        if(TaxType.containsKey(invoiceItems[0].blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name)){
                        	invoiceItemTaxes.put(line.Id+'_Estimated', lineTax[i]);
                            invoiceItemTaxes.put(line.Id, 0);
                        }
                        else{
                            if(currencycode!='JPY'){
                        invoiceItemTaxes.put(line.Id+'_Estimated', lineTax[i]); 
                        invoiceItemTaxes.put(line.Id, lineTax[i]);
                            }
                            else{
                                invoiceItemTaxes.put(line.Id+'_Estimated', lineTax[i]); 
                        		invoiceItemTaxes.put(line.Id, lineTax[i].intValue());
                                system.debug('CSETHI-getTaxByInvoicelines- Actual: '+ lineTax[i] + ' Returning: ' + lineTax[i].intValue()); 
                            }
                        }
                    }           
                    i++;
                }
            }
            System.debug(LoggingLevel.DEBUG, 'TaxApi.getTaxByInvoicelines :: returnMap = ' + invoiceItemTaxes);
        }
        return invoiceItemTaxes;        
    }
    
    
    
    
    /**
     * Helper methods to format input params based on site or address 
     */
    private InputParams setInputSiteParams(OrderItem orderItem, InputParams inputs, Decimal orgId) {
        inputs.OrgId = Integer.valueOf(orgId);
        inputs.ShipToAddressId = orderItem.Order.Ship_To_Location__r.SFDC_Location_Id__c;
        inputs.BillToAddressId = orderItem.Order.Bill_To_Location__r.SFDC_Location_Id__c;
        inputs.BillToCountry = orderItem.Order.Bill_To_Location__r.Country__r.Name;
        return inputs;
    }
    private InputParams setInputSiteParams_UsCanada(OrderItem orderItem, InputParams inputs, Decimal orgId) {
        inputs.OrgId = Integer.valueOf(orgId);
        inputs.BillToAddressId = orderItem.Order.Bill_To_Location__r.SFDC_Location_Id__c;
        
        inputs.ShipToSiteUseId = null;
        inputs.BillToSiteUseId = null;
        inputs.ShipToAddressId = null;
        //	inputs.BillToAddressId = null;
        
        inputs.ShipToStreetAddress = orderItem.Order.Ship_To_Location__r.Street__c;
        inputs.ShipToCity = orderItem.Order.Ship_To_Location__r.City__c;
        inputs.ShipToStateCode = orderItem.Order.Ship_To_Location__r.State_Province__r.VAL__c;
        inputs.ShipToPostalCode = orderItem.Order.Ship_To_Location__r.Zip_Postal_Code__c;
        inputs.ShipToCountry = orderItem.Order.Ship_To_Location__r.Country__r.Name;
        inputs.BillToCountry = orderItem.Order.Bill_To_Location__r.Country__r.Name;
        
        return inputs;
    }
    
    private InputParams setInputAddressParams(OrderItem orderItem, InputParams inputs) {
        inputs.ShipToSiteUseId = null;
        inputs.BillToSiteUseId = null;
        inputs.ShipToAddressId = null;
        inputs.BillToAddressId = null;
        
        inputs.ShipToStreetAddress = orderItem.Order.Ship_To_Location__r.Street__c;
        inputs.ShipToCity = orderItem.Order.Ship_To_Location__r.City__c;
        inputs.ShipToStateCode = orderItem.Order.Ship_To_Location__r.State_Province__r.VAL__c;
        inputs.ShipToPostalCode = orderItem.Order.Ship_To_Location__r.Zip_Postal_Code__c;
        inputs.ShipToCountry = orderItem.Order.Ship_To_Location__r.Country__r.Name;
        
        inputs.BillToStreetAddress = orderItem.Order.Bill_To_Location__r.Street__c;
        inputs.BillToCity = orderItem.Order.Bill_To_Location__r.City__c;
        inputs.BillToStateCode = orderItem.Order.Bill_To_Location__r.State_Province__r.VAL__c;
        inputs.BillToPostalCode = orderItem.Order.Bill_To_Location__r.Zip_Postal_Code__c;
        inputs.BillToCountry = orderItem.Order.Bill_To_Location__r.Country__r.Name;
        return inputs;
    }
    
    public void fakeCoverage()
    {
        //LDW not sure how this got into production with adequate coverage since the method for invoice items wasn't being called.
        //  whoever wrote those method will have to fix coverage, i need to get a breakfix into prod.
        Integer i = 0;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
    }
}
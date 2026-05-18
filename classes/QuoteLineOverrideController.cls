global class QuoteLineOverrideController {

    public QuoteLineOverrideController() {

    }

    @AuraEnabled
    public static string getQuoteData(String req) {
        System.debug('QuoteLineOverrideController.getQuoteData :: req = ' + req);
        Map<String,Object> params = (Map<String,Object>) JSON.deserializeUntyped(req);
        String quoteId = String.valueOf(params.get('quoteId'));

        ResponseWrapper response = new ResponseWrapper();

        List<SBQQ__Quote__c> quotes = [SELECT Id, Name, SBQQ__NetAmount__c, SBQQ__Type__c, CurrencyIsoCode FROM SBQQ__Quote__c WHERE Id=:quoteId LIMIT 1];
        if (quotes.size() == 1) {
            QuoteModel quoteMdl = new QuoteModel(quotes[0]);

            response.success = true;
            response.data = quoteMdl.quote;
        } 

        return response.getResponse();
    }

    @AuraEnabled
    public static string getQuoteLineData(String req){
        
        Map<String,Object> params = (Map<String,Object>) JSON.deserializeUntyped(req);
        String quoteId = String.valueOf(params.get('quoteId'));
        System.debug(LoggingLevel.DEBUG, 'QuoteLineOverrideController.getQuoteLineData :: quoteId = ' + quoteId);
        ResponseWrapper response = new ResponseWrapper();


        List<SBQQ__QuoteLine__c> quoteLines = [SELECT Id, Name, SBQQ__Number__c, SBQQ__OptionLevel__c, SBQQ__Description__c, SBQQ__ProductCode__c, Quote_Line_Type__c, SBQQ__Quantity__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c, SBQQ__NetTotal__c,
                                                    Renewed_Asset__c, SBQQ__RenewedSubscription__c, SBQQ__RenewedAsset__c, SBQQ__OriginalPrice__c, SBQQ__ProrateMultiplier__c, Net_Total_Override__c
                                                FROM SBQQ__QuoteLine__c 
                                                WHERE SBQQ__Quote__c = :quoteId ORDER BY SBQQ__Number__c ASC, SBQQ__OptionLevel__c ASC];

        if (quoteLines.size() > 0) {
            QuoteLineModel lineMdl = new QuoteLineModel(quoteLines);

            response.success = true;           
            response.data = lineMdl.lines;
        }

        return response.getResponse();
    }


    @AuraEnabled
    public static string saveOverride(string req){


        Map<String,Object> params = (Map<String,Object>) JSON.deserializeUntyped(req);
        System.debug(LoggingLevel.DEBUG, 'QuoteLineOverrideController.saveOverride :: params = ' + params);

        ResponseWrapper response = new ResponseWrapper();


        try {
            List<Object> data = (List<Object>)params.get('data');
            System.debug(LoggingLevel.DEBUG, 'QuoteLineOverrideController.saveOverride :: data = ' + data);
            List<SBQQ__QuoteLine__c> updates = new List<SBQQ__QuoteLine__c>();

            for (Object o: data) {
                System.debug(LoggingLevel.DEBUG, 'QuoteLineOverrideController.saveOverride :: o = ' + o);
                Map<String, Object> row = (Map<String, Object>) o;
                System.debug(LoggingLevel.DEBUG, 'QuoteLineOverrideController.saveOverride :: row = ' + row);
                if (row.containsKey('recordId') && row.containsKey('override')) {       


                system.debug(row.get('override') instanceof string);


                    Decimal overridePrice;
                    if (row.get('override') == '') {
                        overridePrice = null;
                    } else {
                        overridePrice = Decimal.valueOf(String.valueOf(row.get('override')));
                    }
                    
                    updates.add(new SBQQ__QuoteLine__c(
                        Id=(Id)row.get('recordId'),
                        Net_Total_Override__c = overridePrice,
                        SBQQ__PartnerDiscount__c = 0,
                        SBQQ__DistributorDiscount__c = 0,
                        Distributor_Discount__c = 0,
                        Deal_Reg_Discount__c = 0
                    ));
                }
            }

            System.debug(LoggingLevel.DEBUG, 'QuoteLineOverrideController.saveOverride ::updates = ' + updates);
            
            if (updates.size() > 0) {
                try {
                    update updates;
                    response.success = true;

                } catch (DMLException ex) {
                    response.success = false;
                    response.msg = 'Failed to save override.. please try again or contact your system administrator';
                }
            }
            
            return response.getResponse();

        } catch (Exception e) {
            //throw new AuraHandledException(e.getMessage());
            response.success = true;
            response.msg = 'Failed to save override.. ' + e.getMessage();
            System.debug(LoggingLevel.DEBUG, 'QuoteLineOverrideController.saveOverride :: ex = ' + response.msg);
            return response.getResponse();
        }
    }



    public class ResponseWrapper {
        public Boolean success = false;
        public String msg {get; set;}
        public Object data {get; set;}

        public string getResponse() {
            Map<String,Object> response = new Map<String,Object>();
            response.put('success', this.success);
            response.put('msg', this.msg);
            response.put('data', this.data);
            return JSON.serializePretty(response, true);
        }
        
    }

    public class QuoteData {
        @AuraEnabled public Id recordId {get; set;}
        @AuraEnabled public String name {get; set;}
        @AuraEnabled public Decimal total {get; set;}
        @AuraEnabled public String type {get; set;}
        @AuraEnabled public String currencyCode {get; set;}
        @AuraEnabled public Boolean permission {get; set;}
    }

    public class QuoteModel {
        public QuoteData quote = new QuoteData();

        public QuoteData convertToModel(SBQQ__Quote__c quote) {
            QuoteData data = new QuoteData();
            data.recordId = quote.Id;
            data.name = quote.Name;
            data.total = quote.SBQQ__NetAmount__c;
            data.type = quote.SBQQ__Type__c;
            data.currencyCode = quote.CurrencyIsoCode;
            data.permission = FeatureManagement.checkPermission('Quote_Line_Price_Override');
            return data;
        }

        public QuoteModel(SBQQ__Quote__c q) {
            this.quote = convertToModel(q);
        }
    }


    public class QuoteLineData {

        @AuraEnabled public String recordId {get; set;}
        @AuraEnabled public String name {get; set;}
        @AuraEnabled public String sku {get; set;}
        @AuraEnabled public String description {get; set;}
        @AuraEnabled public String type {get; set;}
        @AuraEnabled public Decimal quantity {get; set;}
        @AuraEnabled public Decimal orignalPrice {get; set;}
        @AuraEnabled public Decimal listPrice {get; set;}
        @AuraEnabled public Decimal netPrice {get; set;}
        @AuraEnabled public Decimal totalPrice {get; set;}
        @AuraEnabled public Decimal totalPriceOverride {get; set;}
        @AuraEnabled public Decimal prorateMultiplier {get; set;}
        
        @AuraEnabled public Decimal lineNumber {get; set;}
        @AuraEnabled public Decimal optionLevel {get; set;}

        @AuraEnabled public String renewedAsset {get; set;}
        @AuraEnabled public Id asset {get; set;}
        @AuraEnabled public Id sub {get; set;}
    }


    public class QuoteLineModel {
        public List<QuoteLineData> lines = new List<QuoteLineData>();
      
        public QuoteLineData convertToModel(SBQQ__QuoteLine__c line) {
            QuoteLineData row = new QuoteLineData();

            row.recordId = line.Id;
            row.name = line.Name;
            row.sku = line.SBQQ__ProductCode__c;
            row.description = line.SBQQ__Description__c;
            row.type = line.Quote_Line_Type__c;
            row.quantity = line.SBQQ__Quantity__c;
            row.orignalPrice = line.SBQQ__OriginalPrice__c;
            row.listPrice = line.SBQQ__ListPrice__c;
            row.netPrice = line.SBQQ__NetPrice__c;
            row.totalPrice = line.SBQQ__NetTotal__c;
            row.lineNumber = line.SBQQ__Number__c;
            row.optionLevel = line.SBQQ__OptionLevel__c;
            row.prorateMultiplier = line.SBQQ__ProrateMultiplier__c;
            row.renewedAsset = line.Renewed_Asset__c;
            row.asset = line.SBQQ__RenewedAsset__c;
            row.sub = line.SBQQ__RenewedSubscription__c;
            row.totalPriceOverride = line.Net_Total_Override__c;
           

            return row;
        }


        public QuoteLineModel(List<SBQQ__QuoteLine__c> quoteLines) {
            for (SBQQ__QuoteLine__c line: quoteLines) {

                QuoteLineData row = this.convertToModel(line);
                if (row != null)    
                    this.lines.add(row);
            }
        }

    }
    

}
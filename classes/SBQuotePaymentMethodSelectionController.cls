global with sharing class SBQuotePaymentMethodSelectionController {
    
    public class PaymentMethodData{
        @AuraEnabled public String id{get;set;}
        @AuraEnabled public String cardNumber{get;set;}
        @AuraEnabled public String cardType{get;set;}
        @AuraEnabled public String lastFourDigits{get;set;}
        @AuraEnabled public String expiryMonth{get;set;}
        @AuraEnabled public String expiryYear{get;set;}
        @AuraEnabled public String nameOnCard{get;set;}
        @AuraEnabled public String nickName{get;set;}
        @AuraEnabled public Boolean autoPay{get;set;}
        @AuraEnabled public Boolean active{get;set;}
        @AuraEnabled public Boolean isDefault{get;set;}

        public PaymentMethodData(){}
    }
    
    public class GetQuoteLinesDataResponse{
		@AuraEnabled public List<PaymentMethodData> data{get;set;}
        @AuraEnabled public Boolean status{get;set;}
        @AuraEnabled public String errorMessage{get;set;}
    }
    
	@AuraEnabled
    public static String getAllCCPaymentMethodsAvailable(String quoteId){
        GetQuoteLinesDataResponse resp = new GetQuoteLinesDataResponse();
        resp.data = new List<PaymentMethodData>();
        List<SBQQ__Quote__c> quotes = [SELECT Id, Bill_To_Contact__c, Bill_To_Account__c FROM SBQQ__Quote__c WHERE Id =: quoteId];
        if(quotes.size() > 0){
            SBQQ__Quote__c quote = quotes.get(0);
            if(String.isNotBlank(quote.Bill_To_Contact__c) && String.isNotBlank(quote.Bill_To_Account__c)){
                String accountId = quote.Bill_To_Account__c;
                String contactId = quote.Bill_To_Contact__c;
                List<blng__PaymentMethod__c> pMethods = [SELECT Id, blng__CardNumber__c, blng__CardType__c, blng__CardLastFour__c,
                                                         blng__CardExpirationMonth__c, blng__CardExpirationYear__c, blng__Active__c, 
                                                         blng__AutoPay__c, Is_Default__c, blng__Nameoncard__c, blng__NickName__c 
                                                         FROM blng__PaymentMethod__c WHERE blng__Account__c =: accountId AND 
                                                         Contact__c =: contactId AND blng__PaymentType__c = 'Credit Card']; 
                for(blng__PaymentMethod__c pMethod: pMethods){
                    PaymentMethodData pMethodData = new PaymentMethodData();
                    pMethodData.id = pMethod.Id;
                    pMethodData.cardNumber = pMethod.blng__CardNumber__c;
                    pMethodData.cardType = pMethod.blng__CardType__c;
                    pMethodData.lastFourDigits = pMethod.blng__CardLastFour__c;
                    pMethodData.expiryMonth = pMethod.blng__CardExpirationMonth__c;
                    pMethodData.expiryYear = pMethod.blng__CardExpirationYear__c;
                    pMethodData.nameOnCard = pMethod.blng__Nameoncard__c;
                    pMethodData.nickName = pMethod.blng__NickName__c;
                    pMethodData.autoPay = pMethod.blng__AutoPay__c;
                    pMethodData.active = pMethod.blng__Active__c;
                    pMethodData.isDefault = pMethod.Is_Default__c;
                    resp.data.add(pMethodData);
                }
                resp.status = true;
            	resp.errorMessage = '';
            }else if(String.isNotBlank(quote.Bill_To_Account__c)){
                resp.status = false;
            	resp.errorMessage = 'No Bill To Contact Set on Quote';
            }else{
                resp.status = false;
            	resp.errorMessage = 'No Bill To Account Set on Quote';
            }
        }else{
            resp.status = false;
            resp.errorMessage = 'No Quotes Found / Invalid Quote Id';
        }
        return JSON.serialize(resp);
    }
    
    @AuraEnabled
    public static String updateQuoteWithPaymentMethod(String quoteId, String selectedPaymentMethod){
        List<SBQQ__Quote__c> quotes = [SELECT Id, Billing_Payment_Method__c FROM SBQQ__Quote__c WHERE Id =: quoteId];
        if(quotes.size() > 0){
            SBQQ__Quote__c quote = quotes.get(0);
            quote.Billing_Payment_Method__c = String.isNotBlank(selectedPaymentMethod) ? selectedPaymentMethod : null;
            update quote;
        }
        return 'Success';
    }
}
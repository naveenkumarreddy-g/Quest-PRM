public with sharing class Export_CPQQuoteLineItems_Controller {
    public String QuoteId{get;set;}
    public List<SBQQ__QuoteLine__c> LineItemList{get;set;}
    public Export_CPQQuoteLineItems_Controller(ApexPages.StandardController controller) {
        LineItemList=[select SBQQ__Number__c,Delivery_Method2__c,Default_Delivery_Method2__c,SBQQ__ProductCode__c,SBQQ__Description__c,SBQQ__Product__c,SBQQ__Quantity__c,Maintenance_Duration__c,Output_List_Price__c,Discount_for_Template__c,Output_Net_Price__c,Extended_Total_for_Output__c,
                      CurrencyIsoCode from  SBQQ__QuoteLine__c where SBQQ__Hidden__c!=true and SBQQ__Quote__c=:apexpages.currentpage().getparameters().get('id')];
        
        
    }
}
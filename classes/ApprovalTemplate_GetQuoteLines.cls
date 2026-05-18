//This class is used on the approval email template, VF pages, the quote lines VF component
//TEST CLASS:  ApprovalTemplate_GetQuoteLines_Test
public class ApprovalTemplate_GetQuoteLines{
    public id QLId;
    public List<SBQQ__QuoteLine__c> quoteLines;
    
    public List<SBQQ__QuoteLine__c> GetQuoteLine() {
        return quoteLines= [select Id, currencyisocode, SBQQ__Quantity__c, SBQQ__Number__c, SBQQ__Quote__r.name, Name, 
                            SBQQ__Discount__c, SBQQ__ListPrice__c, SBQQ__ProductCode__c, SBQQ__Description__c, 
                            Product_Business_Unit__c, Custom_Subscription_Term__c, SBQQ__NetTotal__c, SBQQ__CustomerPrice__c, Additional_Discount_Percent_Calculated__c
                            from SBQQ__QuoteLine__c where SBQQ__Quote__c = :QLId
                            order by SBQQ__Number__c];
    }
    
    public void setQLId (id s) {
        QLId = s;
    }
    
    public id getQLId () {
        return QLId;
    }
}
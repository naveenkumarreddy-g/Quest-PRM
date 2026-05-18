public class GetQuoteLine{
    public id QLId;
    public List<SBQQ__QuoteLine__c> quoteLines;
    
    public List<SBQQ__QuoteLine__c> GetQuoteLine() {
    return quoteLines= [select Id, SBQQ__Quote__r.name, Name, SBQQ__Discount__c,PSOProduct__c, SBQQ__ListPrice__c, SBQQ__ProductCode__c, SBQQ__Description__c,PSO_Required__c,SBQQ__Quote__r.Business_Unit__c from SBQQ__QuoteLine__c where SBQQ__Quote__c = :QLId];
    }
    
    public void setQLId (id s) {
        QLId = s;
    }
    
    public id getQLId () {
    return QLId;
    }
}
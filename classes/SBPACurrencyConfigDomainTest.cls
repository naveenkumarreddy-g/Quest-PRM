@isTest
public class SBPACurrencyConfigDomainTest
{
    public static testMethod void test1()
    {
        //Create Product
        Product2 pro = new Product2(Name = 'iPhone X', Family = 'Mobile',Product_Business_Unit__c = 'Data Protection and Unified Endpoint Management',Product_Solution_Area__c = 'Data Protection',Product_Family__c = 'BDRS',Product_Interest__c = 'Backup & Disaster Recovery Ste');
        Insert pro;
         
        //Instantiate the Pricebook2 record with StandardPricebookId
        Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
        );
          insert standardPricebook;
        Pricebook2 pb = new Pricebook2(Name='Custom Pricebook', isActive=true, currencyIsoCode = 'USD');
        insert pb;
        
        Currency_Rate__c obCR = new Currency_Rate__c();
        obCR.IsActive__c = true;
        obCR.Source_Currency_Code__c = 'USD';
        obCR.Source_Price_Book__c = standardPricebook.Id;
        obCR.Target_Price_Book__c = standardPricebook.Id;
        insert obCR;
        
        Currency_Rate_Entry__c obCRE = new Currency_Rate_Entry__c();
        obCRE.Currency_Rate__c = obCR.Id;
        obCRE.Price_Book__c = pb.Id;
        insert obCRE;
        
        List<Currency_Rate_Entry__c> lstCRE = [SELECT id,Price_Book__r.Id,Currency_Rate__r.international_uplift__c,Currency_Rate__r.target_currency_code__c,
                                              Currency_Rate__r.Conversion_Rate__c,Price_Book__r.Name,Currency_Rate__r.Id FROM Currency_Rate_Entry__c];
        
        
        SBPACurrencyConfigDomain.getCurrencyConversionRule(lstCRE,pb.Id);
    }
}
@isTest
public class SBCurrencyRatesGridCtrlTest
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
        
        Currency_Rate__c obCR = new Currency_Rate__c();
        obCR.IsActive__c = true;
        obCR.Source_Currency_Code__c = 'USD';
        obCR.Source_Price_Book__c = standardPricebook.Id;
        obCR.Target_Price_Book__c = standardPricebook.Id;
        insert obCR;
        
        Currency_Rate_Entry__c obCRE = new Currency_Rate_Entry__c();
        obCRE.Currency_Rate__c = obCR.Id;
        obCRE.Price_Book__c = standardPricebook.Id;
        insert obCRE;
        
        List<Currency_Rate__c> lstCR = new List<Currency_Rate__c>();
        lstCR.add(obCR);
        List<Currency_Rate_Entry__c> lstCRE = new List<Currency_Rate_Entry__c>();
        lstCRE.add(obCRE);
        
        SBCurrencyRatesGridCtrl.queryCurrencyRates();
        SBCurrencyRatesGridCtrl.queryCurrencyRateEntries(String.valueOf(obCR.Id));
        SBCurrencyRatesGridCtrl.updateCurrencyRates(lstCR);
        SBCurrencyRatesGridCtrl.updateCurrencyRateEntries(lstCRE);
        SBCurrencyRatesGridCtrl.deleteCurrencyRate(String.valueOf(obCR.Id));
        requestData request = new requestData();
        request.priceBook   = string.valueOf(obCRE.Price_Book__c);
        request.currencyRate   = string.valueOf(obCRE.Currency_Rate__c);
        SBCurrencyRatesGridCtrl.validateCurrencyRateEntry(JSON.serialize(request));
    }
    
    public static testMethod void test2()
    {
        //Instantiate the Pricebook2 record with StandardPricebookId
        Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
        );
          insert standardPricebook;
        Currency_Rate__c obCR = new Currency_Rate__c();
        obCR.IsActive__c = true;
        obCR.Source_Currency_Code__c = 'USD';
        obCR.Source_Price_Book__c = standardPricebook.Id;
        obCR.Target_Price_Book__c = standardPricebook.Id;
        insert obCR;
        
        Currency_Rate_Entry__c obCRE = new Currency_Rate_Entry__c();
        obCRE.Currency_Rate__c = obCR.Id;
        obCRE.Price_Book__c = standardPricebook.Id;
        insert obCRE;
        
        List<Currency_Rate__c> lstCR = new List<Currency_Rate__c>();
        lstCR.add(obCR);
        List<Currency_Rate_Entry__c> lstCRE = new List<Currency_Rate_Entry__c>();
        lstCRE.add(obCRE);
        
        SBCurrencyRatesGridCtrl.deleteCurrencyRateEntry(String.valueOf(obCRE.Id));
    }
    public class requestData
    {
        public string priceBook;
        public string currencyRate;
        
    }
}
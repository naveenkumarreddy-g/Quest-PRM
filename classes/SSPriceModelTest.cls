@isTest
public class SSPriceModelTest
{
    public static testMethod void test1()
    {
        List<SSTierPriceModel> lstTP = new List<SSTierPriceModel>();
        SSTierPriceModel obPM = new SSTierPriceModel();
        obPM.tierAttribute = '';
        
        obPM.attributeValue = '';
        
        obPM.minQuantity = 1;
        
        obPM.maxQuantity = 1;
        
        obPM.listPrice = 1;
        
        obPM.tierDescription = '';
        
        obPM.selected = true;
        
        obPM.quantity = '';
        
        obPM.tierId = '';
        
        obPM.bundleDiscountedPrice = 1;
        lstTP.add(obPM);
        
        SSPriceModel obCls = new SSPriceModel();
        
        obCls.priceType = '';
        
        obCls.unitOfMeasure = '';
        
        obCls.currencyCode = '';
        
        obCls.startDate = System.today();
        
        obCls.endDate = System.today();
        
        obCls.enabled = true;
        
        obCls.priceListID = '';
        
        obCls.priceListItemID = '';
        
        obCls.priceListName = '';
        
        obCls.listPrice = 100; 
        
        obCls.minQuantity = 100;
        
        obCls.maxQuantity = 100;
        
        obCls.recurringPrice = true;
        
        obCls.uom = '';  
        
        obCls.subscriptionTermId = ''; 
        
        obCls.subscriptionDuration = 44;
        
        obCls.subscriptionFrequency = ''; 
        
        obCls.subscriptionAutoRenewal = true; 
        
        obCls.availableForSubscription = true; 
        
        obCls.subscriptionInstallmentCount =  100; 
        
        obCls.subscriptionInstallmentFrequency = 100;
        
        obCls.subscriptionInstallmentUOM = '';
        
        obCls.subscriptionName = '';  
        
        obCls.tierPriceList = lstTP;
        
        obCls.bundledComponentPrice = 100;
        
        obCls.productId = '';
        
        obCls.productName = '';
        
        obCls.productType = '';
        
        obCls.attributePricing = '';
        
        obCls.selected = true;
    }
}
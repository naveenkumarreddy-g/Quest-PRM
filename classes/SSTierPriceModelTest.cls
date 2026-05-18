@isTest
public class SSTierPriceModelTest
{
    public static testMethod void test1()
    {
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
    }
}
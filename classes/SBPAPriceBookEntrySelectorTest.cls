@isTest
public class SBPAPriceBookEntrySelectorTest
{
    public static testMethod void test1()
    {
        //Create Product
        Product2 pro = new Product2(Name = 'iPhone X', Family = 'Mobile');
        Insert pro;
         
        //Instantiate the Pricebook2 record with StandardPricebookId
        Pricebook2 standardPricebook = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        Update standardPricebook;
        
        Set<String> productIds = new Set<String>();
        productIds.add(pro.Id);
        Set<String> targetPricebookNames = new Set<String>();
        
        
        Pricebook2 PBOb = [Select name from Pricebook2 where Id =:standardPricebook.Id];
        targetPricebookNames.add(PBOb.name);
        
        
        
        SBPAPriceBookEntrySelector.getPriceBookEntryStaging(String.valueOf(standardPricebook.Id),String.valueOf(pro.Id),String.valueOf(System.today()));
        SBPAPriceBookEntrySelector.getExistingPriceBookEntryStaging(standardPricebook.Id,productIds,System.today(),'ASC');
        SBPAPriceBookEntrySelector.getExistingPBESWithoutJobId(targetPricebookNames,System.today());
        SBPAPriceBookEntrySelector.getExistingPriceBookEntryStagingForADate(System.today(),standardPricebook.Id);
    }
}
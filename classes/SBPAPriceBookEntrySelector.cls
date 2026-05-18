public class SBPAPriceBookEntrySelector {
    
    public static PriceBook_Entry_Stage__c getPriceBookEntryStaging(String priceBookId, String productId, String effectiveDate) {
       	String prSoql = 'SELECT Id, Price__c, price_book__r.Currency_Formula__c, price_book__r.Currency__c ';
        prSoql += 'FROM PriceBook_Entry_Stage__c ';
        prSoql += 'WHERE price_book__c = \'' + priceBookId + '\' ';
        prSoql += ' AND product__c = \'' + productId + '\' AND effective_start_date__c <= ' + effectiveDate;
        prSoql += ' AND (effective_end_date__c = null OR effective_end_date__c >= ' + effectiveDate+')';
        //Enable if we should Get only Staging entries that are marked for publishing, non marked ones should be ignored
        //prSoql += ' AND Price_Job__r.Ready_For_Published__c = true ';
        prSoql += ' ORDER BY Effective_Start_Date__c DESC, LastModifiedDate DESC';
        
       	List<PriceBook_Entry_Stage__c> pbeStageList = Database.query(prSoql);
        if(pbeStageList.size() > 0){
            return pbeStageList.get(0);
        }
        return null;
        
    }
    
    public static List<PriceBook_Entry_Stage__c> getExistingPriceBookEntryStaging(String sourcePricebookId, Set<String> productIds, Date effectiveStartDate, String sortOrder) {
       	String prSoql = 'SELECT Id, Pricebook_Entry__c, Effective_Start_Date__c, Effective_End_Date__c, Product__c, price__c, Price_Job__c, Price_Job__r.Ready_For_Published__c ';
        prSoql += 'FROM PriceBook_Entry_Stage__c ';
        prSoql += 'WHERE price_book__c = :sourcePricebookId ';
        prSoql += ' AND product__c IN :productIds AND effective_start_date__c <= :effectiveStartDate ';
        prSoql += ' AND (effective_end_date__c = null OR effective_end_date__c >= :effectiveStartDate)';
        //Enable if we should Get only Staging entries that are marked for publishing, non marked ones should be ignored
        //prSoql += ' AND Price_Job__r.Ready_For_Published__c = true ';
        prSoql += ' ORDER BY Effective_Start_Date__c '+sortOrder+', LastModifiedDate '+sortOrder;
        
       	return Database.query(prSoql);
        
    }
    
    public static List<PriceBook_Entry_Stage__c> getExistingPBESWithoutJobId(Set<String> targetPricebookNames, Date effStartdate) {
       	String prSoql = 'SELECT Id, Effective_Start_Date__c, price__c, Price_Job__c, Product__r.ProductCode, Price_Book__r.Name,';
        prSoql += 'Status__c FROM PriceBook_Entry_Stage__c WHERE ';
        //prSoql += 'Price_Book__r.Name IN :targetPricebookNames AND';
        prSoql += ' Status__c = \'\' AND Price_Job__c = \'\' AND Effective_Start_Date__c = :effStartdate AND Product__r.ProductCode != \'\'';
        
       	return Database.query(prSoql);
        
    }
    
    public static List<PriceBook_Entry_Stage__c> getExistingPriceBookEntryStagingForADate(Date effectiveStartDate, String sourcePricebookId) {
       	String prSoql = 'SELECT Id, Pricebook_Entry__c, Effective_Start_Date__c, Effective_End_Date__c, Product__c, price__c, Price_Job__c, Price_Job__r.Ready_For_Published__c ';
        prSoql += 'FROM PriceBook_Entry_Stage__c ';
        prSoql += ' WHERE price_book__c = :sourcePricebookId AND Effective_Start_Date__c = :effectiveStartDate AND (Price_Job__c = \'\' OR Price_Job__c = null) AND (Status__c = \'\' OR Status__c = null)';
        prSoql += ' ORDER BY Effective_Start_Date__c ASC, LastModifiedDate ASC';
        
       	return Database.query(prSoql);
        
    }
}
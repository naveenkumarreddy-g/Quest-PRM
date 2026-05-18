public without sharing class SBPriceBookEntryStageNewRecord {
    
    public class SBPricebookEntryStageChange{
        public String id {set; get;}
        public String changedBy {set; get;}
        public Double toPrice {set; get;}
        public String status {set; get;}
        public DateTime changeDate {set; get;}
    }
    
     @AuraEnabled
    public static String getAllListId() {
        List<ListView> lists = [SELECT Id, Name, SobjectType FROM ListView WHERE SobjectType='Pricebook_Entry_Stage__c' AND Name = 'All'];
        if(lists.size() > 0){
            return lists.get(0).Id;
        }
        return '';
    }
    
    @AuraEnabled
    public static String hasDuplicates(Date startDate, Double price, String productId, String pricebookId){
        List<SBPricebookEntryStageChange> resp = new List<SBPricebookEntryStageChange>();
        Date todayDate = (Date.today()).addDays(-2);
        Date tomorrowDate = (Date.today()).addDays(1);
        List<Product2> prod = [SELECT Id, ProductCode FROM Product2 WHERE Id = :productId];
        if(prod.size() > 0){
            String prodCode = prod.get(0).ProductCode;
            List<Product2> activeProd = [SELECT Id, Name FROM Product2 WHERE ProductCode =: prodCode AND  
                                         IsActive = true ORDER BY LastModifiedDate DESC];
            if(activeProd.size() > 0){
                String prodId = activeProd.get(0).Id;
                List<Pricebook_Entry_Stage__c> listy = [SELECT Id, Owner.Name, price__c, Status__c, LastModifiedDate FROM Pricebook_Entry_Stage__c 
                                                        WHERE Effective_Start_Date__c = :startDate AND Product__c = :prodId AND 
                                                        Price_Book__c = :pricebookId AND (LastModifiedDate >= :todayDate AND 
                                                                                          LastModifiedDate <= :tomorrowDate) ORDER BY Status__c DESC];
                System.debug('listy: '+listy);
                if(listy.size() > 0){
                    for(Pricebook_Entry_Stage__c pb: listy){
                        SBPricebookEntryStageChange abc = new SBPricebookEntryStageChange();
                        abc.id = pb.Id;
                        abc.changedBy = pb.Owner.Name;
                        abc.toPrice = pb.price__c;
                        abc.status = pb.Status__c;
                        abc.changeDate = pb.LastModifiedDate;
                        resp.add(abc);
                    }
                }
            }
        }
        return JSON.serialize(resp);
    }
    
    @AuraEnabled
    public static String createRecord(Date startDate, Double price, String productId, String pricebookId){
        Pricebook_Entry_Stage__c dt = new Pricebook_Entry_Stage__c(
            Effective_Start_Date__c = startDate,
            price__c = price,
            Product__c = productId,
            Price_Book__c = pricebookId
        );
        insert dt;
        return dt.Id;
    }
    
    
    
}
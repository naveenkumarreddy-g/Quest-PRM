/*********************************************************************************
Name : TestOpportunityLineItem
Created Date : 25th feb, 2011
Usages : Class to test the functionality for OpportunityLineItem trigger 
*********************************************************************************/
@isTest
private class TestOpportunityLineItem {
    
    static testMethod void TestOpportunityLineItem() {
        User u = TestGenerateData.createUser();
        system.runas(u){
            Account acc = new Account(Name='new_acc');
            insert acc;
            
            Opportunity opp = new Opportunity(Name='new_opp' , CloseDate = Date.Today(), StageName='Qualification',AccountId=acc.Id);
            insert opp;        
            
            Product2 prdObj = new Product2(name='testproduct',family='License');
            insert prdObj ;
            
            ProductNameValues__c prodNameVals = new ProductNameValues__c(Name = 'testproduct',RevenueType__c='testRev');
            insert prodNameVals;
            
          //  Id priceBookId;
            Id theStandardPriceBookId = Test.getStandardPricebookId();
            /*for(priceBook2 priceBook : [select ID from Pricebook2 where IsStandard = TRUE]){
                priceBookId = priceBook.id;
            } */
            
            //PricebookEntry pE1 = new PricebookEntry(Product2Id =prdObj.Id ,Isactive=true ,UnitPrice=100);
            PricebookEntry pE1 = new PricebookEntry();
            pE1.Pricebook2Id = theStandardPriceBookId;
            pE1.Product2Id = prdObj.id;
            pE1.UnitPrice = 1000;
            pE1.IsActive = true;
            Insert pE1;
           // PricebookEntry pE1 = [select id, PriceBook2id, Product2id from PricebookEntry where Product2id=:prdObj.id limit 1];//new PricebookEntry(Product2Id =prdObj.Id ,Isactive=true ,UnitPrice=100);
            
            Test.startTest();
            try{
                if(theStandardPriceBookId != null){
                    //pE1.priceBook2Id = priceBookId ;
                    //insert pE1 ;
                    
                    List<OpportunityLineItem > opplineitems = new List<OpportunityLineItem >();
                    OpportunityLineItem opp_product1 = new OpportunityLineItem(OpportunityId = opp.id, Quantity = 1, totalPrice = 1000, priceBookEntryId = pE1.Id );
                    opplineitems.Add(opp_product1);
                    
                    OpportunityLineItem opp_product2 = new OpportunityLineItem(OpportunityId = opp.id, Quantity = 1, totalPrice = 2000, priceBookEntryId = pE1.Id );
                    opplineitems.Add(opp_product2);
                    
                    insert opplineitems;
                    
                    for(OpportunityLineItem oppLineItem: opplineitems){
                        oppLineItem.Revenue_Type__c = 'testRev';
                    }
                    update opplineitems;
                }
                List<OpportunityLineItem> retrievedList = [Select Id,Revenue_Type__c from OpportunityLineItem where OpportunityId =: opp.Id];
                System.assert(retrievedList[0].Revenue_Type__c == prodNameVals.RevenueType__c);
                System.assert(retrievedList[1].Revenue_Type__c == prodNameVals.RevenueType__c);
            }
            catch(Exception ex){
                //System.assert(ex.getMessage().contains(prodNameVals.ErrorMessage__c));
                
            }
            
            Test.stopTest();
        }
        
    }
}
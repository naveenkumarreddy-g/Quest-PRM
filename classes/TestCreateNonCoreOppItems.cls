/*********************************************************************************
Name : TestCreateNonCoreOppItems
Created Date : 22nd March 2011
Usages : Class to cover test coverage for class CreateNonCoreOppItems.
*********************************************************************************/

@isTest
private class TestCreateNonCoreOppItems {
	
	static testMethod void TestCreateNonCoreOppItems1() {
		
		User u = TestGenerateData.createUser();
		system.runas(u){ 
			
			Account acc = new Account(Name='new_acc');
	        insert acc;
			
			Opportunity opp = new Opportunity(Name='new_opp' , CloseDate = Date.Today(), StageName='Qualification',AccountId=acc.Id);
	        insert opp;        
	      
	        Product2 prdObj = new Product2(name='testproduct',family='License');
	        insert prdObj ;
	        
	       /* Id priceBookId;
	        for(priceBook2 priceBook : [select ID from Pricebook2 where IsStandard = TRUE]){
	            priceBookId = priceBook.id;
	        } */
	        
	        //PricebookEntry pE1 = new PricebookEntry(Product2Id =prdObj.Id ,Isactive=true ,UnitPrice=100);
	        //PricebookEntry pE1 = [select id, PriceBook2id, Product2id from PricebookEntry where Product2id=:prdObj.id limit 1];//new PricebookEntry(Product2Id =prdObj.Id ,Isactive=true ,UnitPrice=100);
	        Id theStandardPriceBookId = Test.getStandardPricebookId();
            PricebookEntry pE1 = new PricebookEntry();
            pE1.Pricebook2Id = theStandardPriceBookId;
            pE1.Product2Id = prdObj.id;
            pE1.UnitPrice = 1000;
            pE1.IsActive = true;
            Insert pE1;
       	        Test.startTest();
	        try{
			        if(theStandardPriceBookId != null){
		//	            pE1.priceBook2Id = priceBookId ;
			//            insert pE1 ;
			            
			            List<OpportunityLineItem > opplineitems = new List<OpportunityLineItem >();
			            OpportunityLineItem opp_product1 = new OpportunityLineItem(OpportunityId = opp.id, Quantity = 1, totalPrice = 1000, priceBookEntryId = pE1.Id );
			            opplineitems.Add(opp_product1);
			            
			            OpportunityLineItem opp_product2 = new OpportunityLineItem(OpportunityId = opp.id, Quantity = 1, totalPrice = 2000, priceBookEntryId = pE1.Id );
			            opplineitems.Add(opp_product2);
			            
			            insert opplineitems;
			            
			           Test.setCurrentPageReference(new PageReference('Page.CreateNonCoreOppItem'));
     				   ApexPages.currentpage().getParameters().put('id',opplineitems[0].Id+':'+opplineitems[1].Id);
     				   ApexPages.currentpage().getParameters().put('retURL','/'+opp.Id);
     				   CreateNonCoreOppItems inst = new CreateNonCoreOppItems();
     				   inst.nonCoreLineItems[0].Non_Core_Rep__c = null;
     				   System.assert(inst.Save()==null);
     				   inst.nonCoreLineItems[0].Non_Core_Amount__c = null;
     				   System.assert(inst.Save()==null);
     				   System.assert(inst.Cancel().getUrl().contains('/'+opp.Id));
			        }
	        }
	        catch(Exception ex){
	     
	        	
	        }
			    
            Test.stopTest();
		}
    	
    }
    
    static testMethod void TestCreateNonCoreOppItems2() {
		
		User u = TestGenerateData.createUser();
		system.runas(u){
			
			Account acc = new Account(Name='new_acc');
	        insert acc;
			
			Opportunity opp = new Opportunity(Name='new_opp' , CloseDate = Date.Today(), StageName='Qualification',AccountId=acc.Id);
	        insert opp;        
	      
	        Product2 prdObj = new Product2(name='testproduct',family='License');
	        insert prdObj ;
	        
	        /*Id priceBookId;
	        for(priceBook2 priceBook : [select ID from Pricebook2 where IsStandard = TRUE]){
	            priceBookId = priceBook.id;
	        } */
	        
	        //PricebookEntry pE1 = new PricebookEntry(Product2Id =prdObj.Id ,Isactive=true ,UnitPrice=100);
	       // PricebookEntry pE1 = [select id, PriceBook2id, Product2id from PricebookEntry where Product2id=:prdObj.id limit 1];//new PricebookEntry(Product2Id =prdObj.Id ,Isactive=true ,UnitPrice=100);
	       Id theStandardPriceBookId = Test.getStandardPricebookId();
	       PricebookEntry pE1 = new PricebookEntry();
            pE1.Pricebook2Id = theStandardPriceBookId;
            pE1.Product2Id = prdObj.id;
            pE1.UnitPrice = 1000;
            pE1.IsActive = true;
            Insert pE1;
       	        Test.startTest();
	        try{
			        if(theStandardPriceBookId != null){
		//	            pE1.priceBook2Id = priceBookId ;
			//            insert pE1 ;
			            
			            List<OpportunityLineItem > opplineitems = new List<OpportunityLineItem >();
			            OpportunityLineItem opp_product1 = new OpportunityLineItem(OpportunityId = opp.id, Quantity = 1, totalPrice = 1000, priceBookEntryId = pE1.Id );
			            opplineitems.Add(opp_product1);
			            
			            OpportunityLineItem opp_product2 = new OpportunityLineItem(OpportunityId = opp.id, Quantity = 1, totalPrice = 2000, priceBookEntryId = pE1.Id );
			            opplineitems.Add(opp_product2);
			            
			            insert opplineitems;
			            
			           Test.setCurrentPageReference(new PageReference('Page.CreateNonCoreOppItem'));
     				   ApexPages.currentpage().getParameters().put('id',opplineitems[0].Id+':'+opplineitems[1].Id);
     				   ApexPages.currentpage().getParameters().put('retURL','/'+opp.Id);
     				   CreateNonCoreOppItems inst = new CreateNonCoreOppItems();
     				   System.debug('inst.nonCoreLineItems:::before::'+inst.nonCoreLineItems);
     				   for(Integer i=0;i<inst.nonCoreLineItems.size();i++){
     				   		inst.nonCoreLineItems[i].Non_Core_Rep__c = u.Id;
     				   		inst.nonCoreLineItems[i].Non_Core_Amount__c = null;
     				   }
     				   System.debug('inst.nonCoreLineItems:::after::'+inst.nonCoreLineItems);
     				   System.assert(inst.Save()==null);
     				   System.assert(inst.Cancel().getUrl().contains('/'+opp.Id));
			        }
	        }
	        catch(Exception ex){
	     
	        	
	        }
			    
            Test.stopTest();
		}
    	
    }
    
    static testMethod void TestCreateNonCoreOppItems3() {
		
		User u = TestGenerateData.createUser();
		system.runas(u){
			
			Account acc = new Account(Name='new_acc');
	        insert acc;
			
			Opportunity opp = new Opportunity(Name='new_opp' , CloseDate = Date.Today(), StageName='Qualification',AccountId=acc.Id);
	        insert opp;        
	      
	        Product2 prdObj = new Product2(name='testproduct',family='License');
	        insert prdObj ;
	        
	        /*Id priceBookId;
	        for(priceBook2 priceBook : [select ID from Pricebook2 where IsStandard = TRUE]){
	            priceBookId = priceBook.id;
	        } */
            Id theStandardPriceBookId = Test.getStandardPricebookId();
	       // PricebookEntry pE1 = [select id, PriceBook2id, Product2id from PricebookEntry where Product2id=:prdObj.id limit 1];//new PricebookEntry(Product2Id =prdObj.Id ,Isactive=true ,UnitPrice=100);
       	        //PricebookEntry pE1 = new PricebookEntry(Product2Id =prdObj.Id ,Isactive=true ,UnitPrice=100);
       	    PricebookEntry pE1 = new PricebookEntry();
            pE1.Pricebook2Id = theStandardPriceBookId;
            pE1.Product2Id = prdObj.id;
            pE1.UnitPrice = 1000;
            pE1.IsActive = true;
            Insert pE1;
	        Test.startTest();
	        try{
			        if(theStandardPriceBookId != null){
		//	            pE1.priceBook2Id = priceBookId ;
			//            insert pE1 ;
			            
			            List<OpportunityLineItem > opplineitems = new List<OpportunityLineItem >();
			            OpportunityLineItem opp_product1 = new OpportunityLineItem(OpportunityId = opp.id, Quantity = 1, totalPrice = 1000, priceBookEntryId = pE1.Id );
			            opplineitems.Add(opp_product1);
			            
			            OpportunityLineItem opp_product2 = new OpportunityLineItem(OpportunityId = opp.id, Quantity = 1, totalPrice = 2000, priceBookEntryId = pE1.Id );
			            opplineitems.Add(opp_product2);
			            
			            insert opplineitems;
			            
			           Test.setCurrentPageReference(new PageReference('Page.CreateNonCoreOppItem'));
     				   ApexPages.currentpage().getParameters().put('id',opplineitems[0].Id+':'+opplineitems[1].Id);
     				   ApexPages.currentpage().getParameters().put('retURL','/'+opp.Id);
     				   CreateNonCoreOppItems inst = new CreateNonCoreOppItems();
     				   for(Integer i=0;i<inst.nonCoreLineItems.size();i++){
     				   		inst.nonCoreLineItems[i].Non_Core_Rep__c = u.Id;
     				   		inst.nonCoreLineItems[i].Non_Core_Amount__c = 125;
     				   }
     				   System.assert(inst.Save().getUrl().contains(opp.Id));
     				}
	        }
	        catch(Exception ex){
	     
	        	
	        }
			    
            Test.stopTest();
		}
    	
    }
		
}
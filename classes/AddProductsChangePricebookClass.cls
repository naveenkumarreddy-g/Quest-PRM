public with sharing class AddProductsChangePricebookClass{
    
    public Opportunity theOpp {get;set;}
    public String searchString {get;set;}
    public opportunityLineItem[] shoppingCart {get;set;}
    public priceBookEntry[] AvailableProducts {get;set;}
    public Pricebook2 theBook {get;set;} 
    public String selectedCountry2{get;set;}
    public String selectedpricebook{get;set;}
    public list<selectoption> pboptions {get;set;}
    public String toSelect {get; set;}
    public String toUnselect {get; set;}
    Public String UnselectProd {get;set;}
    public Decimal Total {get;set;}
    Public integer rowcount{get;set;}
    public Boolean overLimit {get;set;}
    public Boolean multipleCurrencies {get; set;}
    public Integer rowIndex {get;set;}
    Public Integer rownumber1 {get;set;}
    private Boolean forcePricebookSelection = false;
    public set<id> existingproducts ;
    private opportunityLineItem[] forDeletion = new opportunityLineItem[]{};
        
       
        public AddProductsChangePricebookClass(ApexPages.StandardController controller) {
            
            
            multipleCurrencies = UserInfo.isMultiCurrencyOrganization();
            
            // Get information about the Opportunity being worked on
            if(multipleCurrencies)
                theOpp = database.query('select Id, Pricebook2Id,type, Pricebook2.Name, CurrencyIsoCode from Opportunity where Id = \'' + controller.getRecord().Id + '\' limit 1');
            else
                theOpp = [select Id, Pricebook2Id,type, PriceBook2.Name from Opportunity where Id = :controller.getRecord().Id limit 1];
            
            
            shoppingCart = [select Id, Quantity,PriceBookEntry.product2.family,Quest_Product_Group__c, TotalPrice, UnitPrice, Description, PriceBookEntryId, PriceBookEntry.Name, PriceBookEntry.IsActive, PriceBookEntry.Product2Id, PriceBookEntry.Product2.Name, PriceBookEntry.PriceBook2Id from opportunityLineItem where OpportunityId=:theOpp.Id];
            Set<Id> exprods = (new Map<Id,opportunityLineItem>(shoppingcart)).keySet();
            this.existingproducts = exprods;
            rowcount = shoppingcart.size();
            // Check if Opp has a pricebook associated yet
            if(theOpp.Pricebook2Id == null){
                Pricebook2[] activepbs = [select Id, Name from Pricebook2 where isActive = true limit 2];
                if(activepbs.size() == 2){
                    forcePricebookSelection = true;
                    theBook = new Pricebook2();
                }
                else{
                    theBook = activepbs[0];
                }
            }
            else{
                theBook = theOpp.Pricebook2;
            }
            
            if(!forcePricebookSelection)
               // updateAvailableList();
            Selectedpricebook = theopp.Pricebook2Id;
            selectedCountry2 = theopp.Type;
            list<PricebookEntry> ps = [select Id, Pricebook2Id, IsActive, Product2.Name, Product2.Family, Product2.IsActive, Product2.Description, UnitPrice from PricebookEntry limit 4]; 
			system.debug('ps :'+ps);
            AvailableProducts =[select Id, Pricebook2Id, IsActive, Product2.Name, Product2.Family, Product2.IsActive, Product2.Description, UnitPrice from PricebookEntry where IsActive=true and 
                                Product2.family = : selectedCountry2 and Pricebook2Id = :selectedpricebook and CurrencyIsoCode = :theopp.currencyisocode limit 15];
           addToShoppingCart();
        }
    public List<SelectOption> getCountriesOptions() {
        List<SelectOption> countryOptions = new List<SelectOption>();
        countryOptions.add(new SelectOption('','-None-'));
        countryOptions.add(new SelectOption('License','License'));
        countryOptions.add(new SelectOption('Maintenance Renewal','Maintenance Renewal'));
        countryOptions.add(new SelectOption('Forward Maintenance','Forward Maintenance'));
        countryOptions.add(new SelectOption('Professional Services','Professional Services'));
        return countryOptions;
    }
    public list<selectoption> getpbiesoptions(){
        list<pricebook2> pricebookname = [select id, name from pricebook2 where isactive = true];
        List<SelectOption> pbOptions = new List<SelectOption>();
        pboptions.add(new SelectOption('','-None-'));
        for(pricebook2 pb: pricebookname){
            
            pbOptions.add(new selectoption(pb.id,pb.name));
        }
        return pbOptions;
        
    }
    Public void productchange(){
        system.debug(Selectedcountry2 + Selectedpricebook);
        list<PricebookEntry> ps = [select Id, Pricebook2Id, IsActive, Product2.Name, Product2.Family, Product2.IsActive, Product2.Description, UnitPrice from PricebookEntry where IsActive=true and 
                            Product2.family = : selectedCountry2 limit 4]; 
        system.debug('ps :'+ps);
        AvailableProducts =[select Id, Pricebook2Id, IsActive, Product2.Name, Product2.Family, Product2.IsActive, Product2.Description, UnitPrice from PricebookEntry where IsActive=true and 
                            Product2.family = : selectedCountry2 and Pricebook2Id = :selectedpricebook and CurrencyIsoCode = :theopp.currencyisocode limit 15];
        for(PricebookEntry d : AvailableProducts){
            shoppingCart.add(new opportunityLineItem(OpportunityId=theOpp.Id, PriceBookEntry=d, PriceBookEntryId=d.Id, UnitPrice=d.UnitPrice));
            break;
        } 
        
    } 
    public void Pbchangedeleteproducts(){
        if(selectedpricebook != theOpp.pricebook2Id ) {
            list<Opportunitylineitem> delproducts  = [select id from opportunitylineitem where opportunityid = :theopp.id
                                                      and pricebookentry.pricebook2id =:theopp.pricebook2Id];
           
            delete delproducts;
            
            try{
                
                theOpp.Pricebook2Id = selectedpricebook;
                update(theOpp);
            }
            catch(Exception e){
                ApexPages.addMessages(e);
            }
            
        }
    }
    Public void actionchain(){
        
      
        Pbchangedeleteproducts();
    }
 
    public void addToShoppingCart(){
        for(PricebookEntry d : AvailableProducts){
            if(shoppingcart.size() == 0){
                shoppingCart.add(new opportunityLineItem(OpportunityId=theOpp.Id, PriceBookEntry=d, PriceBookEntryId=d.Id, UnitPrice=d.UnitPrice));
                break;
            }
        }
    }
    public void addnewToShoppingCart(){
        pricebookentry d= [select Id, Pricebook2Id, IsActive, Product2.Name, Product2.Family, Product2.IsActive, Product2.Description, UnitPrice from PricebookEntry where id = :toselect];
        
        if(d != null)
            shoppingCart.add(new opportunityLineItem(OpportunityId=theOpp.Id, PriceBookEntry=d, PriceBookEntryId=toselect, UnitPrice=d.UnitPrice));
       system.debug(rowindex +'-----'+rownumber1);
      
       // getrownumber1();
         system.debug(rowindex );
       system.debug(rownumber1); 
       // updateAvailableList();
        
    } 
    
    
    public PageReference removeFromShoppingCart(){
        system.debug(shoppingcart.size());
        system.debug(existingproducts);
       for(opportunityLineItem d : shoppingCart){
           if(!existingproducts.contains(d.id)){
           shoppingCart.remove(rownumber1 - 1); 
               system.debug('New line items');
                break;    
           }   
            if( existingproducts.size()>0 && existingproducts.contains(d.id) && (string)d.id == tounselect){
                    forDeletion.add(d);
               shoppingCart.remove(rownumber1 - 1); 
                system.debug('this already exisiting products');
                break;
                }
           
      }
        return null;
    }
    
    public PageReference onSave(){
        if(forDeletion.size()>0)
            delete(forDeletion);
        try{
            if(shoppingCart.size()>0)
                upsert(shoppingCart);
        }
        catch(Exception e){
           // ApexPages.addMessages(e);
            return null;
        }  
        return new PageReference('/' + ApexPages.currentPage().getParameters().get('Id'));
    }
    
    public PageReference onCancel(){
        
        
        return new PageReference('/' + ApexPages.currentPage().getParameters().get('Id'));
    }
    
}
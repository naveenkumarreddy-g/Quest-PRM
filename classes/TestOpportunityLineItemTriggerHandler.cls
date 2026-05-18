@isTest
public class TestOpportunityLineItemTriggerHandler {
   static testMethod void testopportunityLineItemTriggerHandler() {
    Trigger_Switch__c ts = new Trigger_Switch__c();
       ts.name = 'Account_Account_Group_Assignment';
       ts.Trigger_Function__c = FALSE;
       insert ts;
       
       Trigger_Switch__c ata = new Trigger_Switch__c();
       ata.name = 'Account_Territory_Assignment';
       ata.Trigger_Function__c = FALSE;
       insert ata;
       
       Trigger_Switch__c opphan = new Trigger_Switch__c();
       opphan.name = 'OpportunityHandler';
       opphan.Trigger_Function__c = FALSE;
       insert opphan;
       
       Trigger_Switch__c olit = new Trigger_Switch__c();
       olit.name = 'OpportunityHandlerLineItem';
       olit.Trigger_Function__c = FALSE;
       insert olit;
    
    Country__c c=new Country__c();
    c.Name='United States';
    c.Active__c=true;
    insert c;
    
    State__c s=new State__C();
    s.name='Texas';
    s.Country__c = c.Id;
    insert s;
    
    Account a = new Account();
    a.name = 'test';
    a.City__c='Plano';
    a.Phone='235-345-4564';
    a.Zip_Postal_Code__c='75025';
    a.Siebel_Row_Id__c='1-AX4BC4';
    a.country__c=c.id;
    a.state__c=s.id;
    insert a;
    
    Contact con = new Contact();
    con.firstName = 'test';
    con.lastName = 'test';
    con.accountId = a.Id;
    insert con;
    
    Id theStandardPriceBookId = Test.getStandardPricebookId();
     // Insert Pricebook
    PriceBook2 customPriceBook = new PriceBook2();
    customPriceBook.Name='Custom Pricebook';
    customPriceBook.IsActive=true;
    insert customPriceBook;
    
    Product2 newProduct = new Product2();
    newProduct.Name = 'TestProduct';
    newProduct.ProductCode = 'HOMESRCH' ;
    newProduct.isActive = true;
    insert newProduct;
    
    PricebookEntry thePricebookEntrie = new PricebookEntry();
    thePricebookEntrie.Pricebook2Id = theStandardPriceBookId;
    thePricebookEntrie.Product2Id = newProduct.id;
    thePricebookEntrie.UnitPrice = 1000;
    thePricebookEntrie.IsActive = true;
    Insert thePricebookEntrie;
    
    /*  LDW 1/18/19 field is now a formula not a lookup to product hierarchy
    Product_Group__c pg = new Product_Group__c();
    pg.name = 'test';
    insert pg;
    
    D40_PH_Mapping__c d = new D40_PH_Mapping__c();
    d.Solution_Name__c = 'test';
    insert d;
    
    Product_Hierarchy__c ph = new Product_Hierarchy__c();
    ph.name = 'test';
    ph.D40_Value__c = d.Id;
    ph.Level2__c = 'AD Migration';
    ph.Level3__c = 'Secure Copy';
    ph.Product_Group__c = pg.Id;
    ph.Segment__c = 'test';
    insert ph;
    */
       
    Opportunity theOpportunity = new Opportunity();
    theOpportunity.Name = 'The Opportunity';
    theOpportunity.StageName = 'Prospecting';
    theOpportunity.CloseDate = system.today();
    theOpportunity.AccountId = a.id;
    theOpportunity.pricebook2Id = theStandardPriceBookId;
    insert theOpportunity;
    
    List<OpportunityLineItem> opplineiteList = new List<OpportunityLineItem>();
    Map<Id,OpportunityLineItem > oldolimap = new Map<Id,OpportunityLineItem >();
    Map<Id,OpportunityLineItem > newolimap = new Map<Id,OpportunityLineItem >();
    OpportunityLineItem theOpportunityProduct = new OpportunityLineItem();
    theOpportunityProduct.PricebookEntryId = thePricebookEntrie.id;
    theOpportunityProduct.OpportunityId = theOpportunity.id;
    theOpportunityProduct.Quantity = 10;
    theOpportunityProduct.TotalPrice = 1000;
    //theOpportunityProduct.Quest_Product_Group__c = ph.id;		LDW 1/18/19 this field is now a formula field to pricebook entry product
    opplineiteList.add(theOpportunityProduct);
    try{
        insert opplineiteList;
    }
    catch (exception e){
        
    }
    oldolimap.put(opplineiteList[0].Id,opplineiteList[0]);
    newolimap.put(opplineiteList[0].Id,opplineiteList[0]);
    
    opportunityLineItemTriggerHandler opp = new opportunityLineItemTriggerHandler();
    opp.onBeforeInsert(opplineiteList);
    opp.onAfterInsert(newolimap,oldolimap);
    opp.onBeforeUpdate(newolimap,oldolimap);
    opp.onAfterUpdate(newolimap,oldolimap);
    try{
        opp.onBeforeDelete(oldolimap);
    }
    catch(exception e){}
    //opp.isEditable(opplineiteList[0],theOpportunity); 
    //opp.flagUpdateOppSolutionName(opplineiteList[0],oldolimap,theOpportunity,true);		LDW 1/18/19 obsolete code
    //opp.flagUpdateOppProductName();
    //opp.updateOpps();
    //opp.getOpptys();
    //opp.getOpptyLines();
    //opp.getPbes();
    //opp.getProductHierarchy();
    //opp.getHandler();
    
}
}
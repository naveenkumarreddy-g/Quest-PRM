/*
 * Deverloper Name: Gokulnath K
 * Date: 04-01-2019
 * Jira: ITQTC-2713 - Channel and Status filters - Product Specific
 * Main Class:	EnhancedProductSearch
 */
@isTest 
public class EnhancedProductSearchTest {

     @testSetup static void setup() {

        Trigger_Switch__c  bUtil1 = new Trigger_Switch__c (Name='OpportunityHandler ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil2 = new Trigger_Switch__c (Name='TaskBeforeSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil3 = new Trigger_Switch__c (Name='TaskAfterSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil4 = new Trigger_Switch__c (Name='Activity_Territory_Assignment ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil5 = new Trigger_Switch__c(Name='Product Sales Credit',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil6 = new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil7 = new Trigger_Switch__c (Name='OpptyPartner',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil8 = new Trigger_Switch__c (Name='Contact_Role_Validation',Trigger_Function__c  =false);
         Trigger_Switch__c  bUtil9 = new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false);
        
        insert new List<Trigger_Switch__c>{bUtil1,bUtil2,bUtil3,bUtil4,bUtil5,bUtil6, bUtil7, bUtil8,bUtil9};

        Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;
        
        Account a =new Account(Name='TestAccount',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id);
        insert a;

        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  

        Opportunity opp=new Opportunity(Name='TestOpp',MSP__c=true ,StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id, currencyIsoCode = 'GBP');
        insert opp;


        Pricebook2 pb = new Pricebook2(Name='Custom Pricebook', isActive=true, currencyIsoCode = 'USD');
        insert pb;

        Pricebook2 pbGBP = new Pricebook2(Name='Custom Pricebook', isActive=true, currencyIsoCode = 'GBP');
        insert pbGBP;

        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12);
        insert product;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);		//USD
        insert pe1;        
        PricebookEntry pE2 = new PricebookEntry(PriceBook2id = pbGBP.id, Product2Id = product.Id, Isactive=true, UnitPrice=500);	//GBP
        insert pe2;        
        
        
        //GK
        
        Product2 product3 = new Product2(name='GK1-AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12);
        insert product3;
        
        PricebookEntry pe3 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product3.Id, Isactive=true, UnitPrice=100);
        insert pe3;
        PricebookEntry pE13 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = product3.Id, Isactive=true, UnitPrice=100);		//USD
        insert pe13;    

        Product2 product4 = new Product2(name='GK2-AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12);
        insert product4;
        
        PricebookEntry pe4 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product4.Id, Isactive=true, UnitPrice=100);
        insert pe4;
        PricebookEntry pE14 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = product4.Id, Isactive=true, UnitPrice=100);		//USD
        insert pe14;  
        
        SBQQ__ProductOption__c popt1 = new 	SBQQ__ProductOption__c(SBQQ__Number__c=100,SBQQ__ConfiguredSKU__c=product.Id,SBQQ__OptionalSKU__c=product3.Id,SBQQ__Type__c='Component',SBQQ__Selected__c=true);
        SBQQ__ProductOption__c popt2 = new 	SBQQ__ProductOption__c(SBQQ__Number__c=200,SBQQ__ConfiguredSKU__c=product.Id,SBQQ__OptionalSKU__c=product4.Id,SBQQ__Type__c='Component',SBQQ__Selected__c=true);
        insert popt1;
        insert popt2;
        //GK
        
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pb.id,
            Quote_Name__c = 'TestQuote123Test',
            Siebel_Row_Id__c='3000-Test',
            Quote_Number__c = 'TestQuote123Test',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=a.id,
            Ship_To_Account__c=a.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = a.id,
            End_User_Contact__c = con.id
        );
        insert q;
        
    }
    @isTest static void test_insertPackComp(){
        Test.startTest();
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = '3000-Test' LIMIT 1];      

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
      List<Product2> products2 = [SELECT Id FROM Product2 WHERE Name = 'GK1-AAA-BBB-PB' LIMIT 1];
        List<Product2> products3 = [SELECT Id FROM Product2 WHERE Name = 'GK2-AAA-BBB-PB' LIMIT 1];
        
        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];
        system.debug('GK: Prod 1.0: '+products[0]);
        system.debug('GK: Prod 2.0: '+products2[0]);
        system.debug('GK: Prod 3.0: '+products3[0]);
        
		SBQQ__ProductOption__c popt1 = [SELECT Id FROM SBQQ__ProductOption__c WHERE SBQQ__Number__c = 100 LIMIT 1];
          SBQQ__ProductOption__c popt2 = [SELECT Id FROM SBQQ__ProductOption__c WHERE SBQQ__Number__c = 200 LIMIT 1];
        system.debug('GK: PO1.0: '+popt1);
        system.debug('GK: PO2.0: '+popt2);
        

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
		insert ql;
        system.debug('GK: QL1: '+ql);
   /*     
        SBQQ__QuoteLine__c ql2 = new SBQQ__QuoteLine__c();
        ql2.sbqq__quote__c = q.Id;
        ql2.SBQQ__Product__c = products2[0].id;
        ql2.SBQQ__Quantity__c = 1;
        ql2.SBQQ__RequiredBy__c=ql.Id;
        ql2.SBQQ__ProductOption__c=popt1.Id;
      //  ql2.SBQQ__ListPrice__c=300;
     //   ql2.SBQQ__OptionType__c='Component';
		insert ql2;
        system.debug('GK: QL2.0: '+ql2);
        system.debug('GK: QL2.0 Option type: '+ql2.SBQQ__OptionType__c);
        system.debug('GK: QL2.0 Net Price: '+ql2.SBQQ__NetPrice__c);
        system.debug('GK: QL2.0 List Price: '+ql2.SBQQ__ListPrice__c);
        ql2.SBQQ__Quantity__c = 10;        
       // ql2.SBQQ__RequiredBy__c=ql.Id;
      //  ql2.SBQQ__OptionType__c='Component';
        //ql2.SBQQ__NetPrice__c=3000;
     //   ql2.SBQQ__ListPrice__c=300;
        update ql2;
        system.debug('GK: QL2.1: '+ql2);
                system.debug('GK: QL2.1 Net Price: '+ql2.SBQQ__NetPrice__c);
        system.debug('GK: QL2.1 List Price: '+ql2.SBQQ__ListPrice__c);
     */   
                EnhancedProductSearch ePS= new EnhancedProductSearch();
     //   SObject sQuote = [SELECT Id FROM SBQQ__Quote__c WHERE Quote_Name__c='TestQuote' LIMIT 1];
        system.debug('-GK-SObject Quote:- '+ q);
        ePS.isFilterHidden(q,'');
        ePS.getFilterDefaultValue(q,'');
        ePS.isSearchCustom(q, new Map<String,Object>());
        ePS.getAdditionalSearchFilters(q, new Map<String,Object>());
        
        ePS.search(q, new Map<String,Object>());
      /*  
        SBQQ__QuoteLine__c ql3 = new SBQQ__QuoteLine__c();
        ql3.sbqq__quote__c = q.Id;
        ql3.SBQQ__Product__c = products3[0].id;
        ql3.SBQQ__Quantity__c = 1;
        ql3.SBQQ__RequiredBy__c=ql.Id;
        ql3.SBQQ__ProductOption__c=popt2.Id;
		insert ql3;
        system.debug('GK: QL3.0: '+ql3);
        ql3.SBQQ__Quantity__c = 10;
       // ql3.SBQQ__RequiredBy__c=ql.Id;
       // ql3.SBQQ__OptionType__c='Component';
      //  ql3.SBQQ__NetPrice__c=3000;
     //   ql3.SBQQ__ListPrice__c=300;
		update ql3;        
        
        system.debug('GK: QL3.1: '+ql3);
        delete ql3;*/
		Test.stopTest();        
        
    }
    private static testmethod void testSuggest(){
          Test.startTest();
    	 EnhancedProductSearch ePS= new EnhancedProductSearch();
        SObject sQuote = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = '3000-Test' LIMIT 1];
        system.debug('-GK-SObject Quote:- '+ sQuote);
        ePS.isInputHidden(sQuote,'');
        ePS.getInputDefaultValue(sQuote,'');
        ePS.isSuggestCustom(sQuote, new Map<String,Object>());
        ePS.getAdditionalSuggestFilters(sQuote, new Map<String,Object>());
        
		ePS.suggest(sQuote, new Map<String,Object>());
        Test.stopTest();   
    }
    /*
    private static id quoteLineId = null;
    private static id quoteId = null;
    
    @testSetup static void setup()
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;
        
        Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert enduser;
        
        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = new Account(Name = 'reseller account', Type = 'Partner', RecordTypeId = rtPartner, Partner_Level__c = 'Platinum +');
        insert partner;
        
        Account disti = new Account(Name = 'disti account', Type = 'Distributor', RecordTypeId = rtPartner);
        insert disti;
        
        Contact cont = new Contact(FirstName = 'test',LastName='test',Phone='9999999999',AccountId=enduser.Id);
        insert cont;
        
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);           // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);         // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('TaskBeforeSwitch', true);
        TestGenerateData.createTriggerSwitch('TaskAfterSwitch', true);        
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', true);        
        

        Opportunity o = TestGenerateData.createopportunity(enduser.id);
        o.rvpe__IsDealRegistration__c = false;    //True, False
        update o;
        
        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
        insert pg;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management'; //Filters solution area
        ph.Solution_Area__c = 'Database Management';  //Filters product family
        ph.Level2__c = 'Toad Oracle';           //Product Family, filters product interest
        ph.Level3__c = 'Toad for Oracle';       //Product Interest
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        insert ph;
        
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = new Product2();
        prdA.Name = 'TestProduct';
        prdA.ProductCode = 'HOMESRCH' ;
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Product_Hierarchy__c = ph.id;
        insert prdA;
        
        Product2 prdA2 = new Product2();
        prdA2.Name = 'TestProduct2';
        prdA2.ProductCode = 'HOMESRCH2' ;
        prdA2.isActive = true;
        prdA2.Product_Class__c = 'A';
        prdA2.Quoteable__c=true;
        prdA2.Include_on_Price_List__c=true;
        prdA2.Product_Hierarchy__c = ph.id;
        insert prdA2;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        PricebookEntry spe2 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA2.Id, Isactive=true, UnitPrice=200);
        insert spe2;
        PricebookEntry pE2 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA2.Id, Isactive=true, UnitPrice=200);
        insert pE2;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.Quote_Name__c = 'TestQuote';
        q.Siebel_Row_Id__c='SearchTest';
        q.sbqq__opportunity2__c = o.id;
        q.SBQQ__Account__c = enduser.id;
        q.SBQQ__PrimaryContact__c=cont.Id;
        q.sbqq__partner__c = partner.id;
        q.SBQQ__Distributor__c = disti.id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c=true;
        q.Quote_Source__c='Channel';


        q.Bill_To_Account__c=enduser.id;
        q.Ship_To_Account__c=enduser.id;
        q.SBQQ__PrimaryContact__c = cont.id;
        q.SBQQ__Status__c = 'Draft';
        q.Bill_To_Contact__c = cont.id;
        q.Ship_To_Contact__c = cont.id;
        q.End_User_Account__c = enduser.id;
        q.End_User_Contact__c = cont.id;

        insert q;
        quoteId = q.id;
        system.debug('-GK-Quotes : '+q);    //GK
        SObject sQte = q;
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.id;
        ql.SBQQ__Product__c = prdA.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;
        quoteLineId = ql.id;
        system.debug('-GK-Quote Lines: '+ ql);  //GK
        
    }    

    
    private static testmethod void testSearch(){
        Test.startTest();
        EnhancedProductSearch ePS= new EnhancedProductSearch();
        SObject sQuote = [SELECT Id FROM SBQQ__Quote__c WHERE Quote_Name__c='TestQuote' LIMIT 1];
        system.debug('-GK-SObject Quote:- '+ sQuote);
        ePS.isFilterHidden(sQuote,'');
        ePS.getFilterDefaultValue(sQuote,'');
        ePS.isSearchCustom(sQuote, new Map<String,Object>());
        ePS.getAdditionalSearchFilters(sQuote, new Map<String,Object>());
        
        ePS.search(sQuote, new Map<String,Object>());
        Test.stopTest();    
    }
/*
    private static testmethod void testSuggest(){
    	 EnhancedProductSearch ePS= new EnhancedProductSearch();
        SObject sQuote = [SELECT Id FROM SBQQ__Quote__c WHERE Quote_Name__c='TestQuote' LIMIT 1];
        system.debug('-GK-SObject Quote:- '+ sQuote);
        ePS.isInputHidden(sQuote,'');
        ePS.getInputDefaultValue(sQuote,'');
        ePS.isSuggestCustom(sQuote, new Map<String,Object>());
        ePS.getAdditionalSuggestFilters(sQuote, new Map<String,Object>());
        
		ePS.suggest(sQuote, new Map<String,Object>());    
    }
  */  
}
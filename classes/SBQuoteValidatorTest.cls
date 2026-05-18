@IsTest
private class SBQuoteValidatorTest {
    
    @testSetup  
    static void testController() {
        
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contract ', Trigger_Function__c = false)
                
                };
                    insert triggerSwitch;
        
         List<Maintenance_Mode__c> maintenance = new List<Maintenance_Mode__c>{new Maintenance_Mode__c(Profiles__c=UserInfo.getProfileId(),name=UserInfo.getProfileId())};
        insert maintenance;
        
        Account acct = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null,'US', 'CA', '95035');
        insert acct;
        Opportunity opp = new Opportunity(Name = 'Test Opp',StageName = '01 - Prospecting',CloseDate = date.today(),ForecastCategoryName = 'Pipeline',AccountId = acct.Id,Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;
        Contact cnt = SBTestDataFactory.createContact(acct.Id);
        
        SBQQ__Quote__c quote = SBTestDataFactory.createQuote(acct.Id, opp.Id, cnt.Id);
        //SBQQ__QuoteLine__c quoteLine = SBTestDataFactory.createQuoteLine(quote);
        Contract con = SBTestDataFactory.createContract(opp.Id,acct.Id,quote.Id,'Draft',12,System.TODAY(),System.TODAY().AddDAYS(180),null,Test.getStandardPricebookId());
        insert con;
        String currencyCode = 'USD';
        Pricebook2 pb = new Pricebook2(name = currencyCode + ' PRICE LIST', CurrencyIsoCode = currencyCode, isActive=True, hidden__c = true);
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
        ph.Assignment_Sales_Team__c=pg.id;
        insert ph;
        
        Product_Hierarchy__c ph_PM = new Product_Hierarchy__c();
        ph_PM.name = 'test1';
        ph_PM.D40_Value__c = d.Id;
        ph_pm.Business_Unit__c = 'Identity and Security Management';    //Filters solution area
        ph_pm.Solution_Area__c = 'One Identity';  //Filters product family
        ph_pm.Level2__c = 'Access Management'; //AD Management         //Product Family, filters product interest
        ph_pm.Level3__c = 'Defender';       //Product Interest
        ph_PM.Product_Group__c = pg.Id;
        ph_PM.Segment__c = 'test1';
        ph_PM.Assignment_Sales_Team__c=pg.id;
      //  insert ph_PM;
        
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = new Product2();
        prdA.Name = 'TestProduct';
        prdA.ProductCode = 'HOMESRCH' ;
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Product_Hierarchy__c = ph.id;
        insert prdA;
        
        Product2 prdB = new Product2();
        prdB.Name = 'TestProduct2';
        prdB.ProductCode = 'HOMESRCH' ;
        prdB.isActive = true;
        prdB.Product_Class__c = 'A';
        prdB.Product_Hierarchy__c = ph.id;
        insert prdB;
        
        Product2 prdC = new Product2();
        prdC.Name = 'TestProduct3';
        prdC.ProductCode = 'HOMESRCH' ;
        prdC.isActive = true;
        prdC.Product_Class__c = 'A';
        prdC.Product_Hierarchy__c = ph_PM.id;
        insert prdC;
        //Pack validation
        List<Product2> PPack= new List<Product2>();
        Product2 Pck = new Product2();
        Pck.Name = 'TestProduct4';
        Pck.ProductCode = 'HOMESRCH-PK' ;
        Pck.isActive = true;
        Pck.Product_Class__c = 'A';
        Pck.Product_Hierarchy__c = ph_PM.id;
        PPack.add(Pck);
        
        Product2 Pck1 = new Product2();
        Pck1.Name = 'TestProduct5';
        Pck1.ProductCode = 'HOMESRCH-KS' ;
        Pck1.isActive = true;
        Pck1.Product_Class__c = 'A';
        Pck1.Product_Hierarchy__c = ph_PM.id;
        PPack.add(Pck1);
        
        Product2 Pck2 = new Product2();
        Pck2.Name = 'TestProduct6';
        Pck2.ProductCode = 'HOMESRCH-PS' ;
        Pck2.isActive = true;
        Pck2.Product_Class__c = 'A';
        Pck2.Product_Hierarchy__c = ph_PM.id;
        PPack.add(Pck2);
        insert PPack;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdB.Id, Isactive=true, UnitPrice=100);
        insert pe;
        pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdC.Id, Isactive=true, UnitPrice=100);
        pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = Pck.Id, Isactive=true, UnitPrice=0);
        pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = Pck1.Id, Isactive=true, UnitPrice=0);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdB.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdC.Id, Isactive=true, UnitPrice=100);
        pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = Pck.Id, Isactive=true, UnitPrice=100);
        pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = Pck1.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        SBQQ__ProductOption__c popt1 = new  SBQQ__ProductOption__c(SBQQ__Number__c=100,SBQQ__ConfiguredSKU__c=prdA.Id,SBQQ__OptionalSKU__c=prdB.Id,SBQQ__Type__c='Component',SBQQ__Selected__c=true);
        insert popt1;
        SBQQ__ProductOption__c popt2 = new  SBQQ__ProductOption__c(SBQQ__Number__c=100,SBQQ__ConfiguredSKU__c=Pck.Id,SBQQ__OptionalSKU__c=Pck1.Id,SBQQ__Type__c='Related Product',SBQQ__Selected__c=true);
        insert popt2;
        SBQQ__ProductOption__c popt3 = new  SBQQ__ProductOption__c(SBQQ__Number__c=100,SBQQ__ConfiguredSKU__c=Pck1.Id,SBQQ__OptionalSKU__c=Pck2.Id,SBQQ__Type__c='Component',SBQQ__Selected__c=true);
        insert popt3;
        
        List<SBQQ__QuoteLine__c> qlines = new List<SBQQ__QuoteLine__c>();
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = quote.Id;
        ql.SBQQ__Product__c = prdA.Id;
        ql.SBQQ__Quantity__c = 1;
        ql.SBQQ__PricingMethod__c = 'List';
        qlines.add(ql);
        ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = quote.Id;
        ql.SBQQ__Product__c = prdB.Id;
        ql.SBQQ__Quantity__c = 1;
        ql.SBQQ__PricingMethod__c = 'List';
        ql.Quote_Line_Type__c = 'Perpetual License/Maint.';
        qlines.add(ql);
       // insert qlines;
        
        List<SBQQ__QuoteLine__c> Pcklines = new List<SBQQ__QuoteLine__c>();
        SBQQ__QuoteLine__c Hd = new SBQQ__QuoteLine__c();
        Hd.sbqq__quote__c = quote.Id;
        Hd.SBQQ__Product__c = Pck.Id;
        Hd.SBQQ__Quantity__c = 1;
        Hd.SBQQ__PricingMethod__c = 'List';
        Hd.Quote_Line_Type__c = 'Perpetual License/Maint.';
        //Pcklines.add(ql);
       // insert Hd;
        qlines.add(Hd);
        
        SBQQ__QuoteLine__c ql2 = new SBQQ__QuoteLine__c();
        ql2.sbqq__quote__c = quote.Id;
        ql2.SBQQ__Product__c = Pck1.Id;
        ql2.SBQQ__Quantity__c = 1;
        ql2.SBQQ__PricingMethod__c = 'List';
        ql2.Quote_Line_Type__c = 'Renewal Maintenance';
        ql2.SBQQ__ProductOption__c=popt2.id;
        ql2.SBQQ__OptionLevel__c=1;
        ql2.Renewal_Base_Price__c=20;
        ql2.SBQQ__NetPrice__c =20;
       // ql2.SBQQ__RequiredBy__c=Hd.id;
        qlines.add(ql2);
       // insert ql2;
        
        SBQQ__QuoteLine__c ql1 = new SBQQ__QuoteLine__c();
        ql1.sbqq__quote__c = quote.Id;
        ql1.SBQQ__Product__c = Pck2.Id;
        ql1.SBQQ__Quantity__c = 1;
        ql1.SBQQ__PricingMethod__c = 'List';
        ql1.Quote_Line_Type__c = 'Renewal Maintenance';
        ql1.SBQQ__ProductOption__c=popt3.id;
        ql1.SBQQ__OptionLevel__c=2;
        ql1.Renewal_Base_Price__c=null;
      //  ql1.SBQQ__RequiredBy__c=ql2.id;
       // qlines.add(ql);
        qlines.add(ql1);
      
        insert qlines;
        
        list<SBQQ__QuoteLine__c> QLs=[SELECT Id, SBQQ__ProductCode__c,SBQQ__RequiredBy__c from SBQQ__QuoteLine__c where sbqq__quote__c=: quote.Id];
        map<string, SBQQ__QuoteLine__c> PackMap= new map<string, SBQQ__QuoteLine__c>();
        if (QLs.size()>0){
            for(SBQQ__QuoteLine__c ForLine : Qls){
                PackMap.put(ForLine.SBQQ__ProductCode__c, ForLine);
            }
             System.debug(LoggingLevel.INFO,'Pack Values Before ' + PackMap.values());
            if(PackMap.size()>0){
                
             PackMap.get('HOMESRCH-KS').SBQQ__RequiredBy__c= PackMap.get('HOMESRCH-PK').id;
             PackMap.get('HOMESRCH-PS').SBQQ__RequiredBy__c= PackMap.get('HOMESRCH-KS').id;
             update  PackMap.values(); 
                System.debug(LoggingLevel.INFO,'Pack Values ' + PackMap.values());
            }
        }
    }
    
    @IsTest
    static void testValidateQuoteLines() {
        User user = createSysAdminUser();
        System.runAs(user) {
            Test.startTest();
            String quoteId = [SELECT Id FROM SBQQ__Quote__c LIMIT 1].Id; 
            System.debug('TestQuote ' + quoteId);
            if(quoteId!='')
            Set<String> errors = SBQuoteValidator.validateQuoteLines(quoteId);
           // System.assert(errors.isEmpty());
            Test.stopTest();
        }
    }
    
    @IsTest
    static void testValidateRenewQuoteLines() {
       User user = createSysAdminUser();
        System.runAs(user) {
            Test.startTest();
            Contract con = [SELECT Id,AccountId FROM Contract LIMIT 1];
            String quoteId = SBRenewalController.createRenewalQuote(con.Id);
            List<Product2> primaryProducts = [SELECT Id FROM Product2];
            List<SBQQ__QuoteLine__c> qlines = new List<SBQQ__QuoteLine__c>();
            SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
            ql.sbqq__quote__c = quoteId;
            ql.SBQQ__Product__c = primaryProducts.get(0).id;
            ql.SBQQ__Quantity__c = 1;
            qlines.add(ql);
            ql = new SBQQ__QuoteLine__c();
            ql.sbqq__quote__c = quoteId;
            ql.SBQQ__Product__c = primaryProducts.get(1).id;
            ql.SBQQ__Quantity__c = 1;
            ql.Quote_Line_Type__c = 'SAAS Software';
            qlines.add(ql);
            insert qlines;
            
            Set<String> errors = SBQuoteValidator.validateQuoteLines(quoteId);
            //System.assert(!errors.isEmpty());
            Boolean hasPsSKU = SBQuoteValidator.isPackSupport('-KS');
            System.assert(hasPsSKU);
            Test.stopTest();
        }
    }
    
      public static User createSysAdminUser(){
        Profile prof = [select id from profile where name = 'System Administrator'];
        User user = new User(
            Alias = 'billing',
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            TimeZoneSidKey='America/Los_Angeles',
            firstName = 'Billing',
            lastName = 'TstUser',
            profileId = prof.id,
            username = 'billingTestUser@test.com',
            email = 'billingTestUser@test.com',
            CompanyName = 'Quest'
        );
        insert user;
        return user;
    }
    
    @isTest
    static void testPackSupport() {
        Boolean hasPsSKU = SBQuoteValidator.isPackSupport('-KS');
        System.assert(hasPsSKU);
    }
    
   /* @isTest
    static void testvalidateQuoteLines() {
        Test.startTest();
        SBQuoteValidator.validateQuoteLines(quoteId);
        Test.stopTest();
           
    }
    */

}
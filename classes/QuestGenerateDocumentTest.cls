@isTest
public class QuestGenerateDocumentTest {
    /*
* Gokulnath K, 08-01-2019
Main Class: QuestPreviewDocumentController , QuestSendeSignatureController
*/ 
    
    private static  SBQQ__Quote__c q = new SBQQ__Quote__c();
    
    private static id quoteLineId = null;
    private static id quoteId = null;
    
    static    id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
    static    id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;
    
    
    private static id prodHierarchyId = null;
    private static id opptyId = null;
    private static id endUserId = null;
    private static id contactId = null;
    
    public static SBQQ__Quote__c createQuote(boolean primary)
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;
        
        if (endUserId == null)
        {
            Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault, Status__c = 'Approved');
            insert enduser;
            endUserId = enduser.id;
        }
        
        
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);           // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);         // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', true);       // if false then exist
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);     // Skip contact role validation
        
        if (contactId == null)
        {
            Contact c = TestGenerateData.createContact(enduserId);
            contactId = c.id;
        }
        
        if (opptyId == null)
        {
            Opportunity o = TestGenerateData.createopportunity(endUserId);
            o.rvpe__IsDealRegistration__c = false;    //True, False
            o.Competitor_Status__c='No Competition';
            update o;
            opptyId = o.id;
        }
        
        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = opptyId;
        q.SBQQ__Account__c = endUserId;
        
        q.SBQQ__PrimaryContact__c = contactId;
        q.SBQQ__Status__c = 'Draft';
        q.Bill_To_Account__c = enduserid;
        q.Bill_To_Contact__c = contactId;
        q.Ship_To_Account__c = enduserid;
        q.Ship_To_Contact__c = contactid;
        q.End_User_Account__c = enduserid;
        q.End_User_Contact__c = contactid;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c = primary;
        q.Business_Unit__c = 'Quest';
        insert q;
        
        return q;
    }
    
    public static SBQQ__QuoteLine__c createQuoteLine(SBQQ__Quote__c theQuote, string prdFamily)
    {
        if (prodHierarchyId == null)
        {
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
            
            prodHierarchyId = ph.id;
        }
        
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = new Product2();
        prdA.Name = 'TestProduct-' + prdFamily;
        prdA.ProductCode = 'Test-' + prdFamily;
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Product_Hierarchy__c = prodHierarchyId;
        prdA.Family = prdFamily;
        insert prdA;
        prdA.Family = prdFamily;    // For some reason the family keeps resetting to License.
        update prdA;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = theQuote.SBQQ__PricebookId__c, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = theQuote.Id;
        ql.SBQQ__Product__c = prdA.id;
        ql.SBQQ__Quantity__c = 1;
        
        return ql;
        
    }
    
    private static testmethod void test_DocGen() {
        //Create test records
        
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
        qlList.add(createQuoteLine(quote, 'Maintenance'));
        qlList.add(createQuoteLine(quote, 'Professional Services'));
        qlList.add(createQuoteLine(quote, 'Subscription'));
        test.startTest();
        system.debug('GK: Quote: '+ quote);
        system.debug('GK: QLine: '+qlList);
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
        SBQQ__QuoteTemplate__c qstTemp = new 	SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new 	SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+qlList);
        quote.ApprovalStatus__c = 'Approved';
        
        update quote;        
        system.debug('GK-Quote-'+quote);
        
        
        quoteId = quote.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
        PageReference testPage = Page.QuestPreviewDocument;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestPreviewDocumentController testController = new QuestPreviewDocumentController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndPreview();
        testController.checkBatchStatus();
        testController.goBacktoQuote();
        testController.selectedLanguage = 'Federal';
        quote.ApprovalStatus__c = null;
        update quote;
        testController.shippingregion = 'NAM';
        testController.shippingcountry = 'Canada';
        testController.setDefaultLanguage();
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'China';
        testController.setDefaultLanguage();
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'Japan';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'Malaysia';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'France';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Germany';
        testController.setDefaultLanguage();            
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Italy';
        testController.setDefaultLanguage();   
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Spain';
        testController.setDefaultLanguage();        
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'England';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'NAM';
        testController.shippingcountry = 'United States';
        testController.setDefaultLanguage(); 
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'Brazil';
        testController.setDefaultLanguage();
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'Mexico';
        testController.setDefaultLanguage();   
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'VI';
        testController.setDefaultLanguage();           
        testController.genAndPreview();
        test.stopTest();    
    } 

    private static testmethod void test_DocGen_BypassApproval() {
        //Create test records
        
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
        qlList.add(createQuoteLine(quote, 'Maintenance'));
        qlList.add(createQuoteLine(quote, 'Professional Services'));
        qlList.add(createQuoteLine(quote, 'Subscription'));
        test.startTest();
        system.debug('GK: Quote: '+ quote);
        system.debug('GK: QLine: '+qlList);
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
        SBQQ__QuoteTemplate__c qstTemp = new 	SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new 	SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+qlList);
        quote.ApprovalStatus__c = 'Pending';
        quote.Bypass_Approval__c = true;
        quote.Bypass_Approval_Date__c = Date.today();
        quote.Bypass_Approval_User__c = userinfo.getuserid();
        
        update quote;        
        system.debug('GK-Quote-'+quote);
        
        
        quoteId = quote.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
        PageReference testPage = Page.QuestPreviewDocument;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestPreviewDocumentController testController = new QuestPreviewDocumentController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndPreview();
        testController.checkBatchStatus();
        testController.goBacktoQuote();
        test.stopTest(); 
        
        SBQQ__Quote__c q = [select id, SBQQ__WatermarkShown__c from sbqq__quote__c where id = :a.id];
        system.assert(q.SBQQ__WatermarkShown__c == false, 'Quote is approved so watermark should be hidden');
    } 

    private static testmethod void test_DocGen_NotApproved() {
        //Create test records
        
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
        qlList.add(createQuoteLine(quote, 'Maintenance'));
        qlList.add(createQuoteLine(quote, 'Professional Services'));
        qlList.add(createQuoteLine(quote, 'Subscription'));
        test.startTest();
        system.debug('GK: Quote: '+ quote);
        system.debug('GK: QLine: '+qlList);
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
        SBQQ__QuoteTemplate__c qstTemp = new 	SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new 	SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+qlList);
        quote.ApprovalStatus__c = 'Pending';
        quote.Bypass_Approval__c = false;
        
        update quote;        
        system.debug('GK-Quote-'+quote);
        
        
        quoteId = quote.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
        PageReference testPage = Page.QuestPreviewDocument;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestPreviewDocumentController testController = new QuestPreviewDocumentController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndPreview();
        testController.checkBatchStatus();
        testController.goBacktoQuote();
        test.stopTest(); 
        
        SBQQ__Quote__c q = [select id, SBQQ__WatermarkShown__c from sbqq__quote__c where id = :a.id];
        
        system.assert(q.SBQQ__WatermarkShown__c == true, 'Quote is NOT approved so watermark should be displayed');
        
    } 
    
    private static testmethod void test_DocGen_Approved() {
        //Create test records
        
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
        qlList.add(createQuoteLine(quote, 'Maintenance'));
        qlList.add(createQuoteLine(quote, 'Professional Services'));
        qlList.add(createQuoteLine(quote, 'Subscription'));
        test.startTest();
        system.debug('GK: Quote: '+ quote);
        system.debug('GK: QLine: '+qlList);
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
        SBQQ__QuoteTemplate__c qstTemp = new 	SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new 	SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+qlList);
        quote.ApprovalStatus__c = 'Approved';
        quote.Bypass_Approval__c = false;
        
        update quote;        
        system.debug('GK-Quote-'+quote);
        
        
        quoteId = quote.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
        PageReference testPage = Page.QuestPreviewDocument;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestPreviewDocumentController testController = new QuestPreviewDocumentController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndPreview();
        testController.checkBatchStatus();
        testController.goBacktoQuote();
        test.stopTest(); 
        
        SBQQ__Quote__c q = [select id, SBQQ__WatermarkShown__c from sbqq__quote__c where id = :a.id];
        system.assert(q.SBQQ__WatermarkShown__c == false, 'Quote is approved so watermark should NOT be displayed');
        
    } 
    
    private static testmethod void test_DocSign() {
        //Create test records
        
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
        qlList.add(createQuoteLine(quote, 'Maintenance'));
        qlList.add(createQuoteLine(quote, 'Professional Services'));
        qlList.add(createQuoteLine(quote, 'Subscription'));
        test.startTest();
        system.debug('GK: Quote: '+ quote);
        system.debug('GK: QLine: '+qlList);
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
        SBQQ__QuoteTemplate__c qstTemp = new 	SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new 	SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+qlList);
        quote.ApprovalStatus__c = 'Approved';
        
        update quote;        
        system.debug('GK-Quote-'+quote);
        
        
        quoteId = quote.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
        PageReference testPage = Page.QuestSendeSignature;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestSendeSignatureController testController = new QuestSendeSignatureController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndSend();
        testController.checkBatchStatus();
        testController.goBacktoQuote();
        testController.goBacktoAgreement();
        testController.docId=a.id;
        testController.url='';
        testController.url2='';
        testController.selectedLanguage = 'Federal';
        quote.ApprovalStatus__c = null;
        update quote;
        testController.shippingregion = 'NAM';
        testController.shippingcountry = 'Canada';
        testController.setDefaultLanguage();
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'China';
        testController.setDefaultLanguage();
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'Japan';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'APJ';
        testController.shippingcountry = 'Malaysia';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'France';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Germany';
        testController.setDefaultLanguage();            
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Italy';
        testController.setDefaultLanguage();   
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'Spain';
        testController.setDefaultLanguage();        
        testController.shippingregion = 'EMEA';
        testController.shippingcountry = 'England';
        testController.setDefaultLanguage();    
        testController.shippingregion = 'NAM';
        testController.shippingcountry = 'United States';
        testController.setDefaultLanguage(); 
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'Brazil';
        testController.setDefaultLanguage();
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'Mexico';
        testController.setDefaultLanguage();   
        testController.shippingregion = 'LATAM';
        testController.shippingcountry = 'VI';
        testController.setDefaultLanguage();           
        testController.genAndSend();
        test.stopTest(); 
    } 
    
    private static testmethod void test_DocSign_Approved() {
        //Create test records
        
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
        qlList.add(createQuoteLine(quote, 'Maintenance'));
        qlList.add(createQuoteLine(quote, 'Professional Services'));
        qlList.add(createQuoteLine(quote, 'Subscription'));
        test.startTest();
        system.debug('GK: Quote: '+ quote);
        system.debug('GK: QLine: '+qlList);
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
        SBQQ__QuoteTemplate__c qstTemp = new 	SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new 	SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+qlList);
        quote.ApprovalStatus__c = 'Approved';
        quote.bypass_approval__c = false;
        quote.SBQQ__WatermarkShown__c = true;
        
        update quote;        
        system.debug('GK-Quote-'+quote);
        
        
        quoteId = quote.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, approved__c, sbqq__watermarkshown__c, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
        PageReference testPage = Page.QuestSendeSignature;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestSendeSignatureController testController = new QuestSendeSignatureController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndSend();
        test.stopTest(); 

        SBQQ__Quote__c q = [select id, SBQQ__WatermarkShown__c from sbqq__quote__c where id = :a.id];
        system.assert(q.SBQQ__WatermarkShown__c == false, 'Quote is approved so watermark should NOT be displayed');
        
    } 
    
    private static testmethod void test_DocSign_BypassApproval() {
        //Create test records
        
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
        qlList.add(createQuoteLine(quote, 'Maintenance'));
        qlList.add(createQuoteLine(quote, 'Professional Services'));
        qlList.add(createQuoteLine(quote, 'Subscription'));
        test.startTest();
        system.debug('GK: Quote: '+ quote);
        system.debug('GK: QLine: '+qlList);
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
        SBQQ__QuoteTemplate__c qstTemp = new 	SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new 	SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+qlList);
        quote.ApprovalStatus__c = 'Pending';
        quote.bypass_approval__c = true;
        quote.SBQQ__WatermarkShown__c = true;
        
        update quote;        
        system.debug('GK-Quote-'+quote);
        
        
        quoteId = quote.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, approved__c, sbqq__watermarkshown__c, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
        PageReference testPage = Page.QuestSendeSignature;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestSendeSignatureController testController = new QuestSendeSignatureController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndSend();
        test.stopTest(); 

        SBQQ__Quote__c q = [select id, SBQQ__WatermarkShown__c from sbqq__quote__c where id = :a.id];
        system.assert(q.SBQQ__WatermarkShown__c == false, 'Quote is approved so watermark should NOT be displayed');
        
    }     

    private static testmethod void test_DocSign_NotApproved() {
        //Create test records
        
        SBQQ__Quote__c quote = createQuote(true);
        List<SBQQ__QuoteLine__c> qlList = new List<SBQQ__QuoteLine__c>();
        qlList.add(createQuoteLine(quote, 'License'));
        qlList.add(createQuoteLine(quote, 'Maintenance'));
        qlList.add(createQuoteLine(quote, 'Professional Services'));
        qlList.add(createQuoteLine(quote, 'Subscription'));
        test.startTest();
        system.debug('GK: Quote: '+ quote);
        system.debug('GK: QLine: '+qlList);
        if (qlList != null && qlList.size() > 0)
            insert qlList;
        
        SBQQ__QuoteTemplate__c qstTemp = new 	SBQQ__QuoteTemplate__c(Name = 'Quest');
        insert qstTemp;
        BUbasedTemplateMap__c setting = new BUbasedTemplateMap__c();
        setting.Name = qstTemp.Name;
        setting.Template_Id__c = qstTemp.Id;
        insert setting;
        
        
        SBQQ__QuoteTemplate__c oiTemp = new 	SBQQ__QuoteTemplate__c(Name = 'One Identity');
        insert oiTemp;
        BUbasedTemplateMap__c setting2 = new BUbasedTemplateMap__c();
        setting2.Name = oiTemp.Name;
        setting2.Template_Id__c = oiTemp.Id;
        insert setting2;
        
        system.debug('GK-QuoteLines'+qlList);
        quote.ApprovalStatus__c = 'Pending';
        quote.bypass_approval__c = false;
        quote.SBQQ__WatermarkShown__c = true;
        
        update quote;        
        system.debug('GK-Quote-'+quote);
        
        
        quoteId = quote.Id;
        system.debug('Quote Id is: '+ quoteId);
        SBQQ__Quote__c a = [SELECT Id, approved__c, sbqq__watermarkshown__c, Name,SBQQ__ShippingCountry__c,Ship_To_Region__c FROM SBQQ__Quote__c WHERE Id=:quoteId];
        system.debug('quote is: '+a);
        
        PageReference testPage = Page.QuestSendeSignature;
        testPage.getParameters().put('id',a.id);
        testPage.getParameters().put('shippingcountry',a.SBQQ__ShippingCountry__c);
        testPage.getParameters().put('shippingregion',a.Ship_To_Region__c);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        QuestSendeSignatureController testController = new QuestSendeSignatureController(sc);
        testController.quoteId=a.id;
        testController.getlangValues();
        system.debug('GK: '+testController);
        
        testController.genAndSend();
        test.stopTest(); 

        SBQQ__Quote__c q = [select id, SBQQ__WatermarkShown__c from sbqq__quote__c where id = :a.id];
        system.assert(q.SBQQ__WatermarkShown__c == true, 'Quote is NOT approved so watermark should be displayed');
        
    }     
}
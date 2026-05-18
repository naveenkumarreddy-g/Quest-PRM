@istest(SeeAllData=false)
public class RefreshForecastGroups_Batch_Test 
{
    //
    private static id opptyId = null;
	private static id endUserId = null;
    private static id contactId = null;
    private static id stateId = null;
    private static id countryId = null;
    private static id quoteId = null;
    
    @testsetup
    private static void setup()
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        
        Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert enduser;
        
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);           // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);         // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);     
        TestGeneratedata.createTriggerSwitch('QuoteLineTrigger', true);				// if false then exist
        TestGeneratedata.createTriggerSwitch('Oppty Forecast Product', true);		// if false then exit
        
        Contact c = TestGenerateData.createContact(enduser.Id);
        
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
        ph.Assignment_Sales_Team__c = pg.id;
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

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        Opportunity o = TestGenerateData.createopportunity(enduser.id);
        o.rvpe__IsDealRegistration__c = false;    //True, False
        o.Pricebook2Id = pb.id;
        o.closedate = date.today();
        update o;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = o.id;
        q.SBQQ__Account__c = enduser.id;
        q.sbqq__partner__c = enduser.id;
        q.SBQQ__Distributor__c = enduser.id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__PrimaryContact__c = c.id;

        q.sbqq__status__c = 'Draft';
        q.Bill_To_Account__c = enduser.id;
        q.Bill_To_Contact__c = c.id;
        q.Ship_To_Account__c=enduser.id;
        q.Ship_To_Contact__c = c.id;
        q.End_User_Account__c = enduser.id;
        q.End_User_Contact__c = c.id;
        q.SBQQ__Primary__c = true;
        insert q;
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.id;
        ql.SBQQ__Product__c = prdA.id;
        ql.SBQQ__Quantity__c = 10;
        insert ql;
        
        product_sales_credit__c sc = new product_sales_credit__c();
        sc.Quote__c = q.id;
        sc.Quote_Line__c = ql.id;
        sc.ACV_Type__c = 'New';
        sc.Sales_Credit_Team__c = 'Core';
        sc.Sales_Credit_Split__c = 100;
        sc.Sales_Credit_User__c = userinfo.getuserid();
        insert sc;
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = pe1.id;
        oli.OpportunityId = o.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;
        insert oli;     
        
        o.sbqq__primaryquote__c = q.id;
        update o;
        
    }
    
    private static testmethod void test_batchJob()
    {
        test.starttest();
        
        Opportunity o = [SELECT Id, closedate, createddate, number_of_lineitems__c, sbqq__primaryquote__c, sbqq__primaryquote__r.sbqq__primary__c, lock_assignment__c,
                         (select id from Opportunity_Forecast_Groups__r)
                         from opportunity limit 1];
        system.debug('TEST **********************************');
		system.debug('num of lines: ' + o.number_of_lineitems__c);
		system.debug('forecast grps:' + o.opportunity_forecast_groups__r);
        system.debug('primary quote:' + o.sbqq__primaryquote__c);
        system.debug('primary flag: ' + o.SBQQ__PrimaryQuote__r.sbqq__primary__c);
        system.debug('lock assign:  ' + o.Lock_Assignment__c);
        system.debug('close date:   ' + o.closedate);
        system.debug('TEST **********************************');
        
        system.debug([select id from product_sales_credit__c where quote__c = :o.sbqq__primaryquote__c]);
        
		delete [select id from opportunity_forecast_group__c where opportunity__r.account.name = 'end user account'];
        
        RefreshForecastGroups_Batch.createBatch();
        
        Test.stopTest();
     
    }
    
    private static testmethod void test_batchJob2()
    {
        test.starttest();
        
        Opportunity o = [SELECT Id, closedate, createddate, number_of_lineitems__c, sbqq__primaryquote__c, sbqq__primaryquote__r.sbqq__primary__c, lock_assignment__c,
                         (select id from Opportunity_Forecast_Groups__r)
                         from opportunity limit 1];
        system.debug('TEST **********************************');
		system.debug('num of lines: ' + o.number_of_lineitems__c);
		system.debug('forecast grps:' + o.opportunity_forecast_groups__r);
        system.debug('primary quote:' + o.sbqq__primaryquote__c);
        system.debug('primary flag: ' + o.SBQQ__PrimaryQuote__r.sbqq__primary__c);
        system.debug('lock assign:  ' + o.Lock_Assignment__c);
        system.debug('close date:   ' + o.closedate);
        system.debug('TEST **********************************');
        
        system.debug([select id from product_sales_credit__c where quote__c = :o.sbqq__primaryquote__c]);
        
        RefreshForecastGroups_Batch.createBatch_forOpptyIds(new set<id>{o.id});
        
        Test.stopTest();
     
    }    
    
    private static testmethod void test_schedule()
    {
        test.starttest();
        
        RefreshForecastGroups_Scheduler rb = new RefreshForecastGroups_Scheduler();
        SchedulableContext c;
        rb.execute(c);
        
        Test.stopTest();
     
    }    
    
    private static testmethod void test_errors()
    {
        test.starttest();
        
        try {
            RefreshForecastGroups_Batch.createBatch();
        } catch (Exception ex)
        {
            
        }
        Test.stopTest();
    }    
    
}
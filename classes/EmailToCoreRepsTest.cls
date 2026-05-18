@isTest 
public class EmailToCoreRepsTest {

    private static id quoteLineId = null;
    private static id quoteId = null;
    
    @testSetup static void setup() {
    
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;
        
                
        Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert enduser;
        
        Contact con = new Contact(FirstName = 'test', LastName = 'test', AccountId = enduser.Id);
        insert con;

        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = new Account(Name = 'reseller account', Type = 'Partner', RecordTypeId = rtPartner, Partner_Level__c = 'Platinum +');
        insert partner;
        
        Account disti = new Account(Name = 'disti account', Type = 'Distributor', RecordTypeId = rtPartner);
        insert disti;
        
        Contact cont = new Contact(FirstName = 'test',LastName='test',Phone='9999999999',Account=disti, Email='test@test.com');
        insert cont;
        
        Trigger_Switch__c  bUtil1 = new Trigger_Switch__c (Name='OpportunityHandler ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil2 = new Trigger_Switch__c (Name='TaskBeforeSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil3 = new Trigger_Switch__c (Name='TaskAfterSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil4 = new Trigger_Switch__c (Name='Activity_Territory_Assignment ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil5 = new Trigger_Switch__c(Name='Product Sales Credit',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil6 = new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil7 = new Trigger_Switch__c (Name='OpptyPartner',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil8 = new Trigger_Switch__c (Name='Contact_Role_Validation',Trigger_Function__c  =false);
        insert new List<Trigger_Switch__c>{bUtil1,bUtil2,bUtil3,bUtil4,bUtil5,bUtil6, bUtil7, bUtil8};
        
        Opportunity o=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=enduser.id, rvpe__IsDealRegistration__c = false);
        insert o;
        
		Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';
        insert pg;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management';
        ph.Solution_Area__c = 'Database Management'; 
        ph.Level2__c = 'Toad Oracle';
        ph.Level3__c = 'Toad for Oracle';
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        insert ph;
        
        //License, Maintenance, Professional Services, Subscription
        Product2 prdA = new Product2(Name = 'TestProduct', ProductCode = 'HOMESRCH', IsActive = true, Product_Class__c = 'A', Product_Hierarchy__c = ph.id );
        insert prdA;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.SBQQ__opportunity2__c = o.id;
        q.SBQQ__Account__c = enduser.id;
        q.SBQQ__PrimaryContact__c=cont.Id;
        q.SBQQ__partner__c = partner.id;
        q.SBQQ__Distributor__c = disti.id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c=true;
        q.Bill_To_Account__c=enduser.id;
        q.Ship_To_Account__c=enduser.id;
        q.Bill_To_Contact__c = con.id;
        q.Ship_To_Contact__c = con.id;
        q.End_User_Account__c = enduser.id;
        q.End_User_Contact__c = con.id;

        insert q;
        
        system.debug('-GK-Quotes : '+q);	//GK
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.id;
        ql.SBQQ__Product__c = prdA.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;
        
    }    
 
    private static testmethod void test_add()
    {
        SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        quoteId = quote.Id;
        SBQQ__QuoteLine__c ql = [SELECT Id FROM SBQQ__QuoteLine__c LIMIT 1];
        quoteLineId = ql.Id;
        
        System.debug('*** ldw quote id ' + quoteId);
        System.debug('*** ldw quote line id ' + quoteLineId);
        
        Test.startTest();

        List<User> users = [select id, full_name__c from user where profile.name = 'Quest Sales Rep' and isactive = true limit 5];
        System.assert(users.size() == 5, 'We didnt get 5 sales reps');
    
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.AddProductSalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteLineId);        
     	AddProductSalesCreditsController cont = new AddProductSalesCreditsController();   
        
		cont.doAdd();
        system.assert(cont.objectlist != null && cont.objectlist.size() == 2, 'object list doesnt have 2 rows');
            
        cont.objectlist[1].obj.Sales_Credit_User__c = users[0].id;
        cont.objectlist[1].obj.Sales_Credit_Team__c = 'Core';	//GK
        cont.objectlist[1].obj.Sales_Credit_Split__c = 100.0;
        cont.objectlist[1].obj.Rep_Type__C = 'Account Manager';
        
        cont.doSave();

		//Check for errors        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        System.debug('*** ldw page messages = ' + msgs);
        
        //Requery for the sales credits and verify save
        List<Product_Sales_Credit__c> credits = [Select Quote__c, Quote_Line__c, Sales_Credit_User__c, Sales_Credit_Team__c, Sales_Credit_Split__c, Rep_Type__c 
            									From Product_Sales_Credit__c
                                                where quote_line__c = :quotelineId];
        System.debug('-GK- credits: '+credits);	//GK
     
        
        
        
        SBQQ__Quote__c qtetoupdate = [SELECT SBQQ__Status__c FROM SBQQ__Quote__c WHERE Id =: quoteId LIMIT 1];
		qtetoupdate.ApprovalStatus__c = 'Approved';
        qtetoupdate.SBQQ__Status__c = '5 - Pending Order Creation';
        
        update qtetoupdate;
 
        
        System.debug('-GK-updated quote: '+ qtetoupdate);
        List<Id> qId = new List<Id>();
        qId.add(quoteId);
        CustomerEmailToCoreReps.getCoreRepEmailIDs(qId);
  
        Test.stopTest();
    }    

    private static testmethod void test_orderCreation()
    {
        SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        quoteId = quote.Id;
        SBQQ__QuoteLine__c ql = [SELECT Id FROM SBQQ__QuoteLine__c LIMIT 1];
        quoteLineId = ql.Id;
            
        Test.startTest();
        
        System.debug('EmailToCoreReps.test_orderCreation :: quoteId = ' + quoteId);
        System.debug('EmailToCoreReps.test_orderCreation :: quoteLineId = ' + quoteLineId);
    
        List<User> users = [select id, full_name__c from user where profile.name = 'Quest Sales Rep' and isactive = true limit 5];
        system.assert(users.size() == 5, 'We didnt get 5 sales reps');
    
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.AddProductSalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteLineId);        
     	AddProductSalesCreditsController cont = new AddProductSalesCreditsController();   
        
		cont.doAdd();
        System.assert(cont.objectlist != null && cont.objectlist.size() == 2, 'object list doesnt have 2 rows');
            
        cont.objectlist[1].obj.Sales_Credit_User__c = users[0].id;
        cont.objectlist[1].obj.Sales_Credit_Team__c = 'Core';	//GK
        cont.objectlist[1].obj.Sales_Credit_Split__c = 100.0;
        cont.objectlist[1].obj.Rep_Type__C = 'Account Manager';
        
        cont.doSave();

		//Check for errors        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        System.debug('*** ldw page messages = ' + msgs);
   
        //Requery for the sales credits and verify save
        List<Product_Sales_Credit__c> credits = [Select Quote__c, Quote_Line__c, Sales_Credit_User__c, Sales_Credit_Team__c, Sales_Credit_Split__c, Rep_Type__c 
            									From Product_Sales_Credit__c
                                                where quote_line__c = :quotelineId];
        System.debug('-GK- credits: '+credits);	//GK
     
        
        
        SBQQ__Quote__c qtetoupdate;
        qtetoupdate = [SELECT SBQQ__Status__c FROM SBQQ__Quote__c WHERE Id =: quoteId LIMIT 1];
		qtetoupdate.ApprovalStatus__c = 'Approved';
        qtetoupdate.SBQQ__Status__c = '5 - Pending Order Creation';
        
        update qtetoupdate;
        qtetoupdate.SBQQ__Ordered__c=true;
        update qtetoupdate;
        
        system.debug('-GK-updated quote: '+ qtetoupdate);
        List<Id> qId = new List<Id>();
        qId.add(quoteId);
        
        EmailToCoreReps.getCoreRepEmailIDs(qId);
        test.stopTest();
    }    
}
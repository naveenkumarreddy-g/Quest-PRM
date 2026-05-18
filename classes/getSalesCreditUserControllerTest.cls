@isTest public class getSalesCreditUserControllerTest {
        
    private static id quoteLineId = null;
    private static id quoteId = null;


    @testSetup static void setup() {

        Trigger_Switch__c  bUtil1 = new Trigger_Switch__c (Name='OpportunityHandler ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil2 = new Trigger_Switch__c (Name='TaskBeforeSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil3 = new Trigger_Switch__c (Name='TaskAfterSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil4 = new Trigger_Switch__c (Name='Activity_Territory_Assignment ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil5 = new Trigger_Switch__c(Name='Product Sales Credit',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil6 = new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil7 = new Trigger_Switch__c (Name='OpptyPartner',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil8 = new Trigger_Switch__c (Name='Contact_Role_Validation',Trigger_Function__c  =false);
        
        insert new List<Trigger_Switch__c>{bUtil1,bUtil2,bUtil3,bUtil4,bUtil5,bUtil6, bUtil7, bUtil8};

        Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;
        
        Account a =new Account(Name='TestAccount',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id);
        insert a;

        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  

        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id);
        insert opp;


        Pricebook2 pb = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert pb;
            
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            Quote_Name__c = 'TestQuote123Test',
            Siebel_Row_Id__c='VatTest',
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
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'TOAD DATA HUB';
        pg.name__c = 'TOAD DATA HUB';
        insert pg;

        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.Business_Unit__c = 'Information Management';
        ph.Solution_Area__c = 'Database Management';
        ph.Level2__c = 'Toad Data Point';
        ph.Level3__c = 'Toad for Data Analysts';
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        insert ph;

        Product2 product = new Product2(name='AAA-BBB-PB',family='LICENSE/MAINTENANCE', SBQQ__SubscriptionTerm__c = 12, Product_Class__c = 'A', Product_Hierarchy__c = ph.id);
        insert product;

        SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c (SBQQ__Quote__c=q.Id,SBQQ__Product__c=product.Id, SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, SBQQ__Quantity__c=1);
        insert line;
    }

    private static testmethod void test_getSC() {

        SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        quoteId = quote.Id;
        SBQQ__QuoteLine__c ql = [SELECT Id FROM SBQQ__QuoteLine__c LIMIT 1];
        quoteLineId = ql.Id;


        getSalesCreditUserController gsc = new getSalesCreditUserController();
        Test.setCurrentPageReference(new PageReference('Page.AddProductSalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteLineId);  
        AddProductSalesCreditsController cont = new AddProductSalesCreditsController();   
        
        List<User> users = [select id, full_name__c from user where profile.name = 'Quest Sales Rep' and isactive = true limit 5];
        cont.doAdd();
        cont.objectlist[1].obj.Sales_Credit_User__c = users[0].id;
        cont.objectlist[1].obj.Sales_Credit_Team__c = 'Core';   //GK
        cont.objectlist[1].obj.Sales_Credit_Split__c = 100.0;
        cont.objectlist[1].obj.Rep_Type__C = 'Account Manager';
        
        cont.doSave();
        gsc.qLineItemID = quoteLineId;
        Test.startTest();
        system.debug(gsc.getsalesCreditUser());
        system.debug(gsc.getcoreSalesCreditUser());
        system.debug(gsc.getnonCoreSalesCreditUser());
        Test.stopTest();
    }
    
}
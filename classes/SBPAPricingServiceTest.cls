@isTest
public class SBPAPricingServiceTest
{
    public static testMethod void test1()
    {
        //Create Product
      //  Product2 pro = new Product2(Name = 'iPhone X', Family = 'Mobile',Product_Family__c='Foglight Evolve');
      //  Insert pro;
      
        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test', name__c = 'test');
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
        ph.Assignment_Sales_Team__c = pg.Id;
        insert ph;

        Product2 pro = new Product2(
            name='Ipsample',
            ProductCode = 'Billing Base Product '+'USD',
            family='License',
            SBQQ__SubscriptionType__c = 'Renewable',
            SBQQ__SubscriptionPricing__c = 'Fixed Price', 
            SBQQ__SubscriptionTerm__c = 12,
            CurrencyIsoCode = 'USD',//Use always usd
            IsActive = true,
            Start_Date__c = date.newInstance(1900, 1, 1),
            Start_of_Support__c   = date.newInstance(1900, 1, 1),
            End_Date__c = date.newInstance(2199, 1, 1),
            End_of_Support__c = date.newInstance(2199, 1, 1),
            Product_Business_Unit__c = 'Data Protection and Unified Endpoint Management',
            Product_Solution_Area__c = 'Data Protection',
            Product_Family__c = 'Rapid Recovery',
            Product_Interest__c = 'AppAssure',
           
            SBQQ__ChargeType__c = 'One-Time',
            Product_Hierarchy__c = ph.id,
            Tenant_Group__c = 'testgroup'
        );

        insert pro;
         
        Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
        );
          insert standardPricebook;
         Price_Job__c price_jobObj = new Price_Job__c(
            CurrencyIsoCode = 'USD',Effective_Start_Date__c=system.today() ,
            Effective_End_Date__c=Date.valueOf('2099-12-12'),
        	Source_Price_Book__c=standardPricebook.id,Status__c ='IN PROGRESS');
        insert price_jobObj;
        
         Price_Job_Batch__c price_job_batchObj = new Price_Job_Batch__c(
            CurrencyIsoCode = 'USD',Job_Id__c=price_jobObj.id,
        	Pricebook_Ids__c=standardPricebook.id,Product_Ids__c=pro.id);
        insert price_job_batchObj;
        
       
         
         PricebookEntry pricebookentryObj = new PricebookEntry(
             UnitPrice = 2995,Pricebook2Id=Test.getStandardPricebookId(),
         		Product2Id=pro.id,IsActive=TRUE,CurrencyIsoCode='USD',
         		Effective_From__c=system.today(),Effective_To__c=system.today().addmonths(1));
         insert pricebookentryObj;
        
         Pricebook_Entry_Stage__c pricebook_entry_stageObj = new Pricebook_Entry_Stage__c(
            CurrencyIsoCode = 'USD',
            Action__c = 'Create',
            Effective_Start_Date__c = Date.valueOf('2020-12-01'),
            Is_Uploaded__c = true,
            Price_Book__c = standardPricebook.id,
            Price_Job__c = price_jobObj.id,
            Pricebook_Entry__c = pricebookentryObj.id,
            Product__c = pro.id,
            Status__c = 'Staged',
            price__c = 7337);
        insert pricebook_entry_stageObj;
          Price_Exclusion_Rule__c obPER = new Price_Exclusion_Rule__c();
        obPER.IsActive__c = true;
        obPER.Custom_Rule__c = 'ALL INTL UPLIFT';
        obPER.Product_Attribute__c = 'Product Family';
        obPER.Value__c = 'Toad Oracle';
        obPER.custom_rule_value__c = 'Yes';
        obPER.effective_start_date__c=system.today().adddays(-10);
        obPER.effective_end_date__c=system.today().adddays(10);
        insert obPER;
        
        Price_Exclusion_Entry__c obPEE = new Price_Exclusion_Entry__c();
        obPEE.Price_List__c = standardPricebook.id;
        obPEE.Price_Exclusion_Rule__c = obPER.Id;
        insert obPEE;
        
        SBPAPricingService.getPriceInfo(String.valueOf(standardPricebook.Id),String.valueOf(standardPricebook.Id),String.valueOf(pro.Id),String.valueOf(System.today()));
    }
    
     public static testMethod void test2()
    {
        //Create Product
      //  Product2 pro = new Product2(Name = 'iPhone X', Family = 'Mobile',Product_Family__c='Foglight Evolve');
      //  Insert pro;
      
        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test', name__c = 'test');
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
        ph.Assignment_Sales_Team__c = pg.Id;
        insert ph;

        Product2 pro = new Product2(
            name='Ipsample',
            ProductCode = 'Billing Base Product '+'USD',
            family='License',
            SBQQ__SubscriptionType__c = 'Renewable',
            SBQQ__SubscriptionPricing__c = 'Fixed Price', 
            SBQQ__SubscriptionTerm__c = 12,
            CurrencyIsoCode = 'USD',//Use always usd
            IsActive = true,
            Start_Date__c = date.newInstance(1900, 1, 1),
            Start_of_Support__c   = date.newInstance(1900, 1, 1),
            End_Date__c = date.newInstance(2199, 1, 1),
            End_of_Support__c = date.newInstance(2199, 1, 1),
            Product_Business_Unit__c = 'Data Protection and Unified Endpoint Management',
            Product_Solution_Area__c = 'Data Protection',
            Product_Family__c = 'Rapid Recovery',
            Product_Interest__c = 'AppAssure',
           
            SBQQ__ChargeType__c = 'One-Time',
            Product_Hierarchy__c = ph.id,
            Tenant_Group__c = 'testgroup'
        );

        insert pro;
         
        Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
        );
          insert standardPricebook;
         Price_Job__c price_jobObj = new Price_Job__c(
            CurrencyIsoCode = 'USD',Effective_Start_Date__c=system.today() ,
            Effective_End_Date__c=Date.valueOf('2099-12-12'),
        	Source_Price_Book__c=standardPricebook.id,Status__c ='IN PROGRESS');
        insert price_jobObj;
        
         Price_Job_Batch__c price_job_batchObj = new Price_Job_Batch__c(
            CurrencyIsoCode = 'USD',Job_Id__c=price_jobObj.id,
        	Pricebook_Ids__c=standardPricebook.id,Product_Ids__c=pro.id);
        insert price_job_batchObj;
        
       
         
         PricebookEntry pricebookentryObj = new PricebookEntry(
             UnitPrice = 2995,Pricebook2Id=Test.getStandardPricebookId(),
         		Product2Id=pro.id,IsActive=TRUE,CurrencyIsoCode='USD',
         		Effective_From__c=system.today(),Effective_To__c=system.today().addmonths(1));
         insert pricebookentryObj;
        
         Pricebook_Entry_Stage__c pricebook_entry_stageObj = new Pricebook_Entry_Stage__c(
            CurrencyIsoCode = 'USD',
            Action__c = 'Create',
            Effective_Start_Date__c = Date.valueOf('2020-12-01'),
            Is_Uploaded__c = true,
            Price_Book__c = standardPricebook.id,
            Price_Job__c = price_jobObj.id,
            Pricebook_Entry__c = pricebookentryObj.id,
            Product__c = pro.id,
            Status__c = 'Staged',
            price__c = 7337);
        insert pricebook_entry_stageObj;
           Currency_Rate__c obCR = new Currency_Rate__c();
        obCR.IsActive__c = true;
        obCR.Source_Currency_Code__c = 'USD';
        obCR.Source_Price_Book__c = standardPricebook.Id;
        obCR.Target_Price_Book__c = standardPricebook.Id;
        obCR.effective_start_date__c = system.today().adddays(-10);
        obCR.effective_end_date__c = system.today().adddays(10);
        obCR.international_uplift__c = true;
        obCR.target_currency_code__c = 'AUD';
        obCR.Conversion_Rate__c = 1;
        insert obCR;
        
        Currency_Rate_Entry__c obCRE = new Currency_Rate_Entry__c();
        obCRE.Currency_Rate__c = obCR.Id;
        obCRE.Price_Book__c = standardPricebook.Id;
        insert obCRE;
        
         Price_Copy_Rule__c price_copy_ruleObj = new Price_Copy_Rule__c(
             CurrencyIsoCode = 'USD',
             Discount_Operator__c = '*',
             Discount_Type__c = 'Percentage',
             Discount_Uplift__c = 120,
             Effective_End_Date__c = system.today().adddays(10) ,
             Effective_Start_Date__c =  system.today().adddays(-10),
             Product_Attribute__c = 'All Intl Uplift',
             Rank__c = 1,
             IsActive__c = true,value__c='PRODUCT GROUP',custom_rule__c='ISBPAPricingService',
             Product_Attribute_Condition__c = 'AND');
         insert price_copy_ruleObj;
         
         Price_Copy_Entry__c price_copy_entryObj = new Price_Copy_Entry__c(
             CurrencyIsoCode = 'USD',Price_Copy_Rule__c=price_copy_ruleObj.id,
             Price_List__c =standardPricebook.id);
         insert price_copy_entryObj;
        
        SBPAPricingService.getPriceInfo(String.valueOf(standardPricebook.Id),String.valueOf(standardPricebook.Id),String.valueOf(pro.Id),String.valueOf(System.today()));
    	decimal rentrate1 = SBPAPricingService.getFinalResultAfterMathOperation(10,'Percentage','*',10);
        decimal rentrate2 = SBPAPricingService.getFinalResultAfterMathOperation(10,'Percentage','+',10);
        decimal rentrate3 = SBPAPricingService.getFinalResultAfterMathOperation(10,'Percentage','-',10);
        decimal rentrate4 = SBPAPricingService.getFinalResultAfterMathOperation(10,'Percentage','/',10);
        decimal rentrate5 = SBPAPricingService.getFinalResultAfterMathOperation(10,'Fixed','*',10);
        decimal rentrate6 = SBPAPricingService.getFinalResultAfterMathOperation(10,'Fixed','+',10);
        decimal rentrate7 = SBPAPricingService.getFinalResultAfterMathOperation(10,'Fixed','-',10);
        decimal rentrate8 = SBPAPricingService.getFinalResultAfterMathOperation(10,'Fixed','/',10);
    }
}
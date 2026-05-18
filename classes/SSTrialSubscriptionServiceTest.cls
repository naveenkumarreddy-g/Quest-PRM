@istest
public class SSTrialSubscriptionServiceTest {
	////
    
      @testSetup static void setup() {
        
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
            new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c(Name='Subscription', Trigger_Function__c=false),
                 new Trigger_Switch__c (Name = 'Asset ', Trigger_Function__c = false)
        };
        insert triggerSwitch;
          
          List<Maintenance_Mode__c> maintenance = new List<Maintenance_Mode__c>{new Maintenance_Mode__c(Profiles__c=UserInfo.getProfileId(),name=UserInfo.getProfileId())};
              insert maintenance;
        executionflowutility.doNotFireQuoteTrigger=true;
        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
        insert pricebook;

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
        ph.Assignment_Sales_Team__c=pg.id;
        insert ph;
         
          blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'test blng rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = true;
        insert billingRule;
         
          blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c();
        revenueRecognitionRule.Name = 'someName';
        revenueRecognitionRule.blng__CreateRevenueSchedule__c = 'No';
        insert revenueRecognitionRule;
         
          blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;

        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = billingRule.Id,blng__RevenueRecognitionRule__c = revenueRecognitionRule.id,blng__TaxRule__c = taxRule.Id,Tenant_Group__c = 'testgroup',StockKeepingUnit='OGM-QOD-SAAS-TRIAL',
                                       ProductCode='OGM-QOD-SAAS-TRIAL',Eval_Product_Code__c='OGM-QOD-SAAS-TRIAL',Eval_Max_Duration__c=700, Eval_Max_Quantity__c=200, Is_Trial_SKU__c=true);
        insert product;
        
         Product2 productKS = new Product2(name='AAA-BBB-KS',Include_on_Price_List__c = true,IsActive = true,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                           blng__BillingRule__c = billingRule.Id,blng__RevenueRecognitionRule__c = revenueRecognitionRule.id,blng__TaxRule__c = taxRule.Id,Tenant_Group__c = 'testgroup', Is_Trial_SKU__c=true);
        insert productKS;
         
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1; 

        //GK Start
        
         Country__c countryObj = new Country__c(
             Name = 'United States',
             CurrencyIsoCode = 'USD',
             Active__c = true,
             Country_Code__c = 'US',
             Order_By__c = 1,
             Siebel_Row_Id__c = '1+66+228',
             Global_Geographic_Region__c = 'NAM',
             Country_Calling_Code__c = '+1',
             ISO2__c = 'US',
             ISO3__c = 'USA',
             Sales_Region_LVL1__c = 'NAM',
             Sales_Region_LVL2__c = 'US',
             Default_User_Organization__c = '84 - United States');
         insert countryObj;
         
         State__c stateObj = new State__c(
             Name = 'Washington',
             CurrencyIsoCode = 'USD',
             Order_By__c = 49,
             Siebel_Row_Id__c = '0-2883',
             VAL__c = 'WA',
             Country__c=countryObj.id,
             Global_Geographic_Sub_Region__c = 'US_COMMERCIAL');
         insert stateObj;
         
       
          
        Account acc = new Account(Country__c =countryObj.id,Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        con.email='test@quest.com';
        insert con;

          Location__c locationObj = new Location__c(
             Name = '2401 Utah Ave S, SEATTLE, Washington, 98134, United States',
             CurrencyIsoCode = 'USD',
             Account__c = acc.id,
             City__c = 'SEATTLE',
             Country__c = countryObj.id,
             Integration_Id__c = 'Loc-3828078$Act-52541$84',
             Location_Name__c = 'STARBUCKS COFFEE CO',
             Read_Only__c = true,
             State_Province__c = stateObj.id,
             Street__c = '2401 Utah Ave S',
             Zip_Postal_Code__c = '98134');
         insert locationObj;
          
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = false;

        insert opp;

        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            Quote_Name__c = 'TestOrderQuote',
            Siebel_Row_Id__c='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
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
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id,
            Business_Unit__c='One Identity'
        );
        insert q;
         
         SBQQ__ProductFeature__c pf1 = new  SBQQ__ProductFeature__c(Name='Prepaid Maintenance - AAA-BBB-PS',SBQQ__Number__c=1,SBQQ__ConfiguredSKU__c=productKS.id,SBQQ__OptionSelectionMethod__c='Click');
        insert pf1; 
        
        sbqq__ProductOption__c opKS = new sbqq__ProductOption__c(sbqq__configuredSKU__c = product.ID, sbqq__optionalSKU__c = productKS.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1,SBQQ__Type__c='Related Product');
        insert opKS; 
         SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = product.id;
        ql.SBQQ__Quantity__c = 1;
         ql.SBQQ__ProductOption__c=opKS.id;
        // ql.Quote_Line_Type__c = 'Perpetual License/Maint.';
        insert ql;
         
        
         
         
          Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = acc.id,
            Pricebook2Id = pricebook.id,
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.id,
            blng__BillingDayOfMonth__c = '10',
              type__c='License',
              ShipToLegalEntity__c='84 - United States',
              OracleOrderType__c='US - Standard Order',
              Bill_To_Location__c =locationObj.id,
              Bill_To_Contact__c=con.id
        );
         
         insert order;
         
         blng__Invoice__c invoice = new blng__Invoice__c(
            blng__Account__c = acc.id,
            blng__Order__c = order.id,
            blng__InvoiceStatus__c = 'Posted',
            blng__InvoiceDate__c = Date.today(),
            blng__DueDate__c = date.today(),
            blng__TaxStatus__c = 'Posted'
        );
        insert invoice;
        
        ccrz__E_ContactAddr__c ccrz_e_contactaddrObj = new ccrz__E_ContactAddr__c(
            CurrencyIsoCode = 'USD',
            ccrz__AddressFirstline__c = '9156',
            ccrz__AddressSecondline__c = 'Fulton Ave',
            ccrz__City__c = 'Bridgewater',
            ccrz__CompanyName__c = 'OXY Ltd',
            ccrz__CountryISOCode__c = 'US',
            ccrz__Country__c = 'United States',
            ccrz__FirstName__c = 'Jim',
            ccrz__LastName__c = 'Anderson',
            ccrz__PostalCode__c = '08807',
            ccrz__StateISOCode__c = 'NJ');
        insert ccrz_e_contactaddrObj;
        
        
        ccrz__E_Cart__c ccrz_e_cartObj = new ccrz__E_Cart__c(
            CurrencyIsoCode = 'USD',
            ccrz__Account__c = acc.id,
            ccrz__BillTo__c = ccrz_e_contactaddrObj.id,
            ccrz__BuyerEmail__c = 'jimandersonqa@yopmail.com',
            ccrz__BuyerFirstName__c = 'Jim',
            ccrz__BuyerLastName__c = 'Anderson',
            ccrz__BuyerPhone__c = '9821057804',
            ccrz__CartStatus__c = 'Closed',
            ccrz__CartType__c = 'Cart',
            ccrz__Contact__c = con.id,
            ccrz__CurrencyISOCode__c = 'USD',
            ccrz__EncryptedId__c = '27919fd4-076a-4ad0-a73d-15820ecbabcf',
            ccrz__Name__c = 'New Cart',
            ccrz__RepricedDate__c = date.newInstance(2020, 05, 07),
            ccrz__ShipTo__c = ccrz_e_contactaddrObj.id,
            ccrz__Storefront__c = 'DefaultStore',
            ccrz__ValidationStatus__c = 'CartAuthUserValidated',Opportunity__c= opp.Id);
        insert ccrz_e_cartObj;
         
         q.CC_Cart__c = ccrz_e_cartObj.id;
         update q;
        
        ccrz__E_Product__c ccrz_e_productObj = new ccrz__E_Product__c(
            Name = 'ON DEMAND GROUP MANAGEMENT SAAS FREE TRIAL', 
            CurrencyIsoCode = 'USD',
            ccrz__EndDate__c = date.newInstance(2099, 12, 31) ,
            ccrz__InventoryType__c = 'STANDARD',
            ccrz__LeadTime__c = 1,
            ccrz__LongDescRT__c = 'IT organizations across the world have a dirty little secret – their environments are a mess. The culprit? Active Directory’s exponential growth and years of unmanaged groups. Group management challenges, while significant, is not a new problem – and only increasing an alarming rate with the adoption of Office 365 and Microsoft Teams. The lack of visibility and manageability of groups across an environment – especially a hybrid one - can lead to group sprawl and authorization creep, leaving organizations vulnerable to serious security and compliance risk.<br><br>Enter On Demand Group Management, a simple SaaS solution to control the chaos of managing Azure AD, Office 365 and hybrid AD groups. Mitigate security and compliance risks with robust group creation policies while easily enforcing rules as groups are created. Ensure that on-premises and cloud groups conform to standard naming conventions, have clear ownership with an established purpose and empower users to safely create and manage groups while reducing the reliance on IT.<br><br><b>Key Benefits</b><br><b>Single console visibility: </b>Increase visibility by managing groups via a single console <br><b>Eliminate group chaos: </b>Keep order in your environment with rules for group creation, naming, attestation, expiration, etc. <br><b>Reduce IT workload: </b>Confidently offload administrator workloads to end users using a self-service UI<br><b>Self-service UI: </b>Empower users to create and manage their own groups within a pre-selected framework <br><b>Automated Attestation: </b>Continually validate group membership through automated attestation <br><b>Hybrid Group Management: </b>Discover the creation and modification of all types of groups including cloud only groups, on-premises groups or both.',
            ccrz__ProductIndexStatus__c = 'Current',
            ccrz__ProductStatus__c = 'Released',
            ccrz__ProductType__c = 'Product',
            ccrz__Quantityperunit__c = 1,
            ccrz__SKU__c = 'OGM-QOD-SAAS-TRIAL',
            ccrz__ShortDescRT__c = 'Regain peace of mind and control of Azure AD and Office 365 groups',
            ccrz__StartDate__c = date.newInstance(2099, 05, 07),
            ccrz__Storefront__c = 'DefaultStore',
            ccrz__UnitOfMeasure__c = 'Each',
            Source_Product__c = product.id);
        insert ccrz_e_productObj;
        
        ccrz__E_SubProdTerm__c ccrz_e_subprodtermObj = new ccrz__E_SubProdTerm__c(
            Name = '30 Day Free Trial',
            CurrencyIsoCode = 'USD',
            ccrz__CCProduct__c = ccrz_e_productObj.id,
            ccrz__CartDisplayNameRT__c = '30 Day Free Trial',
            ccrz__DisplayNameRT__c = '30 Day Free Trial',
            ccrz__EffectiveEnd__c = system.today().addyears(5),
            ccrz__EffectiveStart__c = system.today(),
            ccrz__EmailDisplayNameRT__c = '30 Day Free Trial',
            ccrz__Enabled__c = true,
            ccrz__InstallmentCount__c = 1,
            ccrz__InstallmentFrequencyUOM__c = 'Monthly',
            ccrz__InstallmentFrequency__c = 1,
            ccrz__OrderDisplayNameRT__c = '30 Day Free Trial',
            ccrz__ProductDetailDisplayNameRT__c = '30 Day Free Trial',
            ccrz__ProductListDisplayNameRT__c = '30 Day Free Trial',
            ccrz__Sequence__c = 100,
            ccrz__Storefront__c = 'DefaultStore',
            ccrz__SubProdTermId__c = '226',
            Trial__c = false);
        insert ccrz_e_subprodtermObj;
        
        ccrz__E_CartItem__c ccrz_e_cartitemObj = new ccrz__E_CartItem__c(
            CurrencyIsoCode = 'USD',
            ccrz__Cart__c  = ccrz_e_cartObj.id,
            ccrz__ItemStatus__c = 'Available',
            ccrz__OriginalQuantity__c = 1,
            ccrz__PricingType__c = 'auto',
            ccrz__ProductType__c = 'Product',
            ccrz__Product__c = ccrz_e_productObj.id,
            ccrz__Quantity__c = 1,
            ccrz__RequestDate__c = date.newInstance(2020, 05, 07),
            ccrz__StoreID__c = 'DefaultStore',
            ccrz__SubProdTerm__c = ccrz_e_subprodtermObj.id ,
            ccrz__UnitOfMeasure__c = 'Each',
            ccrz__cartItemType__c = 'Major',ccrz__Price__c=500);
        insert ccrz_e_cartitemObj;
        
        ccrz__E_Order__c ccrz_e_orderObj = new ccrz__E_Order__c(
            CurrencyIsoCode = 'USD',
            ccrz__Account__c = acc.id,
            ccrz__BillTo__c = ccrz_e_contactaddrObj.id,
            ccrz__BuyerEmail__c = 'jimandersonqa@yopmail.com',
            ccrz__BuyerFirstName__c = 'Jim',
            ccrz__BuyerLastName__c = 'Anderson',
            ccrz__BuyerPhone__c = '9821057804',
            ccrz__Contact__c = con.id,
            ccrz__CurrencyISOCode__c = 'USD',
            ccrz__EncryptedId__c = 'dd9db3c3-e75b-4659-9b70-da43a4ed968d',
            ccrz__Name__c = 'New Cart',
            ccrz__OrderDate__c = date.newInstance(2020, 05, 07),
            ccrz__OrderNumber__c = 1000000,
            ccrz__OrderStatus__c = 'Order Submitted',
            ccrz__OriginatedCart__c = ccrz_e_cartObj.id,
            ccrz__ShipTo__c = ccrz_e_contactaddrObj.id,
            ccrz__Storefront__c = 'DefaultStore');
        insert ccrz_e_orderObj;
          
          
           Eval_Request__c eval_requestObj = new Eval_Request__c(
            CurrencyIsoCode = 'USD',
            Account__c = acc.id,
            Address__c = '990 Drummond Street 1600330897',
            Approval_Status__c = 'Approved',
            City__c = 'Fremont',
            Country__c = 'United States',
            Eval_Status__c = 'In Eval',
            Eval_Term__c = '30',
            Requested_Ship_Date__c = system.today().adddays(-2),
            Ship_To_Contact__c = con.id,
            Ship_To_Email__c = 'johndoe1600330897@quest.com',
            Ship_To_Phone__c = '8527098661',
            Start_Date__c = system.today(),Expiration_Date__c=system.today().adddays(-2),
            State__c = 'CA',
            Zip_Code__c = '07102');
        insert eval_requestObj;
        
         Eval_Product__c eval_productObj = new Eval_Product__c(
            CurrencyIsoCode = 'USD',
            Golden_Config__c = 'No',
            Product_Category__c = 'Software',Eval_Request__c=eval_requestObj.id,Product_Code__c = ccrz_e_productObj.ccrz__SKU__c,
            Quantity__c = 2);
        insert eval_productObj;
          
          ccrz__E_Subscription__c ccrz_e_subscriptionObj = new ccrz__E_Subscription__c(
            CurrencyIsoCode = 'USD',
            ccrz__CurrencyISOCode__c = 'USD',
            ccrz__InstallmentCountRemaining__c = 1,
            ccrz__InstallmentLastDate__c = Date.newInstance(2020, 06, 07),
            ccrz__InstallmentNextDate__c = Date.newInstance(2020, 06, 07),
            ccrz__InstallmentStatus__c = 'Active',
            ccrz__OrderStatus__c = 'Active',
            ccrz__Quantity__c = 1,
            ccrz__SPTInstallmentCount__c = 1,
            ccrz__SPTInstallmentFrequencyUOM__c = 'Monthly',
            ccrz__SPTInstallmentFrequency__c = 1,
            ccrz__SPT__c = ccrz_e_subprodtermObj.id,
            ccrz__CCOrder__c = ccrz_e_orderObj.Id,
            ccrz__Sequence__c = 100,
            ccrz__Storefront__c = 'DefaultStore',
            ccrz__SubscriptionStartDate__c = Date.newInstance(2020, 05, 07),
            ccrz__SubscriptionStatus__c = 'Active',ccrz__SubscriptionProduct__c=ccrz_e_productObj.id,
            Eval_Request__c=eval_requestObj.id);
        insert ccrz_e_subscriptionObj;
          
          
        
        ccrz__E_PriceList__c ccrz_e_pricelistObj = new ccrz__E_PriceList__c(
            Name = 'Gold Account',
            CurrencyIsoCode = 'USD',
            ccrz__CurrencyISOCode__c = 'USD',
            ccrz__CustomerTypeCode__c = 'General',
            ccrz__Desc__c = 'Gold Account',
            ccrz__Enabled__c = true,
            ccrz__EndDate__c = system.today().addyears(15),
            ccrz__PricelistId__c = 'GOLD-ACCOUNT-USD',
            ccrz__StartDate__c = system.today().addyears(-3),
            ccrz__Storefront__c = 'DefaultStore',Price_Book__c =pricebook.id);
        insert ccrz_e_pricelistObj;
        
        ccrz__E_PriceListItem__c ccrz_e_pricelistitemObj = new ccrz__E_PriceListItem__c(
            CurrencyIsoCode = 'USD',
            ccrz__EndDate__c = system.today().addyears(15),ccrz__SubProdTerm__c=ccrz_e_subprodtermObj.id,
            ccrz__RecurringPrice__c = false,ccrz__Product__c=ccrz_e_productObj.id,
            ccrz__StartDate__c = system.today().addyears(-3),ccrz__Pricelist__c =ccrz_e_pricelistObj.id);
        insert ccrz_e_pricelistitemObj;
         Entitlement entitlementObj = new Entitlement(
             Name = 'Entitlement-CPQ-BAE-BAL-CK-247-2020-06-18 14:45:17',
             CurrencyIsoCode = 'EUR',
             AccountId = acc.id,
             Type = 'Phone Support',
             StartDate = system.today(),
             EndDate = system.today().addyears(1),
             Product__c = product.id,
             Sales_Order__c = order.id,
             Business_Unit__c = 'Identity and Security Management',
             Contract_Action__c = 'New',
             Entitlement_Group_Id__c = 'ef37a392-78e0-0639-2fa3-8987a3284d0a',
             Event_Type__c = 'NEW',
             Fulfillment_Status__c = 'Pending',
             Opportunity__c = opp.id,
             Quantity__c = 44,
             Serial_Number__c = '954451900126676205',
             Support_Level__c = 'Business Critical',
             Tenant_ID__c = '45ca3e6d-472e-b4fe-b9fe-a5e969871e38',
             Transaction_Source__c = 'CPQ',
             Version_Number__c = 1,
             Quote__c = q.id,
             Entitlement_Id__c = '4db9fdc8-47fa-ab88-78e0-fc1eb4493b38',
             Entitlement_Type__c = 'Primary',
             Quote_Line__c = ql.id,
             Quote_Type__c = 'Quote',
          Is_Trial__c=true);
         insert entitlementObj;
         
         OrderItem oi = new OrderItem(
            OrderId           = order.id,
            Quantity          = 1,
            Product2Id        = product.Id,
            PricebookEntryId = pE1.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__Activated__c = true,
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRule.Id,
            UnitPrice = pE1.UnitPrice,
            blng__BillableUnitPrice__c = pE1.UnitPrice,
            ServiceDate = Date.today(),
            SBQQ__Status__c = 'Activated'
        );
        insert oi;
         
          Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
         contract.SBQQ__Opportunity__c =opp.id;
         contract.SBQQ__Quote__c =q.id;
         contract.SBQQ__Order__c =order.id;
         
            insert contract;
         
           SBQQ__Subscription__c sbqq_subscriptionObj = new SBQQ__Subscription__c(
             CurrencyIsoCode = 'USD',
             SBQQ__Account__c = acc.id,
             SBQQ__Product__c = product.id,
             SBQQ__ProrateMultiplier__c = 1,
             SBQQ__Quantity__c = 2,
             SBQQ__QuoteLine__c = ql.id,
             SBQQ__RenewalQuantity__c = 2, SBQQ__Bundle__c = true,
             SBQQ__Number__c = 1,
             SBQQ__Contract__c = contract.id,
             SBQQ__SubscriptionStartDate__c = system.today(),
             SBQQ__SubscriptionEndDate__c = system.today().addyears(1),
             SBQQ__OrderProduct__c = oi.id,
             SBQQ__PricingMethod__c = 'List',
             SBQQ__ChargeType__c = 'One-Time',
             SBQQ__ProductSubscriptionType__c = 'Renewable',
             SBQQ__SubscriptionType__c = 'Renewable');
         insert sbqq_subscriptionObj;
         ql.SBQQ__UpgradedSubscription__c = sbqq_subscriptionObj.id;
         update ql;
         
           Asset a = new Asset();
            a.AccountId = acc.Id;
            a.Product2Id = product.Id;
            a.Quantity = 2;
            a.Price = 300;
            a.PurchaseDate = Date.today();
            a.Status = 'Purchased';
            a.Description = 'Allocated Spaces';
            a.Name = 'Membership Inclusive Training';
            a.SBQQ__OrderProduct__c = oi.Id;
            a.SBQQ__QuoteLine__c = ql.id;
            insert a; 
         
         insert new campaign(name = 'Invalid Campaign');
    }
    
    @istest
    static void createTrialSubscription()
    {
        contact con =[SELECT id FROM CONTACT lIMIT 1];
        Account acc =[SELECT id FROM ACCOUNT lIMIT 1];
        SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
       
        
        SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 2;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(1);
        
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.apiActivityId ='';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/subscription/trial';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(request));
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            SSTrialSubscriptionService.createTrialSubscription();
        }
        catch(Exception ex){}
        Test.stopTest();
    }
    
    @istest
    static void createTrialSubscriptionMethod()
    {
        test.startTest();
        contact con =[SELECT id,Email,FirstName,LastName,Job_Title__c,Phone,Email_Opt_in__c,Role__c,Culture__c,Siebel_Row_Id__c FROM Contact limit 1];
        SSContactModel contactmod = new SSContactModel(con);
        Account acc =[SELECT id,Name,Country__c,Street__c,City__c,State__r.Name,Country__r.Name,Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account limit 1];
        SSAccountModel accountmod = new SSAccountModel(acc);
        accountmod.accountId = '';
        accountmod.accountName = 'Hello123';
         SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
       
        
        SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 2;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(1);
       
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.contact=contactmod;
        request.account=accountmod;
        request.apiActivityId ='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = JSON.serialize(request),
            Request_URL__c = '/api/v1/subscription/trial',
            Response_Payload__c='{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US"}',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb',
            Response_Object_Ids__c =con.id+':'+acc.id+';'+acc.id+':'+con.id);
        insert ss_api_activityObj;
        
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
        test.stopTest();
    }
    
    @istest
    static void createTrialSubscriptionMethod2()
    {
        test.startTest();
        contact con =[SELECT id,Email,FirstName,LastName,Job_Title__c,Phone,Email_Opt_in__c,Role__c,Culture__c,Siebel_Row_Id__c FROM Contact limit 1];
        SSContactModel contactmod = new SSContactModel(con);
        Account acc =[SELECT id,Name,Country__c,Street__c,City__c,State__r.Name,Country__r.Name,Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account limit 1];
        SSAccountModel accountmod = new SSAccountModel(acc);
         SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
       
        
        SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 2;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(1);
        ssmodel.productId ='asdedsd45gfd';
        ssmodel.quantity =1;
        
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.contact=contactmod;
        request.account=accountmod;
        request.apiActivityId ='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = JSON.serialize(request),
            Request_URL__c = '/api/v1/subscription/trial',
            Response_Payload__c='{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US"}',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb',
            Response_Object_Ids__c =con.id+':'+acc.id+';'+acc.id+':'+con.id);
        insert ss_api_activityObj;
        
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
        SSAccountModel accModel = new SSAccountModel();
        Account accountLocal = [SELECT Id, Street__c, City__c, State_Text__c, Country__r.Name, Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account LIMIT 1];
        accModel.accountId = accountLocal.Id;
        Contact requestContact = [SELECT Id, Email, Phone, Account_Street__c, Account_City__c, Account_Postal__c, Account_State_Provience__c FROM Contact LIMIT 1];
        requestContact.Phone = '8888888888';
        accountLocal.Street__c = 'Test';
        update accountLocal;
        SSTrialSubscriptionService.createEvalRequestForTrialSubs(accModel, requestContact, '', '', DateTime.now(), DateTime.now());
        accountLocal.City__c = 'Sacramento';
        accountLocal.State_Text__c = 'CA';
        accountLocal.Zip_Postal_Code__c = '12345';
        update accountLocal;
        SSTrialSubscriptionService.createEvalRequestForTrialSubs(accModel, requestContact, '', '', DateTime.now(), DateTime.now());
        SSAddressModel add = new SSAddressModel();
        add.streetAddress = 'hello';
        add.city = 'Sacramento';
        add.postalCode = '65656';
        add.stateProvince = 'CA';
        add.country = 'US';
        accModel.address = add;
        SSTrialSubscriptionService.createEvalRequestForTrialSubs(accModel, requestContact, '', '', DateTime.now(), DateTime.now());
        test.stopTest();
    }
    
    @istest
    static void createTrialSubscriptionMethodv3()
    {
        contact con =[SELECT id,Email,FirstName,LastName,Job_Title__c,Phone,Email_Opt_in__c,Role__c,Culture__c,Siebel_Row_Id__c FROM Contact limit 1];
        SSContactModel contactmod = new SSContactModel(con);
        Account acc =[SELECT id,Name,Country__c,Street__c,City__c,State__r.Name,Country__r.Name,Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account limit 1];
        SSAccountModel accountmod = new SSAccountModel(acc);
         SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
        
         SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 2;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(1);
       
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.contact=contactmod;
        request.account=accountmod;
        request.apiActivityId ='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = JSON.serialize(request),
            Request_URL__c = '/api/v1/subscription/trial',
            Response_Payload__c='{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US"}',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb',
            Response_Object_Ids__c =con.id+':'+acc.id+';'+acc.id+':'+con.id);
        insert ss_api_activityObj;

        test.startTest();
        
       
        
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
        test.stopTest();
    }
 @istest
    static void createTrialSubscriptionMethodv4()
    {
        contact con =[SELECT id,Email,FirstName,LastName,Job_Title__c,Phone,Email_Opt_in__c,Role__c,Culture__c,Siebel_Row_Id__c FROM Contact limit 1];
        SSContactModel contactmod = new SSContactModel(con);
        Account acc =[SELECT id,Name,Country__c,Street__c,City__c,State__r.Name,Country__r.Name,Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account limit 1];
        SSAccountModel accountmod = new SSAccountModel(acc);
         SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
         ccrz__E_Product__c prod =[SELECT id FROM ccrz__E_Product__c LIMIT 1];
         SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 2;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(1);
        ssmodel.tenantId ='OGM-QOD-SAAS-TRIAL';
       
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.contact=contactmod;
        request.account=accountmod;
        request.apiActivityId ='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = JSON.serialize(request),
            Request_URL__c = '/api/v1/subscription/trial',
            Response_Payload__c='{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US"}',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb',
            Response_Object_Ids__c =con.id+':'+acc.id+';'+acc.id+':'+con.id);
        insert ss_api_activityObj;

        test.startTest();
        
       
        
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
        test.stopTest();
    }
    
    @istest
    static void createTrialSubscriptionMethod5()
    {
        contact con =[SELECT id,Email,FirstName,LastName,Job_Title__c,Phone,Email_Opt_in__c,Role__c,Culture__c,Siebel_Row_Id__c FROM Contact limit 1];
        SSContactModel contactmod = new SSContactModel(con);
        Account acc =[SELECT id,Name,Country__c,Street__c,City__c,State__r.Name,Country__r.Name,Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account limit 1];
        SSAccountModel accountmod = new SSAccountModel(acc);
         SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
         ccrz__E_Product__c prod =[SELECT id FROM ccrz__E_Product__c LIMIT 1];
         SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 2;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(5);
        ssmodel.tenantId ='OGM-QOD-SAAS-TRIAL';
       
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.contact=contactmod;
        request.account=accountmod;
        request.apiActivityId ='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = JSON.serialize(request),
            Request_URL__c = '/api/v1/subscription/trial',
            Response_Payload__c='{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US"}',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb',
            Response_Object_Ids__c =con.id+':'+acc.id+';'+acc.id+':'+con.id);
        insert ss_api_activityObj;

        test.startTest();
        
       
        
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
        test.stopTest();
    }
    
    
    @istest
    static void createTrialSubscriptionMethod6()
    {
        contact con =[SELECT id,Email,FirstName,LastName,Job_Title__c,Phone,Email_Opt_in__c,Role__c,Culture__c,Siebel_Row_Id__c FROM Contact limit 1];
        SSContactModel contactmod = new SSContactModel(con);
        Account acc =[SELECT id,Name,Country__c,Street__c,City__c,State__r.Name,Country__r.Name,Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account limit 1];
        SSAccountModel accountmod = new SSAccountModel(acc);
         SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
         ccrz__E_Product__c prod =[SELECT id FROM ccrz__E_Product__c LIMIT 1];
         SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 1000;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(1);
        ssmodel.tenantId ='OGM-QOD-SAAS-TRIAL';
       
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.contact=contactmod;
        request.account=accountmod;
        request.apiActivityId ='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = JSON.serialize(request),
            Request_URL__c = '/api/v1/subscription/trial',
            Response_Payload__c='{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US"}',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb',
            Response_Object_Ids__c =con.id+':'+acc.id+';'+acc.id+':'+con.id);
        insert ss_api_activityObj;

        test.startTest();
        
       
        
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
        test.stopTest();
    }
    

    @istest
    static void createTrialSubscriptionMethod7()
    {
        system.debug('*********************** start test method 7 **********************');
        
        contact con =[SELECT id,Email,FirstName,LastName,Job_Title__c,Phone,Email_Opt_in__c,Role__c,Culture__c,Siebel_Row_Id__c FROM Contact limit 1];
        con.AccountId = null;
        update con;
        SSContactModel contactmod = new SSContactModel(con);
        Account acc =[SELECT id,Name,Country__c,Street__c,City__c,State__r.Name,Country__r.Name,Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account limit 1];
        SSAccountModel accountmod = new SSAccountModel(acc);
         SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
         ccrz__E_Product__c prod =[SELECT id FROM ccrz__E_Product__c LIMIT 1];
         SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 2;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(1);
        ssmodel.tenantId ='OGM-QOD-SAAS-TRIAL';
       
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.contact=contactmod;
        request.apiActivityId ='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = JSON.serialize(request),
            Request_URL__c = '/api/v1/subscription/trial',
            Response_Payload__c='{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US"}',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb',
            Response_Object_Ids__c =con.id+':'+acc.id+';'+acc.id+':'+con.id);
        insert ss_api_activityObj;

        test.startTest();
        
       
        
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
        test.stopTest();
    }    
    
    @istest
    static void createTrialSubscriptionMethod8()
    {
        contact con =[SELECT id,Email,FirstName,LastName,Job_Title__c,Phone,Email_Opt_in__c,Role__c,Culture__c,Siebel_Row_Id__c FROM Contact limit 1];
        SSContactModel contactmod = new SSContactModel(con);
        Account acc =[SELECT id,Name,Country__c,Street__c,City__c,State__r.Name,Country__r.Name,Zip_Postal_Code__c, Industry__c , Siebel_Row_Id__c FROM Account limit 1];
        SSAccountModel accountmod = new SSAccountModel(acc);
         SBQQ__Subscription__c sub =[SELECT id FROM SBQQ__Subscription__c LIMIT 1];
         ccrz__E_Product__c prod =[SELECT id, Source_Product__c FROM ccrz__E_Product__c LIMIT 1];
         SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
        ssmodel.tenantId ='OGM-QOD-SAAS-TRIAL';
        Product2 produ = new Product2(Id = prod.Source_Product__c, Product_Business_Unit__c = '', Product_Hierarchy__c = null);
        update produ;
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        SSSubscriptionServiceModels.RequestModel request = new SSSubscriptionServiceModels.RequestModel();
        request.xRefId ='';
        request.contact=contactmod;
        request.account=accountmod;
        request.apiActivityId ='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        request.userLocale ='en_US';
        request.userCountry ='USA';
        request.sourcePlatform ='';
        request.maxRetriesAllowed = 2;
        request.previousEvalRequest ='';
        request.products=ssmodelList;
        
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = JSON.serialize(request),
            Request_URL__c = '/api/v1/subscription/trial',
            Response_Payload__c='{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US"}',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb',
            Response_Object_Ids__c =con.id+':'+acc.id+';'+acc.id+':'+con.id);
        insert ss_api_activityObj;

        test.startTest();
        
       
        
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(request));
        test.stopTest();
    }
	
    
}
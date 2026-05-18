/**
/**
* @description Test class for Locations Merge from MDM apex class
*/
@isTest
public class QSTMergeLocations_Test {
 
  @isTest  static void setup(){
    country__c usa = new country__c(name = 'United States', active__c = true);
        insert usa;
        state__c oklahoma = new state__c(name = 'Oklahoma', val__c = 'OK', country__c = usa.id);
        insert oklahoma;
     
        Account acct = new account();
        acct.name = 'test location';
        acct.billingstreet = '123 main street';
        acct.billingcity = 'mustang';
        acct.billingcountry = usa.name;
        acct.billingstate = oklahoma.name;
        acct.BillingPostalCode = '73064';
        insert acct;
        string Surv1='';
        for (Location__c l : [select id, name, state_name__c, country__c, country_name__c from location__c where account__c =: acct.id]){
       l.MDM_ID__c = 'MDM-Surv';
            Surv1=l.MDM_ID__c;
        update l;
        }
        Location__c Vic1= new Location__c(name='test location2',Location_Name__c= 'test location2', 
                                          Account__c=acct.id, Country__c= usa.id, State_Province__c= oklahoma.id,
                                          Street__c='16479 Dallas Pkwy Suite 350', MDM_ID__c = 'MDM-Vict1');
        insert Vic1;
       
      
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
            new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
        	new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'SkipProductHierarchyTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Opportunity', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Account', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Account Hierarchy - Account', Trigger_Function__c = false),
            new Trigger_Switch__c(Name='CPQQuoteTrigger', Trigger_Function__c=false)
        };
        insert triggerSwitch;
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

        Product2 product = new Product2(Product_family__c = 'Desktop Authority', name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert product;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1;
      Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acct.Id;
        con.Email = 'test@gmail.com';
        insert con;
      Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), 
                                        ForecastCategoryName = 'Pipeline', AccountId = acct.id, Competitor_Status__c='No Competition',
                                       Account_Location__c= Vic1.id,Bill_To_Account__c=acct.id,
                                        Bill_to_Contact__c=con.id,Ship_To_Account__c=acct.id, Bill_To_Location__c=Vic1.id, Ship_To_Location__c=Vic1.id,
                                       Ship_to_Contact__c=con.id,End_User_Contact__c=con.id,
                                       EC_Begin_Shaping_VisionMatchd__c = true,
                                        EC_Customer_Agrees_to_Discovery__c = true,
                                        EC_Customer_Agrees_to_Fit_POC__c = true,
                                        EC_Customer_Agrees_to_Meeting__c = true,
                                        EC_Customer_Articulates_Why_Quest_WhyNow__c = true,
                                        EC_Customer_Receives_FinalApprovedQuote__c = true,
                                        EC_EB_Receives_Proposal__c = true,
                                        EC_Initial_Mutual_Plan_Built__c = true,
                                        EC_Key_Stakeholders_Identified__c = true,
                                        EC_PO_Paperwork_Received__c = true,
                                        EC_Power_Agrees_to_VisionMatchd__c = true,
                                        EC_Technical_Win_Confirmed__c = true);
        OpportunityTriggerHandler.skipTriggerProcessing = false;

        insert opp;
      	opp.Account_Location__c= Vic1.id;
      	opp.Bill_To_Location__c=Vic1.id;
      	opp.Ship_To_Location__c=Vic1.id;
     	update opp;
      	
      //insert quote
     		SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            Quote_Name__c = 'TestOrderQuote',
            Siebel_Row_Id__c='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acct.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=acct.id,
            Ship_To_Account__c=acct.id,
         	 Bill_To_Location__c= Vic1.id,
          	End_User_Location__c= Vic1.id,
         	Ship_To_Location__c = Vic1.id,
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
            End_User_Account__c = acct.id,
            End_User_Contact__c = con.id,
            BillingDayOfMonth__c = '6'
        );
        insert q;
      //Quote line
      	SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = product.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;
        q.ApprovalStatus__c = 'Approved';
        q.SBQQ__Status__c='5 - Pending Order Creation';
        q.BillingDayOfMonth__c = '6';
        update q;  
		order Ord= createOrder(q.Id, q.SBQQ__Account__c);
      	blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: 'some Name' LIMIT 1];
      	OrderItem oi = createOrderItemPB(product.Id, Ord.Id, taxRule.Id);
        oi.SBQQ__QuoteLine__c = ql.Id; 
        update oi;
		Ord.OracleOrderType__c = 'US - Standard Order';
		Ord.Status='Activated';
      	Ord.SBQQ__Contracted__c= true;
		update Ord; 
      
      	    Contract contr= new Contract();
            contr.AccountId = acct.id;
            contr.Status    = 'Draft';
            contr.StartDate = system.today();
            contr.EndDate   = system.today().addyears(1);
            contr.ContractTerm= 12;
            contr.SBQQ__Quote__c= q.id;
            contr.SBQQ__Order__c= ord.id;
            contr.SBQQ__Opportunity__c= opp.id;
            contr.Ship_To_Contact__c= con.id;
            contr.Bill_To_Contact__c= con.id;
            contr.Bill_To_Account__c= acct.id;
            contr.Ship_To_Account__c= acct.id;
            contr.Pricebook2Id = Test.getStandardPricebookId();
            contr.SBQQ__AmendmentPricebookId__c = Test.getStandardPricebookId();
            contr.SBQQ__RenewalPricebookId__c = Test.getStandardPricebookId();
            insert contr;
            
            SBQQ__Subscription__c subsc = new SBQQ__Subscription__c();
            subsc.SBQQ__Contract__c =contr.id;
            subsc.SBQQ__QuoteLine__c = ql.id;
            subsc.SBQQ__Account__c =acct.id;
            subsc.SBQQ__Product__c =product.id;
            subsc.SBQQ__SubscriptionStartDate__c =system.today();
            subsc.SBQQ__Quantity__c =1;
            insert subsc;

            QSTMergeLocations_Test.inputRequest inputs= new QSTMergeLocations_Test.inputRequest();
            inputs.locationMDMId= Surv1;
            inputs.accountMDMId='Test';
            list<string> lis= new list<string>{'MDM-Vict1'};
            inputs.duplicateLocations= lis;
            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();
            req.requestURI = '/api/v1/LocationsMerge/*';
            req.httpMethod = 'POST';
            req.requestBody = Blob.valueOf(JSON.serialize(inputs));
            RestContext.request = req;
            RestContext.response = res;
         	QSTMergeLocations.MergeLocations();
	}
      private  class inputRequest{
        string locationMDMId;
        string accountMDMId;
        list<string> duplicateLocations;
    }
 
    public static Order createOrder(Id quoteId, Id accountId){
        Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = accountId,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quoteId,
            ShipToLegalEntity__c= '84 - United States',
            blng__BillingDayOfMonth__c = '6'
        );
        insert order;
        return order;
    }
     public static blng__BillingRule__c createBillingRule(){

        blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'test blng rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = true;
        insert billingRule;
        return billingRule;
    }
    public static blng__RevenueRecognitionRule__c createRevenueRecognitionRule() {
        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c();
        revenueRecognitionRule.Name = 'someName';
        revenueRecognitionRule.blng__CreateRevenueSchedule__c = 'No';
        insert revenueRecognitionRule;
        return revenueRecognitionRule;
    }

    public static blng__TaxRule__c createtaxRule() {
        blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;
        return taxRule;
    }
      public static OrderItem createOrderItemPS(Id productId, Id orderId, Id taxRuleId){
        PricebookEntry pbe = [SELECT Id, UnitPrice  FROM PricebookEntry WHERE Product2id = :productId AND Pricebook2Id = :Test.getStandardPricebookId() Limit 1];
        OrderItem oi = new OrderItem(
            OrderId           = orderId,
            Quantity          = 1,
            Product2Id        = productId,
            PricebookEntryId = pbe.Id,
            SBQQ__ChargeType__c = 'Recurring',
           	SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
       		blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRuleId,
            UnitPrice = pbe.UnitPrice,
            blng__BillableUnitPrice__c = pbe.UnitPrice,
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__DefaultSubscriptionTerm__c = 12,
            SBQQ__ProductSubscriptionType__c= 'Renewable',
            SBQQ__SubscriptionPricing__c ='Fixed Price',
            SBQQ__SubscriptionType__c = 'Renewable',
            ServiceDate = Date.today()
          
        );
        insert oi;
		return oi;
    }
  public static OrderItem createOrderItemPB(Id productId, Id orderId, Id taxRuleId){
		PricebookEntry pbe = [SELECT Id, UnitPrice  FROM PricebookEntry WHERE Product2id = :productId AND Pricebook2Id = :Test.getStandardPricebookId() Limit 1];
        OrderItem oi = new OrderItem(
            OrderId           = orderId,
            Quantity          = 1,
            Product2Id        = productId,
            PricebookEntryId = pbe.Id,
            SBQQ__ChargeType__c = 'One-Time',
		blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRuleId,
            UnitPrice = pbe.UnitPrice,
            blng__BillableUnitPrice__c = pbe.UnitPrice,
            ServiceDate = Date.today()
        );
        insert oi;
		return oi;
    }
    
}
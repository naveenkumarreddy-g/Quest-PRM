/**
 * Created by Quest
 */

/****************************************************************************************************
*                            M O D I F I C A T I O N   L O G                                        *
*****************************************************************************************************
*   Date        Developer   Description                                                             *
*   ----------  ----------- ------------------------------------------------------------------------*
*   2019-1-10  Quest  		Initial Creation                                                        *
*                                                                                                   *
*****************************************************************************************************
*/
/**
* @description Test class for CreateRebillController apex class
* @author Quest
* @date 2010-2-5
*/


@isTest class CreateRebillController_Test {
    ////
    static id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
    static id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;
    
    @testSetup
    private static void createQuote() {

        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskBeforeSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskAfterSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', false));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', false));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Account_Group_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('MergeLogicInResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CampaignMemberLogicInResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        upsert switches;
        executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = true;
        
        OrderItemTriggerHandler.triggerEnabled = false;
        LocationHelper.locationTriggerFlag = true;
		OpportunityLineItemTriggerHandler.lineitemtrigger = true;
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        OrderTriggerHandler.triggerEnabled = false;
        
        Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert enduser;
        
        Contact endUserContact = new Contact(FirstName = 'test', LastName = 'test', Phone = '9999999999', AccountId = enduser.Id);
        insert endUserContact;
        
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;
        Opportunity oppSelected = TestGenerateData.createopportunity(enduser.id);
        oppSelected.EC_Begin_Shaping_VisionMatchd__c = true;
        oppSelected.EC_Customer_Agrees_to_Discovery__c = true;
        oppSelected.EC_Customer_Agrees_to_Fit_POC__c = true;
        oppSelected.EC_Customer_Agrees_to_Meeting__c = true;
        oppSelected.EC_Customer_Articulates_Why_Quest_WhyNow__c = true;
        oppSelected.EC_Customer_Receives_FinalApprovedQuote__c = true;
        oppSelected.EC_EB_Receives_Proposal__c = true;
        oppSelected.EC_Initial_Mutual_Plan_Built__c = true;
        oppSelected.EC_Key_Stakeholders_Identified__c = true;
        oppSelected.EC_PO_Paperwork_Received__c = true;
        oppSelected.EC_Power_Agrees_to_VisionMatchd__c = true;
        oppSelected.EC_Technical_Win_Confirmed__c = true;
        update oppSelected;
        OpportunityTriggerHandler.skipTriggerProcessing = false;
        OpportunityLineItemTriggerHandler.lineitemtrigger = false;
        
        Pricebook2 pb = new Pricebook2(name = 'US PRICE LIST', CurrencyIsoCode = 'USD', isActive = True, hidden__c = true);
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
        ph.Business_Unit__c = 'Information Management';    //Filters solution area
        ph.Solution_Area__c = 'Database Management';  //Filters product family
        ph.Level2__c = 'Toad Oracle';            //Product Family, filters product interest
        ph.Level3__c = 'Toad for Oracle';        //Product Interest
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        ph.Assignment_Sales_Team__c = pg.Id;
        insert ph;
        
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = new Product2();
        prdA.Name = 'TestProduct';
        prdA.ProductCode = 'HOMESRCH' ;
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Default_Delivery_Method2__c='Electronic';
        prdA.Product_Hierarchy__c = ph.id;
        insert prdA;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive = true, UnitPrice = 100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive = true, UnitPrice = 100);
        insert pe1;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = oppSelected.id;
        q.SBQQ__Account__c = enduser.id;
        //q.Default_Delivery_Method2__c= 'Electronic';
        
        q.Bill_To_Account__c = enduser.id;
        q.End_User_Account__c = enduser.id;
        q.Ship_To_Account__c = enduser.id;
        q.SBQQ__PrimaryContact__c = endUserContact.Id;
        q.Bill_To_Contact__c = endUserContact.Id;
        q.End_User_Contact__c = endUserContact.Id;
        //q.sbqq__partner__c = partner.id;
        //q.SBQQ__Distributor__c = disti.id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__Primary__c = true;
        q.BillingDayOfMonth__c= '6';
        insert q;

        system.debug('Test quote : ' + q);
        //SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, prdA.Id);
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.id;
        ql.SBQQ__Product__c = prdA.id;
        //ql.ARR_Type__c = 'N-New Logo';
        //TODO-UNCOMMENT
        ql.Delivery_Method2__c='Electronic';
        ql.SBQQ__Quantity__c = 1;
        insert ql;

        system.debug('\n Quote Lines: ' + ql);
        
        ServerUrl__c sURL = new ServerUrl__c(Name = 'OrderPublishToBoomi', ServerUrl__c = 'https://stage-cfm.quest.com');
        insert sURL;
    }
    
    private static testmethod void test_orderComplianceCheck() {
        
        test.startTest();
        
        Account acct = [select Id,Name,Status__c from Account where RecordTypeId = :rtDefault limit 1];
        SBQQ__Quote__c qtetoupdate = [SELECT id,SBQQ__Status__c,ApprovalStatus__c,BillingDayOfMonth__c,SBQQ__Ordered__c FROM SBQQ__Quote__c WHERE SBQQ__Account__c = :acct.id LIMIT 1];
        qtetoupdate.ApprovalStatus__c = 'Approved';
        qtetoupdate.BillingDayOfMonth__c='6';
        qtetoupdate.SBQQ__Status__c= '5 - Pending Order Creation';
        qtetoupdate.PO_Number__c = 'something';
        update qtetoupdate;
        // qtetoupdate.SBQQ__Ordered__c = true;
        // update qtetoupdate;
        
        Opportunity opp = [select Id,StageName,IsRebill__c from Opportunity limit 1];
        Order orderin = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = acct.id,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = qtetoupdate.id,
            blng__BillingDayOfMonth__c = '6'
        );
        insert orderin;
        
        List<Order> orders = [select Id,Status,TotalAmount,blng__BillingDayOfMonth__c,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c from order];
        Order order = orders != null ? orders[0] : null;
        System.assert(order != null, 'Order is created');
        
        order.OracleOrderType__c='US - Standard Order';
        order.Quote_Source__c = 'Web';
        //  order.status = '10-Completed';
        // order.blng__BillingDayOfMonth__c= '2';
        update order;
        
        opp.StageName='08 - Closed-Won';
        update opp;
        
        
        Test.setCurrentPageReference(new PageReference('Page.CreateRebillOpportunity'));
        ApexPages.StandardController sc = new ApexPages.StandardController(opp);
        CreateRebillController extensionController = new CreateRebillController(sc);
        extensioncontroller.generateRebillOpportunity();
        
        opp = [select Id,StageName,IsRebill__c from Opportunity limit 1];
        System.assertEquals(false,opp.IsRebill__c,'Rebill set to false');
        
        CreateRebillController.fakeIt();
        
        test.stopTest();
        
    }
    

}
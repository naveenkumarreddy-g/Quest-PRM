/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 01-20-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   07-08-2021   Michael Allen   Initial Version
 * 1.1   09-09-2021   Michael Allen   Added setting a value for pse__Billable_Amount_In_Financials__c
 *                                    in the assignment and milestone creation methods
 * 1.2   09-14-2021   Michael Allen   Added work calendar setup on the project and set
 *                                    standard hours per day on work calendar
**/
@isTest
public with sharing class QSI_TestDataHelper {

    private static pse__Region__c region;
    private static pse__Practice__c practice;
    private static pse__Work_Calendar__c workCalendar;
    private static Contact contact;
    private static pse__Permission_Control__c pernissionControl;
    private static blng__TaxRule__c taxRule;
    private static blng__RevenueRecognitionRule__c revRecRule;
    private static blng__BillingRule__c billingRule;

    public static void init(){
        practice = createPractice(true); 
        region = createRegion('Global Region', true); 
        workCalendar = createWorkCalendar(true); 
        contact = createContact(true); 
        taxRule = createTaxRule();
        revRecRule = createRevenueRecognitionRule();
        billingRule = createBillingRule();
    }
    
    public static blng__BillingRule__c createBillingRule() {
        blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'Test Billing Rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = TRUE;
        
        insert billingRule;
        return billingRule;
    }

        
    public static blng__RevenueRecognitionRule__c createRevenueRecognitionRule() {
        blng__RevenueRecognitionRule__c revRecRule = new blng__RevenueRecognitionRule__c();
        revRecRule.Name = 'Test RevRec Rule';
        revRecRule.blng__Active__c = TRUE;
        revRecRule.blng__CreateRevenueSchedule__c = 'No';
        
        insert revRecRule;
        return revRecRule;
    }

    public static Draft_Revenue_Events__c createDraftRevenueEvents (String sourceObject, pse__Assignment__c assignment, pse__Milestone__c milestone){
        Draft_Revenue_Events__c dreRec = new Draft_Revenue_Events__c();
        dreRec.QSI_Assignment__c        = sourceObject == 'Assignment' ? assignment.Id : null;
        dreRec.QSI_Milestone__c         = milestone.Id;
        dreRec.QSI_SourceId__c          = sourceObject == 'Assignment' ? assignment.Id : milestone.Id;
        dreRec.QSI_Source_Object__c     = sourceObject;
        dreRec.QSI_Release_Amount__c    = sourceObject == 'Assignment' ? assignment.pse__Billable_Amount_In_Financials__c : milestone.pse__Billable_Amount_In_Financials__c;
        dreRec.QSI_Project__c           = sourceObject == 'Assignment' ? assignment.pse__Project__c : milestone.pse__Project__c;
        dreRec.QSI_Status__c            = 'Draft';

        insert dreRec;
        return dreRec;
    }  

    public static RevPro_Staging__c createRevProStaging (Decimal releaseAmount, pse__Milestone__c milestone){
        RevPro_Staging__c revProRec = new RevPro_Staging__c();
        revProRec.QSI_Milestone__c         = milestone.Id;
        revProRec.QSI_ReleaseAmount__c     = releaseAmount == null ? milestone.pse__Billable_Amount_In_Financials__c : releaseAmount;
        revProRec.QSI_Project__c           = milestone.pse__Project__c;

        insert revProRec;
        return revProRec;
    }  

    public static Account createAccount(){
        Account account = new Account();
        account.Name = 'Billing Account';
        account.City__c = 'Aliso Viejo';
        account.Phone = '235-345-4564';
        account.Zip_Postal_Code__c = '75043';
        account.Siebel_Row_Id__c = '1-AX4BC4';
        
        insert account;
        return account;
    }

    public static pse__Billing_Event_Batch__c createBillingEventBatch(Boolean withInsert, pse__Proj__c project) {
        pse__Billing_Event_Batch__c billingEventBatch = new pse__Billing_Event_Batch__c();
        billingEventBatch.pse__Account__c = project.pse__Account__c;
        //billingEventBatch.pse__Time_period__c = timePeriod.Id;

        if(withInsert){
            insert billingEventBatch;
        }

        return billingEventBatch;
    }

    public static pse__Billing_Event__c createBillingEvent(Boolean withInsert, pse__Billing_Event_Batch__c billingEventBatch, pse__Proj__c project) {
        pse__Billing_Event__c billingEvent = new pse__Billing_Event__c();
        billingEvent.pse__Billing_Event_Batch__c = billingEventBatch.Id;
        billingEvent.pse__Project__c = project.Id;
        //billingEvent.ffpsai__OwnerCompany__c = ownerCompany.Id;

        if(withInsert){
            insert billingEvent;
        }

        return billingEvent;
    }

    public static pse__Billing_Event_Item__c createBillingEventItem(Boolean withInsert, pse__Billing_Event__c billingEvent, pse__Miscellaneous_Adjustment__c miscellaneousAdjustment) {
        pse__Billing_Event_Item__c billingEventItem = new pse__Billing_Event_Item__c();
        billingEventItem.pse__Billing_Event_Batch__c = billingEvent.pse__Billing_Event_Batch__c;
        billingEventItem.pse__Billing_Event__c = billingEvent.Id;
        billingEventItem.pse__Object_Id__c = miscellaneousAdjustment.Id;
        billingEventItem.pse__Miscellaneous_Adjustment__c = miscellaneousAdjustment.Id;
        billingEventItem.pse__Project__c = billingEvent.pse__Project__c;
        billingEventItem.pse__Category__c = 'MIscellaneous Adjustment';

        if(withInsert){
            insert billingEventItem;
        }

        return billingEventItem;
    }


    public static pse__Assignment__c createAssignment(Boolean withInsert, pse__Milestone__c milestone) {
        pse__Assignment__c assignment = new pse__Assignment__c();
        assignment.pse__Resource__c = contact.Id;
        assignment.pse__Project__c = milestone.pse__Project__c;
        assignment.pse__Schedule__c = createSchedule(true).Id;
        assignment.pse__Bill_Rate__c = 0;
        assignment.pse__Billable_Amount_Submitted__c = 1000;
        assignment.pse__Billable_Amount_In_Financials__c = 1000;
        assignment.Product_Milestone__c = milestone.Id;

        if(withInsert){
            insert assignment;
        }

        return assignment;
    }

    public static pse__Assignment__c createAssignment(Boolean withInsert, pse__Proj__c project) {
        pse__Assignment__c assignment = new pse__Assignment__c();
        assignment.pse__Resource__c = contact.Id;
        assignment.pse__Project__c = project.Id;
        assignment.pse__Schedule__c = createSchedule(true).Id;
        assignment.pse__Bill_Rate__c = 100;
        assignment.pse__Billable_Amount_Submitted__c = 1000;
        assignment.pse__Billable_Amount_In_Financials__c = 1000;
        assignment.pse__Is_Billable__c = true;
        assignment.Product_Milestone__c = createMilestone(true, project).Id;

        if(withInsert){
            insert assignment;
        }

        return assignment;
    }

    public static pse__Milestone__c createMilestone(Boolean withInsert, pse__Proj__c project) {
        pse__Milestone__c milestone = new pse__Milestone__c();
        milestone.pse__Target_Date__c = Date.today();
        milestone.pse__Project__c = project.Id;
        milestone.pse__Billable_Amount_In_Financials__c = 1000;
        milestone.pse__Billable_Amount_Submitted__c = 1000;
        milestone.pse__Planned_Hours__c = 10;
        milestone.RecordTypeId = QSI_Utils.PRODUCT_TRACKING_RECORD_TYPE_ID;
        
        if(withInsert){
            insert milestone;
        }

        return milestone;
    }
    
    public static pse__Timecard_Header__c createTimecard(Boolean withInsert, pse__Proj__c project, pse__Assignment__c assignment) {
        pse__Timecard_Header__c timecard = new pse__Timecard_Header__c();
        timecard.QSI_Approved_Date__c = Datetime.now();
        timecard.pse__Project__c = project.Id;
        timecard.pse__Assignment__c = assignment.Id;
        timecard.pse__Milestone__c = assignment.Product_Milestone__c;
        timecard.pse__Approved__c = true;
        timecard.pse__Submitted__c = true;
        timecard.pse__Billable__c = true;
        timecard.pse__Bill_Rate__c = assignment.pse__Bill_Rate__c;
        timecard.pse__Start_Date__c = Date.today();
        timecard.pse__End_Date__c = Date.today().addDays(6);
        timecard.pse__Monday_Hours__c = 5;
        timecard.pse__Tuesday_Hours__c = 5;
        timecard.pse__Resource__c = assignment.pse__Resource__c;
        
        if(withInsert){
            insert timecard;
        }

        return timecard;
    }

    public static pse__Miscellaneous_Adjustment__c createMiscellaneousAdjustment(Boolean withInsert, pse__Proj__c project, pse__Milestone__c milestone, Id userId) {
        pse__Miscellaneous_Adjustment__c miscellaneousAdjustment = new pse__Miscellaneous_Adjustment__c();
        miscellaneousAdjustment.QSI_Product_Milestone__c = milestone.Id;
        miscellaneousAdjustment.pse__Project__c = project.Id;
        miscellaneousAdjustment.pse__Amount__c = 1000;
        //miscellaneousAdjustment.pse__Approved__c = true;
        //miscellaneousAdjustment.pse__Billed__c = true;
        miscellaneousAdjustment.pse__Include_In_Financials__c = true;
        miscellaneousAdjustment.pse__Status__c = 'Draft';
        miscellaneousAdjustment.pse__Description__c = 'Test';
        miscellaneousAdjustment.pse__Approver__c = userId;
        miscellaneousAdjustment.pse__Bill_Date__c = Date.today();
        miscellaneousAdjustment.pse__Effective_Date__c = Date.today();
        miscellaneousAdjustment.pse__Transaction_Category__c = 'Revenue';
       
        if(withInsert){
            insert miscellaneousAdjustment;
        }

        return miscellaneousAdjustment;
    }

    public static pse__Proj__c createProject(Boolean withInsert, String billingType) {
        pse__Proj__c project = new pse__Proj__c();
        project.Name = 'Test project';
        project.pse__Region__c =  region.Id;
        project.pse__Billing_Type__c = billingType;
        project.pse__Is_Billable__c = true;
        project.pse__Is_Active__c = true;
        project.pse__Work_Calendar__c = workCalendar.Id;

        if(withInsert){
            insert project;
        }
        
        return project;
    }

    public static Contact createContact(Boolean withInsert) {
        Contact contact = new Contact ();
        contact.FirstName = 'Test firstName';
        contact.LastName = 'Test lastName';
        contact.pse__Resource_Role__c = 'Consultant';
        contact.pse__Work_Calendar__c = workCalendar == null ? createWorkCalendar(true).Id : workCalendar.Id;
        contact.pse__Region__c = region == null ? createRegion('Test region', true).Id : region.Id;
        contact.pse__Practice__c = practice == null ? createPractice(true).Id : practice.Id; 
        contact.pse__Is_Resource_Active__c = true;
        contact.pse__Is_Resource__c = true;

        if(withInsert){
            insert contact;
        }

        return contact;
    }

    public static pse__Work_Calendar__c createWorkCalendar(Boolean withInsert) {
        pse__Work_Calendar__c workCalendar = new pse__Work_Calendar__c ();
        workCalendar.Name = 'Test calendar';
        workCalendar.pse__Standard_Hours_Per_day__c = 8;
        
        if(withInsert){
            insert workCalendar;
        }

        return workCalendar;
    }

    public static pse__Region__c createRegion(String name, Boolean withInsert) {
        pse__Region__c region = new pse__Region__c ();
        region.Name = name;
        
        if(withInsert){
            insert region;
        }

        return region;
    }

    public static pse__Practice__c createPractice(Boolean withInsert) {
        pse__Practice__c practice = new pse__Practice__c ();
        practice.Name = 'Test practice';
        
        if(withInsert){
            insert practice;
        }

        return practice;
    }

    public static pse__Schedule__c createSchedule(Boolean withInsert) {
        pse__Schedule__c schedule = new pse__Schedule__c ();
        schedule.pse__Start_Date__c = Date.today().addDays(-10);
        schedule.pse__End_Date__c = Date.today().addDays(10);
        
        if(withInsert){
            insert schedule;
        }

        return schedule;
    }

    public static pse__Permission_Control__c createPermissionControl(Id userId, Boolean withInsert) {

        pse__Permission_Control__c pc = new pse__Permission_Control__c ();
        pc.pse__User__c = userId != null ? userId : createSysAdminUser(true).Id;
        pc.pse__Region__c = region.id != null ? region.Id : createRegion('Test Region', true).Id;

        pc.pse__Staffing__c = true;
        pc.pse__Resource_Request_Entry__c = true;
        pc.pse__Skills_And_Certifications_View__c = true;
        pc.pse__Skills_And_Certifications_Entry__c = true;

        pc.pse__Billing__c = true;
        pc.pse__Invoicing__c = true;

        pc.pse__Timecard_Entry__c = true;
        pc.pse__Timecard_Ops_Edit__c = true;
        pc.pse__Expense_Ops_Edit__c = true;
        pc.pse__Expense_Entry__c = true;

        pc.pse__Forecast_Edit__c = true;
        pc.pse__Forecast_View__c = true;
        pc.pse__Create_Project_Version__c = true;
        pc.pse__Delete_Project_Version__c = true;
        pc.pse__Compare_Project_Version__c = true;

        pc.pse__Edit_Task_Manager__c = true;
        pc.pse__View_Task_Manager__c = true;

        pc.pse__Team_Create__c = true;
        pc.pse__Team_Edit__c = true;
        pc.pse__Team_View__c = true;

        if(withInsert){
            insert pc;
        }

        return pc;
    }
    
    public static Order createOrder(Account account) {
        Order order = new Order();
        order.AccountId = account.Id;
        order.Pricebook2Id = Test.getStandardPricebookId();
        order.EffectiveDate = Date.today();
        order.blng__BillingDayOfMonth__c = '10';
        order.OracleOrderType__c='US - Standard Order';
        order.Quote_Source__c = 'Web';
        order.Status = '10-Completed';
        order.ShipToLegalEntity__c = '84 - United States';
        
        insert order;   
        return order;
    }
    
    public static blng__TaxRule__c createTaxRule() {
        blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'Test Tax Rule';
        taxRule.blng__Active__c = TRUE;
        taxRule.blng__TaxableYesNo__c = 'No';
        
        insert taxRule;
        return taxRule;
    }
    
    public static OrderItem createOrderItem(Order order, Product2 product) {

        PricebookEntry pbe = [SELECT Id, UnitPrice FROM PricebookEntry WHERE Product2id = :product.Id AND Pricebook2Id = :Test.getStandardPricebookId() LIMIT 1];
        
        OrderItem orderItem = new OrderItem();
        orderItem.OrderId = order.Id;
        orderItem.Quantity = 100;
        orderItem.Product2Id = product.Id;
        orderItem.PricebookEntryId = pbe.Id;
        orderItem.SBQQ__ChargeType__c = 'Recurring';
        orderItem.SBQQ__BillingType__c = 'Arrears';
        orderItem.SBQQ__BillingFrequency__c = 'Monthly';
        orderItem.SBQQ__Activated__c = TRUE;
        orderItem.blng__InvoiceRunProcessingStatus__c = 'Pending Billing';
        orderItem.blng__NextBillingDate__c = date.today().addDays(30);
        orderItem.blng__TaxRule__c = taxRule.Id;
        orderItem.UnitPrice = pbe.UnitPrice;
        orderItem.blng__BillableUnitPrice__c = pbe.UnitPrice;
        orderItem.ServiceDate = Date.today();
        orderItem.SBQQ__Status__c = 'Activated';
        
        insert orderItem;     
        return orderItem;
    }
    
    public static Product2 createBaseBillingProduct(String quantityUnitOfMeasure) {
        List<PricebookEntry> customPBEntries = new list<PricebookEntry>();
        
        List<Pricebook2> pricebookList =  [SELECT Id, Name FROM Pricebook2 WHERE currencyIsoCode = 'USD' AND isActive = TRUE];
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test'+quantityUnitOfMeasure);
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test'+quantityUnitOfMeasure, name__c = 'test'+quantityUnitOfMeasure);
        insert pg;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test'+quantityUnitOfMeasure;
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management'; 
        ph.Solution_Area__c = 'Database Management';  
        ph.Level2__c = 'Toad Oracle';          
        ph.Level3__c = 'Toad for Oracle';       
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        ph.Assignment_Sales_Team__c = pg.Id;
        
        insert ph;
        
        Product2 product = new Product2();
        product.Name='Billing Base Product USD '+quantityUnitOfMeasure;
        product.ProductCode = 'Billing Base Product USD '+quantityUnitOfMeasure;
        product.family='License';
        product.SBQQ__SubscriptionType__c = 'Renewable';
        product.SBQQ__SubscriptionPricing__c = 'Fixed Price';
        product.SBQQ__SubscriptionTerm__c = 12;
        product.CurrencyIsoCode = 'USD';
        product.IsActive = TRUE;
        product.Start_Date__c = date.newInstance(1900, 1, 1);
        product.Start_of_Support__c   = date.newInstance(1900, 1, 1);
        product.End_Date__c = date.newInstance(2199, 1, 1);
        product.End_of_Support__c = date.newInstance(2199, 1, 1);
        product.Product_Business_Unit__c = 'Data Protection and Unified Endpoint Management';
        product.Product_Solution_Area__c = 'Data Protection';
        product.Product_Family__c = 'Rapid Recovery';
        product.Product_Interest__c = 'AppAssure';
        product.blng__TaxRule__c = taxRule.Id;
        product.blng__RevenueRecognitionRule__c = revRecRule.Id;
        product.blng__BillingRule__c = billingRule.Id;
        product.SBQQ__ChargeType__c = 'Recurring';
        product.SBQQ__BillingType__c = 'Arrears';
        product.SBQQ__BillingFrequency__c = 'Monthly';
        product.Product_Hierarchy__c = ph.Id;
        product.Product_Type2__c = 'SAAS';
        product.QuantityUnitOfMeasure = quantityUnitOfMeasure;
        
        insert product;
        
        PricebookEntry standardPriceBookEntry = new PricebookEntry();
        standardPriceBookEntry.Pricebook2Id = Test.getStandardPricebookId();
        standardPriceBookEntry.Product2Id = product.Id;
        standardPriceBookEntry.UnitPrice = 100.00;
        standardPriceBookEntry.IsActive = TRUE;
        standardPriceBookEntry.CurrencyIsoCode = 'USD';
        
        insert standardPriceBookEntry;
        
        for(Pricebook2 customPricebook : pricebookList) {
            PricebookEntry customPriceBookEntry = new PricebookEntry();
            customPriceBookEntry.Pricebook2Id = customPricebook.Id;
            customPriceBookEntry.Product2Id = product.Id;
            customPriceBookEntry.UnitPrice = 100.00;
            customPriceBookEntry.UseStandardPrice = FALSE;
            customPriceBookEntry.CurrencyIsoCode = 'USD';
            customPriceBookEntry.IsActive = TRUE;
            
            customPBEntries.add(customPriceBookEntry);
        }
        
        insert customPBEntries;
        return product;
    }

    public static User createSysAdminUser(Boolean withInsert) {
        Profile prof = [SELECT Id FROM Profile WHERE name = 'System Administrator'];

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

        if(withInsert){
            insert user;
        }       

        return user;
    }
}
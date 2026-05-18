/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 02-23-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-17-2021   Michael Allen   Initial Version
 * 1.1   12-16-2021   Michael Allen   Updated the createBaseBillingProduct
 *                                    method to add a specifc product type
 *                                    so it does not cause the "Product Configuration Automation"
 *                                    flow to fail.
**/
@isTest
public with sharing class QSI_TimecardDataFactory {
    private static pse__Region__c region;
    private static pse__Practice__c practice;
    private static pse__Work_Calendar__c workCalendar;
    private static pse__Permission_Control__c pernissionControl;
    //private static Country__c country;
    //private static State__c state;
    private static Account account;
    private static  Contact contact;
    private static Opportunity opp;
    private static OpportunityContactRole oppContactRole;
    private static blng__BillingRule__c billingRule;
    private static blng__TaxRule__c taxRule;
    private static blng__RevenueRecognitionRule__c revRecRule;
    private static Product2 product;
    private static Order order;
    private static OrderItem orderItem;
    private static pse__Proj__c project;
    private static pse__Milestone__c milestone;
    private static pse__Assignment__c assignment;
    private static F52_TriggerToggle__c triggerToggle;
    
    public static void init(){
        triggerToggle = createTriggerToggle();
        practice = createPractice(); 
        region = createRegion(); 
        workCalendar = createWorkCalendar();  
        //country = createCountry();
        //state = createState();
        account = createAccount();
        contact = createContact();
        opp = createOpportunity();
        oppContactRole = createOppContactRole();
        billingRule = createBillingRule();
        taxRule = createTaxRule();
        revRecRule = createRevenueRecognitionRule();
        product = createBaseBillingProduct();      
        order = createOrder();
        orderItem = createOrderItem();
        project = createProject();
        //User user = [SELECT Id FROM User LIMIT 1];
        //QSI_TimecardDataFactory.createPermissionControl(user.Id);
        //milestone = createMilestone();
        //assignment = createAssignment();
    }
    
    public static F52_TriggerToggle__c createTriggerToggle() {
        F52_TriggerToggle__c triggerToggle = new F52_TriggerToggle__c();
        triggerToggle.QSI_CheckMilestoneTotalPlannedHours__c = false;
        triggerToggle.QSI_CheckTimecardHours__c = false;
        triggerToggle.QSI_PopulateBillRateOnAssignment__c = false;
        triggerToggle.QSI_PopulateBillRateOnResourceRequest__c = false;
        
        insert triggerToggle;
        return triggerToggle;
    }

    public static pse__Timecard_Header__c createTimecard(Id assignmentId) {
        pse__Timecard_Header__c timecardRec = new pse__Timecard_Header__c();
        timecardRec.pse__Resource__c = contact.Id;
        timecardRec.pse__Project__c = project.Id;

        timecardRec.pse__Assignment__c = assignmentId;
        timecardRec.pse__Billable__c = TRUE;
        timecardRec.pse__Bill_Rate__c = 0;
        timecardRec.pse__Friday_Hours__c = 20;
        timecardRec.pse__Friday_Notes__c = 'Test';
        timecardRec.pse__Location_Fri__c = 'Onsite';
        timecardRec.pse__Status__c = 'Saved';
        timecardRec.pse__Start_Date__c = Date.today();
        timecardRec.pse__End_Date__c = timecardRec.pse__Start_Date__c.addDays(6);
        
        return timecardRec;
    }

    public static pse__Assignment__c createAssignment() {
        pse__Assignment__c assignment = new pse__Assignment__c();
        assignment.pse__Resource__c = contact.Id;
        assignment.pse__Project__c = project.Id;
        assignment.pse__Schedule__c = createSchedule().Id;
        assignment.pse__Is_Billable__c = TRUE;
        assignment.pse__Closed_for_Time_Entry__c = FALSE;
        assignment.pse__Closed_for_Expense_Entry__c = FALSE;
        assignment.pse__Bill_Rate__c = 0;
        assignment.pse__Planned_Hours__c = 20;
        assignment.pse__Billable_Hours_Submitted__c = 0;
        assignment.pse__Billable_Amount_Submitted__c = 0;
        assignment.pse__Billable_Amount_Submitted__c = 0;
        
        //insert assignment;
        return assignment;
    }
    
    public static pse__Milestone__c createMilestone() {
        Id recordTypeId = [SELECT Id FROM RecordType WHERE DeveloperName = 'QSI_Product_Tracking' LIMIT 1].Id;

        pse__Milestone__c milestone = new pse__Milestone__c();
        milestone.pse__Target_Date__c = Date.today();
        milestone.pse__Project__c = project.Id;
        milestone.pse__Billable_Amount_Submitted__c = 1000;
        milestone.QSI_Order__c = order.Id;
        milestone.QSI_Order_Product__c = orderItem.Id;
        milestone.pse__Planned_Hours__c = 40;
        milestone.RecordTypeId = recordTypeId;
        
        insert milestone;
        return milestone;
    }
    
    public static pse__Proj__c createProject() {
        pse__Proj__c project = new pse__Proj__c();
        project.Name = 'Test project';
        project.pse__Region__c =  region.Id;
        project.pse__Billing_Type__c = 'Time and Materials';
        project.pse__Is_Active__c = TRUE;
        project.pse__Is_Billable__c = TRUE;
        
        insert project;
        return project;
    }
    
    public static Contact createContact() {
        Contact contact = new Contact ();
        contact.FirstName = 'Test firstName';
        contact.LastName = 'Test lastName';
        contact.pse__Resource_Role__c = 'Consultant';
        contact.pse__Work_Calendar__c = workCalendar == null ? createWorkCalendar().Id : workCalendar.Id;
        contact.pse__Region__c = region == NULL ? createRegion().Id : region.Id;
        contact.pse__Practice__c = practice == NULL ? createPractice().Id : practice.Id; 
        contact.pse__Is_Resource_Active__c = TRUE;
        contact.pse__Is_Resource__c = TRUE;
        
        insert contact;
        return contact;
    }
    
    public static pse__Work_Calendar__c createWorkCalendar() {
        pse__Work_Calendar__c workCalendar = new pse__Work_Calendar__c ();
        workCalendar.Name = 'Test calendar';
        workCalendar.pse__Standard_Hours_Per_Day__c = 8;
        
        insert workCalendar;
        return workCalendar;
    }
    
    public static pse__Region__c createRegion() {
        pse__Region__c region = new pse__Region__c ();
        region.Name = 'Test region';
        
        insert region;
        return region;
    }
    
    public static pse__Practice__c createPractice() {
        pse__Practice__c practice = new pse__Practice__c ();
        practice.Name = 'Test practice';
        
        insert practice;
        return practice;
    }
    
    public static pse__Schedule__c createSchedule() {
        pse__Schedule__c schedule = new pse__Schedule__c ();
        schedule.pse__Start_Date__c = Date.today().addDays(-10);
        schedule.pse__End_Date__c = Date.today().addDays(10);
        
        insert schedule;
        return schedule;
    }
    
    public static pse__Permission_Control__c createPermissionControl(Id userId) {
        pse__Permission_Control__c pc = new pse__Permission_Control__c ();
        pc.pse__User__c = userId != NULL ? userId : createSysAdminUser().Id;
        pc.pse__Region__c = region.id != NULL ? region.Id : createRegion().Id;
        
        pc.pse__Staffing__c = TRUE;
        pc.pse__Resource_Request_Entry__c = TRUE;
        pc.pse__Skills_And_Certifications_View__c = TRUE;
        pc.pse__Skills_And_Certifications_Entry__c = TRUE;
        
        pc.pse__Billing__c = TRUE;
        pc.pse__Invoicing__c = TRUE;
        
        pc.pse__Timecard_Entry__c = TRUE;
        pc.pse__Timecard_Ops_Edit__c = TRUE;
        pc.pse__Expense_Ops_Edit__c = TRUE;
        pc.pse__Expense_Entry__c = TRUE;
        
        pc.pse__Forecast_Edit__c = TRUE;
        pc.pse__Forecast_View__c = TRUE;
        pc.pse__Create_Project_Version__c = TRUE;
        pc.pse__Delete_Project_Version__c = TRUE;
        pc.pse__Compare_Project_Version__c = TRUE;
        
        pc.pse__Edit_Task_Manager__c = TRUE;
        pc.pse__View_Task_Manager__c = TRUE;
        
        pc.pse__Team_Create__c = TRUE;
        pc.pse__Team_Edit__c = TRUE;
        pc.pse__Team_View__c = TRUE;
        
        insert pc;
        return pc;
    }
    
    public static User createSysAdminUser() {
        Profile prof = [SELECT Id FROM Profile WHERE name = 'System Administrator'];
        
        User user = new User();
        user.Alias = 'billing';
        user.EmailEncodingKey='UTF-8';
        user.LanguageLocaleKey='en_US';
        user.LocaleSidKey='en_US';
        user.TimeZoneSidKey='America/Los_Angeles';
        user.firstName = 'Billing';
        user.lastName = 'TstUser';
        user.profileId = prof.Id;
        user.username = 'billingTestUser@test.com';
        user.email = 'billingTestUser@test.com';
        user.CompanyName = 'Quest';
        
        insert user;
        return user;
    }
/*    
    public static Country__c createCountry(){
        Country__c country = new Country__c();
        country.Active__c = true;
        country.Name = 'United States';
        country.CurrencyIsoCode = 'USD';
        country.Global_Geographic_Region__c = 'NAM';
        country.ISO2__c = 'US';
        country.ISO3__c = 'USA';
        
        insert country;
        return country;
    }
    
    public static State__c createState(){
        State__c state = new State__c();
        state.Name = 'California';
        state.Country__c = country.id;
        state.CurrencyIsoCode = 'USD';
        state.Global_Geographic_Sub_Region__c = 'West';
        state.VAL__c = 'CA';
        
        insert state;
        return state;
    }
*/   
    public static Account createAccount(){
        Account account = new Account();
        account.Name = 'Billing Account';
        account.City__c = 'Aliso Viejo';
        account.Phone = '235-345-4564';
        account.Zip_Postal_Code__c = '75043';
        account.Siebel_Row_Id__c = '1-AX4BC4';
        //account.Country__c = country.id;
        //account.Street__c = '123 Main';
        //account.State__c = state.id;
        
        insert account;
        return account;
    }
    
    public static Contact createContact(Id accountId) {
        Contact contact = new Contact ();
        contact.FirstName = 'Test firstName';
        contact.LastName = 'Test lastName';
        contact.pse__Resource_Role__c = 'Consultant';
        contact.pse__Work_Calendar__c = workCalendar == null ? createWorkCalendar().Id : workCalendar.Id;
        contact.pse__Region__c = region == NULL ? createRegion().Id : region.Id;
        contact.pse__Practice__c = practice == NULL ? createPractice().Id : practice.Id; 
        contact.pse__Is_Resource_Active__c = TRUE;
        contact.pse__Is_Resource__c = TRUE;
        contact.AccountId = accountId;
        
        insert contact;
        return contact;
    }
    
    public static Opportunity createOpportunity() {
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.StageName = '01 - Prospecting';
        opp.CloseDate = Date.today();
        opp.ForecastCategoryName = 'Pipeline';
        opp.AccountId = account.Id;
        opp.Competitor_Status__c = 'No Competition';
        
        OpportunityTriggerHandler.skipTriggerProcessing = TRUE;
        
        insert opp;
        return opp;
    }
    
    public static OpportunityContactRole createOppContactRole(){
        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        oppContactRole.ContactId = contact.Id;
        oppContactRole.OpportunityId = opp.Id;
        oppContactRole.Role = 'Business User';
        oppContactRole.IsPrimary = TRUE;
        
        insert oppContactRole;
        return oppContactRole;
    }
    
    public static Order createOrder() {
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
    
    public static OrderItem createOrderItem() {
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
    
    public static Product2 createBaseBillingProduct() {
        List<PricebookEntry> customPBEntries = new list<PricebookEntry>();
        
        List<Pricebook2> pricebookList =  [SELECT Id, Name FROM Pricebook2 WHERE currencyIsoCode = 'USD' AND isActive = TRUE];
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test', name__c = 'test');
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
        ph.Assignment_Sales_Team__c = pg.Id;
        
        insert ph;
        
        Product2 product = new Product2();
        product.Name='Billing Base Product USD';
        product.ProductCode = 'Billing Base Product USD';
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
        //product.type = 'SAAS';
        product.Product_Type2__c = 'SAAS';
        product.Product_Hierarchy__c = ph.Id;
        product.QuantityUnitOfMeasure = 'Hourly';
        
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
    
    public static blng__TaxRule__c createTaxRule() {
        blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'Test Tax Rule';
        taxRule.blng__Active__c = TRUE;
        taxRule.blng__TaxableYesNo__c = 'No';
        
        insert taxRule;
        return taxRule;
    }
    
    public static blng__RevenueRecognitionRule__c createRevenueRecognitionRule() {
        blng__RevenueRecognitionRule__c revRecRule = new blng__RevenueRecognitionRule__c();
        revRecRule.Name = 'Test RevRec Rule';
        revRecRule.blng__Active__c = TRUE;
        revRecRule.blng__CreateRevenueSchedule__c = 'No';
        
        insert revRecRule;
        return revRecRule;
    }
}
@istest(seealldata=false)
public class RenewalAssignment_batch_test {
    
    //
    private static id parentId = null;
    private static id childId = null;
    private static id stateId = null;
    private static id countryId = null;
    
    @testsetup
    private static void setup()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskBeforeSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskAfterSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));             // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));           // if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));    // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));         // if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));       // Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Account_Group_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Lead_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('MergeLogicInResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CampaignMemberLogicInResponseTrigger', false));
        upsert switches;
    }
    
    private static testMethod void test_namedAccount_OpptyAssignment()
    {
        Product_Group__c pg = TestGenerateData.createProductGroup('Toad for SQL Server');  
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
                
        Id theStandardPriceBookId = Test.getStandardPricebookId();
        // Insert Pricebook
        PriceBook2 customPriceBook = new PriceBook2();
        customPriceBook.Name='Custom Pricebook';
        customPriceBook.IsActive=true;
        insert customPriceBook;
        
        Product_Hierarchy__c ph = TestGenerateData_Q2C.createProductHierarchy(3, 0, 0, 0, 'PMHierarchy', 'PMSegment', 'PMGroup', pg.id);
        ph.assignment_sales_team__c = pg.id;
        insert ph;
        
        Product2 newProduct = new Product2();
        newProduct.Name = 'TestProduct';
        newProduct.ProductCode = 'HOMESRCH' ;
        newProduct.isActive = true;
        newProduct.product_hierarchy__c = ph.id;
        insert newProduct;
        
        PricebookEntry thePricebookEntrie = new PricebookEntry();
        thePricebookEntrie.Pricebook2Id = theStandardPriceBookId;
        thePricebookEntrie.Product2Id = newProduct.id;
        thePricebookEntrie.UnitPrice = 1000;
        thePricebookEntrie.IsActive = true;
        Insert thePricebookEntrie;
        
        Country__c c = TestGenerateData.createCountryNull('Canada');
        State__c s1 = TestGenerateData.createState('British Columbia', 'BC', c.id);
        
        //Create SRC
        User u = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'System Administrator' limit 1];
        
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', c, s1);
        AccountTeamMember atm = new AccountTeamMember(AccountId = a.id, Assignment_Type__c = 'Named Lead Rep', Product_Group__c = pg.name, TeamMemberRole = 'Account Executive', userid = u.id);
        insert atm;
        
        Contact cont = TestGenerateData.createContact(a.id, c.id, s1.id);
        
        Opportunity theOpportunity = new Opportunity();
        theOpportunity.Name = 'The Opportunity';
        theOpportunity.StageName = 'Prospecting';
        theOpportunity.CloseDate = system.today();
        theOpportunity.AccountId = a.id;
        theOpportunity.pricebook2Id = theStandardPriceBookId;
        theOpportunity.sbqq__renewal__c = true;
        theOPportunity.Run_Assignment__c = true;
        insert theOpportunity;
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.PricebookEntryId = thePricebookEntrie.id;
        oli.OpportunityId = theOpportunity.id;
        oli.Quantity = 10;
        oli.TotalPrice = 1000;
        insert oli;
        
        List<sObject> toAssign = [select id, opportunity.accountid, product2.product_hierarchy__r.Assignment_Sales_Team__r.name from opportunitylineitem where id = :oli.id limit 1];
        
        test.startTest();
        
        renewalAssignment_batch.reassignRenewalOppties(1);
        
        test.stopTest();
    }

    private static testMethod void test_namedAccount_QuoteAssignment()
    {
        Product_Group__c pg = TestGenerateData.createProductGroup('Toad for SQL Server');  
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
                
        Id theStandardPriceBookId = Test.getStandardPricebookId();
        // Insert Pricebook
        PriceBook2 customPriceBook = new PriceBook2();
        customPriceBook.Name='Custom Pricebook';
        customPriceBook.IsActive=true;
        insert customPriceBook;
        
        Product_Hierarchy__c ph = TestGenerateData_Q2C.createProductHierarchy(3, 0, 0, 0, 'PMHierarchy', 'PMSegment', 'PMGroup', pg.id);
        ph.assignment_sales_team__c = pg.id;
        insert ph;
        
        Product2 newProduct = new Product2();
        newProduct.Name = 'TestProduct';
        newProduct.ProductCode = 'HOMESRCH' ;
        newProduct.isActive = true;
        newProduct.Product_Hierarchy__c = ph.id;
        insert newProduct;
        
        PricebookEntry thePricebookEntrie = new PricebookEntry();
        thePricebookEntrie.Pricebook2Id = theStandardPriceBookId;
        thePricebookEntrie.Product2Id = newProduct.id;
        thePricebookEntrie.UnitPrice = 1000;
        thePricebookEntrie.IsActive = true;
        Insert thePricebookEntrie;
        
        Country__c c = TestGenerateData.createCountryNull('Canada');
        State__c s1 = TestGenerateData.createState('British Columbia', 'BC', c.id);
        
        //Create SRC
        User u = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'System Administrator' limit 1];
        
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', c, s1);
        AccountTeamMember atm = new AccountTeamMember(AccountId = a.id, Assignment_Type__c = 'Named Lead Rep', Product_Group__c = pg.name, TeamMemberRole = 'Account Executive', userid = u.id);
        insert atm;
        
        Contact cont = TestGenerateData.createContact(a.id, c.id, s1.id);
        
        test.startTest();
        
        Opportunity theOpportunity = new Opportunity();
        theOpportunity.Name = 'The Opportunity';
        theOpportunity.StageName = 'Prospecting';
        theOpportunity.CloseDate = system.today();
        theOpportunity.AccountId = a.id;
        theOpportunity.pricebook2Id = theStandardPriceBookId;
        theOPportunity.sbqq__renewal__c = true;
        insert theOpportunity;

        sbqq__quote__c q = testGenerateData_q2c.createCPQQuote(theOpportunity.Id, a.id, null, null, cont.id, 'Draft', a.id, cont.id, a.id, cont.id, a.id, cont.id, theStandardPriceBookId, true);
        q.run_assignment__c = true;
        insert q;
        sbqq__quoteline__c ql = testgeneratedata_q2c.createQuoteLine(q.id, newproduct.id, 100);
        insert ql;
        
        List<sObject> toAssign = [select id, sbqq__quote__r.sbqq__account__c, sbqq__product__r.product_hierarchy__r.Assignment_Sales_Team__r.name from sbqq__quoteline__c where id = :ql.id limit 1];
        
        
        renewalAssignment_batch.reassignRenewalQuotes(1);
        
        test.stopTest();

    }
    
}
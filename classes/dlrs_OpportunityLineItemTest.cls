/**
 * Auto Generated and Deployed by the Declarative Lookup Rollup Summaries Tool package (dlrs)
 **/
@IsTest
private class dlrs_OpportunityLineItemTest
{
    @testSetup
    static void setup() {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskBeforeSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TaskAfterSwitch', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Activity_Territory_Assignment', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', false));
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
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contract', false));        
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', true));
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;
        upsert switches;
        
        Product_Group__c pg = TestGenerateData.createProductGroup('Test Prod Group');  
        Product_Interest__c pi = TestGenerateData.createProductInterest('ALL', pg.id);    
        
        system.debug('*** ldw test_RenewalQuote_Geo - pg = ' + pg.name); 
    
        id phDP = null;
        id phOI = null;
        id phIM = null;
        id phPM = null;
        
        List<Product_Hierarchy__c> phList = new List<Product_Hierarchy__c>();
        phList.add(TestGenerateData_Q2C.createProductHierarchy(0, 0, 0, 0, 'DPHierarchy', 'DPSegment', 'DPGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(1, 0, 0, 0, 'OIHierarchy', 'OISegment', 'OIGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(2, 0, 0, 0, 'IMHierarchy', 'IMSegment', 'IMGroup', pg.id));
        phList.add(TestGenerateData_Q2C.createProductHierarchy(3, 0, 0, 0, 'PMHierarchy', 'PMSegment', 'PMGroup', pg.id));
        insert phList;
        for (Product_Hierarchy__c ph : phList)
        {
            system.debug('*** ldw test_RenewalQuote_Geo product hierarchy ' + ph);
            
            if (ph.business_unit__c.startswith('Data Protection')) phDP = ph.id;
        	else if (ph.business_unit__c.startswith('Identity')) phOI = ph.id;
        	else if (ph.business_unit__c.startswith('Information')) phIM = ph.id;
        	else if (ph.business_unit__c.startswith('Platform')) phPM = ph.id;      
        }
        
        Id theStandardPriceBookId = Test.getStandardPricebookId();
        // Insert Pricebook
        PriceBook2 customPriceBook = new PriceBook2();
        customPriceBook.Name='Custom Pricebook';
        customPriceBook.IsActive=true;
        insert customPriceBook;
        
        Product2 newProduct = new Product2();
        newProduct.Name = 'TestProduct';
        newProduct.ProductCode = 'HOMESRCH' ;
        newProduct.isActive = true;
        newProduct.product_group__c = pg.name;
        newProduct.Product_Hierarchy__c = phpm;
        insert newProduct;
        
        system.debug('*** ldw test_RenewalQuote_Geo pg ' + pg.name);
        
        PricebookEntry thePricebookEntry = new PricebookEntry();
        thePricebookEntry.Pricebook2Id = theStandardPriceBookId;
        thePricebookEntry.Product2Id = newProduct.id;
        thePricebookEntry.UnitPrice = 1000;
        thePricebookEntry.IsActive = true;
        Insert thePricebookEntry;
        
        Country__c c = TestGenerateData.createCountryNull('Canada');
        State__c s1 = TestGenerateData.createState('British Columbia', 'BC', c.id);
        
        //Create users
        List<UserTerritory2Association> utList = [SELECT UserId, Territory2.Name, Territory2.DeveloperName, Territory2.Id, 
                                                  Territory2.ParentTerritory2.name, Territory2.Territory2Model.name, Territory2.Territory2TypeId
                                                  FROM UserTerritory2Association  
                                                  WHERE user.isActive = true and user.profile.name != 'nologon' 
                                                  and Territory2.territory2model.State = 'Active'
                          						  and Territory2.parentterritory2id != null 
                          						  and Territory2.parentterritory2.name like 'QST-%' limit 1
                                                 ];
        User u = [select id, name, primary_territory__c from user where id = :utlist[0].userid limit 1];	//where isactive = true and profile.name = 'System Administrator' and primary_territory__c != null limit 1];
        
        system.debug('*** ldw test_RenewalQuote_Geo - user = ' + u.id);
        
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', c, s1);

        Location__c loc = [select id from location__c where account__c = :a.id limit 1];
        Contact cont = TestGenerateData.createContact(a.id, c.id, s1.id);

        User u2 = [select id, name, primary_territory__c from user where isactive = true and profile.name = 'System Administrator' and id != :u.id limit 1];
                
        AccountTeamMember atm = new AccountTeamMember(AccountId = a.id, Assignment_Type__c = 'Named Lead Rep', Product_Group__c = pg.id, TeamMemberRole = 'Account Executive', userid = u2.id);
        insert atm;
        
        Test.startTest();

        Opportunity theOpportunity = new Opportunity();
        theOpportunity.Name = 'The Opportunity';
        theOpportunity.StageName = 'Prospecting';
        theOpportunity.CloseDate = system.today();
        theOpportunity.AccountId = a.id;
        theOpportunity.pricebook2Id = theStandardPriceBookId;
        theOpportunity.Territory2Id = utList[0].Territory2Id;
        theOpportunity.Account_Location__c = loc.id;
        theOPportunity.SBQQ__Renewal__c = true;
        theOpportunity.lock_Assignment__c = false;
        insert theOpportunity;
        
		sbqq__quote__c q = testGenerateData_q2c.createCPQQuote(theOpportunity.Id, a.id, null, null, cont.id, 'Draft', a.id, cont.id, a.id, cont.id, a.id, cont.id, theStandardPriceBookId, true);
        q.end_user_location__c = a.primary_end_user_location__c;
        insert q;
        
        sbqq__quoteline__c ql = testgeneratedata_q2c.createQuoteLine(q.id, newproduct.id, 100);
        insert ql;
    }
    
    @IsTest
    private static void testTrigger()
    {
        sbqq__quoteline__c ql = [select id from sbqq__quoteline__c limit 1];
		ql.sbqq__quantity__c = 1;
        update ql;        
        
        // Force the dlrs_OpportunityLineItemTrigger to be invoked, fails the test if org config or other Apex code prevents this.
        //dlrs.RollupService.testHandler(new OpportunityLineItem());
    }
}
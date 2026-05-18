@isTest
public class CPQ_Asset_Controller_Test {
    @isTest
    public static void controllerTest() {
        Test.startTest();
        
        insert new Trigger_Switch__c(Name = 'OpportunityHandler', Trigger_Function__c = false);
        insert new Trigger_Switch__c(Name = 'Dell_Opportunity_Integration', Trigger_Function__c = true);
        insert new Trigger_Switch__c(Name = 'QuoteLineTrigger', Trigger_Function__c = false);
        insert new Trigger_Switch__c(Name = 'Asset', Trigger_Function__c = false);

        Account a = createAccount();
        Contact c = createContact(a.Id);
        Opportunity o = createOpportunity(a.Id);
        
        OpportunityContactRole ocr = new OpportunityContactRole(
            OpportunityId = o.Id, 
            ContactId = c.Id
        );
        insert ocr;
        update o;

        User u = TestGenerateData.getUser();

        Product2 prdParent = new Product2(Name = 'Test Parent Product', Family = 'License');
        insert prdParent;

        Id priceBookId;
        for(priceBook2 priceBook : [select ID from Pricebook2 where IsStandard = TRUE]){
            priceBookId = priceBook.id;
        }
        SBQQ__Quote__c q = new SBQQ__Quote__c(
            Quote_Name__c = 'TestQuote123Test',
            Quote_Number__c = 'TestQuote123Test',
            Revision__c = 1,
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c = o.Id,
            SBQQ__SalesRep__c = u.Id,
            SBQQ__PricebookId__c = priceBookId,
            Active__c = true
        );
        insert q;

        SBQQ__QuoteLine__c qi1 = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = q.Id, 
            SBQQ__Product__c = prdParent.Id, 
            SBQQ__PricingMethod__c = 'List',
            SBQQ__Number__c = 1, 
            SBQQ__Quantity__c = 1, 
            Quote_Line_Type__c = 'Seed'
            
        );
        
        try {
          insert qi1;
        } catch (Exception e) {
            System.debug('Error inserting QuoteLine: ' + e.getMessage());
        }
       
        
        CPQ_Asset__c testCPQAsset = new CPQ_Asset__c(
            QuoteLine__c = qi1.Id, 
            Service_Tag__c = 'test', 
            Quantity__c = 100, 
            Quest_Product_Group__c = 'testPG'
        );
        insert testCPQAsset;
        asset aPB = createAsset(a.id, prdParent.id, 'pb100');
		
        PageReference testPage = Page.CPQ_Aseets_VF;
        testPage.getParameters().put('id', qi1.Id);
        Test.setCurrentPage(testPage);

        ApexPages.StandardController sc = new ApexPages.StandardController(qi1);
        CPQ_Asset_Controller testController = new CPQ_Asset_Controller(sc);

        // Call controller methods and assert expected behaviors
        testController.sortDirection = 'ASC';
        testController.sortBy();
        testController.searchBy();
        testController.getAssets();
        System.assertNotEquals(null, testController.assts, 'Assets should be populated.');
		testController.refreshfalg = DateTime.now().addMinutes(-5);
        testController.first();
        testController.last();
        testController.prev();
        testController.next();
        testController.pageRefresh();

        for (CPQ_Asset_Controller.AssetWrapper tempWrapper : testController.assts) {
            tempWrapper.selected = true;
        }

        testController.selectedRecords();
        testController.assignAssets();
        testController.DeleteExtAsset();
        
        Test.stopTest();
    }

    private static Account createAccount() {
        Account a = new Account(Name = 'Test Account');
        insert a;
        return a;
    }

    private static Contact createContact(Id accountId) {
        Contact c = new Contact(FirstName = 'Test', LastName = 'Contact', AccountId = accountId);
        insert c;
        return c;
    }

    private static Opportunity createOpportunity(Id accountId) {
        Opportunity o = new Opportunity(
            Name = 'Test Opportunity',
            StageName = '01 - Prospecting',
            Type = 'License',
            AccountId = accountId,
            CloseDate = System.today().addDays(14),
            Amount = 1000
        );
        insert o;
        return o;
    }
    public static asset createAsset(id accountId,
                                    id prodId,
                                    string assetName
                                   ){
                                       Asset a = new Asset();
                                       a.AccountId = accountID;
                                       a.Product2Id = prodId;
                                       a.Quantity = 2;
                                       a.Price = 300;
                                       a.PurchaseDate = Date.today();
                                       a.Status = 'Purchased';
                                       a.Description = 'Asset ' + prodId;
                                       a.Name = assetName;
                                       insert a; 
                                       
                                       system.debug('*** LDW HERE createAsset returning id ' + a.id + ' for product ' + prodId);
                                       return a;
                                   }

}
@isTest
public class CPQQuoteController_Test {
    public static User testUser = [Select Id, Name from User where Name = 'Quest Automation' Limit 1];
    @testSetup static void setup() {

        System.runAs( testUser){
            insert new Credentials__c(
                
                VAT_API_TOKEN__c='1F9D977C-A976-4423-A570-F107F327013D',
                VAT_API_URL__c='https://stage-api.quest.com/api/sfdc/getVATs',
                TAX_API_Key__c='96389B62-0723-491B-8F25-8FDCAF965745',
                Tax_Password__c='TAX_WEB_SERVICE',
                TAX_URL__c='https://stage-api.quest.com/tax/R12UAT?api_key=',
                Tax_UserName__c='DSG$569a'
            );
            
            insert new List<ServerUrl__c>{
                new ServerUrl__c(Name = 'AmazonCloudAttachmentIframe',ServerUrl__c = 'https://cfm-iframe.quest.com/QuoteOrder'),
                    new ServerUrl__c(Name = 'Webportal_CloudAttachment',ServerUrl__c = 'https://cfm.quest.com/encryptionservice')
                    };
                        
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
                Quote_Name__c = 'AuraTest',
                Siebel_Row_Id__c='AuraTest',
                Quote_Number__c = 'AuraTest',
                Revision__c= 1, 
                SBQQ__Primary__c = true,
                SBQQ__Opportunity2__c= opp.Id,
                Bill_To_Account__c=a.id,
                Ship_To_Account__c=a.id,
                Active__c=true,
                Business_Unit__c = 'Quest',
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
            
            pse__Proj__c project = new pse__Proj__c();
            project.Name = 'Test project';
            project.pse__Billing_Type__c = 'Time and Materials';
            project.pse__Is_Active__c = TRUE;
            project.pse__Opportunity__c = opp.Id;
            
            insert project;
            
            
            SBQQ__QuoteTemplate__c qstTemp = new SBQQ__QuoteTemplate__c(Name = 'Quest');            
            insert qstTemp;
            SBQQ__QuoteTemplate__c qstFed = new SBQQ__QuoteTemplate__c(Name = 'Federal');            
            insert qstFed;
            
           
            List<BUbasedTemplateMap__c> settings = new List<BUbasedTemplateMap__c>();
            settings.add(new BUbasedTemplateMap__c(Name='Quest', Template_Id__c=qstTemp.Id));
            settings.add(new BUbasedTemplateMap__c(Name='Federal', Template_Id__c=qstFed.Id));
            insert settings;
        }
    }
    
    static testMethod void testbtnEnabledForStatus() {
        
        
        List<String> btns = new List<String>{'Get_Tax_Enabled__c', 'Get_VAT_Enabled__c'};
            
            Map<String, Boolean> result = CPQQuoteController.btnEnabledForStatus(btns, 'Draft');
        
        System.assertEquals(true, result.get('Get_Tax_Enabled__c'));
        System.assertEquals(true, result.get('Get_VAT_Enabled__c'));
        
    }
    
    
    static testMethod void testCloudAttachmentsUrl() {
        
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'AuraTest' LIMIT 1];
        //System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testVatUpdateSuccess"');
        
        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];
            
            Test.setMock(HttpCalloutMock.class, new CPQ_CloudAttachment_RESTcall_Test()); 
            
            Test.startTest();
            
            
            String url = CPQQuoteController.CloudAttachmentsUrl(quote.Id);
            
            Test.stopTest();
            
            System.assertEquals('https://cfm-iframe.quest.com/QuoteOrder?token=null', url);
            
        }
    }
    
    static testMethod void testIsIAMOrgOnQuoteWithSIMOrSTSProduct() {
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'AuraTest' LIMIT 1];
        //System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testVatUpdateSuccess"');
        
        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];
            
            
            Test.startTest();
            
            Boolean result = CPQQuoteController.isIAMOrgOnQuoteWithSIMOrSTSProduct(quote.Id, '84 - United States');
            
            Test.stopTest();
            
            System.assertEquals(false, result);
            
        }
    }
    
    static testMethod void testGetVAT() {
        
        VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'AuraTest' LIMIT 1];
        //System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testVatUpdateSuccess"');
        
        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];
            
            
            Test.startTest();
            
            CPQQuoteController.Response res = CPQQuoteController.GetVAT(quote.Id);
            
            Test.stopTest();
            
            System.assertEquals(true, res.success);
            
        }
        
    }

    static testMethod void testGetTax() {
        
        VatApi.TEST_ENABLED = true;
        VatApi.TEST_SUCCESS = true;
        
        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'AuraTest' LIMIT 1];
        
        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];
            
            
            Test.startTest();
            
            CPQQuoteController.Response res = CPQQuoteController.GetTax(quote.Id);
            
            Test.stopTest();
            
        }
        
    }


	static testMethod void testGetProjectCloudAttachment() {
        pse__Proj__c project = [SELECT Id FROM pse__Proj__c LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new CPQ_CloudAttachment_RESTcall_Test()); 
        
        Test.startTest();
        String url = CPQQuoteController.getProjectCloudAttachment(project.Id);
        Test.stopTest();
        
        System.assertEquals('https://cfm-iframe.quest.com/QuoteOrder?token=null', url);
    }
    
    static testMethod void testLanguageMap() {
		List<QuoteDocLanguageMap__mdt> lmap = CPQQuoteController.getLanguageMap();
        
    }
    
    static testMethod void testDocGeneration() {
		List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'AuraTest' LIMIT 1];
        
        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];
            
            
            Test.startTest();
            
            String batchId = CPQQuoteController.generateDocument(quote.Id, 'en_US', 'English - United States', 'preview');
            
            CPQQuoteController.checkGenerateStatus((Id)batchId, quote.Id);

            Test.stopTest();
            
        }
        
    }
}
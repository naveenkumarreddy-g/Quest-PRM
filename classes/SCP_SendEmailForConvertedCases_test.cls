@istest(seealldata=false)
Public class SCP_SendEmailForConvertedCases_test
{
    
    @TestSetup
    static void setupData()
    {
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        Account acct = TestGenerateData_Q2C.createAccount('Linnae\'s Cakes', '123 main', 'Mustang', s.id, '73064', ctry.id, 'EU100');
        insert acct;

        Contact con = TestGenerateData_Q2C.createContact('Linnae', 'Wright', acct.id);
        con.Email = 'linnae.wright@quest.com';
        insert con;
        
        
        // create pricebook, entry, products, assets
        Pricebook2 pb = SCP_TestDataFactory.getStandardPricebook();
        List<Product2> products = SCP_TestDataFactory.getProducts(1, true);
        List<PricebookEntry> pbEntries = SCP_TestDataFactory.getPriceBookEntry(pb.Id, products[0].Id, 1, true);

        // create support proudcts
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
		
		// get one of each type of support product attribute and needed cases 
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, con.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 1, true);
    }

    public static testMethod void test_ByIdDebugModeOn()
    {
        Contact con = [select id from contact where firstname = 'Linnae' limit 1];
		Case c = [select id from case where contactid =: con.id limit 1];
        
        id caseId = c.id;	//'5002f00000APgpjAAD';
        id testContactId = con.id;	//'0032f00000bZtMDAA0';
        boolean debugOnly = true;
        string fromAddr = 'support@quest.com';
        id orgWideEmailId = SCP_SendEmailForConvertedCases_batch.getFromEmailAddress(fromAddr);
        string templateName = 'SCP External Migrated Case Notification VF Template';
        id templateId = SCP_SendEmailForConvertedCases_batch.getTemplateId(templateName);
        
		test.starttest();
        
        SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byId(new list<id>{caseId}, orgWideEmailId, templateId, debugOnly, testContactId);
        
        test.stoptest();  
    }

    public static testMethod void test_ById()
    {
        Contact con = [select id from contact where firstname = 'Linnae' limit 1];
		Case c = [select id from case where contactid =: con.id limit 1];
        
        id caseId = c.id;	//'5002f00000APgpjAAD';
        id testContactId = null;	//con.id;	//'0032f00000bZtMDAA0';
        boolean debugOnly = false;
        string fromAddr = 'support@quest.com';
        id orgWideEmailId = SCP_SendEmailForConvertedCases_batch.getFromEmailAddress(fromAddr);
        string templateName = 'SCP External Migrated Case Notification VF Template';
        id templateId = SCP_SendEmailForConvertedCases_batch.getTemplateId(templateName);
        
		test.starttest();
        
        SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byId(new list<id>{caseId}, orgWideEmailId, templateId, debugOnly, testContactId);
        
        test.stoptest();  
    }

    public static testMethod void test_ByIdNoContact()
    {
        Contact con = [select id from contact where firstname = 'Linnae' limit 1];
		Case c = [select id from case where contactid =: con.id limit 1];
        con.Email = '';
        update con;
        
        id caseId = c.id;	//'5002f00000APgpjAAD';
        id testContactId = null;	//con.id;	//'0032f00000bZtMDAA0';
        boolean debugOnly = false;
        string fromAddr = 'support@quest.com';
        id orgWideEmailId = SCP_SendEmailForConvertedCases_batch.getFromEmailAddress(fromAddr);
        string templateName = 'SCP External Migrated Case Notification VF Template';
        id templateId = SCP_SendEmailForConvertedCases_batch.getTemplateId(templateName);
        
		test.starttest();
        
        SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byId(new list<id>{caseId}, orgWideEmailId, templateId, debugOnly, testContactId);
        
        test.stoptest();  
    }

    public static testMethod void test_ByWhereDebugModeOn()
    {
        Contact con = [select id from contact where firstname = 'Linnae' limit 1];
		Case c = [select id from case where contactid =: con.id limit 1];
        
        id caseId = c.id;	//'5002f00000APgpjAAD';
        id testContactId = con.id;	//'0032f00000bZtMDAA0';
        boolean debugOnly = true;
        string fromAddr = 'support@quest.com';
        id orgWideEmailId = SCP_SendEmailForConvertedCases_batch.getFromEmailAddress(fromAddr);
        string templateName = 'SCP External Migrated Case Notification VF Template';
        id templateId = SCP_SendEmailForConvertedCases_batch.getTemplateId(templateName);
        
		test.starttest();
        
        SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byWhere('id = \'' + c.id + '\'', orgWideEmailId, templateId, debugOnly, testContactId);
        
        test.stoptest();  
    }
    
    public static testMethod void test_DefaultQueryDebugModeOn()
    {
        Contact con = [select id from contact where firstname = 'Linnae' limit 1];
		Case c = [select id from case where contactid =: con.id limit 1];
        
        id caseId = c.id;	//'5002f00000APgpjAAD';
        id testContactId = con.id;	//'0032f00000bZtMDAA0';
        boolean debugOnly = true;
        string fromAddr = 'support@quest.com';
        id orgWideEmailId = SCP_SendEmailForConvertedCases_batch.getFromEmailAddress(fromAddr);
        string templateName = 'SCP External Migrated Case Notification VF Template';
        id templateId = SCP_SendEmailForConvertedCases_batch.getTemplateId(templateName);
        
		test.starttest();
        
        SCP_SendEmailForConvertedCases_batch.sendFirstEmail(orgWideEmailId, templateId, debugOnly, testContactId);
        
        test.stoptest();  
    }
    
    
    public static testMethod void test_Errors()
    {
        Contact con = [select id from contact where firstname = 'Linnae' limit 1];
		Case c = [select id from case where contactid =: con.id limit 1];
        
        id caseId = c.id;	//'5002f00000APgpjAAD';
        id testContactId = con.id;	//'0032f00000bZtMDAA0';
        boolean debugOnly = true;
        string fromAddr = 'support@quest.com.invalid';
        id orgWideEmailId = null;
        try {
            orgWideEmailId = SCP_SendEmailForConvertedCases_batch.getFromEmailAddress(fromAddr);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('cannot find org wide'), 'Org Wide missing msg');   
        }
        
		fromAddr = 'support@quest.com';
        orgWideEmailId = SCP_SendEmailForConvertedCases_batch.getFromEmailAddress(fromAddr);
        
        string templateName = 'SCP External Migrated Case Notification VF Template BLAH';
        id templateId = null;
        try {
            templateId = SCP_SendEmailForConvertedCases_batch.getTemplateId(templateName);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('cannot find email template'), 'Template missing msg');   
        }
        templateName = 'SCP External Migrated Case Notification VF Template';
        templateId = SCP_SendEmailForConvertedCases_batch.getTemplateId(templateName);
        
		test.starttest();
        
        try {
            SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byId(new list<id>{caseId}, null, templateId, debugOnly, testContactId);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Org Wide Email Id is required'), 'org wide email missing');   
        }   
        try {
            SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byId(new list<id>{caseId}, orgWideEmailId, null, debugOnly, testContactId);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Template Id is required'), 'template missing');   
        }            
        try {
            SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byId(null, orgWideEmailId, templateId, debugOnly, testContactId);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('List of Case Ids is required'), 'case id missing');   
        }            

        
        try {
            SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byWhere('id = \'' + c.id + '\'', null, templateId, debugOnly, testContactId);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Org Wide Email Id is required'), 'org wide email missing');   
        }   
        try {
            SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byWhere('id = \'' + c.id + '\'', orgWideEmailId, null, debugOnly, testContactId);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Template Id is required'), 'template missing');   
        }            
        try {
            SCP_SendEmailForConvertedCases_batch.sendFirstEmail_byWhere(null, orgWideEmailId, templateId, debugOnly, testContactId);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Where clause is required'), 'where is missing');   
        }            


        try {
            SCP_SendEmailForConvertedCases_batch.sendFirstEmail(null, templateId, debugOnly, testContactId);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Org Wide Email Id is required'), 'org wide email missing');   
        }   
        try {
            SCP_SendEmailForConvertedCases_batch.sendFirstEmail(orgWideEmailId, null, debugOnly, testContactId);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Template Id is required'), 'template missing');   
            SCP_SendEmailForConvertedCases_batch.LogError(ex, 'SCP_SendFirstEmail', 'Error procssing case ' + caseId);
        }            

        test.stoptest();  
    }    
}
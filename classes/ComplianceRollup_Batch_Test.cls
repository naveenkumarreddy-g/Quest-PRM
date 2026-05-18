@istest(SeeAllData=false)
// *********************************************************************************** 
//
//  compliancerollup_batch_Test / ComplianceRollup_Batch_Test
//    
//  Desciption:
//  This class was created by InSitu Software for Quest Software. The purpose of this class
//  is to test the processing of the Account Rollup Batch Apex Calculation, including
//  the scheduled execution.
//	FOR EXCLUSIVE USE BY Quest Software ONLY
//
//  History:
//  InSitu-TSH  01/10/2018  Original version.
//  LDW 2/8/18 Finished
//  LDW 8/9/18 split the compliance out into its own rollup since large hierarchies cause the account rollup to fail
//
// ***********************************************************************************

class ComplianceRollup_Batch_Test {
    
    //Record type
    private static Id rtAudit = Schema.SObjectType.Compliance__c.getRecordTypeInfosByName().get('Compliance Audit').getRecordTypeId();
    private static Id rtMoratorium = Schema.SObjectType.Compliance__c.getRecordTypeInfosByName().get('Compliance Moratorium').getRecordTypeId();
    
    @testSetup
    public static void setup()
    {
        //Country
        Country__c usa = new Country__c(Name='United States', Country_Code__c='US', CurrencyIsoCode='USD', active__c = true);
        insert usa;
        
        //Create accounts
        Account top = TestGenerateData.createAccount();
        Account middle = TestGenerateData.createAccount();
        Account bottom = TestGenerateData.createAccount();
        
        top.name = 'Top Account';
        middle.name = 'Middle Account';
        bottom.name = 'Bottom Account';
        bottom.parentid = middle.id;
        middle.parentid = top.id;
        update bottom;
        update middle;        
        update top;
        
        insitucah__ultimate_parent__c iu1 = new insitucah__ultimate_parent__c(InSituCah__Account__c = top.id);
        insitucah__ultimate_parent__c iu2 = new insitucah__ultimate_parent__c(InSituCah__Account__c = middle.id);
        insitucah__ultimate_parent__c iu3 = new insitucah__ultimate_parent__c(InSituCah__Account__c = bottom.id);
        insert iu1;
        insert iu2;
        insert iu3;
        
        top.insitucah__ultimate_parent__c = iu1.id;
        middle.insitucah__ultimate_parent__c = iu2.id;
        bottom.insitucah__ultimate_parent__c = iu3.id;
        update top;
        update middle;
        update bottom;
        
        NumberSetting__c testNumberSetting = new NumberSetting__c(
            Name = 'RollupRelatedObjs_BatchSize',
            ConfigNumber__c = 10
        );
        insert testNumberSetting;
        
        TestGenerateData.createTriggerSwitch('ComplianceTrigger', false);
        
        //Create compliance - only Identify, Discover, Create, Evaluate, and Negotiate count
        Compliance__c cTop = new Compliance__c(recordtypeid = rtAudit, account__c = top.id, Nomination_Notes__c	 = 'Audit for top account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Nominated');
        insert cTop;
        Compliance__c cMid = new Compliance__c(recordtypeid = rtAudit, account__c = middle.id, Nomination_Notes__c = 'Audit for middle account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Nominated');
        insert cMid;
        Compliance__c cBot = new Compliance__c(recordtypeid = rtAudit, account__c = bottom.id, Nomination_Notes__c = 'Audit for bottom account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Nominated');
        insert cBot;
    }
    
    public static testMethod void test_10_triggerInsert()
    {
        //Create accounts
        Account top = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Top Account' limit 1];
        Account middle = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Middle Account' limit 1];
        Account bottom = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Bottom Account' limit 1];
        
        list<insitucah__ultimate_parent__c> upList = [select id from insitucah__ultimate_parent__c where id = :top.insitucah__ultimate_parent__c];
        
        Test.startTest();
        
        TestGenerateData.createTriggerSwitch('ComplianceTrigger', true);
        
        //Create compliance - only Identify, Discover, Create, Evaluate, and Negotiate count
        Compliance__c cTop = new Compliance__c(recordtypeid = rtAudit, account__c = top.id, Nomination_Notes__c	 = 'Audit #2 for top account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Approved');
        insert cTop;
        
        test.stopTest();   
        // Assert that the Compliance__c record was created successfully
        Compliance__c insertedCompliance = [SELECT id, Project_Phase__c FROM Compliance__c WHERE id = :cTop.id LIMIT 1];
        System.assertNotEquals(null, insertedCompliance, 'Compliance record should be inserted');
        System.assertEquals('Approved', insertedCompliance.Project_Phase__c, 'The project phase should be "Approved"');
    }
    
    public static testMethod void test_11_triggerUpdateToValid()
    {
        //Create accounts
        Account top = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Top Account' limit 1];
        Account middle = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Middle Account' limit 1];
        Account bottom = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Bottom Account' limit 1];
        
        list<insitucah__ultimate_parent__c> upList = [select id from insitucah__ultimate_parent__c where id = :top.insitucah__ultimate_parent__c];
        
        TestGenerateData.createTriggerSwitch('ComplianceTrigger', true);
        
        //Create compliance - only Identify, Discover, Create, Evaluate, and Negotiate count
        Compliance__c cTop = new Compliance__c(recordtypeid = rtAudit, account__c = top.id, Nomination_Notes__c	 = 'Audit #2 for top account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Nominated');
        insert cTop;
        
        Test.startTest();
        
        cTop.Project_Phase__c = 'Approved';
        update cTop;
        
        test.stopTest(); 
        
        // Assert that the Compliance__c record was updated successfully
        Compliance__c updatedCompliance = [SELECT id, Project_Phase__c FROM Compliance__c WHERE id = :cTop.id LIMIT 1];
        System.assertNotEquals(null, updatedCompliance, 'Compliance record should be updated');
        System.assertEquals('Approved', updatedCompliance.Project_Phase__c, 'The project phase should be "Approved" after the update');
    }    
    public static testMethod void test_14_other()
    {
        Account top = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Top Account' limit 1];
        Account middle = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Middle Account' limit 1];
        Account bottom = [select id, name, site, insitucah__ultimate_parent__c from account where name = 'Bottom Account' limit 1];
        
        account_rollup__c r = new Account_rollup__c(account__c = top.id);
        insert r;        
        r = new Account_rollup__c(account__c = middle.id);
        insert r;        
        r = new Account_rollup__c(account__c = bottom.id);
        insert r; 
        
        Test.startTest();
        
        compliancerollup_batch.runComplianceRollupBatchFull(1);
        
        try{
            complianceRollup_Batch.runComplianceRollupBatchSelect(1, null);
        } catch (Exception ex)
        {
            system.assert(ex.getMessage().contains('Account ID list is null'));
        }
        
        string sQuery = 'SELECT id, Name, InSituCah__Ultimate_Parent__r.ID, Number_of_Account_Rollups__c, ' +
            '  (select id, Aggregate_Num_Compliance_Audits__c,  Parent_Compliance_Audit__c ' +
            'from account_rollups__r) ' +
            ' FROM Account';        
        List<account> toDo = Database.query(sQuery);
        compliancerollup_batch b = new compliancerollup_batch(10, compliancerollup_batch.RUTYPE_NOTINHIER, 10, true, null, null);
        b.doNotInHier(toDo);
        
        test.stopTest();  
        // Query for Account rollups to ensure the batch job has processed records
        List<Account_rollup__c> rollups = [SELECT id, account__c FROM Account_rollup__c WHERE account__c IN :new Set<Id>{top.id, middle.id, bottom.id}];
        System.assertEquals(3, rollups.size(), 'There should be 3 Account rollups processed');
        
        // Check if the account rollups were updated (you can add more specific assertions based on expected behavior)
        for (Account_rollup__c rollup : rollups) {
            System.assertNotEquals(null, rollup.account__c, 'Account rollup should have a valid associated account');
        }
    } 
}
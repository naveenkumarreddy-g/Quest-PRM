@istest(SeeAllData=false)
public class AccountHierarchy_batch_test {
    
    private static id parentId = null;
    private static id childId = null;
    private static id stateId = null;
    private static id countryId = null;
    
    private static void setup(string currencyCode)
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));             // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));           // if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));    // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));         // if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));       // Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Account_Territory_Assignment', false));
        upsert switches;
                     
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        countryId = ctry.id;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', countryId);    
        insert s;
        stateId = s.id;
        
        Account parent = TestGenerateData_Q2C.createAccount('parent account', '123 main', 'Mustang', stateId, '73064', countryId, 'PARENT100');
        insert parent;
        parentId = parent.id;
        
        Account child = TestGenerateData_Q2C.createAccount('child account', '999 main', 'Mustang', stateId, '73064', countryId, 'CHILD100');
        child.parentid = parentid;
        insert child;
        childId = child.id;
    }
    
    private static testmethod void test1()
    {
        //Create test records
        setup('USD');

        test.startTest();

        List<id> acctList = new list<id>();
        acctList.add(childId);
        AccountHierarchy_batch.updateAccountHierarchy(acctList);
        
        Test.stopTest();
    }  
    
    private static testmethod void test1a()
    {
        //Create test records
        setup('USD');

        test.startTest();

        AccountHierarchy_batch.updateAccountHierarchy(null);
        
        Test.stopTest();
    }  

    private static testmethod void test2()
    {
        //Create test records
        setup('USD');

        test.startTest();

        AccountHierarchy_batch.runBatch(10, null, AccountHierarchy_batch.runType.missing_parent);
        
        Test.stopTest();
    }      
    
    private static testmethod void test3()
    {
        //Create test records
        setup('USD');

        test.startTest();

        AccountHierarchy_batch.runBatch(10, null, AccountHierarchy_batch.runType.domestic_ult);
        
        Test.stopTest();
    }  
    
    private static testmethod void test3b()
    {
        //Create test records
        setup('USD');

        test.startTest();

        AccountHierarchy_batch.runBatch(10, null, AccountHierarchy_batch.runType.global_ult);
        
        Test.stopTest();
    }  
    
    private static testmethod void test4()
    {
        //Create test records
        setup('USD');

        test.startTest();

        AccountHierarchy_batch.runBatch(10, null, AccountHierarchy_batch.runType.all);
        
        Test.stopTest();
    }  
    
    private static testmethod void test5()
    {
        //Create test records
        setup('USD');

        test.startTest();

        try {
            AccountHierarchy_batch.runBatch(10, null, null);
        } catch (Exception ex)
        { }
        
        Test.stopTest();
    } 

    public static testMethod void testAccount_Rollup_Sched() 
    {
        Test.startTest();
        
        // Run the scheduled job at midnight Sept. 3rd. 2022  
        String CRON_EXP = '0 0 0 3 9 ? 2024';
        String jobId = System.schedule('testScheduledUPCalc', CRON_EXP, new AccountHierarchy_scheduler());
        
        // Get the information from the CronTrigger API object  
        CronTrigger ct = [SELECT id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        
        // Verify the expressions are the same  
        System.assertEquals(CRON_EXP, ct.CronExpression);
        
        // Verify the job has not run  
        System.assertEquals(0, ct.TimesTriggered);
        
        // Verify the next time the job will run  
        System.assertEquals('2024-09-03 00:00:00', String.valueOf(ct.NextFireTime));
        Test.stopTest();
    }//testAccount_Rollup_Sched
}
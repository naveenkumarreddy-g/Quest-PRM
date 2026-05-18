@isTest
Private class NamedAccountAssignmentbatch_Test {
    

    static testMethod void test_byaccountid() {
 	
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', null, 'United States', 'Oklahoma', '10000', '');
        Territory2 t = [select id from territory2 where territory2.territory2model.state = 'Active' limit 1];
 		insert new ObjectTerritory2Association(objectId = a.id, Territory2Id = t.id, AssociationCause = 'Territory2Manual');

		test.starttest();        
        NamedAccountAssignmentBatch.createBatch_byAccountId(1, new set<id>{a.id});
        test.stopTest();
    }
    
    static testMethod void test_byterritoryid() {
 	
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', null, 'United States', 'Oklahoma', '10000', '');
        Territory2 t = [select id from territory2 where territory2.territory2model.state = 'Active' limit 1];
 		insert new ObjectTerritory2Association(objectId = a.id, Territory2Id = t.id, AssociationCause = 'Territory2Manual');

		test.starttest();        
        NamedAccountAssignmentBatch.createBatch_byTerritoryId(1, new set<id>{t.id});
        test.stopTest();
    }
    
    static testMethod void test_byminutes() {
 	
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', null, 'United States', 'Oklahoma', '10000', '');
        Territory2 t = [select id from territory2 where territory2.territory2model.state = 'Active' limit 1];
 		insert new ObjectTerritory2Association(objectId = a.id, Territory2Id = t.id, AssociationCause = 'Territory2Manual');

		test.starttest();        
        NamedAccountAssignmentBatch.createBatch_byPreviousMinutes(1, 15);
        test.stopTest();
    }    

    static testMethod void test_byhours() {
 	
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', null, 'United States', 'Oklahoma', '10000', '');
        Territory2 t = [select id from territory2 where territory2.territory2model.state = 'Active' limit 1];
 		insert new ObjectTerritory2Association(objectId = a.id, Territory2Id = t.id, AssociationCause = 'Territory2Manual');

		test.starttest();        
        NamedAccountAssignmentBatch.createBatch_byPreviousHours(1, 1);
        test.stopTest();
    }    
 
    static testMethod void test_allAccounts() {
 	
        Account a = TestGenerateData.createAccount('Test Account', 'Commercial', null, 'United States', 'Oklahoma', '10000', '');
        Territory2 t = [select id from territory2 where territory2.territory2model.state = 'Active' limit 1];
 		insert new ObjectTerritory2Association(objectId = a.id, Territory2Id = t.id, AssociationCause = 'Territory2Manual');

		test.starttest();        
        NamedAccountAssignmentBatch.createBatch_forAllAccounts(1);
        test.stopTest();
    } 
    
    public static testMethod void testschedule() {
        insert new NamedAccountBatchJob__c(name = 'settings', batch_size__c = 1, query_minutes__c = 30);
        
        Test.StartTest();
        NamedAccountAssignmentbatchscheduler2 sh1 = new NamedAccountAssignmentbatchscheduler2();
        String sch = '0 0 23 * * ?'; system.schedule('Test Territory Check', sch, sh1); 
        Test.stopTest(); 
    }

}
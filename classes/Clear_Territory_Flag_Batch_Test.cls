@isTest(SEEALLDATA=False)

public class Clear_Territory_Flag_Batch_Test {
    
    @testSetup
    static void setup(){
        
         Id DefaultAccountRecordType = 
            Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Default_Account_Record_Type').getRecordTypeId();
        
        Account ac = new Account();
        ac.Name = 'Test Account';
        ac.RecordTypeId = DefaultAccountRecordType;
        insert ac;
        
        Opportunity o = new Opportunity();
        o.AccountId = ac.id;
        o.Name = 'Test Opportunity';
        o.StageName = '01 - Prospecting';
        o.CloseDate = date.today();
        //o.Territory_Update_Flag__c = True;
        insert o;
       o.Territory_Update_Flag__c = true;
        update o;
    }
    
    static testMethod void testMethod1()
    {
        //LDW 6/28/18 this fails to deploy with proper code coverage because it's relying on finding an existing record in PROD to use for test.
        //Not the way to write a test class.  Need to create a record in the situation that tests the code.
        //
        
        Account a = [select id, name from account where recordtype.name = 'Default Account Record Type' limit 1];   // TestGenerateData.createAccount();
       /* Opportunity o = TestOpportunity.createOpportunity(a.id);
        o.Territory_Update_Flag__c = true;
        update o; */

        //Verify
        List<Opportunity> st=new List<Opportunity>([Select id , Name , Territory_Update_Flag__c 
                                                    from Opportunity where Territory_Update_Flag__c = true and lastmodifieddate=today ]);
        system.debug('*** ldw ' + st);
        
        Test.startTest();
        
        Database.BatchableContext BC;
        Clear_Territory_Flag_Batch b = new  Clear_Territory_Flag_Batch();
        
        database.executeBatch(b,500);
        ID myBatchJobIDTask = database.executebatch(b);
        
        Test.stopTest();
        
    }
}
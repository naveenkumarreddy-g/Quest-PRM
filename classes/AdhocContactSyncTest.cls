@IsTest
private class AdhocContactSyncTest {

    @TestSetup
    static void makeData(){

        Country__c usa = new Country__C(name = 'United States', active__c = true);
        insert usa;
        State__c ok = new State__C(name = 'Oklahoma', country__c = usa.id);
        insert ok;
        Country__c mexico = new Country__C(name = 'Mexico', active__c = true);
        insert mexico;
        
        insert new ServerUrl__c(
	        Name='AdhocContactSyncToSiebel',            
            ServerUrl__c='https://stage3-boomi.quest.com/ws/simple/getSFContactToSiebel',
            APIKey__c='45000'
        );
        
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c (Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false)
        };
        insert triggerSwitch;

        Account acc = new Account(Name = 'Test', billingcity = 'Aliso Viejo', Phone = '235-345-4564', billingpostalcode = '75043', Siebel_Row_Id__c = '1-AX4BC4',
                                 billingstreet = '123 main', billingstate = 'Oklahoma', billingcountry = 'United States');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'testLDW';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        con.phone = '405-555-1212';
        con.email = 'test@test.com.invalid';
        insert con;
    }

    testmethod static void testContactSync() {

        test.startTest();

        Contact c = [select id, firstname, lastname, phone, email, Siebel_Row_Id__c, Account_Siebel_Row_Id__c,
                         account.name, account.phone, account.billingstreet, account.billingcity,
                         account.billingstate, account.billingcountry,
                         account.billingpostalcode
                     from contact where firstName = 'testLDW' limit 1];
        List <id> lst = new List<Id>();
        lst.add(c.id);
        
        AdhocContactSync.invokedByTestClass=true;
        AdhocContactSync.ContactSync(lst);
        
        AdhocContactSync.adhocContactSyncResponseDto dto = new AdhocContactSync.adhocContactSyncResponseDto();
        string s = dto.errorcode;
        s = dto.errormessage;
        s = dto.sfdcid;
        s = dto.result;
        s = dto.Status;
        s = dto.siebelrowid;
        integer i = dto.statusCode;
        AdhocContactSync.validate(c);
        AdhocContactSync.logError(c.id, 'this is the msg', 'this is the request string', 'some stack trace', 'adhoc contact sync', 'https://something');
        test.stopTest();
            
    }
    
    testmethod static void testContactSync2() {

        test.startTest();

        Contact c = [select id, firstname, lastname, phone, email, Siebel_Row_Id__c, Account_Siebel_Row_Id__c,
                         account.name, account.phone, account.billingstreet, account.billingcity,
                         account.billingstate, account.billingcountry,
                         account.billingpostalcode
                     from contact where firstName = 'testLDW' limit 1];
        c.Siebel_Row_Id__c = '1-abcde';
        update c;
        
        List <id> lst = new List<Id>();
        lst.add(c.id);
        
        AdhocContactSync.invokedByTestClass=true;
        AdhocContactSync.ContactSync(lst);
        
        AdhocContactSync.adhocContactSyncResponseDto dto = new AdhocContactSync.adhocContactSyncResponseDto();
        string s = dto.errorcode;
        s = dto.errormessage;
        s = dto.sfdcid;
        s = dto.result;
        s = dto.Status;
        s = dto.siebelrowid;
        integer i = dto.statusCode;
        AdhocContactSync.validate(c);
        AdhocContactSync.logError(c.id, 'this is the msg', 'this is the request string', 'some stack trace', 'adhoc contact sync', 'https://something');
        test.stopTest();
            
    }
        
    testmethod static void testContactSync_cannotfind() {

        test.startTest();

        list<id> lst = new list<id>{ '003140000000000000' };
        
        AdhocContactSync.invokedByTestClass=true;
        AdhocContactSync.ContactSync(lst);
        
        test.stopTest();
            
    }    
    
    testmethod static void testContactSync_validation() {

        test.startTest();

        account a = [select id, billingstate, billingcountry from account where name = 'Test' limit 1];
        a.billingstate = '';
        update a;
        
        Contact c = [select id, firstname, lastname, phone, email, Siebel_Row_Id__c, Account_Siebel_Row_Id__c,
                         account.name, account.phone, account.billingstreet, account.billingcity,
                         account.billingstate, account.billingcountry,
                         account.billingpostalcode
                     from contact where firstName = 'testLDW' limit 1];
        List <id> lst = new List<Id>();
        lst.add(c.id);
        
        AdhocContactSync.validate(c);
        
        test.stopTest();
            
    }    
    
    testmethod static void testContactSync_validation2() {

        test.startTest();

        account a = [select id, billingstate, billingcountry from account where name = 'Test' limit 1];
        a.billingstate = '';
        a.billingcountry = 'Mexico';
        update a;
        
        Contact c = [select id, firstname, lastname, phone, email, Siebel_Row_Id__c, Account_Siebel_Row_Id__c,
                         account.name, account.phone, account.billingstreet, account.billingcity,
                         account.billingstate, account.billingcountry,
                         account.billingpostalcode
                     from contact where firstName = 'testLDW' limit 1];
        List <id> lst = new List<Id>();
        lst.add(c.id);
        
        AdhocContactSync.validate(c);
        
        test.stopTest();
            
    }      
}
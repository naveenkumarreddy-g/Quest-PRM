@isTest(seeAllData=false) 
private class TestAccountHelper
{
    static testMethod void testAccountHelperclass()
    {
        List<Account> lstAcct = new List<Account>();
        
        Account a = new Account();
        a.Name = 'test01202012';
        a.Company_Type__c = 'Global System Integrator';
        Account a1 = new Account();
        a1.name= 'test012020121';
    
        lstAcct.add(a);
        lstAcct.add(a1);
        
        insert lstAcct;
        
        //Commenting the below lines as Dell references on Account are marked for deprecation as part of the ticket 'User Story 7353: Account Object: Deprecate Dell references' by ETG Team.
        //  Test updateAffinityModifiedUser
        /*lstAcct[0].Dell_Affinity_Id__c = '123456789';
        update lstAcct[0];*/
    }
    
    static testMethod void testMerge()
    {
        
        Country__c c = new Country__C(name = 'United States', active__c = true);
        insert c;
        State__c s = new State__C(name = 'Oklahoma', country__c = c.id);
        insert s;
        
        Account a1 = TestGenerateData.createAccount('Top Account 1', 'Commercial', c, s);
        Account a2 = TestGenerateData.createAccount('Top Account 2', 'Commerical', c, s);
        Contact c1 = TestGenerateData.createcontact(a1.id, 'Bob', 'BoBob', 'BobBobBoBob@BananaFana.com');
        Contact c2 = TestGenerateData.createContact(a2.id, 'Tim', 'BoBim', 'TimTimBoBim@BananaFana.com');
        
        test.startTest();
        
        merge a1 a2;
        
        test.stopTest();
        
        For (contact tmp : [select id, accountid from contact where id = :c1.id or id = :c2.id])
        {
            system.assert(tmp.accountId == a1.id, 'Contact should be associated to winning account a1');
        }
    }
    
    static testMethod void testMerge2()
    {
     
            insert new Credentials__c(BoomiAccountMergeEndPoint__c='https://ALV01EDG01dev.quest.com/ws/simple/',
                    BoomiAccountSyncEndPoint__c='https://ALV01EDG01dev.quest.com/ws/simple/',
                    BoomiContactSyncEndPoint__c='https://ALV01EDG01dev.quest.com/ws/simple/',
                    BoomiLastModifiedUserAlias__c='https://ALV01EDG01dev.quest.com/ws/simple/',
                    TAX_API_Key__c='96389B62-0723-491B-8F25-8FDCAF965745',
                    Tax_Password__c='TAX_WEB_SERVICE',
                    TAX_URL__c='https://stage-api.quest.com/tax/R12UAT?api_key=',
                    Tax_UserName__c='DSG$569a',
                    VAT_API_TOKEN__c='1F9D977C-A976-4423-A570-F107F327013D',
                    VAT_API_URL__c='https://stage-api.quest.com/api/sfdc/getVATs',
                    SalesSupportProfile__c='Sales Rep - Data Protection - IS,Sales Rep - DataProtection,Sales Manager (InsideSales),Quest Support Admin,Quest Sales Rep,Quest Sales Ops,Quest Sales Ops Admin,Quest Sales Manager,Quest Sales Ops Admin,System Administrator',
                    SalesSupportProfile_Ext1__c='Sales Rep (InsideSales),'
            );
        
        Country__c c = new Country__C(name = 'United States', active__c = true);
        insert c;
        State__c s = new State__C(name = 'Oklahoma', country__c = c.id);
        insert s;
        
        Account a1 = TestGenerateData.createAccount('Top Account 1', 'Commercial', c, s);
        Account a2 = TestGenerateData.createAccount('Top Account 2', 'Commerical', c, s);
        Contact c1 = TestGenerateData.createcontact(a1.id, 'Bob', 'BoBob', 'BobBobBoBob@BananaFana.com');
        Contact c2 = TestGenerateData.createContact(a2.id, 'Tim', 'BoBim', 'TimTimBoBim@BananaFana.com');
        
        a1.Siebel_Row_Id__c = 'hi_there';
        update a1;
        a2.Siebel_Row_Id__c = 'hi_there2';
        update a2;
        
        test.startTest();
        
        merge a1 a2;
        
        test.stopTest();
        
        For (contact tmp : [select id, accountid from contact where id = :c1.id or id = :c2.id])
        {
            system.assert(tmp.accountId == a1.id, 'Contact should be associated to winning account a1');
        }
    }
    
    static testMethod void testDoNotMerge()
    {
        
        Country__c c = new Country__C(name = 'United States', active__c = true);
        insert c;
        State__c s = new State__C(name = 'Oklahoma', country__c = c.id);
        insert s;
        
        Account a1 = TestGenerateData.createAccount('Top Account 1', 'Commercial', c, s);
        Account a2 = TestGenerateData.createAccount('Top Account 2', 'Commerical', c, s);
        Contact c1 = TestGenerateData.createcontact(a1.id, 'Bob', 'BoBob', 'BobBobBoBob@BananaFana.com');
        Contact c2 = TestGenerateData.createContact(a2.id, 'Tim', 'BoBim', 'TimTimBoBim@BananaFana.com');
        
        a2.Do_Not_Merge__c = true;
        update a2;
        
        test.startTest();
        
        try {
            merge a1 a2;
        } catch (DmlException ex)
        {
            system.assert(ex.getMessage().contains('Do Not Merge'), 'Merge should have failed');   
        }
        
        test.stopTest();

    }    
    
    static testMethod void testDoNotMerge2()
    {
        
        Country__c c = new Country__C(name = 'United States', active__c = true);
        insert c;
        State__c s = new State__C(name = 'Oklahoma', country__c = c.id);
        insert s;
        
        Account a1 = TestGenerateData.createAccount('Top Account 1', 'Commercial', c, s);
        Account a2 = TestGenerateData.createAccount('Top Account 2', 'Commerical', c, s);
        Account a3 = TestGenerateData.createAccount('Top Account 3', 'Commerical', c, s);
        Contact c1 = TestGenerateData.createcontact(a1.id, 'Bob', 'BoBob', 'BobBobBoBob@BananaFana.com');
        Contact c2 = TestGenerateData.createContact(a2.id, 'Tim', 'BoBim', 'TimTimBoBim@BananaFana.com');
        
        a2.Do_Not_Merge__c = true;
        update a2;
        a3.Do_Not_Merge__c = true;
        update a3;
        
        test.startTest();
        
        List<Account> losers = new List<Account>();
        losers.add(a2);
        losers.add(a3);
        try {
            merge a1 losers;
        } catch (DmlException ex)
        {
            system.assert(ex.getMessage().contains('Do Not Merge'), 'Merge should have failed');   
        }
        
        test.stopTest();

    }

    static testMethod void testskipsendToBoomi()
    {
        test.startTest();
        
        Bypass_Send_Account_to_Boomi__c b = new Bypass_Send_Account_to_Boomi__c(name=Userinfo.getUserId(), user_alias__c = userinfo.getLastName());
        insert b;
        
        List<Account> lstAcct = new List<Account>();
        
        Account a = new Account();
        a.Name = 'test01202012';
        a.Company_Type__c = 'Global System Integrator';
        insert a;
        
        a.site = 'some site';
        update a;
        
        test.stopTest();
    }    
    
    static testMethod void testsendToBoomi()
    {
        test.startTest();
        
        List<Account> lstAcct = new List<Account>();
        
        Account a = new Account();
        a.Name = 'test01202012';
        a.Company_Type__c = 'Global System Integrator';
        insert a;
        
        a.site = 'some site';
        update a;   //not sure why this doesn't hit the line in the trigger.
        
        AccountHelper.sendAccount(new list<Account>{a}, new map<id, Account>{a.id => a});
        AccountHelper.sendAccountToBoomi(new set<id>{a.id});
        
        test.stopTest();
    }   
    
    static testmethod void testIndustries()
    {
        test.starttest();
        
        DNBConnect__D_B_Connect_Company_Profile__c d = new DNBConnect__D_B_Connect_Company_Profile__c(DNBConnect__PrimName__c = 'Some Name', PrimIndustCode_usSicV4__c = '0101', DNBConnect__DUNSNumber__c = '123456789');
        insert d;

        Account a = new Account();
        a.Name = 'test01202012';
        a.DNBConnect__D_B_Connect_Company_Profile__c = d.id;
        insert a;
        
        test.stoptest();
    } 
    
    static testmethod void testMisc()
    {
        test.starttest();
        set<string> twoDigitSicSet = new set<string>{'01', '99'};
            map<string, map<string, string>> ret = AccountHelper.getIndustryPicklistFields( Account.industry_vertical_main_category__c, twoDigitSicSet );
        
        Account a = new Account();
        a.billingCountry = 'United States';
        a.billingstate = 'Oklahoma';
        a.billingpostalcode = '12345';
        a.Name = 'test01202012';
        insert a;
        
        delete [select id from location__c where account__c = :a.id];
        delete a;     
        
        test.stopTest();
    }
    
}
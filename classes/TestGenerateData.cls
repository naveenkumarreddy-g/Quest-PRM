/***************************************************************************************************************
Name : TestGenerateData
Created By : Reena (Appirio Offshore)
Created Date : 15 th December, 2010
Description :Class in which we will insert dummy data that will be used from all test classes.
***************************************************************************************************************/
@isTest
public class TestGenerateData{
    
    static testmethod void dosomething() {
        test.starttest();
    	system.debug('hi');    
        test.stopTest();
    }
    
    //Create standard Territory object.
   /* public static Territory createStandardTerritory(){
        Territory tr = new Territory();
        tr.Name = 'Test Territory';
        insert tr;
        return tr;
    }
    
    // Create standard terriotry with given Name.
    public static Territory createStandardTerritory(String name){
        Territory tr = new Territory();
        tr.Name = name;
        insert tr;
        return tr;
    }*/
    
   /* public static Territory getStandardTerritory(){
        List<Territory> trs = [select Id, Name,ParentTerritoryId from Territory where ParentTerritoryId = null limit 1];
        if(trs.size() == 1){
            return trs[0];
        }
       
        Recursive.isAtFuture = true;
        Territory terr = createStandardTerritory();
        UpdateCustomTerWithOOBTerritoryHelper.assignCustomTerritoryFn(new Set<Id>{terr.Id}, 'INSERT');
        return terr;
    }*/
    
    public static User getUser(){
        Profile pf = [Select id from Profile where  name = 'System Administrator' LIMIT 1];
        List<User> user = [select Id from User u where u.ProfileId =: pf.Id and isActive = true limit 1];
        if(user.size() == 1){
            return user[0];
        }
        else {
            return createUser();
        }
    }
    
    public static User getSalesOpUser(){
        Profile pf = [Select id from Profile where  name = 'Quest Sales Ops Admin' LIMIT 1];
        List<User> user = [select Id from User u where u.ProfileId =: pf.Id and isActive = true limit 1];
        if(user.size() == 1){
            return user[0];
        }
        else {
            return createSalesOpUser();
        }
    }
    
    public static User createSalesOpUser(){
        Profile pf = [Select id from Profile where  name = 'Quest Sales Ops Admin' LIMIT 1];
        
        user u = new User();
        u.firstName = 'test1';
        u.LastName = 'test2';
        u.Alias = '12';
        u.Email = 'reena.acharya@reenatest.com';
        u.UserName='reena.acharya@reenatest.com' ;
        u.ProfileId = pf.id;
        u.CommunityNickname = u.firstname+'_'+u.lastName;
        u.EmailEncodingKey ='ISO-8859-1';
        u.LanguageLocaleKey = 'en_US';
        u.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        u.LocaleSidKey = 'en_US';
        u.Siebel_UserName__c = 'testUser';
        insert u;
        return u;
    }
    
    //Create a user object.
    public static User createUser(){
        Profile pf = [Select id from Profile where  name = 'System Administrator' LIMIT 1];
        
        user u = new User();
        u.firstName = 'test1';
        u.LastName = 'test2';
        u.Alias = '12';
        u.Email = 'reena.acharya@reenatest.com';
        u.UserName='reena.acharya@reenatest.com' ;
        u.ProfileId = pf.id;
        u.CommunityNickname = u.firstname+'_'+u.lastName;
        u.EmailEncodingKey ='ISO-8859-1';
        u.LanguageLocaleKey = 'en_US';
        u.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        u.LocaleSidKey = 'en_US';
        u.Siebel_UserName__c = 'testUser';
        insert u;
        return u;
    }
    
    //Create a user object.
    public static User createUser(String quoteLocation){
        Profile pf = [Select id from Profile where  name = 'System Administrator' LIMIT 1];
        
        user u = new User();
        u.firstName = 'test1';
        u.LastName = 'test2';
        u.Alias = '12';
        u.Email = 'reena.acharya@reenatest.com';
        u.UserName='reena.acharya@reenatest.com' ;
        u.ProfileId = pf.id;
        u.CommunityNickname = u.firstname+'_'+u.lastName;
        u.EmailEncodingKey ='ISO-8859-1';
        u.LanguageLocaleKey = 'en_US';
        u.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        u.LocaleSidKey = 'en_US';
        u.Siebel_UserName__c = 'testUser';
        u.Siebel_Quote_Location__c =  quoteLocation;
        insert u;
        return u;
    }
    
    //Create a non-admin user object.
    public static User createNonAdminUser(){
        Profile pf = [Select id from Profile where  name = 'Quest Sales Rep' LIMIT 1];
        
        user u = new User();
        u.firstName = 'test11';
        u.LastName = 'test12';
        u.Alias = '121';
        u.Email = 'reena.acharya1@reenatest.com';
        u.UserName='reena.acharya1@reenatest.com' ;
        u.ProfileId = pf.id;
        u.CommunityNickname = u.firstname+'_'+u.lastName;
        u.EmailEncodingKey ='ISO-8859-1';
        u.LanguageLocaleKey = 'en_US';
        u.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        u.LocaleSidKey = 'en_US';
        u.Siebel_UserName__c = 'testUser';
        insert u;
        return u;
    }
   /* TM 2.0 RESIDUAL
    public static Account_Group__c createAccountGroup(){
        Account_Group__c ag = new Account_Group__c();
        ag.Name = 'Test Acc Group';
        ag.Account_Type__c = 'Commercial';
        ag.Name__c = 'Test Account Group Custom';
        insert ag;
        return ag;
    }
    
    public static Account_Group__c createAccountGroup(String accGrpName){
        Account_Group__c ag = new Account_Group__c();
        ag.Name = accGrpName;
        ag.Account_Type__c = 'Commercial';
        ag.Name__c = accGrpName;
        insert ag;
        return ag;
    }
    
    public static Account_Group__c createAccountGroup(String accGrpName, String accGroupType){
        Account_Group__c ag = new Account_Group__c();
        ag.Name = accGrpName;
        ag.Account_Type__c = accGroupType;
        ag.Name__c = accGrpName;
        insert ag;
        return ag;
    }*/
/* TM 2.0 RESIDUAL    
    public static Account_Group_Product_Group__c createAccountGrpProductGrp(Id accGrpId){
        Account_Group_Product_Group__c agpg = new Account_Group_Product_Group__c();
        agpg.Account_Group__c = accGrpId;
        agpg.Name__c = 'Test Account Grp Product Grp';
        insert agpg;
        return agpg;
    }
    
    public static Account_Group_Product_Group__c createAccountGrpProdGrpWithProdGrp(String name, Id accGrpId, Id prodGrpId){
        Account_Group_Product_Group__c agpg = new Account_Group_Product_Group__c();
        agpg.Account_Group__c = accGrpId;
        agpg.Product_Group__c = prodGrpId;
        agpg.Name__c = name+'_PG';
        insert agpg;
        return agpg;
    }
    
    public static Account_Group_Product_Group__c createAccountGrpProdGrpWithProdInt(String name, Id accGrpId, Id prodIntId){
        Account_Group_Product_Group__c agpg = new Account_Group_Product_Group__c();
        agpg.Account_Group__c = accGrpId;
        agpg.Product_Interest__c = prodIntId;
        agpg.Name__c = name+'_PI';
        insert agpg;
        return agpg;
    }*/
   /* TM 2.0 RESIDUAL 
    public static Named_Account_Rules__c createNamedAccountRule(Id terrId, Id accGrpProdGrp, String countries, String states, String postalCodes, String areaCodes){
        Named_Account_Rules__c nac = new Named_Account_Rules__c();
        nac.Territory__c = terrId;
        nac.Account_Group_Product_Group__c = accGrpProdGrp;
        nac.Countries__c = countries;
        nac.States__c = states;
        nac.Postal_Codes__c = postalCodes;
        nac.Area_Codes__c = areaCodes;
        
        insert nac;
        return nac;
    }*/
        
    public static Account createAccount(String name, String actype, Id accGrpId, String billCountry, String billState, String billPostalCode, String areaCode){
        Account ac = new Account();
        ac.Name = name;
        //ac.Account_Group__c = accGrpId;
        ac.BillingCountry = billCountry;
        ac.BillingPostalCode = billPostalCode;
        ac.Zip_Postal_Code__c = billPostalCode;
        ac.BillingState = billState;
        ac.Assignment_Area_Code__c = areaCode;
        ac.Type = actype;
        insert ac;
        return ac;
    }
    
    
    public static Account createAccount(String accName, String accType,Country__c country,State__c state){
        Account ac = new Account();
        ac.Name = accName;
        ac.Type = accType;
        ac.Street__c ='Test Street';
        ac.City__c = 'Test City';
        ac.State__c = state.Id;
        ac.Country__c = country.Id;
        ac.Zip_Postal_Code__c = '123';
        insert ac;
        return ac;
    }
    
    public static Product_Group__c createProductGroup(String name){
        Product_Group__c pr = new Product_Group__c();
        pr.Name = name;
        pr.Name__c = name;
        pr.isActive__c = true;
        
        insert pr;
        return pr;
    }
    
    public static Product_Interest__c createProductInterest(String name){
        Product_Interest__c pi = new Product_Interest__c();
        pi.Name = name;
        pi.Name__c = name;
        
        insert pi;
        return pi;
    }
    public static Product_Interest__c createProductInterest(string name, id pgId)
    {
        Product_Interest__c pi = new Product_Interest__c();
        pi.Name = name;
        pi.Name__c = name;
        pi.Product_Group__c = pgid;
        
        insert pi;
        return pi;
    }
    
/* TM 2.0 RESIDUAL    
    public static Product_Criteria__c createProductCriteriaProdGrp(Id prodGrpId){
        Product_Criteria__c pc = new Product_Criteria__c();
        pc.Product_Group__c = prodGrpId;
        
        insert pc;
        return pc;
    }
    
    public static Product_Criteria__c createProductCriteriaProdint(Id prodIntId){
        Product_Criteria__c pc = new Product_Criteria__c();
        pc.Product_Interest__c = prodIntId;
        
        insert pc;
        return pc;
    }*/
/* TM 2.0 RESIDUAL    
    public static User_Product_Group__c createUserProductGroup(Id prodGrpId, Id prodIntId, Id userId, Boolean primary){
        User_Product_Group__c upg = new User_Product_Group__c();
        upg.Product_Group__c = prodGrpId;
        upg.Product_Interest__c = prodIntId;
        upg.User__c = userId;
        upg.Primary__c = primary;
        
        insert upg;
        return upg;
    }
    
    public static User_Product_Group__c createUserProductGroup(Id prodGrpId, Id prodIntId, Id userId, Boolean primary,String geoCountry){
        User_Product_Group__c upg = new User_Product_Group__c();
        upg.Product_Group__c = prodGrpId;
        upg.Product_Interest__c = prodIntId;
        upg.User__c = userId;
        upg.Primary__c = primary;
        upg.Country_Geo__c = geoCountry;
        
        insert upg;
        return upg;
    }*/
    
    public static Lead createLeadUnassigned(Id prodGrpId, Id prodIntId, String accType, String company){
    
    
        Lead lead = new Lead();
        lead.FirstName = 'Test FName';
        lead.LastName = 'Test LName';
        lead.Company = company;
        lead.Run_Territory_Assignment__c = true;
        lead.account_type_2__c = accType;
        lead.Product_Group__c = prodGrpId;
        lead.Product_Interest__c = prodIntId;
        lead.CurrencyIsoCode = 'USD';
       
        insert lead;
        return lead;
        
    }
    
    public static Lead createLeadUnassigned(Id prodGrpId, Id prodIntId, String accType, String companyName, Id countryId, Id stateId, String postalCode, String areaCode){
        Id recid = Schema.SObjectType.Lead.RecordTypeInfosByName.get('Default Lead Record Type').RecordTypeId;
        Lead lead = new Lead();
        lead.RecordtypeId = recid;
        lead.FirstName = 'Test FName';
        lead.LastName = 'Test LName';
        lead.Company = companyName;
        lead.email = 's@test.com';
        lead.Run_Territory_Assignment__c = true;
        lead.Country__c = countryId;
        lead.State__c = stateId;
        lead.PostalCode = postalCode;
        lead.Zip_Postal_Code__c = postalCode;
        lead.Assignment_Area_Code__c = areaCode;
        lead.account_type_2__c = accType;
        lead.Product_Group__c = prodGrpId;
        lead.Product_Interest__c = prodIntId;
        
        insert lead;
        return lead;
    }
    
    public static Lead createLeadUnassigned(Id prodGrpId, Id prodIntId, String accType, String company, String email){
        Lead lead = new Lead();
        lead.FirstName = 'Test FName';
        lead.LastName = 'Test LName';
        lead.Company = company;
        lead.Email = email;
        lead.Run_Territory_Assignment__c = true;
        lead.account_type_2__c = accType;
        lead.Product_Group__c = prodGrpId;
        lead.Product_Interest__c = prodIntId;
        
        insert lead;
        return lead;
    }
   /* TM 2.0 RESIDUAL 
    public static Name_Criteria__c createNameCriteria(Id accGrpId, String acName){
        Name_Criteria__c nc = new Name_Criteria__c(Account_Group__c = accGrpId, Account_Name__c = acName);
        
        insert nc;
        return nc;
    }*/
     /*TM 2.0 RESIDUAL
    public static Email_Criteria__c createEmailCriteria(Id accGrpId, String email, Boolean reqNameMatch){
        Email_Criteria__c ec = new Email_Criteria__c(Account_Group__c = accGrpId, Email__c = email, Require_Name_Match__c = reqNameMatch);

        insert ec;
        return ec;
    }*/
    
    public static Account createAccount(){
        Country__c countryobj = null;
        
        try {
            countryObj = [Select Id From Country__c Where Name = 'United States'];
        } catch (Exception ex)
        { }
        system.debug('*** ldw createAccount country is ' + countryobj);
        
        if (countryObj == null) 
        {
        	countryObj = new country__c(name = 'United States');
            insert countryObj;
            system.debug('*** ldw createAccount country is ' + countryobj);
        }
        
        Account ac = new Account();
        ac.billingstreet = '123 main street';
        ac.billingcity = 'some city';
        ac.billingcountry = countryObj.id;
        ac.Name = 'Test Account';
        
        insert ac;
        return ac;
    }

    public static Account createPartnerAccount(){
        RecordType rTypePartner = [Select id, Name from RecordType Where Name='Partner Account Record Type'];
        State__c stateobj = [Select Id From State__c Where Name = 'Florida'];
        Country__c countryobj = [Select Id From Country__c Where Name = 'United States'];
        
        Account ac = new Account();
        ac.Name = 'Test Account';
        ac.Phone = '5555555555';
        ac.CurrencyIsoCode = 'USD';
        ac.Street__c = '6000 Broken Sound';
        ac.State__c = stateobj.Id;
        ac.City__c = 'Your Mother';
        ac.Country__c = countryobj.Id;
        ac.Zip_Postal_Code__c = '33487';
        ac.RecordTypeId = rTypePartner.Id;

        insert ac;
        return ac;
    }
    
    public static Account createAccount(Id accGrpId){
        Account ac = new Account();
        ac.Name = 'Test Account';
        //ac.Account_Group__c = accGrpId;
        
        insert ac;
        return ac;
    }
    
    public static Account createAccount1(Id accGrpId){
        Account ac = new Account();
        ac.Name = 'Test Account';
        //ac.Account_Group__c = accGrpId;
        ac.Competitor__c = true;
        ac.Partner__c = true;
        //ac.IsPartner = true;
         
        insert ac;
        return ac;
    }
    public static Account createAccount2(Id accGrpId){
        Account ac = new Account();
        ac.Name = 'Test Account2012';
        //ac.Account_Group__c = accGrpId;
        ac.Competitor__c = true;
        //ac.Partner__c = true;
        //ac.IsPartner = true;
         
        insert ac;
        return ac;
    }
    public static Account createAccount(String accName, String accType){
        Account ac = new Account();
        ac.Name = accName;
        ac.Type = accType;
        insert ac;
        return ac;
    }
    
    public static Opportunity createOpportunity(Id accId){
       Opportunity testMasterOpp = new Opportunity();
       testMasterOpp.AccountId = accId;
       testMasterOpp.CloseDate = system.today().addDays(14);
       testMasterOpp.StageName = '01 - Prospecting';
       //testMasterOpp.Amount = 1000;
       testMasterOpp.Name = 'testOpp' ;
       
       insert testMasterOpp;
       return testMasterOpp;
    }
    
     
    public static Opportunity createOpportunity(Id accId,Id ownerId){
       Opportunity testMasterOpp = new Opportunity();
       testMasterOpp.AccountId = accId;
       testMasterOpp.CloseDate = system.today().addDays(14);
       testMasterOpp.StageName = '01 - Prospecting';
       //testMasterOpp.Amount = 1000;
       testMasterOpp.OwnerId = ownerId;
       testMasterOpp.Name = 'testOpp' ;
         
       insert testMasterOpp;
       return testMasterOpp;
    }
    
    public static Opportunity createOpportunity(Id accId,String taskId){
       Opportunity testMasterOpp = new Opportunity();
       testMasterOpp.AccountId = accId;
       testMasterOpp.CloseDate = system.today().addDays(14);
       testMasterOpp.StageName = '01 - Prospecting';
       testMasterOpp.Amount = 1000;
       testMasterOpp.TaskId__c = taskId;
       testMasterOpp.Name = 'testOpp' ;
         
       insert testMasterOpp;
       return testMasterOpp;
    }
    
    public static Opportunity createOpportunity(Id accId,Id conId,Id recordTypeId){
       Opportunity testMasterOpp = new Opportunity();
       testMasterOpp.AccountId = accId;
       testMasterOpp.CloseDate = system.today().addDays(14);
       testMasterOpp.StageName = '01 - Prospecting';
       testMasterOpp.RecordTypeId = recordTypeId;
       testMasterOpp.Name = 'testOpp' ;
         
       insert testMasterOpp;
       return testMasterOpp;
    }
    
    public static Quote__c createQuote(Id oppId){
       Quote__c testQuote = new Quote__c();
       testQuote.Name = 'Test Quote';
       testQuote.Opportunity__c = oppId;
       testQuote.CurrencyIsoCode = 'USD';
       testQuote.Siebel_Row_Id__c = 'testSiebelId';
       
       insert testQuote;
       return testQuote;
       
    }
    
    public static List<Product_Group__c> createProductGroups(){
        List<Product_Group__c> PGList = new List<Product_Group__c>();
       for(Integer i=0;i<100;i++)
       {
        Product_Group__c pr = new Product_Group__c (Name='Test Product Group'+String.ValueOf(i));
        PGList.add(pr);
       }
       insert PGList;
       return PGList;
    }
    
    public static List<Product_Interest__c> createProductInterests(){
        List<Product_Interest__c> PIList = new List<Product_Interest__c>();
       for(Integer i=0;i<100;i++)
       {
        Product_Interest__c pi = new Product_Interest__c (Name='Test Product Interest'+String.ValueOf(i));
        PIList.add(pi);
       }
       insert PIList;
       return PIList;
    }
/* TM2.0 RESIDUAL    
    public static List<Product_Criteria__c> createProductCriterias(Id prodGrpId,Id prodIntId){
        List<Product_Criteria__c> PCList = new List<Product_Criteria__c>();
       for(Integer i=0;i<100;i++)
       {
        Product_Criteria__c pc = new Product_Criteria__c (Product_Group__c = prodGrpId ,Product_Interest__c = prodIntId);
        PCList.add(pc);
       }
       insert PCList;
       return PCList;
    }*/
    
    public static List<Country__c> createCountries(){
        List<Country__c> countryList = new List<Country__c>();
       for(Integer i=0;i<5;i++)
       {
        Country__c country = new Country__c (Name='Test Country'+String.ValueOf(i), Active__c = true);
        countryList.add(country);
       }
       insert countryList;
       return countryList;
    }
    
    public static List<State__c> createStates(Country__c country){
        List<State__c> stateList = new List<State__c>();
       for(Integer i=0;i<5;i++)
       {
        State__c state = new State__c (Name='Test State'+String.ValueOf(i),Country__c=country.Id,VAL__c='TestVAL'+String.ValueOf(i));
        stateList.add(state);
       }
       insert stateList;
       return stateList;
    }
    
    public static State__c createState(string stateName, string abbrev, id countryId)
    {
    	state__c s = new state__c(name = stateName, val__c = abbrev, country__c = countryId);
        insert s;
        return s;
    }
    
    public static Country__c createCountryNull(){
        
        Country__c country = new Country__c (Name='Bhutan', Active__c = true);
        insert country;
        return country;
    }
    
    public static Country__c createCountryNull(string countryName){
        
        Country__c country = new Country__c (Name= countryName, Active__c = true);
        insert country;
        return country;
    }
    
    public static Country__c createCountryNonNullBothRegex(){
        
        Country__c country = new Country__c (Name='United Kingdom', Active__c = true);
        insert country;
        return country;
    }
    public static Country__c createCountryNonNullSingleRegex(){
        
        Country__c country = new Country__c (Name='Sweden', Active__c = true);
        insert country;
        return country;
    }
    
    public static Account createAccount(Country__c country,State__c state){
        Account ac = new Account();
        ac.Name = 'Test Account';
        ac.Street__c ='Test Street';
        ac.City__c = 'Test City';
        ac.State__c = state.Id;
        ac.Country__c = country.Id;
        
        insert ac;
        return ac;
    }
/*TM 2.0 RESIDUAL    
    public static List<Account_Group__c> createAccountGroups(){
        List<Account_Group__c> accountGrpList = new List<Account_Group__c>();
        for(Integer i=0;i<100;i++) {
            
            Account_Group__c accGrp = new Account_Group__c (Name = 'Test Account Group'+String.ValueOf(i) ,Account_Type__c ='Text',Name__c='Test Account Group Custom'+String.ValueOf(i));
            accountGrpList.add(accGrp);
       }
        insert accountGrpList;
        return accountGrpList;
    }*/
    
    public static Contact createContact(Id accId,String country,String state,String areaCode,String postalCode){
        Contact con = new Contact(LastName='test lastName',FirstName='test firstName',AccountId = accId,MailingCountry = country,MailingState = state,Assignment_Area_Code__c = areaCode,MailingPostalCode  = postalCode,Zip_Postal_Code__c  = postalCode);
        con.leadSource = 'Cognism'; //ldw new contact validation makes it difficult to create without some specific phone format.
        insert con;
        return con;
    }
    
     public static Lead createLead(String lastName , String status , String email){
        Lead ld = new Lead();
        ld.OwnerID = userinfo.getuserid();
        ld.FirstName = 'FirstName';
        ld.LastName = lastName;
        ld.Company = 'test1';
        ld.Email = email;
        ld.Status = status;
        ld.Run_Territory_Assignment__c  = false;
        ld.CurrencyIsoCode = 'USD';
        return ld;
    }

     public static Lead createLeadOwner(String lastName , String status , String email, String Ownerid){
        Lead ld = new Lead();
        ld.OwnerID = userinfo.getuserid();
        ld.LastName = lastName;
        ld.Company = 'test1';
        ld.Zip_Postal_Code__c = '11111';
        ld.Email = email;
        ld.Status = status;
        ld.Run_Territory_Assignment__c  = false;
        ld.OwnerId = Ownerid;
        ld.Country = 'United States';
        ld.State = 'Florida';
        ld.Phone = '555-555-5555';
        return ld;
    }
    
    public static task createTask(Id whoID ,Id whatID){
    list<RecordType> recTypes = new list<RecordType>([select Id from RecordType where sObjectType = 'Task' and Name = 'Quest Lead Response Task']);
        Task newTask = new Task();
        newTask.WhatId = whatID;
        newTask.WhoID = whoID;
        newTask.Run_Activity_Assignment__c = true;
        newTask.RecordTypeId = recTypes[0].Id;
        return newTask;
    }
    
    public static Contact createContact(Id accId,Id countryId,Id stateId){
        Contact con = new Contact(LastName='test lastName',FirstName='test firstName',AccountId = accId,Country__c = countryId,State__c = stateId,Street__c = 'test Street',City__c = 'test City',Assignment_Area_Code__c = '123',Zip_Postal_Code__c='1234');
        con.leadSource = 'Cognism'; //ldw new contact validation makes it difficult to create without some specific phone format.
        insert con;
        return con;
    }
    
    public static Contact createContact(Id accId){
        Contact con = new Contact(LastName='test lastName',FirstName='test firstName',AccountId = accId,Email='abhitest@abhitest.com',SSO_ID__c = 'testId',LeadSource='Other');
        con.leadSource = 'Cognism'; //ldw new contact validation makes it difficult to create without some specific phone format.
        insert con;
        return con;
    }

    public static Contact createContact(Id accId, string last, string first, string email){
        //LDW getting duplicate errors on contacts because I need so many for account hierarchy rollups
        Contact con = new Contact(LastName=last,FirstName=first,AccountId = accId,Email=email,SSO_ID__c = 'testId',LeadSource='Other');
        con.leadSource = 'Cognism'; //ldw new contact validation makes it difficult to create without some specific phone format.
        insert con;
        return con;
    }
    
    public static Asset createAsset(Id AccountId, Id ContactId){
        Asset asst = new Asset();
        asst.Name = 'Test Asset';
        asst.AccountId = AccountId;
        asst.ContactId = ContactId;
        
        insert asst;
        
        return asst;
    }
    
    public static Opportunity createTestOpportunityWithDellOpptyId(Id accId)
    {
       Opportunity testMasterOpp = new Opportunity();
       testMasterOpp.AccountId = accId;
       testMasterOpp.CloseDate = system.today().addDays(14);
       testMasterOpp.StageName = 'Prospect';
       testMasterOpp.Amount = 1000;
       testMasterOpp.Name = 'testOpp' ;
       //estMasterOpp.Dell_Opty_ID__c = 'opptyid';
	// As per Dell Reference Deprecation Process commented the below lines(731,733,737)
	 //  testMasterOpp.Dell_Integrated__c = true;
	   
	  // system.debug('createTestOpportunityWithDellOpptyId-1.0: ' + testMasterOpp.Dell_Integrated__c);
	   
	   insert testMasterOpp;
	   
	  // system.debug('createTestOpportunityWithDellOpptyId-1.1: ' + testMasterOpp.id + ' - ' + testMasterOpp.Dell_Integrated__c);
	   return testMasterOpp;
    }
    /*TM 2.0 RESIDUAL ***/
      /*  public static Domain_Criteria__c createDomainCriteria(Id accGrpId, String domainName){
        Domain_Criteria__c dc = new Domain_Criteria__c(Account_Group__c = accGrpId, Account_Domain__c = domainName);
        
        system.debug('acount group id: ' + accGrpid + ' - ' + domainName);
        
        insert dc;
        return dc;
    }*/

    //LDW 11/28/17 Adding methods for SRCs
    public static Sales_Rep_Configuration__c createSRC(Id UserId)
    {
        Sales_Rep_Configuration__c src = new Sales_Rep_Configuration__c(Sales_Rep_Name__c = UserId);
        insert src;
     	return src;   
    }
 	public static User_Mapping_Product__c createUserMappingProduct(Id src, Id prodGroup, id userId, string prodInt, string primary)   
    {
        User_Mapping_Product__c ump = new User_Mapping_Product__c(Sales_Rep_Configuration__c = src, Product_Group__c = prodGroup, User__c = userId);
        if (prodInt != null && prodInt != '') ump.Product_Interests__c = prodInt;
        if (primary != null && primary != '') ump.PI_Primary__c = primary;
        insert ump;
        return ump;
    }
    
    public static void addSRCProduct(Sales_Rep_Configuration__c src, product_group__c pg, string prodInt, string piPrimary)
    {
        User_Mapping_Product__c um = new User_Mapping_Product__c();
        um.Product_Interests__c = prodInt;
        um.PI_Primary__c = piPrimary;
        um.Sales_Rep_Configuration__c = src.id;
        um.user__c = src.Sales_Rep_Name__c;
        um.Product_Group__c = pg.Id;
        insert um;
    }
    
    
    
    
    public static void createTriggerSwitch(string name)
    {
        Trigger_Switch__c settings = Trigger_Switch__c.getInstance(name);
        
        if(settings == null) {
            settings = new Trigger_Switch__c();
            settings.Name = name;
            settings.Trigger_Function__c = true;
            insert settings;
        }
        else if (!settings.Trigger_Function__c)
        {
            settings.Trigger_Function__c = true;
            update settings;
        }        
    }
    public static void createTriggerSwitch(string name, boolean isOn)
    {
        Trigger_Switch__c settings = Trigger_Switch__c.getInstance(name);
        
        if(settings == null) {
            settings = new Trigger_Switch__c();
            settings.Name = name;
            settings.Trigger_Function__c = isOn;
            insert settings;
        }
        else if (!settings.Trigger_Function__c)
        {
            settings.Trigger_Function__c = isOn;
            update settings;
        }        
    }
}
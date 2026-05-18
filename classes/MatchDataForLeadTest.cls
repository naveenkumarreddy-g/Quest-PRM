@isTest(seeAllData=false)
public class MatchDataForLeadTest {
 @testsetup
    static void setup(){
        Trigger_Switch__c objLeadSwitch = new Trigger_Switch__c();
        objLeadSwitch.Name = 'LeadTrigger';
        objLeadSwitch.Trigger_Function__c = true;
        insert objLeadSwitch;
        /*
        D40_PH_Mapping__c d40 = new D40_PH_Mapping__c();
        d40.Solution_Name__c = 'test';
        insert d40;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';
        insert pg;
        
        Product_Hierarchy__c ph_PM = new Product_Hierarchy__c();
        ph_PM.name = 'LeadTriggerPH';
        ph_PM.D40_Value__c = d40.Id;
        ph_pm.Business_Unit__c = 'Platform Management';    //Filters solution area
        ph_pm.Solution_Area__c = 'Microsoft Platform Management';  //Filters product family
        ph_pm.Level2__c = 'SaaS Migration';          //Product Family, filters product interest
        ph_pm.Level3__c = 'On Demand Migration';       //Product Interest
        ph_PM.Product_Group__c = pg.Id;
        ph_PM.Segment__c = 'LeadTriggerSegment';
        ph_PM.Assignment_Sales_Team__c = pg.id;
        insert ph_PM;*/
        
        TestGenerateData.createState('LeadTriggerState', 'LeadTriggerState', 
                                     TestGenerateData.createCountryNull('LeadTriggerCountry').Id);
        
        Country__c ctry = new Country__c(Name = 'United States', active__c = true, Global_Geographic_Region__c = 'NAM');
        insert ctry;
        State__c s = new State__c(name = 'Oklahoma', val__c = 'OK', country__c = ctry.id); 
        insert s;
        
        ctry = new Country__c(Name = 'United Kingdom', active__c = true, Global_Geographic_Region__c = 'EMEA');
        insert ctry;
        ctry = new Country__c(Name = 'Germany', active__c = true, Global_Geographic_Region__c = 'EMEA');
        insert ctry;
        ctry = new Country__c(Name = 'Canada', active__c = true, Global_Geographic_Region__c = 'NAM');
        insert ctry;  
        List<Lead> leadListToInsert = new List<Lead>();
        Lead objLead = TestGenerateData.createLead('objLead', 'new', 
                                                   'QUEST_LeadTriggerTest@test.com.invalid');
        User u = [select Id, Name from User where Id =: UserInfo.getUserId()];
        Lead objLead2 = TestGenerateData.createLead('objLead2', 'new2', 
                                                   'QUEST_LeadTriggerTest@test.com.invalid2');
        objLead.Zip_Postal_Code__c = '30338';
        //objLead.State = 'GA';
        objLead.Country = 'United States';
        objLead.Street = '100 Ashford Gables';
        objLead.City = 'Dunwoody';
       // objLead.MDM_Account_Id__c= 'MDM-Test2';
        objLead.OwnerId =u.id;
        objLead.Phone ='+11234567890';
        leadListToInsert.add(objLead2);
        
        Insert leadListToInsert;
    }
    @isTest
    public static void validateMethods(){
       List<Lead> leads = [SELECT Id,MDM_Account_Id__c,city,street,Company,country,FirstName,LastName,Email FROM Lead];
        Account Act= new Account();
        Account ac= TestGenerateData.createAccount();
        ac.MDM_ID__c= 'MDM-Test2';
        ac.BillingCountry= 'Germany';
        ac.Name = 'Test Account';
        ac.BillingCity ='some city';
        update ac;
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = ac.Id;
        con.Email = 'test@gmail.com';
        insert con;
        leads[0].Company= 'Test Account';
        leads[0].city='some city';
        leads[0].street = '123 main street';
        leads[0].country='Germany';
        leads[0].FirstName='test';
        leads[0].LastName='test';
        leads[0].Email='test@gmail.com';
        leads[0].state='';
        leads[0].state__c= null;
        update leads[0];
        MatchDataForLead.findDuplicates(leads[0].id);
        MatchDataForLead.updateLead (leads[0].id, ac.id, null);
        MatchDataForLead.updateLead (leads[0].id, ac.id, con.id);
        MatchDataForLead.CreateCase((string)leads[0].id, 'No');
        map<string, string> searchCriteria= new Map<string, string>();
        searchCriteria.put('accountName', 'Test Account'); 
        searchCriteria.put('City', 'some city');
        string customLogic= '1 AND 3';
        map<string, string> SearchCriteriaContact= new Map<string, string>();
        SearchCriteriaContact.put('FirstName', 'test'); 
        SearchCriteriaContact.put('LastName', 'test');
        SearchCriteriaContact.put('email', 'test@gmail.com');
        string ConLogic = '1 AND 2 AND 3';//1 AND 2 AND 3';
        MatchDataForLead.advancedSearch(searchCriteria, customLogic, SearchCriteriaContact, ConLogic);
        MatchDataForLead.covercode();
    }
}
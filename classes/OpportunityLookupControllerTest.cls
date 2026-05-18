@IsTest(seealldata=false)
public class OpportunityLookupControllerTest {

    @IsTest
    static void test_LookupComponentController(){
        string currencyCode = 'USD';
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;        
         Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', s.id, '73064', ctry.id, 'EU100');
        insert enduser;
        //createOpportunity
        
        Opportunity oppTest = TestGenerateData_Q2C.createOpportunity('oppName', enduser.Id);
        oppTest.CurrencyIsoCode = currencyCode;
        insert oppTest;
        Apexpages.currentPage().getParameters().put('id', oppTest.id);
        
        Apexpages.StandardController stdController1 = new Apexpages.StandardController(oppTest);
        OpportunityLookupController ets = new OpportunityLookupController(stdController1);
        ets.realoadPage();
    }
   
}
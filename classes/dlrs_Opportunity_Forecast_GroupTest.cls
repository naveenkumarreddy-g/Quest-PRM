@IsTest
private class dlrs_Opportunity_Forecast_GroupTest {

    //
    static Id countryId, stateId, endUserId, contactId, opptyId;
    static Opportunity opp;

    @testSetup
    static void setup() {
        insert new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='Asset',                        Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Contract',                     Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Subscription',                 Trigger_Function__c=true),
            new Trigger_Switch__c(Name='OpportunityHandler',           Trigger_Function__c=false),
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem',   Trigger_Function__c=false),
            new Trigger_Switch__c(Name='TaskBeforeSwitch',             Trigger_Function__c=false),
            new Trigger_Switch__c(Name='TaskAfterSwitch',              Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Activity_Territory_Assignment',Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Product Sales Credit',         Trigger_Function__c=false),
            new Trigger_Switch__c(Name='LeadTrigger',                  Trigger_Function__c=false),
            new Trigger_Switch__c(Name='OpptyPartner',                 Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Oppty Forecast Product',       Trigger_Function__c=false),
            new Trigger_Switch__c(Name='Contact_Role_Validation',      Trigger_Function__c=false),
            new Trigger_Switch__c(Name='QuoteLineTrigger',             Trigger_Function__c=false),
            new Trigger_Switch__c(Name='CPQQuoteTrigger',              Trigger_Function__c=false)
        };

        Country__c ctry = TestGenerateData_Q2C.createCountry('United states');
        insert ctry;
        countryId = ctry.Id;

        State__c st = TestGenerateData_Q2C.createState('Oklahoma', countryId);
        insert st;
        stateId = st.Id;

        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang', stateId, '73064', countryId, 'EU100');
        insert enduser;
        endUserId = enduser.Id;

        Contact con = TestGenerateData_Q2C.createContact('Bob', 'Smith', endUserId);
        insert con;
        contactId = con.Id;

        Opportunity o = TestGenerateData_Q2C.createOpportunity('TestOpp1', endUserId);
        o.CurrencyIsoCode = 'USD';
        insert o;
        opptyId = o.Id;
        opp = o;
    }

    @IsTest
    private static void testTrigger() {
        Map<String, Map<String, List<String>>> buMap =
            Utils.getThreeLevelPicklist(
                Opportunity_Forecast_Group__c.Solution_Area__c,
                Opportunity_Forecast_Group__c.Product_Family__c
            );
        String bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        String sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        String pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);

        Id localOpptyId = [SELECT Id FROM Opportunity WHERE Account.Name = 'end user account' LIMIT 1].Id;

        String productCategory = 'Perpetual License';

        Test.startTest();
        dlrs.RollupService.testHandler(
            new Opportunity_Forecast_Group__c(
                Sales_Rep__c          = UserInfo.getUserId(),
                Sales_Credit_Team__c  = 'Core',
                Business_Unit__c      = bu,
                Solution_Area__c      = sa,
                Product_Family__c     = pf,
                Product_Category__c   = productCategory,
                Amount__c             = 500.00,
                Opportunity__c        = localOpptyId
            )
        );
        Test.stopTest();
    }
}
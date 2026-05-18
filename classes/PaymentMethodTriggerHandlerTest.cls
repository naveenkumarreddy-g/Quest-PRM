@isTest(SeeAllData=false)
public class PaymentMethodTriggerHandlerTest {
	@testSetup static void setup(){
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
            new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        
        ServerUrl__c objSU = new ServerUrl__c(Name='AdhocAccountSync', 
                                              ServerUrl__c='https://test.pmtht.com', 
                                              APIKey__c='12000');
        insert objSU;
        ServerUrl__c objSU1 = new ServerUrl__c(Name='AdhocContactSync', 
                                              ServerUrl__c='https://test.pmtht.com', 
                                              APIKey__c='12000');
        insert objSU1;
        
        Country__c country = new Country__c(Name='Test', 
                                            Global_Geographic_Region__c ='APJ',
                                            Active__c=True);
        insert country;
        
        Account acc = new Account (Name = 'Test', 
                                   City__c = 'Aliso Viejo',
                                   Country__c = country.id, 
                                   Phone = '235-345-4564', 
                                   Zip_Postal_Code__c = '75043', 
                                   Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;
        
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        con.Email = 'PaymentMethodTriggerHandlerTest@test.com';
        insert con;
        
        blng__PaymentGateway__c paymentgatewayObj = new blng__PaymentGateway__c(
            Name = 'CyberSource Quest',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Default__c = true,
            blng__GatewayType__c = 'CyberSource',
            csblng__MerchantId__c = '********',
            csblng__MerchantReference__c = '*****',
            csblng__TestMode__c = true,
            csblng__TransactionSecurityKey__c = 'E8X7+56P3wFk7MHJ+SppGfaWZ4uT8Y3K3Go3Dq1GCZVJoOwJEw30CSvC1zjJjeh==');
        insert paymentgatewayObj;
    }
    
    private static testmethod void uniqueDefaultPerContactnAccountCombo(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AdhocAccountLocationSyncMock()); 
        blng__PaymentMethod__c objPM = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = [SELECT Id FROM blng__PaymentGateway__c LIMIT 1].Id,
        	blng__Account__c = [SELECT Id FROM Account LIMIT 1].Id,
            blng__PaymentType__c = 'Credit Card',
            Contact__c = [SELECT Id FROM Contact LIMIT 1].Id,
        	Is_Default__c = true);
        insert objPM;
        
        blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = [SELECT Id FROM blng__PaymentGateway__c LIMIT 1].Id,
        	blng__Account__c = [SELECT Id FROM Account LIMIT 1].Id,
        	blng__PaymentType__c = 'Credit Card',
            Contact__c = [SELECT Id FROM Contact LIMIT 1].Id,
            Is_Default__c = true
        	);
        insert paymentmethodObj;        
        Update objPM;
        PaymentMethodTriggerHandler.uniqueDefaultPerContactnAccountCombo(
            new Map<Id, blng__PaymentMethod__c>(new List<blng__PaymentMethod__c>{objPM}));
        Test.stopTest();
    }
}
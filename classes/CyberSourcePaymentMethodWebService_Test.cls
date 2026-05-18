@isTest
public class CyberSourcePaymentMethodWebService_Test {
    static Account acc;
    static Contact contact;
    @isTest
    static void testWebservice() {
        // Create ServerUrl__c Custom Setting
        ServerUrl__c serverURLCustomSetting = new ServerUrl__c();         
        serverURLCustomSetting.Name = 'AdhocContactSync';        
        serverURLCustomSetting.ServerUrl__c = 'https://boomi.quest.com/ws/simple/getSFContact';
		serverURLCustomSetting.APIKey__c = '15000'; 
        insert serverURLCustomSetting;
        
        blng__PaymentMethod__c paym = [select id from blng__PaymentMethod__c][0];
        acc = [SELECT Id FROM Account LIMIT 1];
        contact = [SELECT Id FROM Contact LIMIT 1];

        CyberSourcePaymentMethodWebService.PaymentMethodRequestWrapper request = new CyberSourcePaymentMethodWebService.PaymentMethodRequestWrapper();

        CyberSourcePaymentMethodWebService.PaymentMethodRequest pmr = new CyberSourcePaymentMethodWebService.PaymentMethodRequest();
        CyberSourceWebService.PaymentMethod pm = new CyberSourceWebService.PaymentMethod();

        pm.paymentMethodId = paym.Id;

        CyberSourceWebService.PaymentCard pc = new CyberSourceWebService.PaymentCard();
        pc.cardNumber = '4111111111111111';
        pc.expirationMonth = '01';
        pc.expirationYear = '2024';
        pc.nameOnCard = 'bb bb';
        pc.type = 'Visa';
        pc.token = '5881782863446414803007';
        pm.card = pc;

        CyberSourceWebService.BillTo bt = new CyberSourceWebService.BillTo();
        bt.firstName = 'bb';
        bt.lastName = 'bb';
        bt.address1 = 'Main str.';
        bt.locality = 'New York City';
        bt.administrativeArea = 'NY';
        bt.postalCode = '39899';
        bt.country = 'United States';
        bt.email = 'bb@gmail.com';
        bt.phoneNumber = '23489384938';
        pm.billTo = bt;
        pmr.billTo = bt;
        pmr.account = acc.Id;
        pmr.contact = contact.Id;
        pmr.card = pc;
		
        
        CyberSourceWebService.PaymentTransaction pt = new CyberSourceWebService.PaymentTransaction();
        pmr.paymentTransaction = pt;
        request.req = pmr;

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/CyberSourcePaymentMethod';
        req.httpMethod = 'PATCH';
        String jsonStr = JSON.serialize(request);
        req.requestBody = Blob.valueof(jsonStr);

        RestContext.request = req;
        RestContext.response = res;
		 Test.setMock(HttpCalloutMock.class, new CyberSourcePaymentMethodMock());
        Test.startTest();

        CyberSourceWebService.TransactionResponse response = CyberSourcePaymentMethodWebService.UpdatePaymentMethod();

        Test.stopTest();

        system.debug(response.message);

    }
    
    @isTest
    static void testWebservice2() {
        
        // Create ServerUrl__c Custom Setting
        ServerUrl__c serverURLCustomSetting = new ServerUrl__c();         
        serverURLCustomSetting.Name = 'AdhocContactSync';        
        serverURLCustomSetting.ServerUrl__c = 'https://boomi.quest.com/ws/simple/getSFContact';
		serverURLCustomSetting.APIKey__c = '15000'; 
        insert serverURLCustomSetting;
        
        blng__PaymentMethod__c paym = [select id from blng__PaymentMethod__c][0];
        acc = [SELECT Id FROM Account LIMIT 1];
        contact = [SELECT Id FROM Contact LIMIT 1];

        CyberSourcePaymentMethodWebService.PaymentMethodRequestWrapper request = new CyberSourcePaymentMethodWebService.PaymentMethodRequestWrapper();

        CyberSourcePaymentMethodWebService.PaymentMethodRequest pmr = new CyberSourcePaymentMethodWebService.PaymentMethodRequest();
        CyberSourceWebService.PaymentMethod pm = new CyberSourceWebService.PaymentMethod();

        pm.paymentMethodId = paym.Id;

        CyberSourceWebService.PaymentCard pc = new CyberSourceWebService.PaymentCard();
        pc.cardNumber = '4111111111111111';
        pc.expirationMonth = '01';
        pc.expirationYear = '2024';
        pc.nameOnCard = 'bb bb';
        pc.type = 'Visa';
        pc.token = '5881782863446414803007';
        pm.card = pc;

        CyberSourceWebService.BillTo bt = new CyberSourceWebService.BillTo();
        bt.firstName = 'bb';
        bt.lastName = 'bb';
        bt.address1 = 'Main str.';
        bt.locality = 'New York City';
        bt.administrativeArea = 'NY';
        bt.postalCode = '39899';
        bt.country = 'United States';
        bt.email = 'bb@gmail.com';
        bt.phoneNumber = '23489384938';
        pm.billTo = bt;
        pmr.billTo = bt;
        //pmr.account = acc.Id;
        //pmr.contact = contact.Id;
        pmr.card = pc;
        CyberSourceWebService.PaymentTransaction pt = new CyberSourceWebService.PaymentTransaction();
        pmr.paymentTransaction = pt;
        request.req = pmr;

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/CyberSourcePaymentMethod';
        req.httpMethod = 'PATCH';
        String jsonStr = JSON.serialize(request);
        req.requestBody = Blob.valueof(jsonStr);

        RestContext.request = req;
        RestContext.response = res;
        Test.setMock(HttpCalloutMock.class, new CyberSourcePaymentMethodMock());
        Test.startTest();
		
        CyberSourceWebService.TransactionResponse response = CyberSourcePaymentMethodWebService.UpdatePaymentMethod();

        Test.stopTest();

        system.debug(response.message);

    }


    @testSetup
    public static void setup() {
        Profile prof = [select id from profile where name = 'System Administrator'];
        User user = new User(
                Alias = 'billing',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                firstName = 'Billing',
                lastName = 'TstUser',
                profileId = prof.id,
                username = 'billingTestUser@test.com',
                email = 'billingTestUser@test.com',
                CompanyName = 'Quest'
        );
        insert user;
         

        System.runAs(user){
            Account top = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564',
                    Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
            insert top;

            RecordType recordType = [Select id, Name from RecordType Where Name='Default Account Record Type'];

            top.BillingState = 'sdfsdfsfsadfsd';
            top.RecordType = recordType;
            top.Type = 'College/University';
            update top;
            acc = top;
            Contact topContact = TestGenerateData.createContact(top.Id);
            contact = topContact;
/*          Opportunity topOpportunity = TestGenerateData.createOpportunity(top.Id);
            OpportunityContactRole opportunityContactRole =
                    new OpportunityContactRole(Contact = topContact, Opportunity = topOpportunity,
                            ContactId = topContact.Id, OpportunityId = topOpportunity.Id, IsPrimary = true);
            insert opportunityContactRole;
            SBQQ__Quote__c quote = new SBQQ__Quote__c (Quote_Name__c = 'TestQuote123Test',
                    Siebel_Row_Id__c = '3000-Test',
                    Quote_Number__c = 'TestQuote123Test',
                    Revision__c = 1,
                    SBQQ__Primary__c = true,
                    SBQQ__Opportunity2__c = topOpportunity.Id,
                    SBQQ__Account__c = top.Id,
                    Bill_To_Account__c = top.id,
                    Ship_To_Account__c = top.id,
                    End_User_Account__c = top.Id,
                    SBQQ__PrimaryContact__c = topContact.Id,
                    End_User_Contact__c = topContact.Id,
                    Bill_To_Contact__c = topContact.Id,
                    Ship_To_Contact__c = topContact.Id,
                    Active__c = true,
                    SBQQ__Status__c = 'Draft',
                    Status_Siebel__c = 'draft',
                    ApprovalStatus__c = 'Approved',
                    Estimated_Tax__c = null,
                    Oracle_VAT_Status__c = '',
                    Ship_To_Tax_Area_Id__c = '',
                    Bill_To_Oracle_Customer__c = '',
                    VAT_Registration_Number__c = '',
                    Doc_Cloud_Upload_Status__c = false,
                    SBQQ__StartDate__c = Date.today(),
                    PSO_Email__c = true,
                    Account_Region__c = 'NAM',
                    Is_PO_Attached__c = false,
                    Is_Signed_Quote_Attached__c = false,
                    PO_Number__c = '12345',
                    Business_Unit__c = 'Quest'
            );
            insert quote;
            Order order = new Order();
            order.AccountId = quote.Bill_To_Account__c;
            order.Status = '4-Submit to Oracle';
            order.SBQQ__Quote__c = quote.Id;
            order.EffectiveDate = Date.today();
            insert order;


            blng__Invoice__c invoice = new blng__Invoice__c(Conga_Document_Created__c = true,
                    Conga_Document_Sent__c = false,
                    Dont_Send_Conga_Document__c = False,
                    blng__Order__c = order.Id,
                    blng__Account__c = top.Id);

            insert invoice;*/

            blng__PaymentGateway__c pg = new blng__PaymentGateway__c();
            pg.blng__GatewayType__c = 'CyberSource';
            pg.blng__Default__c = True;

            insert pg;

/*          blng__InvoiceLine__c invline = new blng__InvoiceLine__c();
            invline.blng__Invoice__c = invoice.Id;
            invline.blng__TotalAmount__c = 100.01;

            insert invline;*/

            blng__PaymentMethod__c pm = new blng__PaymentMethod__c();

            pm.blng__Account__c = top.Id;
            pm.blng__PaymentType__c = 'Credit Card';
            pm.blng__PaymentGateway__c = pg.Id;
            pm.blng__Active__c = True;

            pm.blng__BillingFirstName__c = 'bb';
            pm.blng__BillingLastName__c = 'bb';
            pm.blng__BillingEmail__c = 'bb@gmail.com';
            pm.blng__BillingPhone__c = '23489384938';

            pm.blng__Nameoncard__c = 'bb bb';
            pm.blng__CardNumber__c = '4111111111111111';
            pm.blng__CardType__c = 'Visa';
            pm.blng__CardExpirationMonth__c = '01';
            pm.blng__CardExpirationYear__c = '2024';
            pm.blng__PaymentGatewayToken__c = '5881782863446414803007';

            pm.blng__BillingCity__c = 'New York City';
            pm.blng__BillingStreet__c = 'Main str.';
            pm.blng__StreetAddress2__c = '';
            pm.blng__BillingStateProvince__c = 'NY';
            pm.blng__BillingZipPostal__c = '12345';
            pm.blng__BillingCountry__c = 'United States';
            pm.blng__BillingCompany__c = '';

            insert pm;
        }
    }
}
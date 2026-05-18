@isTest
public class CyberSourceWebService_Test {

	@isTest
	static void testWebservice() {
		blng__Invoice__c inv = [select id from blng__Invoice__c][0];


		CyberSourceWebService.TransactionRequest1 request1 = new CyberSourceWebService.TransactionRequest1();

		request1.invoice = inv.Id;


		CyberSourceWebService.PaymentMethod pm = new CyberSourceWebService.PaymentMethod();

		//pm.paymentMethodId = 'aAv2h0000008Q9F';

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

		request1.paymentMethod = pm;


		CyberSourceWebService.PaymentTransaction pt = new CyberSourceWebService.PaymentTransaction();
		pt.amount = 0.02;
		pt.gatewayDate = DateTime.now();
		pt.gatewayStatus = 'Success';
		pt.gatewayResponse = 'This transaction has been approved';
		pt.responseCode = '100';
		pt.responseStatus = 'Approved';
		pt.responseMessage = 'Successful transaction';
		pt.gatewayId = '38042384928934';

		request1.paymentTransaction = pt;

		CyberSourceWebService.TransactionRequest request = new CyberSourceWebService.TransactionRequest();
		request.req = request1;




		RestRequest req = new RestRequest();
		RestResponse res = new RestResponse();

		req.requestURI = '/services/apexrest/CyberSourceWebService';
		req.httpMethod = 'POST';
		String jsonStr = JSON.serialize(request);
		req.requestBody = Blob.valueof(jsonStr);

		RestContext.request = req;
		RestContext.response = res;

		Test.startTest();

		CyberSourceWebService.TransactionResponse response = CyberSourceWebService.InsertTransaction();

		Test.stopTest();

		system.debug(response.message);
		//System.assertEquals('true', response.success);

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
			Contact topContact = TestGenerateData.createContact(top.Id);
			Opportunity topOpportunity = TestGenerateData.createOpportunity(top.Id);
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
            order.blng__BillingDayOfMonth__c = '10';
			insert order;


			blng__Invoice__c invoice = new blng__Invoice__c(Conga_Document_Created__c = true,
					Conga_Document_Sent__c = false,
					Dont_Send_Conga_Document__c = False,
					blng__Order__c = order.Id,
					blng__Account__c = top.Id);

			insert invoice;

			blng__PaymentGateway__c pg = new blng__PaymentGateway__c();
			pg.blng__GatewayType__c = 'CyberSource';
			pg.blng__Default__c = True;

			insert pg;

			blng__InvoiceLine__c invline = new blng__InvoiceLine__c();
			invline.blng__Invoice__c = invoice.Id;
			invline.blng__TotalAmount__c = 100.01;

			insert invline;
		}
	}
}
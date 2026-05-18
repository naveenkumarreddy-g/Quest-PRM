@isTest class InactivateQuote_Test {
	@testSetup static void testController() {
		OpportunityTriggerHandler.skipTriggerProcessing = true;
		OpportunityLineItemTriggerHandler.lineitemtrigger = true;

		Date today = Date.today();


		Country__c c1 =
				new Country__c(Name = 'United States', Global_Geographic_Region__c = 'NAM', Active__c = true);
		insert new List<Country__c>{c1};

		Account acc = new Account();
		acc.name = 'test';

		Account a =
				new Account(Name = 'TestAccount', City__c = 'Plano', Phone = '235-345-4564',
						Zip_Postal_Code__c = '75043',
						Siebel_Row_Id__c = '1-AX4BC4', Country__c = c1.id);
		insert new List<Account>{acc, a};

		Contact con = new Contact();
		con.firstName = 'test';
		con.lastName = 'test';
		con.accountId = acc.Id;

		Contact aContact = new Contact();
		aContact.firstName = 'test';
		aContact.lastName = 'test';
		aContact.accountId = a.Id;

		insert new List<Contact>{con, aContact};

		Opportunity opportunity =
				new Opportunity(Name = 'TestOpp', Competitor_Status__c = 'No Competition',
						StageName = '01 - Prospecting',
						CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = a.id);


		insert new list<Opportunity>{
				opportunity
				};

		Id priceBookId;
		Pricebook2 customPB = new Pricebook2(Name = 'Custom Pricebook', isActive = true);
		insert customPB;
		for (priceBook2 priceBook : [select ID,Name from Pricebook2]) {
			priceBookId = priceBook.id;
		}

		SBQQ__Quote__c quote = new SBQQ__Quote__c (Quote_Name__c = 'TestQuote123Test',
				Siebel_Row_Id__c = '3000-Test',
				Quote_Number__c = 'TestQuote123Test',
				Revision__c = 1,
				SBQQ__Primary__c = true,
				SBQQ__Opportunity2__c = opportunity.Id,
				SBQQ__SalesRep__c = UserInfo.getUserId(), //salesUser.id,
				SBQQ__PricebookId__c = priceBookId,
				SBQQ__Account__c = a.Id,
				Bill_To_Account__c = a.id,
				Ship_To_Account__c = a.id,
				End_User_Account__c = a.Id,
				SBQQ__PrimaryContact__c = aContact.Id,
				End_User_Contact__c = aContact.Id,
				Bill_To_Contact__c = aContact.Id,
				Ship_To_Contact__c = aContact.Id,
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
				SBQQ__StartDate__c = today.addDays(-2),
				SBQQ__EndDate__c = today.addDays(-1),
				PSO_Email__c = true,
				Account_Region__c = 'NAM',
				Is_PO_Attached__c = false,
				Is_Signed_Quote_Attached__c = false
		);

		insert quote;


		OpportunityTriggerHandler.skipTriggerProcessing = false;
		OpportunityLineItemTriggerHandler.lineitemtrigger = false;
	}

	@isTest static void testSchedulable() {
		Test.startTest();
		InactivateQuoteSched iqs = new InactivateQuoteSched();
		String sch = '0 0 23 * * ?';
		system.schedule('Inactivate Quote', sch, iqs);


		InactivateQuoteBatch iqb = new InactivateQuoteBatch();
		Id batchId = Database.executeBatch(iqb);
		Test.stopTest();

		SBQQ__Quote__c quoteAfter = [select Active__c from SBQQ__Quote__c][0];

		system.assertEquals(false, quoteAfter.Active__c);
	}

	@isTest static void testSchedulableException() {
		InactivateQuoteBatch.throwExceptionForTest = true;

		Test.startTest();
		InactivateQuoteSched iqs = new InactivateQuoteSched();
		String sch = '0 0 23 * * ?';
		system.schedule('Inactivate Quote', sch, iqs);


		InactivateQuoteBatch iqb = new InactivateQuoteBatch();
		Id batchId = Database.executeBatch(iqb);
		Test.stopTest();
		InactivateQuoteBatch.throwExceptionForTest = false;

	}

}
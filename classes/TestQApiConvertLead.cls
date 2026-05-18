/***************************************************************************************************************
 * Created By   : Hanh Tong
 * Created Date : 05/05/2020
 * Description	: Test class for QAPiConvertLead
 ***************************************************************************************************************/
@isTest (SeeAllData = false)
public class TestQApiConvertLead {

	@isTest
	static void convertLeadforSubscription()
		{
			Profile testProfile = [SELECT Id
					FROM profile
					WHERE Name = 'System Administrator'
			LIMIT 1];

			User testUser = new User(LastName = 'test user 1',
					Username = 'test.user.1@example.com',
					Email = 'test.1@example.com',
					Alias = 'testu1',
					TimeZoneSidKey = 'GMT',
					IsActive = true,
					LocaleSidKey = 'en_GB',
					EmailEncodingKey = 'ISO-8859-1',
					ProfileId = testProfile.Id,
					LanguageLocaleKey = 'en_US', dlt__c = 'dlt');

			insert testUser;
			system.runAs(testUser){

				Trigger_Switch__c bUtil1 = new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false);
				Trigger_Switch__c bUtil2 =
						new Trigger_Switch__c(Name = 'Lead_Account_Group_Assignment', Trigger_Function__c = false);
				Trigger_Switch__c bUtil3 =
						new Trigger_Switch__c(Name = 'Lead_Territory_Assignment', Trigger_Function__c = false);
				insert new List<Trigger_Switch__c>{bUtil1, bUtil2, bUtil3};

/*        Lead lead = new Lead();
        lead.FirstName = 'LeadTestF';
        lead.LastName = 'LeadTestL';
        lead.Email = 'LeadTest@gmailtest.com';
        lead.Company = 'LeadTest';
        lead.OwnerID = userinfo.getuserid();*/

				Product_Group__c pr = new Product_Group__c();
				pr.Name = 'name1';
				pr.Name__c = 'name2';
				insert pr;

				Product_Interest__c pi = new Product_Interest__c();
				pi.Name = 'name3';
				pi.Name__c = 'name4';
                pi.product_group__c = pr.id;
				insert pi;

				Country__c country = new Country__c (Name = 'United States', Active__c = true);
				insert country;

				State__c state = new State__c (Name = 'California', Country__c = country.Id, VAL__c = 'TestVAL');
				insert state;

				Lead lead = new Lead();
				id recordtypeid = Schema.Sobjecttype.Lead.getRecordTypeInfosByName().get(
						'Default Lead Record Type').getRecordTypeId();
				lead.FirstName = 'LeadTestF';
				lead.LastName = 'LeadTestL';
				lead.Company = 'LeadTest';
				lead.ownerid = testUser.Id;
				lead.leadsource = 'Campaigns';
				lead.recordtypeid = recordtypeid;
				lead.email = 'LeadTest@gmailtest.com';
				lead.status = 'new';
				lead.Run_Territory_Assignment__c = true;
				lead.Account_Type_2__c = 'Commercial';
				lead.Product_Group__c = pr.Id;
				lead.Product_Interest__c = pi.Id;
				lead.CurrencyIsoCode = 'USD';
				lead.dlt__c = true;
				lead.State__c = state.id;
				lead.Country__c = country.id;

				insert lead;

				Account acct = new Account();
				acct.Name = 'TestAcct';
				acct.billingstreet = '123 main';
				acct.billingcity = 'anytown';
				acct.billingstate = 'California';
				acct.billingcountry = 'United States';
				acct.BillingPostalCode = '12345';

				insert acct;

				Test.startTest();

				QApiConvertLead.QApiLeadConvertResult result =
						QApiConvertLead.convertLeadforSubscription(lead.Id, acct.Id);

				Test.StopTest();

				System.assertEquals(result.success, true);
				Contact contact = [select Id, AccountId, FirstName, LastName, Email from Contact where Id= :result.id ];
				if (contact != null)
				{
					System.assertEquals(contact.AccountId, acct.Id);
					System.assertEquals(lead.FirstName, contact.FirstName);
					System.assertEquals(lead.LastName, contact.LastName);
					System.assert(lead.Email.equalsIgnoreCase(contact.Email));
				}
			}
		}
}
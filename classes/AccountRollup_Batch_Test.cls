@istest(SeeAllData=false)
// *********************************************************************************** 
//
//  AccountRollup_Batch_Test / ComplianceRollup_Batch_Test
//    
//  Desciption:
//  This class was created by InSitu Software for Quest Software. The purpose of this class
//  is to test the processing of the Account Rollup Batch Apex Calculation, including
//  the scheduled execution.
//	FOR EXCLUSIVE USE BY Quest Software ONLY
//
//  History:
//  InSitu-TSH  01/10/2018  Original version.
//  LDW 2/8/18 Finished
//
// ***********************************************************************************

class AccountRollup_Batch_Test 
{
	@testSetup static void setup() {
		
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
				new Trigger_Switch__c (Name='Asset',Trigger_Function__c  =false)
				};
					insert triggerSwitch;

		//Create accounts
		Account top = TestGenerateData.createAccount();
		Account middle = TestGenerateData.createAccount();
		Account bottom = TestGenerateData.createAccount();

		InSituCah__Ultimate_Parent__c i = new InSituCah__Ultimate_Parent__c();
		insert i;

		top.InSituCah__Ultimate_Parent__c = i.id;
		middle.InSituCah__Ultimate_Parent__c = i.id;
		bottom.InSituCah__Ultimate_Parent__c = i.id;

		top.name = 'Top Account';
		middle.name = 'Middle Account';
		bottom.name = 'Bottom Account';

		bottom.parentid = middle.id;
		middle.parentid = top.id;
		update bottom;
		update middle;        
		update top;
		
	}
	
	//--------------------------------------------------------------------------------
	//  testAccount_Rollup_Sched()
	// -------------------------------------------------------------------------------
	public static testMethod void testAccount_Rollup_Sched() 
	{
		Test.startTest();
		
		// Run the scheduled job at midnight Sept. 3rd. 2022  
		date tomorrow = date.today().addDays(1);
		String CRON_EXP = '0 0 0 ' + tomorrow.day() + ' ' + tomorrow.month() + ' ? ' + tomorrow.year();
		String jobId = System.schedule('testScheduledUPCalc', CRON_EXP, new AccountRollup_Sched());
		
		// Get the information from the CronTrigger API object  
		CronTrigger ct = [SELECT id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
		
		// Verify the expressions are the same  
		System.assertEquals(CRON_EXP, ct.CronExpression);
		
		Test.stopTest();
	}//testAccount_Rollup_Sched
	
	
	public static testMethod void test_01_ContactRollup()
	{
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];

		//Create contact
		Contact cTop1 = TestGenerateData.createContact(top.id, 'top1 last', 'top1 first', 'top1@somewhere.com');
		Contact cTop2 = TestGenerateData.createContact(top.id, '2nd top last', '2nd top first', '2ndtop@somwhereelse.com');
		Contact cTop3 = TestGenerateData.createContact(top.id, 'third top last', 'third top first', 'thirdtop@somwhereelse.com');
		Contact cMid1 = TestGenerateData.createContact(middle.id, 'mid1 last', 'mid1 first', 'mid1@somewhere.com');
		Contact cMid2 = TestGenerateData.createContact(middle.id, '2nd mid last', '2nd mid first', '2ndmid@somwhereelse.com');
		Contact cBot1 = TestGenerateData.createContact(bottom.id, 'bot1 last', 'bot1 first', 'bottom1@somewhere.com');
		
		Test.startTest();
		
		//accountrollup_batch.runAccountRollupBatchFull(0);
		accountrollup_batch.runAccountRelatedObjRollup(top.id);
		accountrollup_batch.runAccountRollup(top.id);
		
		Test.stopTest();
		
		List<Account> ret = [select id, (select id, Num_Contacts__c, Aggregate_Num_Contacts__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id ];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN,  '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
			
			//Validate rollups    
			Account_Rollup__c roll = a.account_rollups__r[0];
			if (a.id == top.id)
			{
				system.assert(roll.Num_Contacts__c == 3);                
				system.assert(roll.Aggregate_Num_Contacts__c == 6);
			}
			else if (a.id == middle.id)
			{
				system.assert(roll.Num_Contacts__c == 2);                
				system.assert(roll.Aggregate_Num_Contacts__c == 3);
			}
			else
			{
				system.assert(roll.Num_Contacts__c == 1);                
				system.assert(roll.Aggregate_Num_Contacts__c == 1);
			}
		}
	}//test_1_ContactRollup

	public static testMethod void test_03_CaseRollup()
	{
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];
        List<case> caselist = new List<Case>();
		//Create Cases - rollup is only open cases so closed should be ignored
		Case cTop1 = new Case(AccountId = top.id, Type = 'POC', Status = 'New');
		Case cTop2 = new Case(AccountId = top.id, Type = 'POC', Status = 'Closed');
		Case cMid1 = new Case(AccountId = middle.id, Type = 'POC', Status = 'New');
		Case cMid2 = new Case(AccountId = middle.id, Type = 'POC', Status = 'Closed');
		Case cBot1 = new Case(AccountId = bottom.id, Type = 'POC', Status = 'New');
		Case cBot2 = new Case(AccountId = bottom.id, Type = 'POC', Status = 'Closed');
		caselist.add(cTop1);
		caselist.add(cTop2);
		caselist.add(cMid1);
		caselist.add(cMid2);
		caselist.add(cBot1);
		caselist.add(cBot2);
		Insert caselist;
		Test.startTest();
		
		//accountrollup_batch.runAccountRollupBatchFull(0);
		accountrollup_batch.runAccountRelatedObjRollup(top.id);
		accountrollup_batch.runAccountRollup(top.id);
		
		Test.stopTest();
		
		List<Account> ret = [select id, (select id, Num_Open_Cases__c, Aggregate_Num_Open_Cases__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id ];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
			
			//Validate rollups    
			Account_Rollup__c roll = a.account_rollups__r[0];
			if (a.id == top.id)
			{
				system.assert(roll.Num_Open_Cases__c == 1);                
				system.assert(roll.Aggregate_Num_Open_Cases__c == 3);
			}
			else if (a.id == middle.id)
			{
				system.assert(roll.Num_Open_Cases__c == 1);                
				system.assert(roll.Aggregate_Num_Open_Cases__c == 2);
			}
			else
			{
				system.assert(roll.Num_Open_Cases__c == 1);                
				system.assert(roll.Aggregate_Num_Open_Cases__c == 1);
			}
		}
	}//test_3_CaseRollup
	private static void createOppty(List<Opportunity> opps, Id accountId, string sBU, decimal amt, boolean isOpen)
	{
        User u = TestGenerateData.getUser();
		Opportunity o = TestGenerateData.createOpportunity(accountId);
		o.amount = amt;
		o.Opty_Amount__c = amt;
		o.Product_Business_Units__c = sBU;
		if (!isOpen) o.StageName = '08 - Closed-Won';
        //Id QuoteId = createQuote('TestQuote'+o.name, o.id, u.id);
        //o.SBQQ__PrimaryQuote__c = QuoteId;
		opps.add(o);
	}
	private static id createQuote(String QName, Id QOppId, Id QSalesRepId)
	{
        SBQQ__Quote__c q = new SBQQ__Quote__c(
            Quote_Name__c = QName,
            Quote_Number__c = 'TestQuote123Test',
            Revision__c = 1,
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c = QOppId,
            SBQQ__SalesRep__c = QSalesRepId,
            SBQQ__PricebookId__c = Test.getStandardPricebookId(),
            Active__c = true
        );
        insert q;
        return q.id;
    } 
    
	private static void debugPrintRollup(Account_Rollup__c roll, boolean printHeader, boolean printTotal, boolean printDPK, boolean printIM, boolean printOI, boolean printOther, boolean printPM)
	{
		if (printHeader)
		{
		system.debug(loggingLevel.warn, 'Aggregate_Num_Accounts__c = ' + roll.Aggregate_Num_Accounts__c);
		system.debug(loggingLevel.warn, '*** ldw Num_Assets__c = ' + roll.Num_Assets__c + ',  Aggregate_Num_Assets__c = ' + roll.Aggregate_Num_Assets__c);
		system.debug(loggingLevel.warn, '*** ldw Num_Contacts__c = ' + roll.Num_Contacts__c + ',  Aggregate_Num_Contacts__c = ' + roll.Aggregate_Num_Contacts__c);
		system.debug(loggingLevel.warn, '*** ldw Num_Open_Cases__c = ' + roll.Num_Open_Cases__c + ',  Aggregate_Num_Open_Cases__c = ' + roll.Aggregate_Num_Open_Cases__c);
		}
		if (printTotal)
		{
			system.debug(loggingLevel.warn, '*** ldw Num_Open_Opps__c = ' + roll.Num_Open_Opps__c + ',  Aggregate_Num_Open_Opps__c = ' + roll.Aggregate_Num_Open_Opps__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Open_Opps_USD__c = ' + roll.Amt_Open_Opps_USD__c + ',  Aggregate_Open_Opps_USD__c = ' + roll.Aggregate_Open_Opps_USD__c);
			system.debug(loggingLevel.warn, '*** ldw Num_Won_Opps__c = ' + roll.Num_Won_Opps__c + ',  Aggregate_Num_Won_Opps__c = ' + roll.Aggregate_Num_Won_Opps__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Won_Opps_USD__c = ' + roll.Amt_Won_Opps_USD__c + ',  Aggregate_Won_Opps_USD__c = ' + roll.Aggregate_Won_Opps_USD__c);
		}
		if (printDPK)
		{
			system.debug(loggingLevel.warn, '*** ldw Num_Open_Opps_DPK__c = ' + roll.Num_Open_Opps_DPK__c + ',  Aggregate_Num_Open_Opps_DPK__c = ' + roll.Aggregate_Num_Open_Opps_DPK__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Open_Opps_USD_DPK__c = ' + roll.Amt_Open_Opps_USD_DPK__c + ',  Aggregate_Open_Opps_USD_DPK__c = ' + roll.Aggregate_Open_Opps_USD_DPK__c);
			system.debug(loggingLevel.warn, '*** ldw Num_Won_Opps_DPK__c = ' + roll.Num_Won_Opps_DPK__c + ',  Aggregate_Num_Won_Opps_DPK__c = ' + roll.Aggregate_Num_Won_Opps_DPK__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Won_Opps_USD_DPK__c = ' + roll.Amt_Won_Opps_USD_DPK__c + ',  Aggregate_Won_Opps_USD_DPK__c = ' + roll.Aggregate_Won_Opps_USD_DPK__c);
		}
		if (printIM)
		{
			system.debug(loggingLevel.warn, '*** ldw Num_Open_Opps_IM__c = ' + roll.Num_Open_Opps_IM__c + ',  Aggregate_Num_Open_Opps_IM__c = ' + roll.Aggregate_Num_Open_Opps_IM__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Open_Opps_USD_IM__c = ' + roll.Amt_Open_Opps_USD_IM__c + ',  Aggregate_Open_Opps_USD_IM__c = ' + roll.Aggregate_Open_Opps_USD_IM__c);
			system.debug(loggingLevel.warn, '*** ldw Num_Won_Opps_IM__c = ' + roll.Num_Won_Opps_IM__c + ',  Aggregate_Num_Won_Opps_IM__c = ' + roll.Aggregate_Num_Won_Opps_IM__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Won_Opps_USD_IM__c = ' + roll.Amt_Won_Opps_USD_IM__c + ',  Aggregate_Won_Opps_USD_IM__c = ' + roll.Aggregate_Won_Opps_USD_IM__c);
		}
		if (printOI)
		{
			system.debug(loggingLevel.warn, '*** ldw Num_Open_Opps_OI__c = ' + roll.Num_Open_Opps_OI__c + ',  Aggregate_Num_Open_Opps_OI__c = ' + roll.Aggregate_Num_Open_Opps_OI__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Open_Opps_USD_OI__c = ' + roll.Amt_Open_Opps_USD_OI__c + ',  Aggregate_Open_Opps_USD_OI__c = ' + roll.Aggregate_Open_Opps_USD_OI__c);
			system.debug(loggingLevel.warn, '*** ldw Num_Won_Opps_OI__c = ' + roll.Num_Won_Opps_OI__c + ',  Aggregate_Num_Won_Opps_OI__c = ' + roll.Aggregate_Num_Won_Opps_OI__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Won_Opps_USD_OI__c = ' + roll.Amt_Won_Opps_USD_OI__c + ',  Aggregate_Won_Opps_USD_OI__c = ' + roll.Aggregate_Won_Opps_USD_OI__c);
		}
		if (printOther)
		{
			system.debug(loggingLevel.warn, '*** ldw Num_Open_Opps_Other__c = ' + roll.Num_Open_Opps_Other__c + ',  Aggregate_Num_Open_Opps_Other__c = ' + roll.Aggregate_Num_Open_Opps_Other__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Open_Opps_USD_Other__c = ' + roll.Amt_Open_Opps_USD_Other__c + ',  Aggregate_Open_Opps_USD_Other__c = ' + roll.Aggregate_Open_Opps_USD_Other__c);
			system.debug(loggingLevel.warn, '*** ldw Num_Won_Opps_Other__c = ' + roll.Num_Won_Opps_Other__c + ',  Aggregate_Num_Won_Opps_Other__c = ' + roll.Aggregate_Num_Won_Opps_Other__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Won_Opps_USD_Other__c = ' + roll.Amt_Won_Opps_USD_Other__c + ',  Aggregate_Won_Opps_USD_Other__c = ' + roll.Aggregate_Won_Opps_USD_Other__c);
		}
		if (printPM)
		{
			system.debug(loggingLevel.warn, '*** ldw Num_Open_Opps_PM__c = ' + roll.Num_Open_Opps_PM__c + ',  Aggregate_Num_Open_Opps_PM__c = ' + roll.Aggregate_Num_Open_Opps_PM__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Open_Opps_USD_PM__c = ' + roll.Amt_Open_Opps_USD_PM__c + ',  Aggregate_Open_Opps_USD_PM__c = ' + roll.Aggregate_Open_Opps_USD_PM__c);
			system.debug(loggingLevel.warn, '*** ldw Num_Won_Opps_PM__c = ' + roll.Num_Won_Opps_PM__c + ',  Aggregate_Num_Won_Opps_PM__c = ' + roll.Aggregate_Num_Won_Opps_PM__c);
			system.debug(loggingLevel.warn, '*** ldw Amt_Won_Opps_USD_PM__c = ' + roll.Amt_Won_Opps_USD_PM__c + ',  Aggregate_Won_Opps_USD_PM__c = ' + roll.Aggregate_Won_Opps_USD_PM__c);
		}
		
		
	}	
	public static testMethod void test_04_OpptyRollup_DPK()
	{
        Trigger_Switch__c AccountTriggerSwitch = new Trigger_Switch__c(
            Name = 'Account',
            Trigger_Function__c = false // Enable the trigger
        );
        insert AccountTriggerSwitch;

		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		//Create oppties
		string sBU = 'Data Protection';
		List<Opportunity> opps = new List<Opportunity>();
		createOppty(opps, top.id, sBU, 100, true);
		Test.startTest();
		
		createOppty(opps, top.id, '', 1000, true);
		system.debug(Logginglevel.WARN, '*** ldw opps count ' + opps.size());
		update opps;
		
		//accountrollup_batch.runAccountRollupBatchFull(0);
		accountrollup_batch.runAccountRelatedObjRollup(top.id);
		accountrollup_batch.runAccountRollup(top.id);
		
		Test.stopTest();
		
		List<Account> ret = [select id, (select id, Aggregate_Num_Accounts__c, 
											  Num_Assets__c, Aggregate_Num_Assets__c, 
											  Num_Contacts__c, Aggregate_Num_Contacts__c, 
											  Num_Open_Cases__c, Aggregate_Num_Open_Cases__c, 
											  Num_Open_Opps__c, Aggregate_Num_Open_Opps__c, 
											  Num_Open_Opps_DPK__c, Aggregate_Num_Open_Opps_DPK__c, 
											  Num_Open_Opps_IM__c, Aggregate_Num_Open_Opps_IM__c, 
											  Num_Open_Opps_OI__c, Aggregate_Num_Open_Opps_OI__c, 
											  Num_Open_Opps_Other__c, Aggregate_Num_Open_Opps_Other__c, 
											  Num_Open_Opps_PM__c, Aggregate_Num_Open_Opps_PM__c, 
											  Amt_Open_Opps_USD__c, Aggregate_Open_Opps_USD__c, 
											  Amt_Open_Opps_USD_DPK__c, Aggregate_Open_Opps_USD_DPK__c, 
											  Amt_Open_Opps_USD_IM__c, Aggregate_Open_Opps_USD_IM__c, 
											  Amt_Open_Opps_USD_OI__c, Aggregate_Open_Opps_USD_OI__c, 
											  Amt_Open_Opps_USD_Other__c, Aggregate_Open_Opps_USD_Other__c, 
											  Amt_Open_Opps_USD_PM__c, Aggregate_Open_Opps_USD_PM__c, 
											  Num_Won_Opps__c, Aggregate_Num_Won_Opps__c, 
											  Num_Won_Opps_DPK__c, Aggregate_Num_Won_Opps_DPK__c, 
											  Num_Won_Opps_IM__c, Aggregate_Num_Won_Opps_IM__c, 
											  Num_Won_Opps_OI__c, Aggregate_Num_Won_Opps_OI__c, 
											  Num_Won_Opps_Other__c, Aggregate_Num_Won_Opps_Other__c, 
											  Num_Won_Opps_PM__c, Aggregate_Num_Won_Opps_PM__c, 
											  Amt_Won_Opps_USD__c, Aggregate_Won_Opps_USD__c, 
											  Amt_Won_Opps_USD_DPK__c, Aggregate_Won_Opps_USD_DPK__c, 
											  Amt_Won_Opps_USD_IM__c, Aggregate_Won_Opps_USD_IM__c, 
											  Amt_Won_Opps_USD_OI__c, Aggregate_Won_Opps_USD_OI__c, 
											  Amt_Won_Opps_USD_Other__c, Aggregate_Won_Opps_USD_Other__c, 
											  Amt_Won_Opps_USD_PM__c, Aggregate_Won_Opps_USD_PM__c
										from account_rollups__r) 
							 from account where id = :top.id /*or id = :middle.id or id = :bottom.id */];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
		}
	}//test_4_OpptyRollup_DPK

	public static testMethod void test_09_Unprocessed()
	{
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];
		
		//Create contact
		Contact cTop1 = TestGenerateData.createContact(top.id, 'top1 last', 'top1 first', 'top1@somewhere.com');
		Contact cTop2 = TestGenerateData.createContact(top.id, '2nd top last', '2nd top first', '2ndtop@somwhereelse.com');
		Contact cTop3 = TestGenerateData.createContact(top.id, 'third top last', 'third top first', 'thirdtop@somwhereelse.com');
		Contact cMid1 = TestGenerateData.createContact(middle.id, 'mid1 last', 'mid1 first', 'mid1@somewhere.com');
		Contact cMid2 = TestGenerateData.createContact(middle.id, '2nd mid last', '2nd mid first', '2ndmid@somwhereelse.com');
		Contact cBot1 = TestGenerateData.createContact(bottom.id, 'bot1 last', 'bot1 first', 'bottom1@somewhere.com');
		
		Test.startTest();
		
		accountrollup_batch.runAccountRollupBatchUnprocessed(0);
		
		Test.stopTest();
		
		List<Account> ret = [select id, (select id, Num_Contacts__c, Aggregate_Num_Contacts__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id ];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN,  '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
		}
	}//test_9_Unprocessed

	public static testMethod void test_10_threePasses()
	{
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];
		
		Account alone = TestGenerateData.createAccount();
		Account alone2 = TestGenerateData.createAccount();
		Account_Rollup__c roll = new Account_Rollup__c(account__c = alone2.id, Num_Contacts__c = 16, Aggregate_Num_Contacts__c = 25);
		insert roll;
		
		//Create contact
		Contact cTop1 = TestGenerateData.createContact(top.id, 'top1 last', 'top1 first', 'top1@somewhere.com');
		Contact cTop2 = TestGenerateData.createContact(top.id, '2nd top last', '2nd top first', '2ndtop@somwhereelse.com');
		Contact cTop3 = TestGenerateData.createContact(top.id, 'third top last', 'third top first', 'thirdtop@somwhereelse.com');
		Contact cMid1 = TestGenerateData.createContact(middle.id, 'mid1 last', 'mid1 first', 'mid1@somewhere.com');
		Contact cMid2 = TestGenerateData.createContact(middle.id, '2nd mid last', '2nd mid first', '2ndmid@somwhereelse.com');
		Contact cBot1 = TestGenerateData.createContact(bottom.id, 'bot1 last', 'bot1 first', 'bottom1@somewhere.com');
		
		Test.startTest();

		List<Account> ret = [select id, insitucah__ultimate_parent__c, name, parentid, (select id, Num_Contacts__c, Aggregate_Num_Contacts__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id or id = :alone.id ];
		
		Database.BatchableContext bc;
		AccountRollup_Batch sbatch = new AccountRollup_Batch(0, 'RelatedRollup', 10, true, false);
		Database.QueryLocator dl = sbatch.start(bc);
		Id batchprocessid = Database.executeBatch(sbatch,3);
		sbatch.execute(null, ret);
		System.assert(batchprocessid != null);
				
		sbatch = new AccountRollup_Batch(0, 'NotInHier', 10, true, false);
		dl = sbatch.start(bc);
		batchprocessid = Database.executeBatch(sbatch,3);
		sbatch.execute(null, ret);
		System.assert(batchprocessid != null);
		
		Test.stopTest();
		
		ret = [select id, (select id, Num_Contacts__c, Aggregate_Num_Contacts__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id ];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN,  '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
		}
	}//test_10_threePasses

	public static testMethod void test_12_RollupsVF()
	{
        Trigger_Switch__c AccountTriggerSwitch = new Trigger_Switch__c(
            Name = 'Account',
            Trigger_Function__c = false // Enable the trigger
        );
        insert AccountTriggerSwitch;

		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		//Account middle = [select id from account where name = 'Middle Account' limit 1];
		//Account bottom = [select id from account where name = 'Bottom Account' limit 1];

		top.CurrencyIsoCode = 'CAD';
		update top;
		
		TestGenerateData.createTriggerSwitch('OpportunityHandler', true);	//Skip
		
		//Create oppties
		string sBU = 'Platform Management';
		List<Opportunity> opps = new List<Opportunity>();
		createOppty(opps, top.id, sBU, 100, true);
		//createOppty(opps, top.id, sBU, 200, false);
		//createOppty(opps, middle.id, sBU, 400, true);
		//createOppty(opps, middle.id, sBU, 500, false);
		
		system.debug(Logginglevel.WARN, '*** ldw opps count ' + opps.size());
		update opps;
		
		Test.startTest();
		
		//accountrollup_batch.runAccountRollupBatchFull(0);
		accountrollup_batch.runAccountRelatedObjRollup(top.id);
		accountrollup_batch.runAccountRollup(top.id);
		
		Test.setCurrentPageReference(new PageReference('Page.Account_Hierarchy_Rollups'));
		ApexPages.currentpage().getParameters().put('id',top.id);        
		ApexPages.StandardController sc = new ApexPages.StandardController(top); 
	 	AccountHierarchyRollups_Controller extensionController = new AccountHierarchyRollups_Controller();   
		extensioncontroller.runcalcondemand();
		system.debug(extensioncontroller.getErrorMsg());
		system.debug(extensioncontroller.getShowErrMsg());
		
		Test.stopTest();
		
	}//test_12_RollupsVF
 
	public static testMethod void test_13_RollupsRefreshButtonVF()
	{
       Trigger_Switch__c AccountTriggerSwitch = new Trigger_Switch__c(
            Name = 'Account',
            Trigger_Function__c = false // Enable the trigger
        );
        insert AccountTriggerSwitch;

		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		//Account middle = [select id from account where name = 'Middle Account' limit 1];
		//Account bottom = [select id from account where name = 'Bottom Account' limit 1];

		top.CurrencyIsoCode = 'CAD';
		update top;
		
		//TestGenerateData.createTriggerSwitch('OpportunityHandler', true);	//Skip
		
		//Create oppties
		string sBU = 'Data Protection';
		List<Opportunity> opps = new List<Opportunity>();
		createOppty(opps, top.id, sBU, 100, true);
		/*createOppty(opps, top.id, sBU, 200, false);
		createOppty(opps, middle.id, sBU, 400, true);*/
		
		system.debug(Logginglevel.WARN, '*** ldw opps count ' + opps.size());
		update opps;
		
		Test.startTest();
		
		Test.setCurrentPageReference(new PageReference('Page.Account_Hierarchy_Rollups'));
		ApexPages.currentpage().getParameters().put('id',top.id);        
		ApexPages.StandardController sc = new ApexPages.StandardController(top); 
	 	AccountRollup_RecalcAcct_Controller extensionController = new AccountRollup_RecalcAcct_Controller(sc);   
		extensionController.runCalcOnDemand();
		system.debug(extensioncontroller.getErrorMsg());
		system.debug(extensioncontroller.getShowErrMsg());
		
		Test.stopTest();
		
	}//test_13_RollupsRefreshButtonVF
 
    public static testMethod void test_14_OpptRptVF() {
        
       Trigger_Switch__c AccountTriggerSwitch = new Trigger_Switch__c(
            Name = 'Account',
            Trigger_Function__c = false // Enable the trigger
        );
        insert AccountTriggerSwitch;

        // Create accounts
       Account top = [select id from account where name = 'Top Account' limit 1];
     //   Account middle = [select id from account where name = 'Middle Account' limit 1];
     //   Account bottom = [select id from account where name = 'Bottom Account' limit 1];

       top.CurrencyIsoCode = 'CAD';
       update top;
        
        // Create opportunities
        String sBU = 'Data Protection';
        List<Opportunity> opps = new List<Opportunity>();
        createOppty(opps, top.id, sBU, 100, true);
        //createOppty(opps, middle.id, sBU, 400, true);
            //createOppty(opps, middle.id, sBU, 500, false);
        
        system.debug(Logginglevel.WARN, '*** ldw opps count ' + opps.size());
        update opps;
        
        Test.startTest();
        
        // Only test one page reference at a time to avoid hitting governor limits
        testPageReference(top, 't');
        testPageReference(top, 's');
        testPageReference(top, 'm');
        testPageReference(top, 'l');
        
        Test.stopTest();
    }
    
    private static void testPageReference(Account acc, String size) {
        ApexPages.currentpage().getParameters().put('id', acc.id);
        ApexPages.currentpage().getParameters().put('size', size);
        ApexPages.StandardController sc = new ApexPages.StandardController(acc);
        AccountRollup_OpenOppRpt_Controller extensionController = new AccountRollup_OpenOppRpt_Controller(sc);
    }

 
	public static testMethod void test_15_ContactRollup_Hidden()
	{
		//Contacts are hidden
		RecordType rt = [select Id, name from RecordType where SobjectType = 'Contact' and name = 'Hidden Record' limit 1];
		
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];
		
		//Create contact
		Contact cTop1 = TestGenerateData.createContact(top.id, 'top1 last', 'top1 first', 'top1@somewhere.com');
		Contact cTop2 = TestGenerateData.createContact(top.id, '2nd top last', '2nd top first', '2ndtop@somwhereelse.com');
		Contact cTop3 = TestGenerateData.createContact(top.id, 'third top last', 'third top first', 'thirdtop@somwhereelse.com');
		Contact cMid1 = TestGenerateData.createContact(middle.id, 'mid1 last', 'mid1 first', 'mid1@somewhere.com');
		Contact cMid2 = TestGenerateData.createContact(middle.id, '2nd mid last', '2nd mid first', '2ndmid@somwhereelse.com');
		Contact cBot1 = TestGenerateData.createContact(bottom.id, 'bot1 last', 'bot1 first', 'bottom1@somewhere.com');
		
		//Make them hidden
		cMId1.RecordTypeId = rt.id;
		cMid2.RecordTypeId = rt.id;
		cBot1.RecordTypeId = rt.id;
		update cMid1;
		update cMid2;
		update cBot1;
		
		Test.startTest();
		
		//accountrollup_batch.runAccountRollupBatchFull(0);
		accountrollup_batch.runAccountRelatedObjRollup(top.id);
		accountrollup_batch.runAccountRollup(top.id);
		
		Test.stopTest();
		
		List<Account> ret = [select id, (select id, Num_Contacts__c, Aggregate_Num_Contacts__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id ];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN,  '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
			
			//Validate rollups    
			Account_Rollup__c roll = a.account_rollups__r[0];
			if (a.id == top.id)
			{
				system.assert(roll.Num_Contacts__c == 3);                
				system.assert(roll.Aggregate_Num_Contacts__c == 3);	//3 are hidden
			}
			else if (a.id == middle.id)
			{
				system.assert(roll.Num_Contacts__c == 0);        	//2 are hidden        
				system.assert(roll.Aggregate_Num_Contacts__c == 0); //bottom is hidden
			}
			else
			{
				system.assert(roll.Num_Contacts__c == 0);        	//bottom is hidden        
				system.assert(roll.Aggregate_Num_Contacts__c == 0);
			}
		}
	}//test_15_ContactRollup_Hidden

	public static testMethod void test_17b_CaseRollup_Hidden()
	{
		//Contacts are hidden
		RecordType rt = [select Id, name from RecordType where SobjectType = 'Case' and name = 'Hidden Record' limit 1];
		
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];
		
		//Create Cases - rollup is only open cases so closed should be ignored
		List<case> caselist = new List<Case>();
        Case cTop1 = new Case(AccountId = top.id, Type = 'POC', Status = 'New');
		Case cTop2 = new Case(AccountId = top.id, Type = 'POC', Status = 'Closed');
		Case cMid1 = new Case(AccountId = middle.id, Type = 'POC', Status = 'New');
		Case cMid2 = new Case(AccountId = middle.id, Type = 'POC', Status = 'Closed');
		Case cBot1 = new Case(AccountId = bottom.id, Type = 'POC', Status = 'New');
		Case cBot2 = new Case(AccountId = bottom.id, Type = 'POC', Status = 'Closed');
		caselist.add(cTop1);
		caselist.add(cTop2);
		caselist.add(cMid1);
		caselist.add(cMid2);
		caselist.add(cBot1);
		caselist.add(cBot2);
		Insert caselist;
		
		//Hide some cases
		cMid1.RecordTypeId = rt.id;
		cBot1.RecordTypeId = rt.id;
		update cMid1;
		update cBot1;
		
		Test.startTest();
		
		//accountrollup_batch.runAccountRollupBatchFull(0);
		accountrollup_batch.runAccountRelatedObjRollup(top.id);
		accountrollup_batch.runAccountRollup(top.id);
		
		Test.stopTest();
		
		List<Account> ret = [select id, (select id, Num_Open_Cases__c, Aggregate_Num_Open_Cases__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id ];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
			
			//Validate rollups    
			Account_Rollup__c roll = a.account_rollups__r[0];
			if (a.id == top.id)
			{
				system.assert(roll.Num_Open_Cases__c == 1);                
				system.assert(roll.Aggregate_Num_Open_Cases__c == 1);	//Middle and bottom are hidden
			}
			else if (a.id == middle.id)
			{
				system.assert(roll.Num_Open_Cases__c == 0);                
				system.assert(roll.Aggregate_Num_Open_Cases__c == 0);	//Middle and bottom are hidden
			}
			else
			{
				system.assert(roll.Num_Open_Cases__c == 0);                
				system.assert(roll.Aggregate_Num_Open_Cases__c == 0);	//Middle and bottom are hidden
			}
		}
	}//test_17b_CaseRollup_Hidden

	public static testMethod void test_19_ComplianceRollup()
	{
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];
		
		TestGenerateData.createTriggerSwitch('ComplianceTrigger', false);
						
		//Create compliance - only Identify, Discover, Create, Evaluate, and Negotiate count
		Id rt = Schema.SObjectType.Compliance__c.getRecordTypeInfosByName().get('Compliance Audit').getRecordTypeId();
		Compliance__c cTop = new Compliance__c(account__c = top.id, Nomination_Notes__c	 = 'Audit for top account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Completed', recordtypeid = rt);
		insert cTop;
		Compliance__c cMid = new Compliance__c(account__c = middle.id, Nomination_Notes__c = 'Audit for middle account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Approved', recordtypeid = rt);
		insert cMid;
		Compliance__c cBot = new Compliance__c(account__c = bottom.id, Nomination_Notes__c = 'Audit for bottom account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Negotiate', recordtypeid = rt);
		insert cBot;

		Test.startTest();
		
		
		//Trigger switch is false but running these triggers the same logic
		//accountrollup_batch.runAccountRollupBatchFull(0);
		accountrollup_batch.runAccountRelatedObjRollup(top.id);
		accountrollup_batch.runAccountRollup(top.id);
				
		Test.stopTest();
		
		List<Account> ret = [select id, Compliance_on_Me__c, Compliance_on_Child__c, Compliance_on_Parent__c, Compliance_Show_Alert__c,
							 	(select id, Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id ];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
			
			//Validate rollups    
			Account_Rollup__c roll = a.account_rollups__r[0];
			if (a.id == top.id)
			{
				system.assert(roll.Num_Compliance_Audits__c == 0);                
				system.assert(roll.Aggregate_Num_Compliance_Audits__c == 2);
				system.assert(roll.Parent_Compliance_Audit__c == false);
				system.assert(a.Compliance_on_Me__c == 0);
				system.assert(a.Compliance_on_Parent__c == 0);
				system.assert(a.Compliance_on_Child__c > 0);
				system.assert(a.Compliance_Show_Alert__c == true);
			}
			else if (a.id == middle.id)
			{
				system.assert(roll.Num_Compliance_Audits__c == 1);                
				system.assert(roll.Aggregate_Num_Compliance_Audits__c == 2);
				system.assert(roll.Parent_Compliance_Audit__c == false);
				system.assert(a.Compliance_on_Me__c > 0);
				system.assert(a.Compliance_on_Parent__c == 0);
				system.assert(a.Compliance_on_Child__c > 0);
				system.assert(a.Compliance_Show_Alert__c == true);
			}
			else
			{
				system.assert(roll.Num_Compliance_Audits__c == 1);                
				system.assert(roll.Aggregate_Num_Compliance_Audits__c == 1);
				system.assert(roll.Parent_Compliance_Audit__c == true);
				system.assert(a.Compliance_on_Me__c > 0);
				system.assert(a.Compliance_on_Parent__c > 0);
				system.assert(a.Compliance_on_Child__c > 0);
				system.assert(a.Compliance_Show_Alert__c == true);
			}
		}

	}//test_19_ComplianceRollup

	public static testMethod void test_19_ComplianceRollup_Moratorium()
	{
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];
		
		TestGenerateData.createTriggerSwitch('ComplianceTrigger', false);
		
		//Create compliance - only Identify, Discover, Create, Evaluate, and Negotiate count
		Id rt = Schema.SObjectType.Compliance__c.getRecordTypeInfosByName().get('Compliance Moratorium').getRecordTypeId();
		Compliance__c cTop = new Compliance__c(account__c = top.id, Nomination_Notes__c	 = 'Audit for top account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Moratorium', recordtypeid = rt, Moratorium_start_date__c = Date.today(), Moratorium_end_Date__c = Date.today());
		insert cTop;
		Compliance__c cMid = new Compliance__c(account__c = middle.id, Nomination_Notes__c = 'Audit for middle account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Moratorium', recordtypeid = rt, Moratorium_start_date__c = Date.today(), Moratorium_end_Date__c = Date.today());
		insert cMid;
		Compliance__c cBot = new Compliance__c(account__c = bottom.id, Nomination_Notes__c = 'Audit for bottom account', Primary_Nominating_BU__c = 'IM', Project_Phase__c = 'Moratorium', recordtypeid = rt, Moratorium_start_date__c = Date.today(), Moratorium_end_Date__c = Date.today());
		insert cBot;

		Test.startTest();
		
		//Trigger switch is false but running these triggers the same logic
		//accountrollup_batch.runAccountRollupBatchFull(0);
		accountrollup_batch.runAccountRelatedObjRollup(top.id);
		accountrollup_batch.runAccountRollup(top.id);
		
		Test.stopTest();
		
		List<Account> ret = [select id, Compliance_on_Me__c, Compliance_on_Child__c, Compliance_on_Parent__c, Compliance_Show_Alert__c, Compliance_Moratorium_on_Me__c, Alert__c,
							 	(select id, Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c from account_rollups__r) 
							 from account where id = :top.id or id = :middle.id or id = :bottom.id ];
		For (Account a : ret)
		{
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r);
			system.debug(Logginglevel.WARN, '*** ldw ' + a.account_rollups__r.size());
			
			//Acct has a rollup object, one and only one
			system.assert(a.account_rollups__r != null && a.account_rollups__r.size() == 1);
			
			//Validate rollups    
			Account_Rollup__c roll = a.account_rollups__r[0];
			if (a.id == top.id)
			{
				system.assert(roll.Num_Compliance_Audits__c == 0);                
				system.assert(roll.Aggregate_Num_Compliance_Audits__c == 0);
				system.assert(roll.Parent_Compliance_Audit__c == false);
				system.assert(a.Compliance_on_Me__c == 0);
				system.assert(a.Compliance_on_Parent__c == 0);
				system.assert(a.Compliance_on_Child__c == 0);
				system.assert(a.Compliance_Show_Alert__c == false);
				system.assert(a.Compliance_Moratorium_on_Me__c == 1);
				system.assert(a.alert__c.contains('Moratorium'));
			}
			else if (a.id == middle.id)
			{
				system.assert(roll.Num_Compliance_Audits__c == 0);                
				system.assert(roll.Aggregate_Num_Compliance_Audits__c == 0);
				system.assert(roll.Parent_Compliance_Audit__c == false);
				system.assert(a.Compliance_on_Me__c == 0);
				system.assert(a.Compliance_on_Parent__c == 0);
				system.assert(a.Compliance_on_Child__c == 0);
				system.assert(a.Compliance_Show_Alert__c == false);
				system.assert(a.Compliance_Moratorium_on_Me__c == 1);
				system.assert(a.alert__c.contains('Moratorium'));
			}
			else
			{
				system.assert(roll.Num_Compliance_Audits__c == 0);                
				system.assert(roll.Aggregate_Num_Compliance_Audits__c == 0);
				system.assert(roll.Parent_Compliance_Audit__c == false);
				system.assert(a.Compliance_on_Me__c == 0);
				system.assert(a.Compliance_on_Parent__c == 0);
				system.assert(a.Compliance_on_Child__c == 0);
				system.assert(a.Compliance_Show_Alert__c == false);
				system.assert(a.Compliance_Moratorium_on_Me__c == 1);
				system.assert(a.alert__c.contains('Moratorium'));
			}
		}

	}//test_19_ComplianceRollup_Moratorium

	public static testMethod void test_misc()
	{
		//Create accounts
		Account top = [select id from account where name = 'Top Account' limit 1];
		Account middle = [select id from account where name = 'Middle Account' limit 1];
		Account bottom = [select id from account where name = 'Bottom Account' limit 1];
		
		Test.startTest();
		
		//Trigger switch is false but running these triggers the same logic
		accountrollup_batch.runAccountRollupBatchSelect(1, new List<Id> { top.id, middle.id, bottom.id });
		
		Test.stopTest();
		
	}//

}
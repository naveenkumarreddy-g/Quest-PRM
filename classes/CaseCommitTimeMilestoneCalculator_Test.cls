@isTest
public class CaseCommitTimeMilestoneCalculator_Test {

	@TestSetup
	static void setupData()
	{
		Country__c ctry = testGenerateData_Q2c.createCountry('Canada');
		insert ctry;
		
		State__c s = testGenerateData_Q2C.createState('Ontario', ctry.id);    
		insert s;
		
		Account acct = TestGenerateData_Q2C.createAccount('Testable', '123 Brant st', 'Burlington', s.id, 'L7R 3Z6', ctry.id, '123');
		insert acct;

		Contact con = TestGenerateData_Q2C.createContact('Doug', 'Gilmour', acct.id);
		con.Email = 'cory.caines@quest.com';
		insert con;
		
		
		// create pricebook, entry, products, assets
		Pricebook2 pb = SCP_TestDataFactory.getStandardPricebook();
		List<Product2> products = SCP_TestDataFactory.getProducts(1, true);
		List<PricebookEntry> pbEntries = SCP_TestDataFactory.getPriceBookEntry(pb.Id, products[0].Id, 1, true);

		// create support proudcts
		List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
		
		Entitlement ent = new Entitlement();
		ent.Name = 'SE-TEST-ENT';
		ent.recordTypeId = EntitlementCheckService.getRecordTypeId();
		ent.AccountId = acct.Id;
		ent.Support_Level2__c = 'Standard';
		ent.Is_Internal__c = true;
		ent.StartDate = Date.today();
		ent.EndDate = Date.today().addDays(365 * 1000);
		ent.BusinessHoursId = EntitlementService.getBusinessHoursByName('24X7');
		ent.SlaProcessId = EntitlementService.getSLAProcessId();
		insert ent;

        // get any needed cases
		List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, con.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 3', 1, true);

	}

	static testMethod void CaseCommitTimeMilestoneCalculator_Test() {
		// Select an existing milestone type to test with
		MilestoneType[] mtLst = [SELECT Id, Name FROM MilestoneType WHERE Name='Commit Time' LIMIT 1];
		if(mtLst.size() == 0) { return; }
		MilestoneType mt = mtLst[0];

        Case c = [SELECT Id, entitlementid FROM Case LIMIT 1];
        
		CaseCommitTimeMilestoneCalculator calculator = new CaseCommitTimeMilestoneCalculator();
		Integer actualTriggerTime = calculator.calculateMilestoneTriggerTime(c.Id, mt.Id);
	}
    
    static testMethod void CaseCommitTimeMilestoneCalculator_IncreasePriority() {
		// Select an existing milestone type to test with
		MilestoneType[] mtLst = [SELECT Id, Name FROM MilestoneType WHERE Name='Commit Time' LIMIT 1];
		if(mtLst.size() == 0) { return; }
		MilestoneType mt = mtLst[0];

        entitlement ent = [select id from entitlement where name = 'SE-TEST-ENT' limit 1];
		Case c = [SELECT Id, entitlementid, scp_entitlement_level__c FROM Case LIMIT 1];
        c.entitlementid = ent.id;
        c.SCP_Entitlement_Level__c = 'Premier';
        system.debug('*********** Test - before entitlement ');
        update c;
        system.debug('*********** Test - after entitlement b   ');
        
        //Starting milestone
        CaseMilestone cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 3 should be 120 min');
        
        //Updating priority will trigger it again
        c.priority = 'Level 2';
        system.debug('*********** Test - before priority update ');
        update c;
        system.debug('*********** Test - after priority update ');

		//Check, decrease in commit time is allowed
        cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 60, 'Premier support for level 2 should be 60 min');
        
    }
    
    static testMethod void CaseCommitTimeMilestoneCalculator_LowerPriority() {
		// Select an existing milestone type to test with
		MilestoneType[] mtLst = [SELECT Id, Name FROM MilestoneType WHERE Name='Commit Time' LIMIT 1];
		if(mtLst.size() == 0) { return; }
		MilestoneType mt = mtLst[0];

        entitlement ent = [select id from entitlement where name = 'SE-TEST-ENT' limit 1];
		Case c = [SELECT Id, entitlementid, scp_entitlement_level__c FROM Case LIMIT 1];
        c.entitlementid = ent.id;
        c.SCP_Entitlement_Level__c = 'Premier';
        update c;

        //Starting milestone
        CaseMilestone cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 3 should be 120 min');
        
        //Updating priority will trigger it again
        c.priority = 'Level 4';
        system.debug('*********** Test - before priority update ');
        update c;
        system.debug('*********** Test - after priority update ');

		//Check, increase in commit time is not allowed
        cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 4 wont increase time, still 120 minutes not 240');
        
    }
 
    static testMethod void CaseCommitTimeMilestoneCalculator_LessThan30() {
		// Select an existing milestone type to test with
		MilestoneType[] mtLst = [SELECT Id, Name FROM MilestoneType WHERE Name='Commit Time' LIMIT 1];
		if(mtLst.size() == 0) { return; }
		MilestoneType mt = mtLst[0];

        entitlement ent = [select id from entitlement where name = 'SE-TEST-ENT' limit 1];
		Case c = [SELECT Id, entitlementid, scp_entitlement_level__c FROM Case LIMIT 1];
        c.entitlementid = ent.id;
        c.SCP_Entitlement_Level__c = 'Premier';
        update c;

        //Starting milestone
        CaseMilestone cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 3 should be 120 min');
        
		system.debug('*********** before: milestone start ' + cm.startdate + ', target ' + cm.targetdate + ', remaining ' + cm.timeremaininginmins);        
        
		//Change start to 100 minutes ago, time remaining is only 20 minutes
		cm.startdate = DateTime.now().addMinutes(-100);
        update cm;

        cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
		system.debug('*********** after: milestone start ' + cm.startdate + ', target ' + cm.targetdate + ', remaining ' + cm.timeremaininginmins);        
        
        //Updating priority will trigger it again
        c.priority = 'Level 2';
        update c;

		//Check, shouldn't change if less than 30 minutes remaining
        cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 2 sticks at 120 due to time remaining');
        
    }    
    
    static testMethod void CaseCommitTimeMilestoneCalculator_NewTimeExpired() {
		// Select an existing milestone type to test with
		MilestoneType[] mtLst = [SELECT Id, Name FROM MilestoneType WHERE Name='Commit Time' LIMIT 1];
		if(mtLst.size() == 0) { return; }
		MilestoneType mt = mtLst[0];

        entitlement ent = [select id from entitlement where name = 'SE-TEST-ENT' limit 1];
		Case c = [SELECT Id, entitlementid, scp_entitlement_level__c FROM Case LIMIT 1];
        c.entitlementid = ent.id;
        c.SCP_Entitlement_Level__c = 'Premier';
        update c;

        //Starting milestone
        CaseMilestone cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 3 should be 120 min');
        
		system.debug('*********** before: milestone start ' + cm.startdate + ', target ' + cm.targetdate + ', remaining ' + cm.timeremaininginmins);        
        
		//Change start to 80 minutes ago, time remaining is only 40 minutes
		cm.startdate = DateTime.now().addMinutes(-80);
        update cm;

        cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
		system.debug('*********** after: milestone start ' + cm.startdate + ', target ' + cm.targetdate + ', remaining ' + cm.timeremaininginmins);        
        
        //Updating priority will trigger it again
        c.priority = 'Level 2';
        update c;

		//Check, shouldn't change since we used 80 minutes of original 120 so setting to 60 would be immediate expired (20 minutes ago)
        cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 2 sticks at 120 due to time remaining');
        
    }      
    
    static testMethod void CaseCommitTimeMilestoneCalculator_NewLessThan30() {
		// Select an existing milestone type to test with
		MilestoneType[] mtLst = [SELECT Id, Name FROM MilestoneType WHERE Name='Commit Time' LIMIT 1];
		if(mtLst.size() == 0) { return; }
		MilestoneType mt = mtLst[0];

        entitlement ent = [select id from entitlement where name = 'SE-TEST-ENT' limit 1];
		Case c = [SELECT Id, entitlementid, scp_entitlement_level__c FROM Case LIMIT 1];
        c.entitlementid = ent.id;
        c.SCP_Entitlement_Level__c = 'Premier';
        update c;

        //Starting milestone
        CaseMilestone cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 3 should be 120 min');
        
		system.debug('*********** before: milestone start ' + cm.startdate + ', target ' + cm.targetdate + ', remaining ' + cm.timeremaininginmins);        
        
		//Change start to 45 minutes ago, time remaining is only 75 minutes
		cm.startdate = DateTime.now().addMinutes(-45);
        update cm;

        cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
		system.debug('*********** after: milestone start ' + cm.startdate + ', target ' + cm.targetdate + ', remaining ' + cm.timeremaininginmins);        
        
        //Updating priority will trigger it again
        c.priority = 'Level 2';
        update c;

		//Check, shouldn't change since we used 45 minutes of original 120 so setting to 60 would only leave us 15 minutes
        cm = [SELECT id, startdate, targetdate, targetresponseinmins, timeremaininginmins, elapsedtimeinmins, timesincetargetinmins, iscompleted, isviolated
                            FROM CaseMilestone WHERE CaseId = :c.id];
        system.assert(cm.targetresponseinmins == 120, 'Premier support for level 2 sticks at 120 due to time remaining');
        
    }            
}
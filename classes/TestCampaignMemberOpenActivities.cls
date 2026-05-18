@isTest
public with sharing class TestCampaignMemberOpenActivities {

	static testMethod void testCampaignMemberOpenActivities() {
		
		Test.startTest();
				
		Campaign c = new Campaign();
		c.name = 'test';
		insert c;
		
		Account a = TestGenerateData.createAccount();
		Contact ct = TestGenerateData.createContact(a.id);
		
		CampaignMember cm = new CampaignMember();
		cm.campaignid = c.id;
		cm.contactid = ct.id;
		insert cm;
		
		ApexPages.currentPage().getParameters().put('ID',cm.id);
		
		CampaignMemberOpenActivities cmoa = new CampaignMemberOpenActivities(new ApexPages.StandardController(cm));
		
		
		Test.stopTest();
	}
}
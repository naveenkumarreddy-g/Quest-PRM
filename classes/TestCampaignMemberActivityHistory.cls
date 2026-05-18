@isTest
private class TestCampaignMemberActivityHistory {

    static testMethod void CampaignMemberActivityHistoryTest() {
		Pagereference pageRef = Page.existingDealRegistration;
		Test.setCurrentPage(pageRef);
		

		Account testAcc = TestGenerateData.createAccount();
		Contact testContact = TestGenerateData.createContact(testAcc.Id);
		Lead lead = TestGenerateData.createLead('testLastName', 'New', 'email@email.net');								//	Lead
		insert lead;
		
		Campaign campaign = new Campaign();
		campaign.Name = 'Test Campaign';
		campaign.IsActive = true;
		insert campaign;
		
		CampaignMember campmemb = new CampaignMember();
		campmemb.CampaignId = campaign.Id;
		campmemb.LeadId = lead.Id;
		campmemb.ContactId = testContact.Id;
		insert campmemb;
		
		insert TestGenerateData.createTask(testContact.Id, campaign.Id);
				
		ApexPages.currentpage().getParameters().put('ID',campmemb.id);
		
		ApexPages.StandardController sc = new ApexPages.StandardController(campmemb); 
		CampaignMemberAcitvityHistory cmah = new CampaignMemberAcitvityHistory(sc);
    }
}
@isTest (seeAllData=false)
public class FeedItemTriggerHandler_Test {

    @testSetup
    public static void setup()
    {

        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        triggerSwitchMap.put('FeedItemTrigger', new Trigger_Switch__c(Name='FeedItemTrigger', Trigger_Function__c=true));

        SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);
        SCP_TestDataFactory.createServerUrls();
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        SCP_TestDataFactory.createSupportProductAttributes(supportProducts);

        List<Account> accounts = SCP_TestDataFactory.getAccounts('Entitlement API Test', 2, true);
        Account acct = accounts[0];

        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'EntitlementAPI', 'Case Contact', 'EntitlementAPI.requestor@email.trash', '800111222', 1, true);
        Contact cnt = contacts[0];
        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, cnt.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);
        delete ts;

		// add collaboration request
		Collaboration_Request__c cr = new Collaboration_Request__c(
			additional_information__c = 'here is some additional information',
			Request_Details__c = 'some request details here',
			External_Tracking_ID__c = 'external_123',
			Reproducable__c = 'Yes',
			Resolution__c = 'Customer/Sales Educated',
			Type__c = '3rd Party',
			Status__c = 'New',
			Steps_Taken__c = 'no steps taken yet'
		);
		insert cr;
    }
    
    @isTest
    public static void testFeedItem()
    {
        Collaboration_request__c cr = [select id, chatter_update__c from collaboration_request__c limit 1];
        system.assert(cr.chatter_update__c == false, 'Flag starts out as false');
        
		//Add chatter
		feedItem f = new feedItem(
			parentId = cr.id,
			type = 'TextPost',
			body = 'HI there'
		);
		insert f;

		//flag should be true now
		cr = [select id, chatter_update__c from collaboration_request__c limit 1];
        system.assert(cr.chatter_update__c == true, 'Flag should be true');
        
        //Add a feed comment
        FeedComment fc = new FeedComment(
            feedItemId = f.id,
            commentType = 'TextComment',
            commentBody = 'Comment 1'
            );
        insert fc;
        
		//flag should be false now
		cr = [select id, chatter_update__c from collaboration_request__c limit 1];
        system.assert(cr.chatter_update__c == false, 'Flag should be false');
        
        //Add another feed comment
        fc = new FeedComment(
            feedItemId = f.id,
            commentType = 'TextComment',
            commentBody = 'Comment 2'
            );
        insert fc;
        
		//flag should be true now
		cr = [select id, chatter_update__c from collaboration_request__c limit 1];
        system.assert(cr.chatter_update__c == true, 'Flag should be true');
        
		//Add another chatter
		f = new feedItem(
			parentId = cr.id,
			type = 'TextPost',
			body = 'HI there #2'
		);
		insert f;

		//flag should be true now
		cr = [select id, chatter_update__c from collaboration_request__c limit 1];
        system.assert(cr.chatter_update__c == false, 'Flag should be false');        
    }

    @isTest
    public static void testFeedItem_account()
    {
        Account a = [select id from account limit 1];
        
		//Add chatter
		feedItem f = new feedItem(
			parentId = a.id,
			type = 'TextPost',
			body = 'HI there'
		);
		insert f;

        //Add a feed comment
        FeedComment fc = new FeedComment(
            feedItemId = f.id,
            commentType = 'TextComment',
            commentBody = 'Comment 1'
            );
        insert fc;
    }

    @isTest
    public static void testFeedItem_contact()
    {
        Contact c = [select id from contact limit 1];
        
		//Add chatter
		feedItem f = new feedItem(
			parentId = c.id,
			type = 'TextPost',
			body = 'i am a feed item'
		);
		insert f;

        //Add a feed comment
        FeedComment fc = new FeedComment(
            feedItemId = f.id,
            commentType = 'TextComment',
            commentBody = 'Comment 1'
            );
        insert fc;
    }
}
public class FeedItemTriggerHandler {

    public static void feedItem_afterInsert(List<FeedItem> triggerNew)
    {
        feedItem_updateCollaborationRequestFlag(triggerNew);
    }
        
    public static void feedComment_afterInsert(List<feedComment> triggerNew)
    {
        set<id> idSet = new set<id>();
        set<id> crIdSet = new set<id>();

		//cannot reference "Parent." on the FeedComment like I can for FeedItem, nor can I reference "FeedItem." 
		//  Apparently can check it in a sub-query so get the IDs first then requery for the Feed Comments related to CR's       
        for (FeedComment i : triggerNew)
        {
            idSet.add(i.id);
        }
        for (FeedComment c : [SELECT Id, ParentId 
                              FROM FeedComment 
                              WHERE Id IN :idSet 
                              AND FeedItemId IN (
                                SELECT Id 
                                FROM FeedItem 
                                WHERE Parent.Type = 'Collaboration_Request__c')])
        {
            crIdSet.add(c.parentid);
        }

        updateCollaborationRequestFlag(crIdSet);    
    }

    private static void updateCollaborationRequestFlag(set<id> crIdSet)
    {
        system.debug('updateCollaborationRequestFlag: ' + crIdSet);
        
        if (crIdSet == null || crIdSet.size() == 0) return;
        
        List<collaboration_request__c> toUpd = [select id, chatter_update__c from collaboration_request__c where id in :crIdSet];
        for (collaboration_request__c cr : toUpd)
        {
            cr.chatter_update__c = !cr.chatter_update__c;
        }
        update toUpd;
    }

    private static void feedItem_updateCollaborationRequestFlag(List<FeedItem> newFeedItems) {
        
        Set<Id> crIdSet = new Set<Id>();
        for (FeedItem c : [SELECT Id, ParentId 
                              FROM FeedItem 
                              WHERE Id in :newFeedItems 
                                AND Parent.Type = 'Collaboration_Request__c'])
        {
            crIdSet.add(c.parentid);
        }

        updateCollaborationRequestFlag(crIdSet);
    }
}
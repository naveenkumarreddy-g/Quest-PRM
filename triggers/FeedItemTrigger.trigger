trigger FeedItemTrigger on FeedItem (after insert) {

    if (trigger.isAfter && trigger.isInsert)
    {
        FeedItemTriggerHandler.feedItem_afterInsert(trigger.new);
    }
}
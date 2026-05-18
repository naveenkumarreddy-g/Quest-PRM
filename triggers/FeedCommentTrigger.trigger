trigger FeedCommentTrigger on FeedComment (after insert) {

    if (trigger.isAfter && trigger.isInsert)
    {
        FeedItemTriggerHandler.feedComment_afterInsert(trigger.new);
    }
}
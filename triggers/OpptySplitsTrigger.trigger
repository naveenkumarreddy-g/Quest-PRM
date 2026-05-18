trigger OpptySplitsTrigger on OpportunitySplit (after insert, after delete) {

    //When oppty splits are added the team members are added too but they're added as read only.  They need to be read/write.
    if (trigger.isafter && trigger.isinsert)
    {
      OpptySplitsTriggerHelper.handleAddOpptySplits(trigger.new);  
    }
    
    
    //When oppty splits are deleted the team members need to go too.
    if (trigger.isafter && trigger.isdelete)
    {
        OpptySplitsTriggerHelper.handleDeleteOpptySplits(trigger.old);     
    }
}
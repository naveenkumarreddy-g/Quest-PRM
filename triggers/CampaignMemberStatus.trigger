trigger CampaignMemberStatus on Campaign (after delete, after insert, after undelete, 
after update, before delete, before insert, before update) {
	if(trigger.isAfter)
	{
		if(trigger.isInsert)
		{
			CampaignHelper.CampaignMemberStatusValues(trigger.new);		
		}
	}
}
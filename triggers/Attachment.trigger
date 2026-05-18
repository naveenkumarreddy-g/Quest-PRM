trigger Attachment on Attachment (after insert, after update, before delete) {

	if(trigger.isInsert && trigger.isAfter)
	{
		List<string> lstCaseId = new List<String>();
		Map<string, string> mapCaseID = new map<string, string>();
		Map<string, string> mapName = new map<string, string>();
		for(Attachment A: Trigger.new)
		{
			String parentid = A.ParentId;
			if(parentid.startswith('500'))
			{
				lstCaseid.add(A.parentid);
				mapCaseid.put(A.parentid, A.id);
				mapName.put(A.parentid, A.name);
			}
		}
		
		if(lstCaseId.size()>0)
		{
			List<Case> lstCaseUpdate = new List<Case>();
			for(Case c: [select id, AttachmentEmail__c, attachmentName__C from case where id in: lstCaseId])
			{
				c.attachmentEmail__c = mapCaseID.get(c.id);
				c.attachmentName__C = mapName.get(c.id);
				lstCaseUpdate.add(c);
			}
			
			if(lstCaseUpdate.size()>0)
			{
				update lstCaseUpdate;
			}
		}
	}
	
	if(trigger.isBefore && trigger.isDelete)
	{
		List<string> lstCaseId = new List<String>();
		Map<string, string> mapCaseID = new map<string, string>();
		Map<string, string> mapName = new map<string, string>();
		for(Attachment A: Trigger.old)
		{
			String parentid = A.ParentId;
			if(parentid.startswith('500'))
			{
				lstCaseid.add(A.parentid);
				mapCaseid.put(A.parentid, A.id);
				mapName.put(A.parentid, A.name);
			}
		}
		

		if(lstCaseId.size()>0)
		{
			List<Case> lstCaseUpdate = new List<Case>();
			for(Case c: [select id, AttachmentEmail__c, attachmentName__C from case where id in: lstCaseId])
			{
				if(c.attachmentEmail__c == mapCaseID.get(c.id))
					c.attachmentEmail__c = '';
				
				if(c.attachmentName__C == mapName.get(c.id))				
					c.attachmentName__C = '';
				lstCaseUpdate.add(c);
			}
			
			if(lstCaseUpdate.size()>0)
			{
				update lstCaseUpdate;
			}
		}
	}
}
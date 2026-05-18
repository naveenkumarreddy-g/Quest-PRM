trigger Competitor on Competitor__c (after delete, after insert, after update, 
before delete, before insert, before update) {
	
	if(trigger.isAfter) 
	{ 
		if(Trigger.isInsert || Trigger.isUpdate)
		{
		List<ID> lstComp = new List<ID>(); 
		List<ID> lstAcc = new List<ID>();
		map<string, string> mapComp = new map<string, string>();
		map<string, Competitor__c> mapAcc = new map<string, Competitor__c>();
		List<Opportunity> lstOpptoUpdate = new List<Opportunity>();
		List<Competitor__c> lstComptoUpdate = new List<Competitor__c>();
		
	 	for(Competitor__c c: Trigger.new)
	 	{
	 		string oppID = c.Opportunity__c;
	 		if(oppID.startswith('006'))
	 		{
	 			lstComp.add(c.opportunity__C);
	 			lstAcc.add(c.Competitor__C);
	 			mapComp.put(c.opportunity__C, c.Competitor__c);
	 			mapAcc.put(c.Competitor__c, c);
	 		}
	 	}
	 	
	 	if(lstComp.size()>0 && lstAcc.size()>0)
	 	{
	 		for(Account a: [select id, competitor__C from Account where id in:lstAcc ])
	 		{
	 			if(a.Competitor__c == false)
	 				lstComptoUpdate.add(mapAcc.get(a.id));	
	 		}
	 		
	 		for(Opportunity o: [select id,Competitor__c from opportunity where id in: lstComp])
	 		{
	 			o.Competitor__c = mapComp.get(o.id);
	 			
	 			lstOpptoUpdate.add(o);
	 		} 
	 	}
	 	
	 		if(lstComptoUpdate.size()>0){
		 		for(Competitor__c c: lstComptoUpdate)
		 		{
		 			c.addError('The selected Competitor does not have the Competitor flag set on the Account.  Please set the Competitor flag on the account or choose a different site where the Competitor flag is already set.');
		 		}
			}
	 	
	 	if(lstOpptoUpdate.size()>0)
	 
	 		update lstOpptoUpdate;
		}
	}
}
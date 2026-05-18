/*
 * Name: POPartyDuplicateCheck
 * Type: Apex Class
 * Test Class: POPartyDuplicateCheckTest
 * Description:  Class called from flow to find matched PO parties
 * Change History:
 *=========================================================================================================
 * Version     Author               Date  Modified              Description
 * 1.0         Chetan                06/01/2020                1. Initial Version created
 */
public class POPartyDuplicateCheck {
//public class MyDupeException extends Exception {}
	 @InvocableMethod(label='Duplicate AccountContact Check')
	public static list<list<sObject>> POPartyDuplicateCheck(List<sObject> Party)
	{
		List<sObject> retList = new List<sObject>();
		List<Id> AccntmatchIds= new List<Id>();
		List<Id> ContmatchIds= new List<Id>();
		Map<Id, double> ret = new Map<Id, double>();
		Boolean PartyType;
		Datacloud.FindDuplicatesResult[] results=null;

		results = Datacloud.FindDuplicates.findDuplicates(Party);
		
		if (results != null && results.size() > 0) 
		{
			for (Datacloud.FindDuplicatesResult findDupeResult : results) 
			{
				for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults()) 
				{
					// Return only match results of matching rules that 
					//  find duplicate records
					Datacloud.MatchResult[] matchResults = 
							dupeResult.getMatchResults();
					//First Record
					Datacloud.MatchResult matchResult = matchResults[0];
					if(matchResult.getEntityType()=='Account')
						PartyType=true;
					Datacloud.MatchRecord[] matchRecords = matchResult.getMatchRecords();
					system.debug('*** csethi- Result- ' + matchRecords);
					// Add matched record to the duplicate records variable
					for (Datacloud.MatchRecord matchRecord : matchRecords) {
						ret.put(matchRecord.getRecord().Id, matchRecord.getMatchConfidence());
						if(matchResult.getEntityType()=='Account')
							AccntmatchIds.add(matchRecord.getRecord().Id);
						else
							ContmatchIds.add(matchRecord.getRecord().Id);
					}
				}
			}
			if (ret != null && ret.size() > 0)
			{
				system.debug('*** csethi-Party Type: ' + PartyType);
				if(AccntmatchIds.Size()>0){
					// BKFX-7180 Get the existing matched parties, we don't want to duplicate every time this is run
					set<id> matchedIds = new set<id>();
					for (PO_Matched_Parties_Account__c m : [select matched_account__c 
									from po_matched_parties_account__c
									where parent_po_party__c = :party[0].Id
									and po_party__c = :party[0].id])
					{
						matchedIds.add(m.matched_account__c);
					}

					for (Integer a = 0; a < AccntmatchIds.Size(); a++ ){
						//Add matched party record only if it doesn't already exist
						if (matchedIds != null && matchedIds.size() > 0 && matchedIds.contains(accntMatchIds.get(a)))
						{
							//Skip - we already have this account in the PO matched parties list
							system.debug('skipping, account ' + accntMatchIds.get(a) + ' alrady exists');
						} else {
							system.debug('adding, account ' + accntMatchIds.get(a) + ' doesnt exists');
							retList.add(new PO_Matched_Parties_Account__c(Matched_Account__c= AccntmatchIds.get(a),
														Match_Percent__c= ret.get(AccntmatchIds.get(a)),
														Parent_PO_Party__c= Party[0].Id,
														PO_Party__c=   Party[0].Id
																		
														));
						}
					}
					system.debug('*** csethi-Matched Party Account: ' + retList);
				}
				if(ContmatchIds.Size()>0){
					// BKFX-7180 Get the existing matched parties, we don't want to duplicate every time this is run
					set<id> matchedIds = new set<id>();
					for (PO_Matched_Parties_Contact__c m : [select Matched_Contact__c 
									from PO_Matched_Parties_Contact__c
									where parent_po_party__c = :party[0].Id
									and Purchase_Order_Party__c = :party[0].id])
					{
						matchedIds.add(m.Matched_Contact__c);
					}

					for (Integer a = 0; a < ContmatchIds.Size(); a++ ){
						//Add matched party record only if it doesn't already exist
						if (matchedIds != null && matchedIds.size() > 0 && matchedIds.contains(ContmatchIds.get(a)))
						{
							//Skip - we already have this account in the PO matched parties list
							system.debug('skipping, contact ' + ContmatchIds.get(a) + ' alrady exists');
						} else {
							system.debug('adding, contact ' + ContmatchIds.get(a) + ' doesnt exists');
							retList.add(new PO_Matched_Parties_Contact__c(Matched_Contact__c= ContmatchIds.get(a),
														Match_Percent__c= ret.get(ContmatchIds.get(a)),
														Parent_PO_Party__c= Party[0].Id,
														Purchase_Order_Party__c=Party[0].Id
														));
						}
					}
				}
					system.debug('*** csethi-Matched Party Contact: ' + retList);
			}
		}
		system.debug('*** csethi-Matched Records ' + retList);
		Set<sobject> DupSet = new Set<sobject>();
		List<sobject> FinalList = new List<sobject>();
		DupSet.addAll(retList);
		FinalList.addAll(DupSet);
		system.debug('*** csethi-Matched Records Final List ' + FinalList);
		return  new list<list<sObject>>{FinalList} ;
	}
}
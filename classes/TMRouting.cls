//Test class TMRouting_Test

public class TMRouting {

    //
	//Assignment type, passed in, value matches that on SRC and used to query for valid set of SRC records
	public static string ASSIGNMENT_TYPE_LEAD = 'Lead';
	//public static string ASSIGNMENT_TYPE_NEWBUS = 'New Business Oppty/Quote';
	public static string ASSIGNMENT_TYPE_RENEWAL = 'Renewal';
	public static string ASSIGNMENT_TYPE_RENEWAL_TERM = 'Renewal - Term';
	public static string ASSIGNMENT_TYPE_RENEWAL_SAAS = 'Renewal - SaaS';
	public static string ASSIGNMENT_TYPE_RENEWAL_PERPETUAL = 'Renewal - Perpetual';

	public static string TERRITORY_ASSIGNMENT_MANUAL = 'Territory2Manual';
	public static string TERRITORY_ASSIGNMENT_RULE = 'Territory2AssignmentRule';
 
	public static string UNASSIGNED_QUEUE = '00G30000001oe3Q';
    public static string DAPI_USER = '005a000000912FgAAI';
	public static string NO_SALES_CREDIT_USER = '00530000004Cvcq';
 
	public static void doAssignment(string assignmentType, map<id, TMRouting_Helper.assignee> toAssign)
	{
		system.debug('doAssignment : records = ' + toAssign);

		//Of the territories, find the matching SRCs considering product logic. For oppty/quote they come from account.
		Map<id, list<TMRouting_Helper.assignmentRule>> matchingSRCs = AssignRecords(assignmentType, toAssign);

		//Process the results
		for (id objId : toAssign.keyset())
		{
			//Of the matching SRCs, find a named account winner first

			system.debug('doAssignment : matchingSRCs (' + matchingSRCs?.get(objId)?.size() + ') = ' + matchingSRCs);

			// 1. Get the named territories from the object being assigned
			TMRouting_Helper.assignee obj = toAssign.get(objId);
			set<string> namedTerritories = new set<string>();
			set<string> ruleBasedTerritories = new set<string>();

			for (TMRouting_Helper.territory t : obj.territories)
			{
				if (t.assignmentType == TERRITORY_ASSIGNMENT_MANUAL) namedTerritories.add(t.territoryName);
				else if (t.assignmentType == TERRITORY_ASSIGNMENT_RULE) ruleBasedTerritories.add(t.territoryName);
			}

			system.debug('doAssignment : namedTerritories (' + namedTerritories.size() + ') = ' + namedTerritories);
			system.debug('doAssignment : ruleBasedTerritories (' + ruleBasedTerritories.size() + ') = ' + ruleBasedTerritories);

			map<integer, list<TMRouting_Helper.assignmentRule>> prodRankMap = new map<integer, list<TMRouting_Helper.assignmentRule>>();
			list<TMRouting_Helper.assignmentRule> winningRules = new list<TMRouting_Helper.assignmentRule>();
			boolean named = false;

			//2. If found, see if any of the matching SRCs are for that territory (may be more than one). If more than
			//   one matching SRC pick the one with the highest product rank matching (primary, specific interest, all)
			if (namedTerritories != null && namedTerritories.size() > 0)
			{
				winningRules = getWinningRules(namedTerritories, matchingSRCs.get(objId));
				system.debug('doAssignment : winningRules (Named) (' + winningRules.size() + ') = ' + winningRules);
				if (winningRules.size() > 0) named = true;
			}
			
			//If no named rules matched (or we didn't have any) check geo
			if (ruleBasedTerritories != null && ruleBasedTerritories.size() > 0 && winningRules.size() == 0)
			{
				//If no named match, find a geo territory winner
				winningRules = getWinningRules(ruleBasedTerritories, matchingSRCs.get(objId));
				system.debug('doAssignment : winningRules (geo) (' + winningRules.size() + ') = ' + winningRules);
			}

			//Update the object with territory & owner
			if (winningRules == null || winningRules.size() == 0) 
			{
				obj.assignedOwnerId = ((assignmentType == ASSIGNMENT_TYPE_LEAD) ? UNASSIGNED_QUEUE : NO_SALES_CREDIT_USER);
				obj.assignmentMsg = 'No matching rule.';
				obj.assignedTerritory = '';
				obj.assignedTerritoryId = null;
				system.debug('doAssignment : no matching rules');
			}
			else if (winningRules.size() == 1)
			{
				system.debug('doAssignment : assignment type = ' + assignmentType + ' / ' + ASSIGNMENT_TYPE_LEAD);
				system.debug('doAssignment: winning rule queue owner ' + winningRules[0].queueOwner);
				system.debug('doAssignment: winning rule rep ' + winningRules[0].repId);
				
				//LDW 7/13/23 for leads, owner can be a queue so that we can get rid of lead assignment rules for sharktanks
				obj.assignedOwnerId = (assignmentType == ASSIGNMENT_TYPE_LEAD && !string.isblank(winningRules[0].queueOwner) && winningRules[0].queueOwner != null) ? winningRules[0].QueueOwner : winningRules[0].repId;
				obj.assignmentMsg = (named ? 'NamedRep: ' : 'GeoRep: ') + winningRules[0].ruleName;
				//If the SRC has multiple territories then pick the first matching one
				for (TMRouting_Helper.territory t : obj.territories)
				{
					if (winningRules[0].territoryNameSet.contains(t.territoryName))
					{
						obj.assignedTerritory = t.territoryName;
						obj.assignedTerritoryId = t.territoryId;
						break;
					}
				}
				obj.assignedNamed = named;
				obj.assignedGeo = !named;
				system.debug('doAssignment : winning rule ' + winningRules[0]);
				system.debug('doAssignment: assignedOwnerId = ' + obj.assignedOwnerId);
			}
			else
			{
				obj.assignedOwnerId = ((assignmentType == ASSIGNMENT_TYPE_LEAD) ? UNASSIGNED_QUEUE : NO_SALES_CREDIT_USER);
				obj.assignmentMsg = '';
				for (TMRouting_Helper.assignmentRule r : winningRules)
					obj.assignmentMsg += r.ruleName + ',';
				obj.assignedTerritory = '';
				obj.assignedTerritoryId = null;
				system.debug('doAssignment : multiple matches ' + obj.assignmentMsg);
			}
		}
		

	}

	public static Map<id, list<TMRouting_Helper.assignmentRule>> AssignRecords(string assignmentType, map<id, TMRouting_Helper.assignee> records)
	{
		Set<String>objProdSet=new Set<String>();
		map<String, id>objTerriSet=new map<String, id>();
	
		//return map of sobject id to assignment rules (map of assigment rule id to rule)
		Map<id, list<TMRouting_Helper.assignmentRule>> matchingSRCs = new Map<id, list<TMRouting_Helper.assignmentRule>>();

		// ********************************

		//Get the Products & Territories to query SRC records
		for(TMRouting_Helper.assignee obj : records.values())
		{
			matchingSRCs.put(obj.objectId, new list<TMRouting_Helper.assignmentRule>());

			objProdSet.add(obj.prodGroup);

			if (obj.territories == null || obj.territories.size() == 0)
				continue;

			for (TMRouting_Helper.territory ter : obj.territories)
				objTerriSet.put(ter.territoryName, ter.territoryId);
		}  
			
		system.debug('TMRouting.AssignRecords : records ' + records);
		system.debug('TMRouting.AssignRecords : objProdSet ' + objProdSet);
		system.debug('TMRouting.AssignRecords : objTerriSet ' + objTerriSet);
	
		//Fetch the matched SRCs data - maps of SRC Name to criteria 
		Map<String,TMRouting_Helper.assignmentRule> SRCMap=new Map<String,TMRouting_Helper.assignmentRule>();
		Map<String,String> mtypeMap=new Map<String,String>();
		map<string,integer> mqlRankMap = new map<string, integer>();		
		Map<String,Map<String,map<String,String>>> productMap=new Map<String,Map<String,Map<String,String>>>();

		QueryForSRCs(objProdSet, objTerriSet, assignmentType, SRCMap, mtypemap, productMap);
	
		boolean repfound=false;
		boolean repprimary=false;
		system.debug('MQL Type Map--'+mtypeMap);
		system.debug('SRCMap ' + SRCMap);
		system.debug('productMap ' + productMap);
			
		//For each assigned record
		for(TMRouting_Helper.assignee o : records.values())
		{
			system.debug('*** ldw theObject is ' + o);
			
			//For each potential matching SRC
			for(String s : SRCMap.KeySet())
			{
				system.debug('*** ldw working on src ' + s);
				
				TMRouting_Helper.assignmentRule src = srcMap.get(s);

				repprimary=false; repfound=false; 
				
				//Need to match the basics - product group
				if (!(productMap.get(s) != null && productMap.get(s).KeySet().contains(o.prodGroup)))
					continue;
				
				system.debug('*** ldw product group matches : ' + o.prodGroup);
					
				//For renewals, check product type (term, SaaS, perpetual)
				if (!checkProductType(src, o, assignmentType)) 
					continue;

				system.debug('*** ldw product type matches: ' + o.prodType + ', ' + src.assignmentObject + ', ' + assignmentType);

				//Check the header criteria
				if (!checkHeaderCriteria(o, s, mtypeMap, mqlRankMap))
					continue;
					
				system.debug('*** ldw product header criteria matches : ' + o.mqlType + ', looking at pi map: ' + productMap.get(s).get(o.prodGroup).keyset());

				integer mqlRank = mqlRankMap.get(s);
				string mqlRankType = mqlRank == 1 ? 'ActualMatch' : 'BlankMatch';

				//Now check product interest = keyset list is semi colon delimited list of product interest values so simple "contains" is matching true
				//		on both ApexSQL Build and ApexSQL Build Professional.  Need to consider the delimiter.       
				if(new List<String>(productMap.get(s).get(o.prodGroup).KeySet())[0].contains(o.prodInterest + ';') || 
					productMap.get(s).get(o.prodGroup).KeySet().Contains(o.prodInterest) ||
					productMap.get(s).get(o.prodGroup).KeySet().Contains('ALL'))
				{
					system.debug('Product Interest matched..');  
					
					if(productMap.get(s).get(o.prodGroup).Values()[0] != null && productMap.get(s).get(o.prodGroup).Values()[0].contains(o.prodInterest))
					{
						system.debug('Primary user matched.Specific Primary PI.');
						repfound=true;
						matchingSRCs.get(o.objectId).add(new TMRouting_Helper.assignmentRule(src, 'PISpecific', 2, mqlRankType, mqlRank, src.territories));
					}
					
					if(!repfound && (productMap.get(s).get(o.prodGroup) != null) && (productMap.get(s).get(o.prodGroup).keyset().contains('ALL')))
					{
						system.debug('Primary user matched..with ALL.');                                                                      
						repfound=true;
						repprimary=true;
						matchingSRCs.get(o.objectId).add(new TMRouting_Helper.assignmentRule(src, 'PrimaryProd', 1, mqlRankType, mqlRank, src.territories));
					}
					
					if(repprimary==false&&repfound==false){
						repfound=true;
						matchingSRCs.get(o.objectId).add(new TMRouting_Helper.assignmentRule(src, 'JustPIMatch', 3, mqlRankType, mqlRank, src.territories));
					}
				}
				
				system.debug('*** ldw repFound ' + repFound);
				
			}//for each assignment rule
			
			//Order of ranking for product matches is PrimaryProd, PISpecific, JustPIMatch

		}//end of outer for loop

		system.debug('*** ldw matchingSRCs : ' + matchingSRCs);
		return matchingSRCs;
	}

	public static void QueryForSRCs(Set<String>prodSet, map<String, id>Terriset, string assignmentType, Map<String,TMRouting_Helper.assignmentRule> srcMap, Map<String,String> mtypeMap, Map<String,Map<String,map<String,String>>> productMap)
	{
		system.debug('QueryForSRCs - assignmentType ' + assignmentType + ' ' + terriset);
		system.debug('prodSet ' + prodSet);
		
		string assignTypeForQuery = '\'' + assignmentType + '\'';
		if (assignmentType == ASSIGNMENT_TYPE_RENEWAL) 
            assignTypeForQuery = '\'' + ASSIGNMENT_TYPE_RENEWAL_PERPETUAL + '\', \'' + ASSIGNMENT_TYPE_RENEWAL_SAAS + '\', \'' + ASSIGNMENT_TYPE_RENEWAL_TERM + '\'';

		set<string> leadQueueNames = new set<string>();

		//Query for the valid SRCs based on territory.  territories come from lead (using tmrouting_helper
		//	dummy accounts) or oppty/quote account.
		map<string, list<src_territory__c>> srcList = new map<string, list<src_territory__c>>();
		set<id> srcIdSet = new set<id>();
        
        set<id> territoryIds = new set<id>();
        territoryIds.addall(terriSet.values());
            
        string sql = string.format('select sales_rep_configuration__c, sales_rep_configuration__r.name, ' +
                                            'sales_rep_configuration__r.sales_rep_name__c, sales_rep_configuration__r.sales_rep_name__r.name, ' +
                                            'territory_id__c, territory_name__c, sales_rep_configuration__r.Queue_Owner_Leads__c ' +
                                            'from src_territory__c ' +
                                            'where sales_rep_configuration__r.sales_rep_name__c != null  ' +
                                            'and sales_rep_configuration__r.sales_rep_name__r.isactive = true  ' +
                                            'and sales_rep_configuration__r.sales_rep_name__r.profile.name != \'nologon\'  ' +
                                   'and sales_rep_configuration__r.assignment_object__c includes ({0}) ' +
                                   'and territory_id__c in :territoryIds', new string[]{assignTypeForQuery});
        system.debug('sql ' + sql);
        
        for (src_territory__c ter : database.query(sql)) 
		{
			system.debug('found src / territory: ' + ter.sales_rep_configuration__r.name + ', ' + ter.territory_name__c);

			srcIdSet.add(ter.sales_rep_configuration__c);
			if (!srclist.containskey(ter.sales_rep_configuration__r.name)) srcList.put(ter.sales_rep_configuration__r.name, new list<src_territory__c>());
			srcList.get(ter.sales_rep_configuration__r.name).add(ter);

			if (!string.isblank(ter.Sales_Rep_Configuration__r.Queue_Owner_Leads__c))
				leadQueueNames.add(ter.Sales_Rep_Configuration__r.Queue_Owner_Leads__c);
		}

		system.debug('queryForSRCs - terr');

		map<string, id> leadQueueIds = new map<string, id>();
		if (assignmentType == ASSIGNMENT_TYPE_LEAD && leadQueueNames != null && leadQueueNames.size() > 0)
		{
			for (QueueSobject q : [SELECT QueueId, Queue.Name FROM QueueSobject WHERE SobjectType = 'Lead' and queue.name in :leadQueueNames])
				leadQueueIds.put(q.queue.name, q.queueId);
		}

		//ProductMapping
		//LDW 5/1/20 Q2C2-507 - pull records by assignment type
		//LDW 11/3/21 BKFX 1402 - need to also exclude those with "nologon" profile, they cannot be the owner of records anyway
		//LDW 1/25/23 src rewrite - Query products matching product group but also having territores of the object's territories
		for(User_Mapping_Product__c uMapPrgp : [select id,Product_Group__r.name,Product_Group__c,PI_Primary__c,Product_Interests__c,
												User__r.name,user__c,Sales_Rep_Configuration__r.MQL_Type__c,
												Sales_Rep_Configuration__r.Sales_Rep_Name__c, Sales_Rep_Configuration__c,
												Sales_Rep_Configuration__r.name, Sales_Rep_Configuration__r.Assignment_Object__c,
												sales_rep_configuration__r.Queue_Owner_Leads__c 
												from User_Mapping_Product__c  
												where (Product_Group__c IN:prodSet or product_group__r.name in :prodSet)	//Oppty & quote use name not id
												and Sales_Rep_Configuration__c in :srcIdSet]  )
		{ 
			system.debug('uMapPrgp found ' + uMapPrgp.sales_rep_configuration__r.name + ' with product ' + uMapPrgp.product_group__r.name);

			string useForProductGroup = uMapPrgp.product_Group__c;
			if (assignmentType != ASSIGNMENT_TYPE_LEAD)
				useForProductGroup = uMapPrgp.product_group__r.name;
			
			list<TMRouting_Helper.territory> territories = new list<TMRouting_Helper.territory>();
			if (srcList.get(uMapPrgp.sales_rep_configuration__r.name) != null)
			{
				for (src_territory__c t : srcList.get(uMapPrgp.sales_rep_configuration__r.name))
				{
					system.debug('adding src territory ' + t.territory_name__c + ' to territories list');
					territories.add(new TMRouting_Helper.territory(t.territory_name__c, t.territory_id__c, null, null));
				}
			}

			//User SCR Map - territory ID cannot be populated here becuase right now SRC can have more than one territory 
			//		in a semi-colon delimited list

			//LDW 7/13/23 BKFX-7128 need to be able to assign Queue so we can get rid of lead assignment rules that are firing at the wrong time
			//  The SRC stores the queue name, I need the queue ID on the assignmentRule 
			TMRouting_Helper.assignmentRule ar = new TMRouting_Helper.assignmentRule(uMapPrgp, null, null, null, null, territories);
			string qOwner = uMapPrgp.Sales_Rep_Configuration__r.Queue_Owner_Leads__c;
			if (assignmentType == ASSIGNMENT_TYPE_LEAD && !string.isblank(qOwner) && leadQueueIds.containskey(qOwner))
				ar.queueOwner = leadQueueIds.get(qOwner);

			srcMap.put(uMapPrgp.Sales_Rep_Configuration__r.name, ar);
			

			//MQL Type Map  - 3/2/2023 this can apparently be null now, need to have an entry in the map for the SRC with a blank mql type 
			//if(uMapPrgp.Sales_Rep_Configuration__r.MQL_Type__c!=null)
			//{
				if (assignmentType == ASSIGNMENT_TYPE_LEAD)	
					mtypeMap.put(uMapPrgp.Sales_Rep_Configuration__r.name,uMapPrgp.Sales_Rep_Configuration__r.MQL_Type__c);
				else
					mtypeMap.put(uMapPrgp.Sales_Rep_Configuration__r.name,'ANY');
			//}

			//Product - > Product interest and Primary flag map.    
			if(!productMap.KeySet().Contains(uMapPrgp.Sales_Rep_Configuration__r.name)){
				productMap.put(uMapPrgp.Sales_Rep_Configuration__r.name,new Map<String,Map<String,String>>{useForProductGroup=>new Map<String,String>{uMapPrgp.Product_Interests__c=>uMapPrgp.PI_Primary__c}});
			}else{
				if(!productMap.get(uMapPrgp.Sales_Rep_Configuration__r.name).KeySet().contains(useForProductGroup))
					productMap.get(uMapPrgp.Sales_Rep_Configuration__r.name).put(useForProductGroup,new Map<String,String>{uMapPrgp.Product_Interests__c=>uMapPrgp.PI_Primary__c});
			}
		}
	}//Function End

	public static boolean checkProductType(TMRouting_Helper.assignmentRule src, TMRouting_Helper.assignee obj, string assignmentType) 
	{
		//Only checking product type for renewal oppty/quote assignments
		if (assignmentType != ASSIGNMENT_TYPE_RENEWAL) return true;

		//Assignment Object on the SRC specifies whether they cover renewal term, SaaS or perpetual

		boolean isTerm = RenewalAssignmentHandler.isTermProduct(obj.prodType);
		boolean isSaaS = RenewalAssignmentHandler.isTermSubSaaSProduct(obj.prodGroup, obj.prodType);

		if (src.assignmentObject.contains(ASSIGNMENT_TYPE_RENEWAL_TERM) && isTerm) return true;
		if (src.assignmentObject.contains(ASSIGNMENT_TYPE_RENEWAL_SAAS) && isSaaS) return true;
		if (src.assignmentObject.contains(ASSIGNMENT_TYPE_RENEWAL_PERPETUAL) && !isTerm && !isSaas) return true;

		return false;
	}

	public static boolean checkHeaderCriteria(TMRouting_Helper.assignee o, string s, Map<String,String> mtypeMap, map<string,integer> mqlRankMap)
	{
	  boolean mqlMatch = false;
	  
	  system.debug('*** ldw checkHeaderCritieria object has values ' + o.mqlType);
	  if (mtypeMap == null || !mtypeMap.containskey(s)) system.debug('*** ldw checkHeaderCritieria mtypeMap is null or doesnt contain ' + s);
	  
	  //If value is on the record it has to be on the rule and has to match...unless we have the "OR" condition for company size & revenue
	  //If value is NOT on the record but on the rule, cannot be considered a match.
	  //If value is NOT on the record and not on the rule then it can be considered a match.
	  
		  // LDW 3/5/23 have to rank the mql match now that it's optional on the SRC - 1 is an actual match ranked higher for multiple
		  //   matches, 2 is if it was blank but still can be considered and ranked lower for multiple matches
	  //MQL Type
	  if (mtypeMap != null && mtypeMap.containskey(s) && mtypeMap.get(s) != null)
	  {
		system.debug('*** ldw checkHeaderCriteria - mqlType ' + o.mqlType + ' & ' + mtypeMap);
		
		//Since the rule has values, it has to match on the record
		if (o.mqlType != null && mtypeMap.get(s).contains(o.mqlType))
		{
		  system.debug('*** ldw checkHeaderCriteria - mqlType match on ' + o.mqlType);
		  mqlMatch = true;
				  mqlRankMap.put(s, 1);
		}
		else  // mqlType is not on the record but rule has mqlTypes, or values don't match
		{
		  return false;                
		} 
	  }
	  else  // mqlType is not on the rule so we can't consider that for comparison, it's not a match but it doesn't exclude the rule.
	  {
		system.debug('*** ldw checkHeaderCriteria - mqlType is blank on the rule, default match');
		mqlMatch = true;  //3/2/2023 this should have been true, i think it was false becasue at one point it was considering other header criteria
		mqlRankMap.put(s, 2);            
	  }        

	  system.debug('*** ldw checkHeaderCriteria, leaving ' + mqlMatch);
	  return mqlMatch;
	}

	public static list<TMRouting_Helper.assignmentRule> getWinningRules(set<string>territoryList, List<TMRouting_Helper.assignmentRule> ruleList)
	{
	  //Multiple rules can match but there's a ranking to the product match (primary product interest, pi specific, all)
	  //  store in a map so that we only get the winning src once if it specifies multiple territories and more than one territory matches
	  //map<integer, map<string, TMRouting_Helper.assignmentRule>> prodRankMap = new map<integer, map<string, TMRouting_Helper.assignmentRule>>();
	  
	  //LDW 3/5/23 for territory planning we took away the product interest and primary, so there's really no ranking on produts anymore.
	  //   There is however a ranking on header match - either an actual match on MQL Type or they're both blank.  Actual match is higher than blank match.
	  map<integer, map<string, TMRouting_Helper.assignmentRule>> mqlRankMap = new map<integer, map<string, TMRouting_Helper.assignmentRule>>();
	  
	  list<TMRouting_Helper.assignmentRule> winningRules = new list<TMRouting_Helper.assignmentRule>();
  
	  system.debug('getWinningRules - territoryList (' + territoryList?.size() + '): ' + territoryList);
	  system.debug('getWinningRules - ruleList (' + ruleList?.size() + '): ' + ruleList);
	  
	  //Looking through either the named territories or geo territories. See if the winning rules match the territory.
	  //  If yes return those winning rules by product match rank.
	  if (territoryList != null && territoryList.size() > 0)
	  {
		for (string terr : territoryList)
		{
		  for (TMRouting_Helper.assignmentRule rule : ruleList)
		  {
			system.debug('getWinningRules - working on terr ' + terr + ', rule ' + rule + ', terrNameSet ' + rule.territoryNameSet);
  
			if (rule.territoryNameSet.contains(terr))
			{
			  system.debug('getWinningRules - rule ' + rule.ruleName + ' matches territory with mql rank ' + rule.mqlMatchRanking);
  
			  integer rank = rule.mqlMatchRanking;
			  if (!mqlRankMap.containskey(rank)) mqlRankMap.put(rank, new map<string, TMRouting_Helper.assignmentRule>());
			  mqlRankMap.get(rank).put(rule.ruleName, rule);
  
			  system.debug('getWinningRules - mqlRankMap ' + mqlRankMap);
			}
		  }
		}
  
		//MQL match ranking is both src and lead have values and they match, secondary is SRC is blank and doesn't matter what lead has
		if (mqlRankMap.containskey(1))  winningRules.addall(mqlRankMap.get(1).values());
		else if (mqlRankMap.containskey(2)) winningRules.addall(mqlRankMap.get(2).values());
	  }
  
	  system.debug('getWinningRules returning (' + winningRules.size() + ') ' + winningRules);
	  return winningRules;
	}

}
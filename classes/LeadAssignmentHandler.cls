// Test Class = TMRouting_Test

public class LeadAssignmentHandler {

    //
    public static boolean fromLeadReassignment = false;
    
	public class InvocableRequest {
		@InvocableVariable(label='Lead Id' required=true)
		public Id leadId;
		@InvocableVariable(label='Service Action' description='The Lead Assignment Service action to Invoke' required=true)
		public string action; 
	}

	public class InvocableResponse {
		@InvocableVariable(label='Message')
		public String message;
		@InvocableVariable(label='Success')
		public Boolean success;
		@InvocableVariable(label='Reassign')
		public Boolean reassign;
		@InvocableVariable(label='Data')
		public String data;
	}

	@InvocableMethod(label='AssignLead')
	public static List<InvocableResponse> InvokeService(List<InvocableRequest> requests) {
		System.debug('LeadAssignmentHandler.InvokeService :: requests = ' + requests);
		InvocableRequest req = requests[0];
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();

		if (req.action == 'AssignLead') {
			list<lead> toAssign = new list<lead>();
			return LeadAssignmentHandler.assignLead(req.leadId);
		} else {		
			response.success = false;
			response.message = 'The selected action does not exist';
		}

		responses.add(response);
		return responses;
	}

	public static List<InvocableResponse> AssignLead(Id leadId) {
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();
		response.success = false;

		if (leadId == null) {
			response.message = 'Lead Id is required';
			responses.add(response);
			return responses;
		}
        
		fromLeadReassignment = true;
        
        //Do we have lead with tasks?
        map<id, task> taskMap = new map<id, task>([select id from task where whoId = :leadId and recordtype.DeveloperName  = 'Quest_Lead_Response_Task']);
        if (taskMap == null || taskMap.size() == 0)    
			doLeadAssignment(new set<id>{leadId});
        else
            doTaskAssignment(new set<id>(taskMap.keyset()));	

        //Process results
        //16809 LDW adding account segment to assignment rules, thus need it for lead territories
		lead l = [select id, name, owner.name, Eloqua_Matched_Contact__c, 
				Domain_Assignment_Result__c, Domain_Assignment_Match__c, Domain_Assignment_Match__r.name, 
				Eloqua_Num_of_Employees__c, Eloqua_Sales_Volume__c, TM_Multiple_Owner_found__c, domain__c, run_assignment__c,
                  Account_Segment__c
				from lead where id = :leadId limit 1];

		system.debug('assignLead: Eloqua_matched_Contact__c' + l.Eloqua_matched_Contact__c);
		system.debug('assignLead: Domain_Assignment_Result__c' + l.Domain_Assignment_Result__c);
		system.debug('assignLead: Domain_Assignment_Match__c' + l.Domain_Assignment_Match__c);
		system.debug('assignLead: Eloqua_Num_of_Employees__c' + l.Eloqua_Num_of_Employees__c);
		system.debug('assignLead: Eloqua_Sales_Volume__c' + l.Eloqua_Sales_Volume__c);

		if (l.Eloqua_matched_Contact__c != null) {
			response.message = 'Lead was assigned using Eloqua Matched Contact. See Eloqua Matching Info tab for details.';
			response.success = true;
			response.reassign = false;
		} else if (l.Domain_Assignment_Result__c == 'Named' && l.Domain_Assignment_Match__c != null) {
			response.message = 'Lead was assigned to a Named Account rep via domain matching logic. See Eloqua Matching Info tab for details.';
			response.success = true;
			response.reassign = false;
		} else if (l.Domain_Assignment_Result__c == 'Try Domain Geo') {
			response.message = 'Lead was not assigned via Named Account domain matching. Click Next to try finding a Geo rep via domain matching.';
			response.success = true;
			response.reassign = true;
		} else if (l.Domain_Assignment_Result__c == 'Domain Geo') {
			response.message = 'Lead was assigned to a Geo rep via domain matching logic. See Eloqua Matching Info tab for details.';
			response.success = true;
			response.reassign = false;
		} else if (l.Domain_Assignment_Result__c == 'Try Geo') {
			response.message = 'Lead was not assigned via Named Account or Geo Rep domain matching. Click Next to assign using standard Lead logic.';
			response.success = true;
			response.reassign = true;
		} else if (l.Eloqua_Num_of_Employees__c > 0 || l.Eloqua_Sales_Volume__c > 0) {
			response.message = 'Lead assigned using Eloqua Employee or Sales information. See Eloqua Matching Info tab for details.';
			response.success = true;
			response.reassign = false;
		} else {
			response.message = 'Assignment process is complete.';
			response.success = true;
			response.reassign = false;
		}

		responses.add(response);
		return responses;
	}

    public static void doLeadAssignment(set<id> leadIdSet)	
    {
        //Called from LeadTriggerHandler.handleAfterUpdate (Lead trigger) and LeadTrigger (currentyly inactive).  Only passes in the leads if marked for assignment

        map<id, TMRouting_Helper.assignee> toAssign = new map<id, TMRouting_Helper.assignee>();
        map<id, Lead> useTheseLeads = new map<id, Lead>();
        
        if (leadIdSet == null || leadIdSet.size() == 0) {
            system.debug('doLeadAssignment leaving, nothing to assign');
            return;
        }
        
        //16809 LDW adding account segment to assignment rules, thus need it for lead territories
        for (Lead l : [select id, routing_type__c, product_group__c, product_group__r.name,
                       product_interest__c, product_interest__r.name,
                       Eloqua_Matched_Contact__c, Eloqua_Matched_Contact__r.AccountId, eloqua_employee_range__c, eloqua_sales_range__c,
                       country_name__c, zip_postal_code__c, state_name__c, account_type_2__c, 
                       Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c, industry__c, industry,
                       Account_Segment__c
                       from lead where id in :leadIdSet])
        {
            system.debug('doLeadAssignment: status before = ' + l.domain_assignment_result__c);
            
            //IF we're on second or third pass, leave the domain status field as is.  Else clear it out so we start over
            if (l.domain_assignment_result__c != 'Try Domain Geo' && l.domain_assignment_result__c != 'Try Geo') 
                l.domain_assignment_result__c = '';
            
            system.debug('doLeadAssignment: status after = ' + l.domain_assignment_result__c);
            
            useTheseLeads.put(l.id, l);
        }
        
        //Get the tasks for those leads
        map<id, task> leadTaskMap = new map<id, task>();
        for (task t : [select id, Product_Group__c, Product_Group__r.name, Product_Interest__r.name, MQL_Type__c, ownerid, whoid
                       from Task where whoId in :useTheseLeads.keyset() and recordtype.DeveloperName  = 'Quest_Lead_Response_Task']) 
        {
            leadTaskMap.put(t.whoId, t);
        }
        
        //Setup the list of items to assign
        //ADO 4570 10/2/24 no longer require a task for assignment.  Apparently assignments are happening for eloqua leads even before the task
        //  is created.  All of the data fields are on the lead anyway, just pull from the lead.  Leave the task query because if one exists
        //  we do update the task owner to the lead owner.
        for (id leadId : useTheseLeads.keyset()) {
            Lead l = useTheseLeads.get(leadId);
            system.debug('doLeadAssignment : have pg ' + l.product_group__r.name + ', pi ' + l.product_interest__r.name + ', mql ' + l.Routing_Type__c);
            toAssign.put(leadId, new TMRouting_Helper.assignee(leadId, l.product_group__c, l.Product_Interest__r.name, l.Routing_Type__c, null));
        }
        
        system.debug('doLeadAssignment : toAssign (' + toAssign.size() + ') = ' + toAssign);
        
        //Don't want to exit yet if we didn't find anything because we still need to clear the run assignment flag
        
        if (toAssign != null && toAssign.size() >= 0) {
            //Determine territory(ies) for each lead in the list.  We're going to create an in-memory account with the lead's 
            //  data just to get what the territories would be if it were an actual account. The account creation is rolled back.
            Map<id, list<TMRouting_Helper.territory>> leadToTerritoryMap = TMRouting_Helper.getTerritories(TMRouting_Helper.LEADS, useTheseLeads.values());
            for (id leadId : toAssign.keyset())
            {
                system.debug('doLeadAssignment : working on lead ' + leadId);
                
                if (leadToTerritoryMap.containskey(leadId) && leadToTerritoryMap.get(leadId) != null && leadToTerritoryMap.get(leadId).size() > 0)
                {
                    toAssign.get(leadId).territories = leadToTerritoryMap.get(leadId);
                    system.debug('doLeadAssignment : found territories ' + toAssign.get(leadId).territories);
                }
                else
                {
                    system.debug('doLeadAssignment : no territories found');
                }
            }
            
            system.debug('doLeadAssignment : toAssign with territories = ' + toAssign);
            
            //Do lead assignment if we still have something
            TMRouting.doAssignment(TMRouting.ASSIGNMENT_TYPE_LEAD, toAssign);
        }
        
        //Get existing territories for those leads
        map<id, set<id>> leadTerrMap = new map<id, set<id>>();
        for (ObjectTerritory2Association ot : [select objectid, territory2id from ObjectTerritory2Association where objectId in :toAssign.keyset()]) {
            if (!leadTerrMap.containskey(ot.objectId)) leadTerrMap.put(ot.objectId, new set<id>());
            leadTerrMap.get(ot.objectId).add(ot.territory2Id);
        }
        
        //Update the leads & tasks - assign and/or clear out the assignment flag
        list<Lead> toUpd = new list<Lead>();
        list<task> toUpdTask = new List<Task>();
        List<ObjectTerritory2Association> toIns = new list<ObjectTerritory2Association>();
        
        for (id respId : useTheseleads.keyset())
        {
            Lead theLead = useTheseLeads.get(respId);
            boolean updateTask = true;
            
            if (toAssign.containskey(respId)) {
                
                TMRouting_Helper.assignee resp = toAssign.get(respId);
                Lead newR = new Lead(id = respId);
                
                system.debug('doLeadAssignment: working on lead ' + theLead.id + ' with status ' + theLead.Domain_Assignment_Result__c);
                
                //If we have eloqua matched contact id
                if (theLead.Eloqua_Matched_Contact__c != null) {
                    system.debug('doLeadAssignment: assignment based on eloqua contact match, setting status to Skip');
                    newR.Domain_Assignment_Result__c = 'Skip';
                    newR.ownerid = resp.assignedOwnerId;
                    newR.TM_Multiple_Owner_found__c = 'EloquaContact ' + resp.assignmentMsg;
                }
                
                //If we tried the named domain match and found a result, set it as a named result
                else if (resp.assignedNamed) {
                    system.debug('doLeadAssignment: found named domain match, status staying at Named');
                    
                    newR.Domain_Assignment_Result__c = 'Named';
                    if (resp.territories != null && resp.territories.size() > 0)
                        newR.Domain_Assignment_Match__c = resp.territories[0].parentId;  
                    newR.TM_Multiple_Owner_found__c = 'Domain Match (Named) - ' + resp.assignmentMsg;
                    newR.ownerid = resp.assignedOwnerId;
                }
                
                //If we tried named match but didn't find anything, queue it up for geo domain attempt
                else if (theLead.Domain_Assignment_result__c == 'Named' && !resp.assignedNamed) {
                    system.debug('doLeadAssignment: No named domain match, queued for geo domain assignment, status changing to Try Domain Geo');
                    
                    newR.Domain_Assignment_Result__c = 'Try Domain Geo';
                    newR.Domain_Assignment_Match__c = null;
                    newR.TM_Multiple_Owner_found__c = 'No named domain match, queued for geo domain assignment.';
                    resp.assignedTerritoryId = null;  //Setting to skip the sections below
                    resp.assignedTerritory = '';
                    resp.assignedOwnerId = null;
                    resp.assignmentMsg = newR.TM_Multiple_Owner_Found__c;
                    newR.OwnerId = TMRouting.UNASSIGNED_QUEUE;  //reset the owner
                    updateTask = false;
                    
                    //If we were trying domain geo...if we found a geo rep mark it, else queue it up for regular geo
                } else if (theLead.Domain_Assignment_Result__c == 'Try Domain Geo') {
                    if (resp.assignedGeo) {
                        system.debug('doLeadAssignment: did domain geo assignment, status is Domain Geo');
                        newR.Domain_Assignment_Result__c = 'Domain Geo';
                        if (resp.territories != null && resp.territories.size() > 0)
                            newR.Domain_Assignment_Match__c = resp.territories[0].parentId;  
                        newR.ownerid = resp.assignedOwnerId;
                        newR.TM_Multiple_Owner_found__c = 'Domain Match (Geo) ' + resp.assignmentMsg;
                    } else {
                        //No assignment, try regular geo
                        system.debug('doLeadAssignment: No domain match geo, queued for regular geo assignment, status changing to Try Geo');
                        
                        newR.Domain_Assignment_Result__c = 'Try Geo';
                        newR.Domain_Assignment_Match__c = null;
                        newR.TM_Multiple_Owner_found__c = 'No geo domain match, queued for geo assignment.';
                        resp.assignedTerritoryId = null;  //Setting to skip the sections below
                        resp.assignedTerritory = '';
                        resp.assignedOwnerId = null;
                        resp.assignmentMsg = newR.TM_Multiple_Owner_Found__c;
                        newR.OwnerId = TMRouting.UNASSIGNED_QUEUE;  //reset the owner
                        updateTask = false;
                    }          
                } else {
                    //Else was eloqua contact match or regular geo assignment
                    system.debug('doLeadAssignment: did regular assignment, status is Geo');
                    newR.Domain_Assignment_Result__c = 'Geo';
                    newR.ownerid = resp.assignedOwnerId;
                    newR.TM_Multiple_Owner_found__c = resp.assignmentMsg;
                }
                newR.run_assignment__c = false;
                
                //lead has territory related list
                if (resp.assignedTerritoryId != null) {
                    //Create lead territory if it doesn't already have this territory associated
                    if (leadTerrMap == null || !leadTerrMap.containskey(respId) || (leadTerrMap.containskey(respId) && !leadTerrMap.get(respId).contains(resp.assignedTerritoryId))) {
                        toIns.add(new ObjectTerritory2Association(objectId = respId, territory2Id = resp.assignedTerritoryId, AssociationCause  = 'Territory2Manual'));
                    }
                }
                
                //newR.Territory__c = resp.assignedTerritory;
                //newR.Territory_Id__c = resp.assignedTerritoryId;
                
                system.debug('doLeadAssignment : lead ' + resp.objectId + ' assigned to ' + resp.assignedOwnerId + ', msg = ' + resp.assignmentMsg + ', terr = ' + resp.assignedTerritory + ', terr id = ' + resp.assignedTerritoryId);
                toUpd.add(newR);
                
                if (updateTask && leadTaskMap.containskey(respId) && leadTaskMap.get(respId) != null) {
                    Task newT = new Task(id = leadTaskMap.get(respId).id);
                    newT.ownerId = resp.assignedOwnerId;
                    toUpdTask.add(newT);
                }
            } else {
                //Something went wrong, could not assign
                toUpd.add(new lead(id = respId, run_assignment__c = false, TM_Multiple_Owner_found__c = 'Unknown error, not in the list to assign'));
            }
        }
        
        //update leads
        if (toUpd != null && toUpd.size() > 0)
            update toUpd;
        
        //update tasks
        if (toUpdTask != null && toUpdTask.size() > 0)
            update toUpdTask;
        
        //insert lead territories
        if (toIns != null && toIns.size() > 0)
            insert toIns;      
    }
    
    public static void doTaskAssignment(set<id> taskIdSet)	// <-- I know this needs to be combined with above, ran out of time.
    {
        //Called from TaskHelper (Task trigger).  Ensures quest lead response task, associated to a lead, flagged for assignment.

        map<id, TMRouting_Helper.assignee> toAssign = new map<id, TMRouting_Helper.assignee>();
        map<id, Task> useTheseTasks = new map<id, Task>();
        map<id, Id> taskLeadIdMap = new map<id, Id>();
        
        if (taskIdSet == null || taskIdSet.size() == 0) {
            system.debug('doTaskAssignment leaving, nothing to assign');
            return;
        }
        
        //16809 LDW adding account segment to assignment rules, thus need it for lead territories
        for (Task t : [select id, whoid, mql_type__c, OwnerId, product_group__c, product_group__r.name, 
                            product_interest__c, product_interest__r.name, Run_Activity_Assignment__c,
                            Domain_Assignment_Result__c, Domain_Assignment_Match__c, Last_Assignment_Message__c, Last_Assignment_Error__c,
                           lead__r.ownerid, lead__r.eloqua_matched_contact__c, lead__r.Eloqua_Matched_Contact__r.AccountId, 
                           lead__r.eloqua_employee_range__c, lead__r.eloqua_sales_range__c,
                           lead__r.country_name__c, lead__r.zip_postal_code__c, lead__r.state_name__c, lead__r.account_type_2__c, 
                           lead__r.Domain__c, lead__r.industry__c, lead__r.industry, lead__r.Account_Segment__c,
                           product_family__c, link_source__c, registration_date__c, lead_source__c, mrdb__c, 
                       	   program_sub_type__c, asset_name__c, asset_code__c
                       from task 
                       where id in :taskIdSet])
        {
            system.debug('doTaskAssignment: status before = ' + t.domain_assignment_result__c);
            
            //IF we're on second or third pass, leave the domain status field as is.  Else clear it out so we start over
            if (t.domain_assignment_result__c != 'Try Domain Geo' && t.domain_assignment_result__c != 'Try Geo') 
                t.domain_assignment_result__c = '';
            
            system.debug('doTaskAssignment: status after = ' + t.domain_assignment_result__c);
            
            useTheseTasks.put(t.id, t);
            taskLeadIdMap.put(t.id, t.whoId);
        }
        
        //Get the leads for those tasks
        //16809 LDW adding account segment to assignment rules, thus need it for lead territories
        map<id, Lead> leadMap = new map<id, lead>();
        for (Lead l : [select id, ownerId, Eloqua_Matched_Contact__c, Eloqua_Matched_Contact__r.AccountId, eloqua_employee_range__c, eloqua_sales_range__c,
                       country_name__c, zip_postal_code__c, state_name__c, account_type_2__c, 
                       Domain__c, Domain_Assignment_Result__c, Domain_Assignment_Match__c, industry__c, industry,
                       Account_Segment__c, product_group__c, product_interest__c, product_family__c, source_info_link__c,
                       routing_type__c, registration_date__c, asset_name__c, asset_code__c
                       from lead where id in :taskLeadIdMap.values()])
        {
            //If we're reassigning the lead, reset owner & status
            if (fromLeadReassignment)
            {
                l.domain_assignment_result__c = '';
                l.ownerid = TMRouting.UNASSIGNED_QUEUE;
            }
            leadMap.put(l.id, l);
        }
        
        
        //Setup the list of items to assign
        for (id taskId : useTheseTasks.keyset()) {
            Task t = useTheseTasks.get(taskId);
            system.debug('doTaskAssignment : have pg ' + t.product_group__r.name + ', pi ' + t.product_interest__r.name + ', mql ' + t.mql_type__c);
            toAssign.put(taskId, new TMRouting_Helper.assignee(taskId, t.product_group__c, t.Product_Interest__r.name, t.mql_type__c, null));
        }
        
        system.debug('doTaskAssignment : toAssign (' + toAssign.size() + ') = ' + toAssign);
        
        //Don't want to exit yet if we didn't find anything because we still need to clear the run assignment flag
        
        if (toAssign != null && toAssign.size() >= 0) {
            //Determine territory(ies) for each task in the list.  We're going to create an in-memory account with the lead's 
            //  data just to get what the territories would be if it were an actual account. The account creation is rolled back.
            //  map key is lead id not task id.
            Map<id, list<TMRouting_Helper.territory>> taskToTerritoryMap = TMRouting_Helper.getTerritories(TMRouting_Helper.TASKS, useTheseTasks.values());
            for (id taskId : toAssign.keyset())
            {
                system.debug('doTaskAssignment : working on task ' + taskId);
                
                if (taskToTerritoryMap.containskey(taskId) && taskToTerritoryMap.get(taskId) != null && taskToTerritoryMap.get(taskId).size() > 0)
                {
                    toAssign.get(taskId).territories = taskToTerritoryMap.get(taskId);
                    system.debug('doTaskAssignment : found territories ' + toAssign.get(taskId).territories);
                }
                else
                {
                    system.debug('doTaskAssignment : no territories found');
                }
            }
            
            system.debug('doTaskAssignment : toAssign with territories = ' + toAssign);
            
            //Do lead assignment if we still have something
            TMRouting.doAssignment(TMRouting.ASSIGNMENT_TYPE_LEAD, toAssign);
        }
        
        //Get existing territories for the task's lead
        map<id, set<id>> leadTerrMap = new map<id, set<id>>();
        for (ObjectTerritory2Association ot : [select objectid, territory2id from ObjectTerritory2Association where objectId in :taskLeadIdMap.values()]) {
            if (!leadTerrMap.containskey(ot.objectId)) leadTerrMap.put(ot.objectId, new set<id>());
            leadTerrMap.get(ot.objectId).add(ot.territory2Id);
        }
        
        //Update the leads & tasks - assign and/or clear out the assignment flag
        list<Task> toUpd = new list<Task>();
        map<id, Lead> toUpdLead = new map<id, Lead>();
        List<ObjectTerritory2Association> toIns = new list<ObjectTerritory2Association>();
        
        for (id taskId : useTheseTasks.keyset())
        {
            Task theTask = useTheseTasks.get(taskId);
            id leadId = theTask.whoId;
            Lead theLead = leadMap.get(leadId);
            
            //Assume we'll find an owner for the task, needing to update lead as well
            boolean updateLead = true;
            
            if (toAssign.containskey(taskId)) {
                
                TMRouting_Helper.assignee resp = toAssign.get(taskId);
                Task newT = new Task(id = taskId);
                
                system.debug('doTaskAssignment: working on task ' + theTask.id + ' with status ' + theTask.Domain_Assignment_Result__c);
                
                //If we have eloqua matched contact id
                if (theLead.Eloqua_Matched_Contact__c != null) {
                    system.debug('doTaskAssignment: assignment based on eloqua contact match, setting status to Skip');
                    newT.Domain_Assignment_Result__c = 'Skip';
                    newT.ownerid = resp.assignedOwnerId;
                    newT.Last_Assignment_Message__c = 'EloquaContact ' + resp.assignmentMsg;
                }
                
                //If we tried the named domain match and found a result, set it as a named result
                else if (resp.assignedNamed) {
                    system.debug('doTaskAssignment: found named domain match, status staying at Named');
                    
                    newT.Domain_Assignment_Result__c = 'Named';
                    if (resp.territories != null && resp.territories.size() > 0)
                        newT.Domain_Assignment_Match__c = resp.territories[0].parentId;  
                    newT.Last_Assignment_Message__c = 'Domain Match (Named) - ' + resp.assignmentMsg;
                    newT.ownerid = resp.assignedOwnerId;
                }
                
                //If we tried named match but didn't find anything, queue it up for geo domain attempt
                else if (theTask.Domain_Assignment_result__c == 'Named' && !resp.assignedNamed) {
                    system.debug('doTaskAssignment: No named domain match, queued for geo domain assignment, status changing to Try Domain Geo');
                    
                    newT.Domain_Assignment_Result__c = 'Try Domain Geo';
                    newT.Domain_Assignment_Match__c = null;
                    newT.Last_Assignment_Message__c = 'No named domain match, queued for geo domain assignment.';
                    resp.assignedTerritoryId = null;  //Setting to skip the sections below
                    resp.assignedTerritory = '';
                    resp.assignedOwnerId = null;
                    resp.assignmentMsg = newT.Last_Assignment_Message__c;
                    newT.OwnerId = TMRouting.UNASSIGNED_QUEUE;  //reset the owner
                    updateLead = false;
                    
                    //If we were trying domain geo...if we found a geo rep mark it, else queue it up for regular geo
                } else if (theTask.Domain_Assignment_Result__c == 'Try Domain Geo') {
                    if (resp.assignedGeo) {
                        system.debug('doTaskAssignment: did domain geo assignment, status is Domain Geo');
                        newT.Domain_Assignment_Result__c = 'Domain Geo';
                        if (resp.territories != null && resp.territories.size() > 0)
                            newT.Domain_Assignment_Match__c = resp.territories[0].parentId;  
                        newT.ownerid = resp.assignedOwnerId;
                        newT.Last_Assignment_Message__c = 'Domain Match (Geo) ' + resp.assignmentMsg;
                    } else {
                        //No assignment, try regular geo
                        system.debug('doTaskAssignment: No domain match geo, queued for regular geo assignment, status changing to Try Geo');
                        
                        newT.Domain_Assignment_Result__c = 'Try Geo';
                        newT.Domain_Assignment_Match__c = null;
                        newT.Last_Assignment_Message__c = 'No geo domain match, queued for geo assignment.';
                        resp.assignedTerritoryId = null;  //Setting to skip the sections below
                        resp.assignedTerritory = '';
                        resp.assignedOwnerId = null;
                        resp.assignmentMsg = newT.Last_Assignment_Message__c;
                        newT.OwnerId = TMRouting.UNASSIGNED_QUEUE;  //reset the owner
                        updateLead = false;
                    }          
                } else {
                    //Else was eloqua contact match or regular geo assignment
                    system.debug('doTaskAssignment: did regular assignment, status is Geo');
                    newT.Domain_Assignment_Result__c = 'Geo';
                    newT.ownerid = resp.assignedOwnerId;
                    newT.Last_Assignment_Message__c = resp.assignmentMsg;
                }
                newT.Run_Activity_Assignment__c = false;
                
                //lead has territory related list
                if (resp.assignedTerritoryId != null) {
                    //Create lead territory if it doesn't already have this territory associated
                    if (leadTerrMap == null || !leadTerrMap.containskey(leadId) || 
                        (leadTerrMap.containskey(leadId) && !leadTerrMap.get(leadId).contains(resp.assignedTerritoryId))) {
                        toIns.add(new ObjectTerritory2Association(objectId = leadId, territory2Id = resp.assignedTerritoryId, AssociationCause  = 'Territory2Manual'));
                    }
                }
                
                system.debug('doTaskAssignment : task ' + resp.objectId + ' assigned to ' + resp.assignedOwnerId + ', msg = ' + resp.assignmentMsg + ', terr = ' + resp.assignedTerritory + ', terr id = ' + resp.assignedTerritoryId);
                toUpd.add(newT);
                
                //If we found a new owner for the lead, Can only update owner if it's the first task ( currently unassigned)
                //ADO 18529 10/8/25 timing issue from when lead actions are created which updates lead with new product info, and when
                //  eloqua picks them all up to decide the first or second or third etc. is the one that causes it to be MQL and thus creating
                //  the first task.  Lead's info no longer reflects the task created for assignment so assignment looks wrong.  Reset lead 
                //  product/marketing fields to reflect tasks lead action.
                if (updateLead && theLead != null && !toUpdLead.containskey(theLead.Id) && (theLead.ownerId == TMRouting.UNASSIGNED_QUEUE || theLead.ownerID == TMRouting.DAPI_USER)) {
                    Lead newL = new Lead(id = theLead.id, ownerId = newT.ownerId, Domain_Assignment_Result__c = newT.Domain_Assignment_Result__c,
                                         Domain_Assignment_Match__c = newT.Domain_Assignment_Match__c, 
                                         TM_Multiple_Owner_found__c = newT.Last_Assignment_Message__c, 
                                         Last_Assignment_Message__c = newT.Last_Assignment_Message__c,
                                         product_group__c = theTask.product_group__c, product_interest__c = theTask.Product_Interest__c,
                                         product_family__c =theTask.Product_Family__c, Source_Info_Link__c = theTask.Link_Source__c,
                                         routing_type__c = theTask.MQL_Type__c, registration_date__c = theTask.Registration_Date__c,
                                         asset_name__c = theTask.Asset_Name__c, asset_code__c = theTask.Asset_Code__c,
                                        LeadSource = theTask.Lead_Source__c);
                    toUpdLead.put(theLead.id, newL);
                    system.debug('doTaskAssignment : updating lead owner from ' + theLead.ownerId + ' to ' + newT.ownerId);
                }

            } else {
                //Something went wrong, could not assign
                toUpd.add(new task(id = taskId, run_activity_assignment__c = false, Last_Assignment_Message__c = 'Unknown error, not in the list to assign'));
            }
        }
        
        //update tasks
        if (toUpd != null && toUpd.size() > 0)
            update toUpd;
        
        //update leads
        if (toUpdLead != null && toUpdLead.size() > 0)
            update toUpdLead.values();
        
        //insert lead territories
        if (toIns != null && toIns.size() > 0)
            insert toIns;      

        //DON'T NEED LEAD SHARES : new owner's territory is added to the lead so that gives the new owner read/write
    }

	public class assignmentResult 
	{	
		public string domainMatch;
		public id domainMatchId;
		public string domainResult;
		public id ownerId;
		public string assignmentMsg;
	}
}
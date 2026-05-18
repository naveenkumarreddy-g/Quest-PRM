// Author:  Linnae Wright
// Description: handles the oppty team when oppty splits are added / deleted.  Std behavior is that splits add the rep to the team but it adds
// 				them as read only.  they need edit access.  Plus they wanted them to have a role such as Sales Rep.  Deleting splits should remove
// 				that rep from the team as well (as long as they're not present on any other split).
public class OpptySplitsTriggerHelper {

    private static map<id, map<id, id>> opptyIds = new map<id, map<id, id>>();
    
    public static Boolean skipTriggerProcessing = false;
    
    public static void handleAddOpptySplits(List<OpportunitySplit> splitsList)
    {
        system.debug('*** ldw handleAddOpptySplits ' + skipTriggerProcessing);
        
        //If we're adding default splits below skip this since we don't need team members.
        if (skipTriggerProcessing) return;

		getSplitIds(splitsList);
        List<OpportunityTeamMember> teamUpd = new List<OpportunityTeamMember>();
        
        //Make sure oppty team after adding splits is read/write and role "Sales Rep"
        for (Opportunity o : [select id, 
                              (select id, OpportunityId, UserId, user.full_name__c, OpportunityAccessLevel, TeamMemberRole 
                               from OpportunityTeamMembers)
                              from opportunity where id in :opptyIds.keyset()])
        {
            map<id,id> repIDs = new map<id,id>();
            if (opptyIds.containskey(o.id))
            {
                //These are the reps we just inserted as oppty splits
                repIds = opptyIds.get(o.id);
                
                if (o.opportunityteammembers != null && o.opportunityteammembers.size() > 0)
                {
                    //Make sure the team row for the oppty split rep is read/write & role = sales rep
                    for (OpportunityTeamMember m : o.opportunityteammembers)
                    {
                        if (repIDs != null && repIDs.size() > 0 && repIDs.containskey(m.userid) && (m.OpportunityAccessLevel != 'Edit' || m.teamMemberRole != 'Sales Rep'))
                        {
                            m.OpportunityAccessLevel = 'Edit';
                            m.teamMemberRole = 'Sales Rep';
                            teamUpd.add(m);
                        }
                    }
                }
            }
        }

        //Update any team member records
        if (teamUpd.size() > 0)
            update teamUpd;
    }
    
    public static void handleDeleteOpptySplits(List<OpportunitySplit> splitsList)
    {
        //LDW ITSM 4880 - when changing owner the users always check the "Keep team" box so we can't execute this code.
        if(OwnerChangeUtility.opptyOwnerChange)
        {
            system.debug('*** ldw handleDeleteOpptySplits - oppty owner change is running, skip.  Need to leave the team alone on an owner change.');
            return;
        }
        
        system.debug('*** ldw handleDeleteOpptySplits size ' + splitsList.size());
        
		getSplitIds(splitsList);
        List<OpportunityTeamMember> teamDel = new List<OpportunityTeamMember>();
        
        //Deleting splits reps needs to delete them from the team too
        for (Opportunity o : [select id, owner.full_name__c,
                              (select id, OpportunityId, UserId, user.full_name__c, OpportunityAccessLevel, TeamMemberRole 
                               from OpportunityTeamMembers)
                              from opportunity where id in :opptyIds.keyset()])
        {
            system.debug('*** ldw handleDeleteOpptySplits oppty owner ' + o.owner.full_name__c);
            
            map<id,id> repIDs = new map<id,id>();
            if (opptyIds.containskey(o.id))
            {
                //These are the reps we just deleted from oppty splits
                repIds = opptyIds.get(o.id);
                
                system.debug('*** ldw repids.size ' + repIds.size());
                
                if (o.opportunityteammembers != null && o.opportunityteammembers.size() > 0)
                {
                    //If the team rep is one of the reps we just deleted in splits then delete their team record too
                    //  ** cannot delete the oppty owner from the team.
                    for (OpportunityTeamMember m : o.opportunityteammembers)
                    {
                        system.debug('*** ldw deleteopptysplits have oppty team member ' + m.user.full_name__c);
                        if (repIDs != null && repIDs.size() > 0 && repIDs.containskey(m.userid) && m.userid != o.ownerid)
                        {
                            system.debug('*** ldw handleDeleteOpptySplits deleting oppty team member ' + m.user.full_name__c);
                            teamDel.add(m);
                        }
                    }
                }
            }
        }

        //Update any team member records
        //LDW - changing owner at the oppty level and this "keep oppty team" built-in functionality is messing with the splits and team.  If the box is
        //not marked SFDC automatically deletes splits & team members that aren't the owner and this happens after forecast groups have been updated and
        //everything cascades down to splits and team.  If that checkbox is marked then it throws an error when something tries to delete a team membmer
        //that already has a split.  If the rep has a split they need to stay anyway so ignore the error on delete they shouldn't have been deleted in
        //the first place.
        if (teamDel.size() > 0)
        {
            //delete teamDel;     
               
            // DML statement
            Database.DeleteResult[] srList = Database.delete(teamDel, false);
            
            // Iterate through each returned result
            for (Database.DeleteResult sr : srList) {
                if (sr.isSuccess()) {
                    // Operation was successful, so get the ID of the record that was processed
                    System.debug('Successfully deleted team. Tea, ID: ' + sr.getId());
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Team fields that affected this error: ' + err.getFields());
                    }
                }
            }            
        }
    }
    
    private static void getSplitIds(List<OpportunitySplit> theList)
    {
        if (theList != null && theList.size() > 0)
        {
            for (OpportunitySplit s : theList)
            {
                map<id, id> reps = new map<id, id>();
                if (opptyIds.containskey(s.OpportunityId))
                {
                    reps = opptyIds.get(s.OpportunityId);
                }
                if (!reps.containskey(s.SplitOwnerId))
                {
                    reps.put(s.SplitOwnerId, s.SplitOwnerId);
                }
                opptyIds.put(s.OpportunityId, reps);
            }
        }
    }

    //ADO 17913 LDW no automatic splits creation
    /*
    public static void createDefaultSplits(Map<Id, Id> ownerMap)
    {
        List<opportunitySplit> toIns = new list<OpportunitySplit>();

        //Get split types
        map<string, opportunitySplitType> opptySplitTypes = new map<string, opportunitysplittype>();
        for (OpportunitySplitType s : [SELECT Id, DeveloperName, MasterLabel FROM OpportunitySplitType 
                                       where isactive = true and masterLabel != : SBConstants.SPLIT_CORE and masterlabel != : SBConstants.SPLIT_NONCORE])
        {
            opptySplitTypes.put(s.MasterLabel, s);      // Core - Bookings...don't need a default one for Core or NonCore
        }  

        // ** this does not need to go through the trigger to create team members since at this point we've only got the owner.

        for (id opptyId : ownerMap.keyset())
        {
            for (string s : opptySplitTypes.keyset())
            {
                OpportunitySplit os = new OpportunitySplit();
                os = new OpportunitySplit();
                os.SplitOwnerId = ownerMap.get(opptyId); 
                os.SplitPercentage = 100.0;
                os.SplitTypeId = opptySplitTypes.get(s).id;
                os.OpportunityId = opptyId;  
                toIns.add(os);
            }

        }

        //Set flag to skip processing above for team members.  On new oppty we just have 1 rep the owner and owner is already on the team.
        skipTriggerProcessing = true;

        if (toIns != null && toIns.size() >0)
            insert toIns;

        skipTriggerProcessing = false;
    }
    */
}
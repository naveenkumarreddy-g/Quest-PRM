public class LightningFlowHelper_Cases {
    
    @InvocableMethod(label='Assign Case')    
    public static void assignCase(List<id> caseId)
    {
        //Fetching the assignment rules on case
        AssignmentRule AR = new AssignmentRule();
        AR = [select id from AssignmentRule where SobjectType = 'Case' and Active = true limit 1];
        
        //Creating the DMLOptions for "Assign using active assignment rules" checkbox
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.assignmentRuleHeader.assignmentRuleId= AR.id;
        
        List<Case> newCases = [select id, status from case where id in :caseId];
        
        for (Case newCase : newCases)
        {
            //Setting the DMLOption on Case instance
            newCase.setOptions(dmlOpts);
        }
        
        update newCases ;
    }

}
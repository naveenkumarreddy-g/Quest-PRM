public with sharing class SCPCaseHelper  {

    @AuraEnabled
    public static List<Case> assignCase(List<Case> cases, String assignmentRuleName)
    {
        string errorMsg = '';
        string errorTrace = '';

        try {
            AssignmentRule ar = new AssignmentRule();
            ar = [SELECT Id, Name FROM AssignmentRule WHERE SobjectType = 'Case' and Active = true and Name = :assignmentRuleName LIMIT 1];

            Database.DMLOptions dmlOpts = new Database.DMLOptions();
            dmlOpts.assignmentRuleHeader.assignmentRuleId= ar.id;
                    
            for (Case theCase : cases)
            {            
                theCase.setOptions(dmlOpts);
            }       
            
            insert cases;
        } catch (Exception e)
        {
            errorMsg = e.getMessage();
            errorTrace = e.getStackTraceString();
            throw new AuraHandledException(errorMsg);
        }

        return cases;
    }
}
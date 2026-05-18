/***************************************************************************************************************
Name : CreateRelatedOpportunityController 
Created By : Ritika (Appirio Offshore)
Created Date : 16 th December, 2010
Description :On click of the 'Create Related Opportunity' button, a new opportunity is created.
***************************************************************************************************************/

public class CreateRelatedOpportunityController {

    private Opportunity opp;
    public CreateRelatedOpportunityController(ApexPages.StandardController controller){
        
        Id oppId = controller.getId();      
        opp = [select Id, StageName, Account.Id, ForecastCategoryName, CloseDate,Name, Probability,RecordTypeId from Opportunity where id=: oppId];
    }
    
    public PageReference createRelOpp(){
        
        Opportunity relOpp = new Opportunity();
        relOpp.Master_Opportunity__c = opp.Id;
        relOpp.StageName = opp.StageName;
        relOpp.ForecastCategoryName = opp.ForecastCategoryName;
        relOpp.CloseDate = opp.CloseDate ;
        relOpp.Probability = opp.Probability;
        relOpp.AccountId = opp.Account.Id;
        //Added to populate Oppty Name while insertion as it is required field.
        relOpp.Name = opp.Name;
        
        // Add Record Type
        Id masterRecTypeId = opp.RecordTypeId ;
        
        List<RecordType> rt = [select id, name from RecordType where id=: masterRecTypeId];
        
        Schema.DescribeSObjectResult d = Schema.SObjectType.Opportunity;
        Map<String,Schema.RecordTypeInfo> rtMapByName = d.getRecordTypeInfosByName();
        Schema.RecordTypeInfo rtByName = rtMapByName.get(rt[0].name);
        
        String recTypeName = rtByName.getName();
        String relRecTypeName;
        if(recTypeName == 'Long Sales Process')
             relRecTypeName = 'Related Opportunity-Long Sales Process';
        else if(recTypeName == 'Short Sales Process')
            relRecTypeName = 'Related Opportunity-Short Sales Process' ;
        else
            relRecTypeName = 'Related Opportunity-Short Sales Process' ;
            
        relOpp.RecordTypeId = rtMapByName.get(relRecTypeName).getRecordTypeId();
        
        insert relOpp;
        
        return new pageReference('/'+opp.Id);
    }
}
public class CampaignMemberAcitvityHistory 
{
    public List<Task> tasks{get;set;}
    public CampaignMemberAcitvityHistory(ApexPages.StandardController controller)
    {
        List<Task> lstOpenTasks = new List<Task>();
        List<Task> lstAllTasks = new List<Task>();
         string strQuery='';
         string ID = ApexPages.currentPage().getParameters().get('ID');
         CampaignMember CM = [Select Leadid, ContactId, Id from CampaignMember where id = :ID ];
         string ContactID = CM.ContactId;
         
         if(ContactID <> '' && ContactID <> NULL)
            strQuery = CM.ContactId;
         else
            strQuery = CM.LeadId;
            
         if(strQuery <> '')
         {
            lstOpenTasks = [select id from Task where WhoID =: strQuery and isclosed=false];
            lstAllTasks = [select id from Task where WhoID =: strQuery all rows];
            
            List<string> lstClosedTasks = new List<string>();
            
            
            if(lstAllTasks.size()>0)
            {
                Boolean blPresent = false;
                for(Task at: lstAllTasks)
                {
                    if(lstOpenTasks.size()>0)
                    {
                        for(Task ot: lstOpenTasks)
                        {
                            if(at.id == ot.id)
                                blPresent = true;
                        }
                    }
                    if(blPresent == false)
                        lstClosedTasks.add(at.id); 
                }
            }
             
            if(lstClosedTasks.size()>0)
            {
                 tasks = [select id, subject, What.Name, ActivityDate,Status, Priority, owner.name, URL__c, lastModifieddate from Task where ID in: lstClosedTasks and isdeleted =:false all rows];
            }            
         }
    }
}
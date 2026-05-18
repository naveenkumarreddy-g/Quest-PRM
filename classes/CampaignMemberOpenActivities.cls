public class CampaignMemberOpenActivities 
{
	public List<Task> tasks{get;set;}
    public CampaignMemberOpenActivities(ApexPages.StandardController controller)
    {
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
            tasks = [select id, subject, What.Name, ActivityDate,Status, Priority, owner.name, URL__c from Task where WhoID =: strQuery and isclosed=false];
         }      
    } 
}
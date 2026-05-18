public with sharing class CampaignMemberAssets 
{
    public string LeadID;
    public string ContactID;
    public String sortField {get; set;}
    public String previousSortField {get; set;}
    
    
    public List<Asset> Assets{get;set;}
    public List<Asset> leads{get;set;}
    
    public CampaignMemberAssets(ApexPages.StandardController controller)
    {
    	 string strQuery;
         string ID = ApexPages.currentPage().getParameters().get('ID');
         CampaignMember CM = [Select ContactId, Id from CampaignMember where id = :ID ];
         ContactID = CM.ContactId;
          
         if(ContactID <> '' && ContactID <> null)
         {
            assets = [select id,Name, accountid, description, product_type__c, Product_Description__c,Quest_Product_Group__c,Quest_Product_Family__c,
                        Maint_Start_Date__c, Maint_End_Date__c, Quantity, Status, CreatedDate, URL__c from Asset where Contactid =: ContactID];
         }      
    } 
}
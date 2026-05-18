/***************************************************************************************************************
Name : ProductGroup 
Created By : Parul Gupta (Appirio Offshore)
Created Date : 8th Jan, 2011
Related PR  : PR-07859
Description : 1.) Restricts delete if any User Product Group records have the deleted Product Group.
              2.) Deletes any associated Product Criteria records.
              3.) Restricts user from undeleting a product group.
***************************************************************************************************************/
trigger ProductGroup on Product_Group__c (before insert, before update, before delete, after undelete, after insert, after update, after delete) {

    // Set trigger name for debug purpose.
    private String TRIGGERNAME = 'ProductGroup';
    private String sourceOfError = ' Trigger : '+ TRIGGERNAME ;
    
    try {
        if(trigger.isafter && Trigger.isUndelete){
            // Restrict undelete for product group records. 
            ProductGroupHelper.restrictUnDelete(Trigger.new);
        } 
        else if(trigger.isbefore && Trigger.isDelete){
            // Restrict delete for product group records if user group records are associated with
            // otherwise delete all associated product criteria records.
            ProductGroupHelper.validateDelete(Trigger.oldMap);
        }
        else if (trigger.isbefore) {// insert or update
            ProductGroupHelper.updateNameField(Trigger.new);
        }
        else if (trigger.isafter)
        {
            //LDW named accounts redesign - need to keep product group updates in sync with a picklist on the account team member object.
            ProductGroupHelper.updateAccountTeamPicklist();
        }
        
    }
    catch(Exception ex){Utils.addErrorInLogForException(ex, sourceOfError);}   
}
/***************************************************************************************************************
Name : ProductInterest 
Created By : Abhishek Pareek (Appirio Offshore)
Created Date : 8th Jan, 2011
Related PR  : PR-07860
Description : 1.) Restricts delete if any User Product Group associated with the deleted Product Interest Record.
              2.) Deletes any associated Product Criteria records.
              3.) Restricts user from undeleting a product Interest.
***************************************************************************************************************/
trigger ProductInterest on Product_Interest__c (before insert, before update, before delete,after undelete) {
    
    private String TRIGGERNAME = 'ProductInterest';
    private String sourceOfError = ' Trigger : '+ TRIGGERNAME ;
    
    try 
    {  
        if(Trigger.isDelete)
        {
                ProductInterestTAHelper.validateDelete(Trigger.oldMap);
        }
        else if(Trigger.isUnDelete)
        {
                ProductInterestTAHelper.restrictUndelete(Trigger.new);
        }
        else {// Insert or Update
            ProductInterestTAHelper.updateNameField(Trigger.new);
        } 
        
    }
    
    catch(Exception ex){Utils.addErrorInLogForException(ex, sourceOfError);}

}
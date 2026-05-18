trigger ProductLineItem on Deal_Reg_Line_Items__c (after insert, after update, before insert, before update) 
{

    private String TRIGGERNAME = 'Product_Line_Items';
    private String sourceOfError = ' Trigger : '+ TRIGGERNAME ;

    
    if ((executionFlowUtility.doNotFireTrigger == null || executionFlowUtility.doNotFireTrigger == false))
    {
    
        try {
                   
            
            RecordType rt = [select Id from RecordType where Name = 'Dell Referral Record Type' and SobjectType = 'Deal_Reg_Line_Items__c' limit 1];        
            
            List<Deal_Reg_Line_Items__c> pline_items = new List<Deal_Reg_Line_Items__c>();
            
            for(Deal_Reg_Line_Items__c pli:Trigger.new)
            {
                if(pli.recordtypeid == rt.id) 
                    pline_items.add(pli);
            }
            
            
            if(pline_items.size() > 0){
                if(Trigger.isBefore){
                   
                    if(Utils.isProdLineItemProdInterestAssignmentOn()){
                        ProductLineItemsHelper.assignProdInterestProdGroups(pline_items);
                    }
                    
                  /*  if(Utils.isProdLineItemAccGroupAssignmentOn()){
                        ProductLineItemsHelper.assignAccountGroupToPlis(pline_items);                   
                    }*/
                                               
                    
                }
               /* else 
                {
                    system.debug('starting assignment');
                    if(Utils.isProdLineItemTerritoryAssignmentOn()){
                        ProductLineItemsHelper.assignTerritoriesToPlis(pline_items);
                    }
                    else
                     system.debug('PLI Sales Resp Assignment if Off');
                              
                }*/
            }       
            
        }
        catch(Exception ex){}
        /*    // Adding error on all PLI records, preventing write
            for(Deal_Reg_Line_Items__c pli: Trigger.new)
            {
                pli.addError(ex.getMessage());
            }       
            Utils.addErrorInLogForException(ex, sourceOfError);
        }*/
    }       
 
 
}
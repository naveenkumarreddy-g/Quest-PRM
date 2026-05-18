public with sharing class OpportunityLineItemTriggerHandler {

    public static boolean lineitemtrigger=false;

    static {
        if (!Test.isRunningTest()){
            lineitemtrigger=CustomSettings.TriggerSwitch('OpportunityHandlerLineItem').Trigger_Function__c;
        }
    }
    
    private static OpportunityLineItemTriggerHandler handler;
    
    public void onBeforeInsert(List<OpportunityLineItem> newOppLines) 
    {
        //Need bookings value as a currency field on the oppty line for the header rollup field, can't roll a formula
		for (opportunityLineItem oli : newOppLines)
        {
            //"ISM" is NOT identity and security mgmt it's information and systems mgmt.  Identity and security mgmt is One Identity (OID) 
            //  everything else (IM, DP, UEM) is ISM. 
            oli.bookings_value_copy__c = oli.bookings_value__c;
            oli.Bookings_Value_Copy_PM__c = (oli.Business_Unit__c == SBConstants.BU_PlatformMgmt ?  oli.bookings_value__c : 0.0);
            oli.Bookings_Value_Copy_OID__c = (oli.Business_Unit__c == SBConstants.BU_OneIdentity ?  oli.bookings_value__c : 0.0);
            oli.Bookings_Value_Copy_ISM__c = (oli.Business_Unit__c != SBConstants.BU_PlatformMgmt && oli.Business_Unit__c != SBConstants.BU_OneIdentity ?  oli.bookings_value__c : 0.0);
        }
    }
    
    public void onAfterInsert(Map<Id,OpportunityLineItem> newOppLines, Map<Id,OpportunityLineItem> oldOppLines) 
    {
        
    }
    
    public void onBeforeUpdate(Map<Id,OpportunityLineItem> newOppLines, Map<Id,OpportunityLineItem> oldOppLines) 
    {
        
        //LDW Q2C oppty cleanup 
        //  - moved dated conversion rate query from class header to here so it's only used when needed.  
        //  - changed "isEditable" to use oppty stage formula field on line item rather than requerying oppty
        //  - ** DO ** should we still be updating unit price??  wouldn't that come from the CPQ Quote?
        
        //Map<Id,Opportunity> opps = getOpptys(newOppLines.values());
        Map<string,double> currconvrate=new Map<string,double>();
        
        //For(DatedConversionRate cr : [Select ConversionRate, IsoCode, NextStartDate, StartDate from DatedConversionRate order by createddate]) {
        For(DatedConversionRate cr : CachedQueryHelper.datedConversionRates)
        {
            currconvrate.put(cr.IsoCode,cr.ConversionRate);
        }
        
        for (OpportunityLineItem oli : newOppLines.values()) {
            
            //"ISM" is NOT identity and security mgmt it's information and systems mgmt.  Identity and security mgmt is One Identity (OID) 
            //  everything else (IM, DP, UEM) is ISM. 
            oli.bookings_value_copy__c = oli.bookings_value__c;
            oli.Bookings_Value_Copy_PM__c = (oli.Business_Unit__c == SBConstants.BU_PlatformMgmt ?  oli.bookings_value__c : 0.0);
            oli.Bookings_Value_Copy_OID__c = (oli.Business_Unit__c == SBConstants.BU_OneIdentity ?  oli.bookings_value__c : 0.0);
            oli.Bookings_Value_Copy_ISM__c = (oli.Business_Unit__c != SBConstants.BU_PlatformMgmt && oli.Business_Unit__c != SBConstants.BU_OneIdentity ?  oli.bookings_value__c : 0.0);

            isEditable(oli);    //, opps.get(oli.opportunityId));
            
            oli.Is_CBO__c = oli.CBO_Flag__c ? 1 : 0;
            OpportunityTriggerHandler.lineEditInProgress = true; 
            
            if(oli.USD_Amount__c != oldOppLines.get(oli.id).USD_Amount__c && oli.USD_Amount__c != null){
                oli.UnitPrice = oli.USD_Amount__c * currconvrate.get(oli.OpptyCurrency__c);
            }
        }
    }
    
    public void onAfterUpdate(Map<Id,OpportunityLineItem> newOppLines, Map<Id,OpportunityLineItem> oldOppLines) 
    {
                    
    }
    
    public void onBeforeDelete(Map<Id,OpportunityLineItem> oldOppLines) 
    {
        
    }
    
    private Boolean isEditable(OpportunityLineItem oli) {

        //LDW 12/19/18 Q2C oppty cleanup:
        //  - created stage field on oppty line so we don't need to query oppties
        Boolean hasBypass = FeatureManagement.checkPermission('ByPassOpportunityLineItemIsEditable'); 
        Boolean editable = true;
        if (!hasBypass){
        if (oli.Opportunity_Stage__c == '08 - Closed-Won' && !Userinfo.getUserId().startsWith('00530000004CnwN')) {           
            oli.addError('No Adding or Editing or deleting the line item if the opportunity is in booked stage');
            editable = false;
           }       
        }
        return editable;
    }
    
    public static OpportunityLineItemTriggerHandler getHandler() {
        
        if (handler == null) {
            handler = new OpportunityLineItemTriggerHandler();
        }
        
        return handler;
    }
        
    
}
/***************************************************************************************************************
Name : Account 
Created By : Ritika (Appirio Offshore)
Created Date : 23 th December, 2010
Description : Account Group Assignment and Named Account Assignment of territories based on Name Account Rules
***************************************************************************************************************/

trigger Account on Account (before insert, before update, after insert, after update,after delete) {

    private String TRIGGERNAME = 'Account';
    private String sourceOfError = ' Trigger : '+ TRIGGERNAME ;

    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('Account');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('Account Trigger switch: ' + triggerSwitch);
        return;
    }
    if (trigger.isInsert && Trigger.isBefore){
        boolean isAllowed= FeatureManagement.checkPermission('Manual_Account_Creation_Allowed');
        boolean isTrial=	FeatureManagement.checkPermission('Create_Trial_Account');
        if(!isAllowed && !isTrial && !Test.isRunningTest() && AccountTAHelper.creatingRollbackAccount != true)
        	Trigger.new[0].addError('Direct Account creation is disabled. Submit request through Lead.'); 
    }

    //for dummy accounts created for territories then rolled back, don't need all this just the address copy
    if (AccountTAHelper.creatingRollbackAccount) 
    {
        AccountTAHelper.copyAddressFields(trigger.new,Trigger.OldMap);
        return;
    }

    // Named Assignment on Account
    
    try {

        List<Account> accountsToProcess = Trigger.new;
        if(Trigger.isBefore && !trigger.isDelete){

            //LDW 10/18/19 cleanup - moving account name set out of address method since address method now checks for actual changes to address.
            AccountTAHelper.setAccountName(accountsToProcess, Trigger.OldMap);

            if(!AccountTAHelper.skipAddressCopy) {
                AccountTAHelper.copyAddressFields(accountsToProcess,Trigger.OldMap);
            }
            
           //Commenting the below method as Dell references on Account are marked for deprecation as part of the ticket 'User Story 7353: Account Object: Deprecate Dell references' by ETG Team.
           /* if(Trigger.isUpdate){
                List<Account> accountsUpdated = new List<Account>();
                for(Account acc : accountsToProcess){
                    if (acc.Dell_Affinity_Id__c != Trigger.oldMap.get(acc.Id).Dell_Affinity_Id__c) { 
                        accountsUpdated.add(acc);
                    }
                }
                
                AccountHelper.updateAffinityModifiedUser(accountsUpdated);
            }*/
            
            //LDW 3/3/2020 Q2C P2 - make sure that fields are actually changing before doing the queries
            if(trigger.isInsert || trigger.isUpdate){
                AccountTAHelper.copyStateandCountryIds(trigger.new, trigger.oldMap);
            } 
       }
        
        if (Trigger.isAfter && (trigger.isInsert || trigger.isUpdate))
        {
            //Q2C handle location logic
            AccountTAHelper.createLocation(trigger.new, trigger.oldmap, trigger.isInsert);
            
            AccountTAHelper.updateFinancialFields(trigger.new, trigger.oldmap, trigger.isInsert);
            
        
            //LDW DRD-40 - industry fields (4-digit sic from D&B to 2-digic sic & simple industry value)
            //system.debug('*** ldw account before trigger');       
            AccountHelper.setIndustryFields(trigger.oldMap, trigger.new, trigger.isInsert); 
            
            // LDW 1/9/2018 Account Hierarchy - I need to access external fields D and B Company Id and D u n s Number, those aren't
            //      available in the trigger, only a class.  So the logic to check which fields actually changed happens there.
            //      ** DO ** need to figure out delete for merging
            //LDW 2/15/2021 LDW data.com fields disappeared so this is failing
            //AccountHierarchyHelper.processHierarchy(Trigger.new, Trigger.oldmap, trigger.isInsert, trigger.IsUpdate, trigger.IsDelete);
            
            //LDW 6/11/20 Q2C2-771 we're using locations rather than individual address fields
            //so removing update of account billing address to quote billing & shipping address
        }
        
    }
    catch(Exception ex1)
    { 
        // Adding error on all account records, preventing write
        for(Account ac : Trigger.new)
            ac.addError(ex1.getMessage());
        
        Utils.addErrorInLogForException(ex1, sourceOfError);
    }
    
    if(Trigger.isBefore && !trigger.isDelete)
    {
        AccountHelper.updateCompanytype(trigger.new);
    }

    if(Trigger.isAfter && Trigger.isUpdate){
        AccountHelper.sendAccount(Trigger.new, Trigger.oldMap);
     //   AccountHelper.updateInvoiceBatchOnOrders(Trigger.new, Trigger.oldMap);
    }

    if(Trigger.isAfter && Trigger.isDelete){
        System.debug('\n ON DELETE MERGE');
        AccountHelper.processMergeAccountInfo(Trigger.Old, Trigger.OldMap);

    }


}
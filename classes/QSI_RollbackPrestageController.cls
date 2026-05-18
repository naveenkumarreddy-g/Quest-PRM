/**
 * @description       : 
 * @author            : Yurii Pinchuk
 * @group             : 
 * @last modified on  : 03-01-2021
 * @last modified by  : Yurii Pinchuk
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   03-01-2021   Yurii Pinchuk   Initial Version
**/
public with sharing class QSI_RollbackPrestageController {
    public Set<Id> selectedPrestageIds;

    public QSI_RollbackPrestageController (ApexPages.StandardSetController ctr){
        selectedPrestageIds = new Set<Id> ();
        
        for(Draft_Revenue_Events__c event : (List<Draft_Revenue_Events__c>) ctr.getSelected()){
            System.debug('event ' + event);
            selectedPrestageIds.add(event.Id);
        }
    }

    public PageReference  rollBackSelected(){
        QSI_Utils.rollBackPrestages(selectedPrestageIds);
        return new ApexPages.Action('{!List}').invoke();
    }
}
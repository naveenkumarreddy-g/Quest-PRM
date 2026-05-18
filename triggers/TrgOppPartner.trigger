/*******************************************************************************
Name : TrgOppPartner 
Created By : Link (hisoft Offshore)
Creted Date : 21st dec 2011 
Description : Need to fire the insert, update or delete opportunity partner,
1.when this partner is a Distributor then set opportunity Distributor__c field with the name of the partner.
2.when this partner is Primary, and the partner role is not Distributor then opportunity Primary_Partner__c field with the name of the partner.
3.when delete a primary opportunity parnter, the Distributor__c or Primary_Partner__c and Partner_Role__c fields should also be deleted. Moreover, set 
the opportunity parnter which is next to the deleted one to primary. If the deleted one at the bottom of the list, set the previous one to primary.
*******************************************************************************/
trigger TrgOppPartner on Opportunity_Partners__c (before insert, before update, after update, after insert, before delete) 
{
    Boolean skipTriggerProcessing = CustomSettings.TriggerSwitch('OpptyPartner').Trigger_Function__c;  
    if (!skipTriggerProcessing) 
        return;  

    //LDW 1/21/21 CRMEHMT-244 - distributor, influencer and referral roles cannot be primary
    //LDW 4/19/21 KES-802 - MSP cannot be primary and is also treated as direct
    if (trigger.isbefore && (trigger.isinsert || trigger.isupdate))
    {
        for(Opportunity_Partners__c op : Trigger.new)
        {
            system.debug('*** ldw opp partner role ' + op.partner_role__c);
            
            //if (op.Partner_Role__c == 'Distributor' || op.Partner_Role__c == 'Referral' || op.Partner_Role__c == 'Influencer') 
            if (!opportunityPartnerController.partnerCanBePrimary(op.Partner_Role__c))
            {
                op.Primary__c = false;        
            }
        }
        
        return;
    }
    
    Set<ID> oppId = new Set<ID>();    
    Set<ID> opId = new Set<ID>();    
    
    map<id, Opportunity_Partners__c> toUpdPartners = new map<id, Opportunity_Partners__c>();  
    Map<Id, Opportunity> toUpdOppties = new Map<Id, Opportunity>();

    if(!trigger.isDelete){
        
        for(Opportunity_Partners__c op : Trigger.new){ 
            oppId.add(op.Opportunity__c);
            opId.add(op.Id);
        }
        
        
        //Get the oppty partner record being modified
        map<Id,Opportunity_Partners__c> tempMap = new Map<Id,Opportunity_Partners__c>([Select o.Primary__c, o.Opportunity__c, o.Id From Opportunity_Partners__c o where o.Id = :opId]);
        
        //Get the oppty
        map<Id,Opportunity> oppMap = new Map<Id,Opportunity>([select Primary_Partner__c,Distributor__c,Partner_Role__c, Id,
                                                                (select primary__c, opportunity__c, id from opportunity_partners__r order by createddate asc) 
                                                              from Opportunity where Id = :oppId]);

        
        for(Opportunity_Partners__c op : Trigger.new){  
            Opportunity theOppty = oppMap.get(op.Opportunity__c);    
            
            if(trigger.isInsert){
                
                //If inserting the first partner, make it primary; or if other partners exist but they can't be marked primary
                // (disti, referral, influencer) then this one has to be primary
                if(theOppty.opportunity_partners__r == null || theOppty.opportunity_partners__r.size() == 0){
                    toUpdPartners.put(op.id, new Opportunity_partners__c(id = op.id, primary__c = true));
                }
                else {
                    boolean markPrimary = true;
                    
                    for(Opportunity_Partners__c opp: theOppty.opportunity_partners__r){
                        //LDW 3/31/21 bkfx-739 any partner added is being marked as primary even if the primary
                        //flag is set.  this condition said if oppty != oppty & primary = true.  The original was
                        //if oppty = oppty so that must have been changed by mistake when I rewrote this on a past fix.
                        if (op.Opportunity__c == opp.Opportunity__c && opp.primary__c == true) 
                        {
                            markPrimary = false;
                            break;
                        }
                    }  
                    
                    if (markPrimary)
                        toUpdPartners.put(op.id, new Opportunity_partners__c(id = op.id, primary__c = true));
                }
            }
            
            //If inserting a new partner as primary or updating existing to primary, uncheck the rest as primary
            if(op.Primary__c == true){
                
                //for remove primary of other opportunity partners
                if (theOppty.opportunity_partners__r != null && theOppty.opportunity_partners__r.size() > 0)
                {
                    for(Opportunity_Partners__c oo: theOppty.opportunity_Partners__r){
                        if(oo.Primary__c == true && oo.Id != op.Id){                        
                            toUpdPartners.put(oo.id, new opportunity_partners__c(id = oo.id, primary__c = false));
                        }
                    }
                }
            }
                
            //If new partner is primary but not Distributor, set oppty primary partner to this partner
            if(op.Primary__c == true){  //Disti can't be primary according to new before insert logic} && op.Partner_Role__c != 'Distributor'){  
                if(!toUpdOppties.containsKey(theOppty.Id)){
                    toUpdOppties.put(theOppty.Id, theOppty);
                }
                toUpdOppties.get(theOppty.Id).Primary_Partner__c = op.Partners__c;
                toUpdOppties.get(theOppty.Id).Partner_Role__c = op.Partner_Role__c;
            }
            
            //If new partner is not primary but is distributor, set oppty distributor to this partner
            if(op.Primary__c != true && op.Partner_Role__c == 'Distributor'){
                if(!toUpdOppties.containsKey(theOppty.Id)){
                    toUpdOppties.put(theOppty.Id, theOppty);
                }
                toUpdOppties.get(theOppty.Id).Distributor__c = op.Partners__c;
            }           
        }
    
    }else{

        for(Opportunity_Partners__c op : Trigger.old){ 
            oppId.add(op.Opportunity__c);
        }
        
        //LDW 3/30/21 BKFX-770 referral or influencer ends up being primary when primary is deleted.  Added query filter to just ignore them.
        //LDW 4/19/21 KES-802 - MSP cannot be primary and is also treated as direct
        map<Id,Opportunity> oppMap = new Map<Id,Opportunity>([select Primary_Partner__c,Distributor__c,Partner_Role__c, Id 
                                                              from Opportunity where Id = :oppId]);
        map<id, List<opportunity_partners__c>> oppToResellers = new map<id, List<opportunity_partners__c>>();
        map<id, List<opportunity_partners__c>> oppToDistis = new map<id, List<opportunity_partners__c>>();
        
        for (opportunity_partners__c op : [Select o.Primary__c, o.Opportunity__c,o.Partner_Role__c,o.Partners__c, o.Id 
                                          From Opportunity_Partners__c o 
                                          where o.Opportunity__c = :oppId  
                                          and partner_role__c not in :OpportunityPartnerController.nonPrimaryNonDistiRoles()
                                          order by o.CreatedDate asc])
        {
            if (!oppToResellers.containskey(op.Opportunity__c))
                oppToResellers.put(op.opportunity__c, new list<opportunity_partners__c>());
            if (!oppToDistis.containskey(op.Opportunity__c))
                oppToDistis.put(op.Opportunity__c, new list<opportunity_partners__c>());
            
            //Add to either the reseller or disti map (reseller meaning any partner role that can be primary partner)
            if (op.Partner_Role__c == 'Distributor')
                oppToDistis.get(op.Opportunity__c).add(op);
            else 
                oppToResellers.get(op.Opportunity__c).add(op);
        }

        system.debug('*** ldw oppToResellers ' + oppToResellers);
        system.debug('*** ldw oppToDistis ' + oppToDistis);
        
        List<Opportunity_Partners__c> opptyPartnersToUpdate = new List<Opportunity_Partners__c>();
        
        for(Opportunity_Partners__c deletedOP : Trigger.old){  
            system.debug('*** ldw deleted partner is primary ' + deletedOP.primary__c + ' ' + deletedOP.partners__c);
            
            if(deletedOP.Primary__c == true)
            {
                //get the remaining partners that can be primary, for the current opportunity
                List<opportunity_partners__c> oppResellers = oppToResellers.get(deletedOP.Opportunity__c);
                
                Integer index = 0;
                
                //If we have others, pick one to be primary
                if(oppResellers.size() > 1){
                    //set the opportunity parnter which is next to the deleted one to primary. If the deleted one at the bottom of the list, set the previous one to primary.       
                    for(Integer i = 0; i < oppResellers.size(); i++){
                        Opportunity_Partners__c thisOpptyPartner = oppResellers.get(i);
                        
                        //If this is the one we're deleting either get the next one in line
                        if(thisOpptyPartner.Id == deletedOP.Id){    
                            if(i + 1 < oppResellers.size()){
                                index = i + 1;
                            }else{
                                index = i - 1;
                            }
                            break;
                        }
                    }
                    
                    opportunity_partners__c newPrimaryOP = oppResellers.get(index);
                    Opportunity oppToUpdate = oppMap.get(newPrimaryOP.Opportunity__c);
                    newPrimaryOP.Primary__c = true;
                    
                    opptyPartnersToUpdate.add(newPrimaryOP);
                    
                    //set the Primary_Partner__c and Partner_Role__c accroding to the current primary opportunity partner (not allowed to be a disti as primary)
                    oppToUpdate.Primary_Partner__c = newPrimaryOP.Partners__c;            
                    oppToUpdate.Partner_Role__c = newPrimaryOP.Partner_Role__c;
                    
                    toUpdOppties.put(oppToUpdate.Id, oppToUpdate);
                    
                }else if(oppResellers.size() == 1){
                    //I guess if there's just one left then it's the one just deleted??
                    
                    Opportunity oppToUpdate = oppMap.get(deletedOP.Opportunity__c);
                    //LDW 4/22/21 if we're deleting the primary, distributor can no longer be primary so only update primary partner field.  
                    //we could still have a disti but we're not deleting the disti...so leave it alone
                    //tempOpp1.Distributor__c = null;       
                    oppToUpdate.Primary_Partner__c = null;
                    oppToUpdate.Partner_Role__c = null;
                    toUpdOppties.put(oppToUpdate.Id, oppToUpdate);
                }
            }
            else if (deletedOP.Partner_Role__c == 'Distributor')
            {
                system.debug('*** ldw deleted partner is non primary disti');
                
                //If opp partner is not primary but it's the distributor, the distributor field isn't getting cleared.  
                id newDisti = null;
                
                //see if we have other distis for this opportunity
                for(Opportunity_Partners__c otherDisti: oppToDistis.get(deletedOP.Opportunity__c)){
                    system.debug('*** ldw checking other disti = ' + otherDisti);
                    
                    if(otherDisti.id != deletedOP.id)
                    {
                        system.debug('*** ldw oppty has another disti thats not the one being deleted ' + otherDisti.Partners__c);
                        newDisti = otherDisti.Partners__c;
                        break;
                    }
                }
                
                Opportunity oppToUpdate = oppMap.get(deletedOP.Opportunity__c);
                if (newDisti != null || (newDisti == null && oppToUpdate.Distributor__c != null))
                {
                    system.debug('*** ldw updating disti on oppty to ' + newDisti);
                    
                    oppToUpdate.distributor__c = newDisti;
                    toUpdOppties.put(oppToUpdate.Id, oppToUpdate);
                }
            }
        }
        
        if(opptyPartnersToUpdate.size() != 0){
            update opptyPartnersToUpdate;
        }
    }
    
    
    //update any oppty partners where we had to uncheck the primary
    if(toUpdPartners.size() != 0){
        update toUpdPartners.values();
    }
    
    //update the oppties where we populated primary partner & disti fields
    if(toUpdOppties.size() != 0){
        update toUpdOppties.values();
    }
    
    if(Trigger.isAfter & Trigger.IsInsert){
        OpportunityPartnerTriggerHandler.HistoryTrackingInsert(Trigger.new);
    }
    if(Trigger.isbefore & Trigger.Isdelete){
        OpportunityPartnerTriggerHandler.HistoryTrackingdelete(Trigger.old);
    }
}
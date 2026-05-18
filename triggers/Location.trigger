trigger Location on Location__c (after insert, after update) {

    system.debug('*** ldw in location trigger ' + trigger.isafter + ' ' + trigger.isinsert);
    
    if (LocationHelper.locationTriggerFlag) return;
    
    List<Location__c> toUpd = new List<Location__c>();
    for (Location__c l : [select id, street__c, city__c, state_name__c, country_name__c, zip_postal_code__c 
                         from location__c where id in :trigger.newmap.keyset()])
    {
		string newName = LocationHelper.getLocationName(l.street__c, l.city__c, l.state_name__c, l.country_name__c, l.zip_postal_code__c);        
        toUpd.add(new Location__c(id = l.id, name = newName));
    }

	locationHelper.locationTriggerFlag = true;    
    update toUpd;
    locationHelper.locationTriggerFlag = false;
}
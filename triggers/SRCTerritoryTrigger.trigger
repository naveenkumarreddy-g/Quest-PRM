trigger SRCTerritoryTrigger on SRC_Territory__c (after insert, after update, after delete) {

    List<SRC_territory__c> theList = trigger.old;
    if (trigger.isinsert || trigger.isupdate) theList = trigger.new;
    
    system.debug('territory trigger ' + trigger.isafter + ', ' + trigger.isinsert);
    
    set<id> srcIdSet = new set<id>();
    for (src_territory__c t : theList)
    {
        srcIdSet.add(t.sales_rep_configuration__c);
    }

    List<sales_rep_configuration__c> toUpd = new list<Sales_rep_configuration__c>();
    for (sales_rep_configuration__c s : [select id, name, territory__c, (select territory_name__c from src_territories__r order by territory_name__c) 
                                         from sales_rep_configuration__c where id in :srcIdSet])
    {
        system.debug('working on src ' + s.name + ' with territory ' + s.territory__c);
        
        if (s.src_territories__r != null)
        {
            set<string>nameSet = new set<string>();
            for (src_territory__c t : s.src_territories__r)
            {
                system.debug('found territory ' + t.territory_name__c);
                
                nameSet.add(t.territory_name__c);
            }
            string sTerr = (nameSet == null || nameSet.size() == 0) ? '' : string.join(new list<string>(nameSet), ';');
            system.debug('using territory string ' + sTerr);
            if (sTerr.length() > 255) sTerr = sTerr.left(255);
            
            toUpd.add(new sales_rep_configuration__c(id = s.id, territory__c = sTerr));
        }
    }
    
    if (toUpd != null && toUpd.size() > 0)
        update toUpd;
}
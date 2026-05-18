public class OwnerChangeUtility {
    
    public static Boolean isRunning = false;
    
    //LDW matt is using IsRunning to exit out of the forecat group trigger and I don't have time to figure out what he was trying to skip.  I initially set
    //this flag to false in the "oppty without quote" logic so that it would process forecast groups, but I need it to then skip the "delete oppty team" part
    //so the flag needs to be true there.  Not ideal but I'm making my own flag rather than trying to debug his thinking.  this ticket needs to be done asap.
    public static boolean opptyOwnerChange = false; 
    
    static Set<Id> ownerChangeIds;
    static Boolean canChangeOwner(Id recordId) {
        if(ownerChangeIds == null)
            ownerChangeIds = new Set<Id>();
        if(ownerChangeIds.contains(recordId))
            return false;
        return true;
    }
    static SObject changeOwner(SObject record, Id newOwnerId, String ownerField) {
        if(ownerChangeIds == null)
            ownerChangeIds = new Set<Id>();
        ownerChangeIds.add((Id)record.get('Id'));
        record.put(ownerField, newOwnerId);
        return record;
    }
    
    public static void handleOwnerChangeOpportunity(Map<Id, Opportunity> newMap, Map<Id, Opportunity> oldMap) {
        system.debug('owner change utility, in handle owner change oppty');

        List<Id> changedOwnerOpptyIds = new List<Id>();
        for(Opportunity opp : newMap.values()) {
            if(opp.OwnerId != oldMap.get(opp.Id).OwnerId) {
                changedOwnerOpptyIds.add(opp.Id);
                //changeOwner(opp, opp.OwnerId, 'OwnerId');
            }
        }
        
        if(changedOwnerOpptyIds.size() == 0)
            return;
        isRunning = true;
        
        system.debug('owner change utility, still in handle owner change oppty');
        
        // Get all related records we are changing ownership
        // ITQTC-4166 LDW 7/23/19 - not all oppties have quotes, and changing the oppty owner still needs to update forecast groups.  Matt is only changing 
        // product sales credits which cascades to forecast groups / splits / oppty team...however when the oppty has no quote these things aren't getting updated.
        List<Opportunity> changedOwnerOpptys = [SELECT Id, (SELECT Id FROM SBQQ__Quotes2__r WHERE Active__c = true) FROM Opportunity WHERE Id IN :changedOwnerOpptyIds];
        List<ID> opptyWithoutQuoteId = new List<ID>();
        Set<Id> quoteIds = new Set<Id>();
        for(Opportunity opp : changedOwnerOpptys) {
            if (opp.sbqq__quotes2__r == null || opp.sbqq__quotes2__r.size() == 0)
            {
                opptyWithoutQuoteID.add(opp.id);  
            }
            else
            {
                for(SBQQ__Quote__c q : opp.SBQQ__Quotes2__r) {
                    quoteIds.add(q.Id);
                }
            }
        }
        
        if (quoteIds != null && quoteIds.size() > 0)
        {
            system.debug('owner change utility, with quotes');

            opptyOwnerChange = true;        //ITQTC-4923 LDW 9/16/19 Need to skip team delete when the owner is changing.  Bug was that it only did this for oppties without quotes

            Map<Id, SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>([SELECT Id, (SELECT Id, quote__c, Quote_Line__c, Sales_Credit_User__c, Sales_Credit_Team__c, Sales_Credit_Split__c, acv_type__c FROM Product_Sales_Credits__r) FROM SBQQ__Quote__c WHERE Id IN :quoteIds]);
            
            // Lists to DML
            List<SBQQ__Quote__c> updateQuotes = new List<SBQQ__Quote__c>();
            List<Product_Sales_Credit__c> updateProductSalesCredits = new List<Product_Sales_Credit__c>();
            List<Product_Sales_Credit__c> deleteProductSalesCredits = new List<Product_Sales_Credit__c>();
            
            // Loop thru and change owner if possible
            for(Opportunity opp : changedOwnerOpptys) {
                Id newOwnerId = newMap.get(opp.Id).OwnerId;
                Id oldOwnerId = oldMap.get(opp.Id).OwnerId;
                for(SBQQ__Quote__c q : opp.SBQQ__Quotes2__r) {
                    system.debug(ownerChangeIds);
                    
                    if(canChangeOwner(q.Id)) {
                        updateQuotes.add((SBQQ__Quote__c)changeOwner(q, newOwnerId, 'OwnerId'));
                        ownerChangeIds.add(q.Id);
                    }
                    
                    Map<String, Product_Sales_Credit__c> oldOwnerProductSalesCreditsMap = new Map<String, Product_Sales_Credit__c>();
                    Map<String, Product_Sales_Credit__c> newOwnerProductSalesCreditsMap = new Map<String, Product_Sales_Credit__c>();
                    for(Product_Sales_Credit__c psc : quoteMap.get(q.Id).Product_Sales_Credits__r) {
                        
                        //21812 quote lines have multiple sales credits now, by acv type. we're deleting valid sales credits when multiple exist on the quote line (renewal & PI or US)
                        string sKey = psc.quote_line__c + '|' + psc.ACV_Type__c;
                        
                        if(psc.Sales_Credit_User__c == oldOwnerId)
                            oldOwnerProductSalesCreditsMap.put(sKey, psc);
                        else if(psc.Sales_Credit_User__c == newOwnerId)
                            newOwnerProductSalesCreditsMap.put(sKey, psc);
                    }
                    
                    for(String sKey : oldOwnerProductSalesCreditsMap.keyset()) {
                        Product_Sales_Credit__c oldOwnerQliPsc = oldOwnerProductSalesCreditsMap.get(sKey);
                        Product_Sales_Credit__c newOwnerQliPsc = newOwnerProductSalesCreditsMap.get(sKey);
                        
                        if(newOwnerQliPsc == null) {
                            if(canChangeOwner(oldOwnerQliPsc.Id))
                                updateProductSalesCredits.add((Product_Sales_Credit__c)changeOwner(oldOwnerQliPsc, newOwnerId, 'Sales_Credit_User__c'));
                            
                        } else {
                            switch on (oldOwnerQliPsc.Sales_Credit_Team__c + '_' + newOwnerQliPsc.Sales_Credit_Team__c) {
                                when 'Non-Core_Non-Core' {
                                    // If old owner is non-core on this quote line and new owner is non-core delete the old owner non-core record
                                    // Keep the new owner non-core but give them highest percentage of the 2 records
                                    if(oldOwnerQliPsc.Sales_Credit_Split__c > newOwnerQliPsc.Sales_Credit_Split__c) {
                                        newOwnerQliPsc.Sales_Credit_Split__c = oldOwnerQliPsc.Sales_Credit_Split__c;
                                        updateProductSalesCredits.add(newOwnerQliPsc);
                                    }
                                    deleteProductSalesCredits.add(oldOwnerQliPsc);
                                }
                                when 'Non-Core_Core' {
                                    // If old owner is non-core and new owner is core, keep the new owner core record and delete the old owner non-core
                                    deleteProductSalesCredits.add(oldOwnerQliPsc);
                                }
                                when 'Core_Non-Core' {
                                    // If the old owner is core and the new owner is non-core keep the core record setting rep to new owner
                                    // Delete the non-core record for new owner
                                    if(canChangeOwner(oldOwnerQliPsc.Id))
                                        updateProductSalesCredits.add((Product_Sales_Credit__c)changeOwner(oldOwnerQliPsc, newOwnerId, 'Sales_Credit_User__c'));
                                    deleteProductSalesCredits.add(newOwnerQliPsc);
                                }
                                when 'Core_Core' {
                                    // If the old owner is core and the new owner is core also (a split of core reps for this quote line) 
                                    // Delete the old owner core keep the new owner core but set new owner's core to a combination of old owner's % and new owner's %
                                    newOwnerQliPsc.Sales_Credit_Split__c += oldOwnerQliPsc.Sales_Credit_Split__c;
                                    if(newOwnerQliPsc.Sales_Credit_Split__c > 100)
                                        newOwnerQliPsc.Sales_Credit_Split__c = 100;
                                    updateProductSalesCredits.add(newOwnerQliPsc);
                                    deleteProductSalesCredits.add(oldOwnerQliPsc);
                                }
                            }
                        }
                    }
                }
            }
        
            if (deleteProductSalesCredits.size() > 0)
            {
                if (QuoteLineQueueHelper.platformEventProcessing) 
                {
                    Database.DeleteResult[] results = Database.delete(deleteProductSalesCredits, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.DeleteResult dr = results[i];
                        Product_Sales_Credit__c original = deleteProductSalesCredits[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventError) {
                            // Collect all error messages for this row
                            string sMsg = 'ownerChange_deleteSalesCredits: Record ' + original.Id + ' failed ';                            
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug(sMsg);
                            QuoteLineQueueHelper.storePlatformError(original.quote__c, sMsg);
                        }
                    }
                } else {
                    delete deleteProductSalesCredits;
                }
            }
            
            if(updateProductSalesCredits.size() > 0)
            {
                if (QuoteLineQueueHelper.platformEventProcessing)
                {
                    Database.SaveResult[] results = Database.update(updateProductSalesCredits, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.SaveResult dr = results[i];
                        Product_Sales_Credit__c original = updateProductSalesCredits[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventError) {
                            // Collect all error messages for this row
                            string sMsg = 'ownerChange_insertSalesCredits: Record ' + original.Id + ' failed ';                            
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug(sMsg);
                            
                            QuoteLineQueueHelper.storePlatformError(original.quote__c, sMsg);
                        }
                    }
                } else {
                    update updateProductSalesCredits;
                }
            }
            
            if(updateQuotes.size() > 0)
            {
                if (QuoteLineQueueHelper.platformEventProcessing) 
                {
                    Database.SaveResult[] results = Database.update(updateQuotes, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.SaveResult dr = results[i];
                        SBQQ__Quote__c original = updateQuotes[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventError) {
                            // Collect all error messages for this row
                            string sMsg = 'ownerChange_insertSalesCredits: Record ' + original.Id + ' failed ';                            
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug(sMsg);
                            
                            QuoteLineQueueHelper.storePlatformError(original.Id, sMsg);
                        }
                    }
                } else {
                    update updateQuotes;
                }
            }            
        } 
        else if (opptyWithoutQuoteId != null && opptyWithoutQuoteId.size() > 0)
        {
            system.debug('*** ldw ownerChangeUtility fixing oppties without quotes');
            
            isRunning = false;  // LDW 8/20 - matt was using this to keep the update on quotes out of a loop, but I need to update oppties directly when they have no quote
            opptyOwnerChange = true;        //...but I also need to know it's running so that I can skip the oppty team delete logic.
            
            //LDW 9/18/19 ITQTC-4923 we need to allow the system to update forecast groups to new owner for oppties with quote.  The quote logic updates sales 
            //          credits, and product sales credit trigger helper already sets this flag
            executionFlowUtility.forecastGroup_systemEdit = true;
            
            // Ideally this should look through all of the forecast groups, update the old owner to the new, make sure the new owner doesn't have duplicates etc
            // but I don't have time to do that and the chances of the oppty having been split initially between the old & new owner are slim.
            List<Opportunity_Forecast_Group__c> toUpdate = new list<Opportunity_Forecast_Group__c>();
            set<id> opptiesWithoutUpdates = new set<id>();
            
            for (Opportunity o : [select id, (select id, sales_rep__c from Opportunity_Forecast_Groups__r) from opportunity where id in :opptyWithoutQuoteId])
            {
                if (o.opportunity_forecast_Groups__r != null)
                {
                    boolean updatedFG = false;
                    for (Opportunity_Forecast_Group__c fg : o.opportunity_forecast_groups__r)
                    {
                        if(fg.sales_rep__c == oldMap.get(o.Id).OwnerId)
                        {
                            toUpdate.add(new opportunity_Forecast_Group__C( id = fg.id, sales_rep__c = newMap.get(o.id).ownerId));
                            updatedFG = true;
                        }
                    }
                    
                    if (!updatedFG) {
                        system.debug('*** ldw owner change utility oppty didnt have any FG changes : ' + o.id);
                        opptiesWithoutUpdates.add(o.id);
                    }
                }
            }
            
            if (toUpdate != null && toUpdate.size() > 0)
            {
                system.debug('*** ldw owner change utility updating FGs : ' + toUpdate.size());
                
                if (QuoteLineQueueHelper.platformEventProcessing)
                {
                    Database.SaveResult[] results = Database.update(toUpdate, false);
                    
                    for (Integer i = 0; i < results.size(); i++) {
                        Database.SaveResult dr = results[i];
                        Opportunity_Forecast_Group__c original = toUpdate[i];
                        
                        if (!dr.isSuccess() || QuoteLineQueueHelper.throwTestPlatformEventError) {
                            // Collect all error messages for this row
                            string sMsg = 'ownerChange_insertForecastGroups: Record ' + original.Id + ' failed ';                        
                            for (Database.Error err : dr.getErrors()) {
                                sMsg += '[' + err.getStatusCode() + '] ' + err.getMessage() + '; ';
                            }
                            
                            system.debug(sMsg);
                            
                            QuoteLineQueueHelper.storePlatformError(original.Id, sMsg);
                        }
                    }
                } else {
                    update toUpdate;
                }
            }
            if (opptiesWithoutUpdates != null && opptiesWithoutUpdates.size() > 0)
            {
                system.debug('*** ldw owner change utility updating Opps : ' + opptiesWithoutUpdates.size());
                OpptyForecastGroupHelper.processForecastGroups_ByOpptySet(opptiesWithoutUpdates);
            }
        }
        
    }
    
    public static void handleOwnerChangeQuote(Map<Id, SBQQ__Quote__c> newMap, Map<Id, SBQQ__Quote__c> oldMap) {
        if(isRunning)
            return;
        List<Id> changedOwnerQuoteIds = new List<Id>();
        for(SBQQ__Quote__c q : newMap.values()) {
            if(q.OwnerId != oldMap.get(q.Id).OwnerId) {
                if(canChangeOwner(q.Id)) {
                    ownerChangeIds.add(q.Id);
                    changedOwnerQuoteIds.add(q.Id);
                }
                //changeOwner(q, q.OwnerId, 'OwnerId');
            }
        }
        
        if(changedOwnerQuoteIds.size() == 0)
            return;
        
        // Updating the Opportunity owner will subsequently update all related Quotes and Product Sales Credit
        List<Opportunity> updateOpps = new List<Opportunity>();
        Set<Id> opptyIdsUpdated = new Set<Id>();
        for(Id qId : changedOwnerQuoteIds) {
            SBQQ__Quote__c q = newMap.get(qId);
            if(!opptyIdsUpdated.contains(q.SBQQ__Opportunity2__c)) {
                updateOpps.add(new Opportunity(Id = q.SBQQ__Opportunity2__c, OwnerId = q.OwnerId));
                opptyIdsUpdated.add(q.SBQQ__Opportunity2__c);
            }
        }
        
        if(updateOpps.size() > 0)
            update updateOpps;
    }
    
}
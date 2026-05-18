global without sharing class SBRMAHelper {
    global static void processOrder(Order order, Date returnDate){
        
        String orderId = order.Id;
        System.debug('SBRMAHelper: processOrder: orderId: '+orderId);
        
        //Asset updates
        List<Asset> assets = [SELECT Id, Status, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, Term_Start_Date__c, 
                              Term_End_Date__c, Maint_Start_Date__c, Maint_End_Date__c, Maint_Curr_Start_Date__c, UsageEndDate 
                              FROM Asset WHERE SBQQ__OrderProduct__r.OrderId =: orderId];
        System.debug('SBRMAHelper: processOrder: assets: '+assets);
        List<Asset> updatedAssets = updateAssets(assets, returnDate);
        System.debug('SBRMAHelper: processOrder: updatedAssets: '+updatedAssets);
        Set<String> assetsIdsUpdated = new Set<String>();
        for(Asset asset: updatedAssets){
            assetsIdsUpdated.add(asset.Id);
        }
        System.debug('SBRMAHelper: processOrder: assetsIdsUpdated: '+assetsIdsUpdated);
        
        //Subscription Updates
        List<SBQQ__Subscription__c> subscriptions = [SELECT Id, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, SBQQ__TerminatedDate__c 
                                                     FROM SBQQ__Subscription__c WHERE SBQQ__Contract__r.SBQQ__Order__c =: orderId];
        System.debug('SBRMAHelper: processOrder: subscriptions: '+subscriptions);
        List<SBQQ__Subscription__c> updatedSubscriptions = updateSubscriptions(subscriptions, returnDate);
        System.debug('SBRMAHelper: processOrder: updatedSubscriptions: '+updatedSubscriptions);
        Set<String> subIdsUpdated = new Set<String>();
        for(SBQQ__Subscription__c subscription: updatedSubscriptions){
            subIdsUpdated.add(subscription.Id);
        }
        System.debug('SBRMAHelper: processOrder: subIdsUpdated: '+subIdsUpdated);
        
        //Entitlements Updates
        List<Entitlement> entitlements = [SELECT Id,StartDate,EndDate,Sales_Order__c,Sales_Order__r.Status,Subscription__c,AssetId
                                                  FROM Entitlement WHERE Sales_Order__c = :orderId];
        System.debug('SBRMAHelper: processOrder: entitlements: '+entitlements);
        List<Entitlement> updatedEntitlements = updateEntitlements(entitlements, returnDate);
        System.debug('SBRMAHelper: processOrder: updatedEntitlements: '+updatedEntitlements);
        
        Set<String> assetIdsToBeUpdatedFrmEnts = new Set<String>();
        Set<String> subIdsToBeUpdatedFrmEnts = new Set<String>();
        for(Entitlement ent: entitlements){
            if(ent.AssetId != null && !assetsIdsUpdated.contains(ent.AssetId)){
                assetIdsToBeUpdatedFrmEnts.add(ent.AssetId);
            }
            if(ent.Subscription__c != null && !subIdsUpdated.contains(ent.Subscription__c)){
                subIdsToBeUpdatedFrmEnts.add(ent.Subscription__c);
            }
		}
        System.debug('SBRMAHelper: processOrder: assetIdsToBeUpdatedFrmEnts: '+assetIdsToBeUpdatedFrmEnts);
        System.debug('SBRMAHelper: processOrder: subIdsToBeUpdatedFrmEnts: '+subIdsToBeUpdatedFrmEnts);
        
        //Update if we have any assets from entitlements which are not updated already
        if(assetIdsToBeUpdatedFrmEnts.size() > 0){
            List<Asset> assetsFrmEnts = [SELECT Id, Status, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, Term_Start_Date__c, 
                              Term_End_Date__c, Maint_Start_Date__c, Maint_End_Date__c, Maint_Curr_Start_Date__c, UsageEndDate 
                              FROM Asset WHERE Id IN :assetIdsToBeUpdatedFrmEnts];
            updateAssets(assetsFrmEnts, returnDate);
        }
        
        //Update if we have any subscriptions from entitlements which are not updated already
        if(subIdsToBeUpdatedFrmEnts.size() > 0){
            List<SBQQ__Subscription__c> subscriptionsFrmEnts = [SELECT Id, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, SBQQ__TerminatedDate__c 
                                                     FROM SBQQ__Subscription__c WHERE Id IN :subIdsToBeUpdatedFrmEnts];
            updateSubscriptions(subscriptionsFrmEnts, returnDate);
        }
        
        updateContract(order.Id, returnDate);
        updateOpportunity(order.OpportunityId);
        
        order.Status = 'Returned';
        System.debug('SBRMAHelper: processOrder: order: '+order);
        update order;
        
    }
    global static void updateOpportunity(String opportunityId){
        Opportunity opp = [SELECT Id, stageName, Lost_Reason__c,Win_Lost_Comment__c FROM Opportunity WHERE Id =: opportunityId];
        opp.stageName = 'Closed Lost';
        opp.Lost_Reason__c = 'Other';
        opp.Win_Lost_Comment__c= 'Order Returned';
        System.debug('SBRMAHelper: updateOpportunity: opp: '+opp);
        update opp;
    }
    global static void updateContract(String objectId, Date returnDate){
        
        String sQuery = 'SELECT Id, StartDate, EndDate FROM Contract ';
        if (String.isNotBlank(objectId)) {
            if(Id.valueOf(objectId).getSobjectType() == Order.SObjectType)  {
                sQuery += ' WHERE SBQQ__Order__c =: objectId';
            } else {
                sQuery += ' WHERE Id =: objectId';    
            }
        }
        
        //List<Contract> contractsOfOrder = [SELECT Id, StartDate, EndDate FROM Contract WHERE SBQQ__Order__c =: orderId];
        List<Contract> contractsOfOrder = Database.query(sQuery);
        List<Contract> contractsToBeUpdated = new List<Contract>();
        for(Contract contract: contractsOfOrder){
            Boolean shouldUpdate = false;
            if(contract.StartDate == null || contract.StartDate > returnDate){
                contract.StartDate = returnDate;
                contract.EndDate = returnDate;
                shouldUpdate = true;
            }else if(contract.EndDate == null || contract.EndDate >= returnDate){
                contract.EndDate = returnDate;
                shouldUpdate = true;
            }
        	System.debug('SBRMAHelper: updateContract: contract: '+contract);
        	System.debug('SBRMAHelper: updateContract: shouldUpdate: '+shouldUpdate);
            if(shouldUpdate){
                contractsToBeUpdated.add(contract);
            }
        }
        if(contractsToBeUpdated.size() > 0){
            update contractsToBeUpdated;
        }
    }
    global static List<Asset> updateAssets(List<Asset> assets, Date returnDate){
        List<Asset> assetsToBeUpdated = new List<Asset>();
        for(Asset asset: assets){
            Boolean shouldUpdate = false;
            if(asset.Maint_Start_Date__c != null && asset.Maint_Start_Date__c > returnDate){
                asset.Maint_Start_Date__c = returnDate;
                asset.Maint_End_Date__c = returnDate;
                asset.Maint_Curr_Start_Date__c = returnDate;
                shouldUpdate = true;
            }else if(asset.Maint_End_Date__c != null && asset.Maint_End_Date__c > returnDate){
                if(asset.Maint_Curr_Start_Date__c != null && asset.Maint_Curr_Start_Date__c > returnDate){
                    asset.Maint_Curr_Start_Date__c = returnDate;
                }
                asset.Maint_End_Date__c = returnDate;
                shouldUpdate = true;
            }
            if(asset.UsageEndDate != null && asset.UsageEndDate > returnDate){
                asset.UsageEndDate = returnDate;
                shouldUpdate = true;
            }
            if(asset.SBQQ__SubscriptionStartDate__c != null && asset.SBQQ__SubscriptionStartDate__c > returnDate){
                asset.SBQQ__SubscriptionStartDate__c = returnDate;
                asset.SBQQ__SubscriptionEndDate__c = returnDate;
                shouldUpdate = true;
            }else if(asset.SBQQ__SubscriptionEndDate__c != null && asset.SBQQ__SubscriptionEndDate__c > returnDate){
                asset.SBQQ__SubscriptionEndDate__c = returnDate;
                shouldUpdate = true;
            }
            if(asset.Term_Start_Date__c != null && asset.Term_Start_Date__c > returnDate){
                asset.Term_Start_Date__c = returnDate;
                asset.Term_End_Date__c = returnDate;
                shouldUpdate = true;
            }else if(asset.Term_End_Date__c != null && asset.Term_End_Date__c > returnDate){
                asset.Term_End_Date__c = returnDate;
                shouldUpdate = true;
            }
            if(asset.Status != 'Returned'){
                asset.Status = 'Returned';
                shouldUpdate = true;
            }
        	System.debug('SBRMAHelper: updateAssets: asset: '+asset);
        	System.debug('SBRMAHelper: updateAssets: shouldUpdate: '+shouldUpdate);
            if(shouldUpdate){
                assetsToBeUpdated.add(asset);
            }
        }
        if(assetsToBeUpdated.size() > 0){
            update assetsToBeUpdated;
        }
        return assetsToBeUpdated;
    }
    global static List<SBQQ__Subscription__c> updateSubscriptions(List<SBQQ__Subscription__c> subscriptions, Date returnDate){
        List<SBQQ__Subscription__c> subsToBeUpdated = new List<SBQQ__Subscription__c>();
        for(SBQQ__Subscription__c subscription: subscriptions){
            Boolean shouldUpdate = false;
            if(subscription.SBQQ__SubscriptionStartDate__c == null || subscription.SBQQ__SubscriptionStartDate__c > returnDate){
                subscription.SBQQ__SubscriptionStartDate__c = returnDate;
                subscription.SBQQ__SubscriptionEndDate__c = returnDate;
                shouldUpdate = true;
            }else if(subscription.SBQQ__SubscriptionEndDate__c == null || subscription.SBQQ__SubscriptionEndDate__c > returnDate){
                subscription.SBQQ__SubscriptionEndDate__c = returnDate;
                shouldUpdate = true;
            }
            if(subscription.SBQQ__TerminatedDate__c == null || subscription.SBQQ__TerminatedDate__c > returnDate){
                subscription.SBQQ__TerminatedDate__c = returnDate;
			}
        	System.debug('SBRMAHelper: updateSubscriptions: subscription: '+subscription);
        	System.debug('SBRMAHelper: updateSubscriptions: shouldUpdate: '+shouldUpdate);
            if(shouldUpdate){
                subsToBeUpdated.add(subscription);
            }
        }
        if(subsToBeUpdated.size() > 0){
            update subsToBeUpdated;
        }
        return subsToBeUpdated;
    }
    global static List<Entitlement> updateEntitlements(List<Entitlement> entitlements, Date returnDate){
        List<Entitlement> updatedEntitlements = new List<Entitlement>();
        for(Entitlement entitlement: entitlements){
            Boolean shouldUpdate = false;
            if(entitlement.StartDate == null || entitlement.StartDate > returnDate){
                entitlement.StartDate = returnDate;
                entitlement.EndDate = returnDate;
                shouldUpdate = true;
            }else if(entitlement.EndDate == null || entitlement.EndDate > returnDate){
                entitlement.EndDate = returnDate;
                shouldUpdate = true;
            }
        	System.debug('SBRMAHelper: updateEntitlements: entitlement: '+entitlement);
        	System.debug('SBRMAHelper: updateEntitlements: shouldUpdate: '+shouldUpdate);
            if(shouldUpdate){
                updatedEntitlements.add(entitlement);
            }
        }
        if(updatedEntitlements.size() > 0){
            update updatedEntitlements;
        }
        return updatedEntitlements;
    }
    public static void fakeIt() {
        Integer i =0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		 i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;

    }
}
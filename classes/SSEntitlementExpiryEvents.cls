global class SSEntitlementExpiryEvents implements Schedulable {    
	global void execute(SchedulableContext ctx) {
        sendExpiryAzureEvents();
    }
    
    global static void sendExpiryAzureEvents(){
        Date todayDate = Date.today();
        List<Entitlement> expiringEntitlements = [SELECT Id, Product__c, Serial_Number__c, Tenant_ID__c, Version_Number__c,
                                                  Product__r.Business_Unit__c, Product__r.Product_Business_Unit__c,
                                                  Product__r.Tenant_Group__c, Product__r.Tenant_Product_Group__c, Sales_Order__c,
                                                  Product__r.Provisioning_Service__c, Product__r.TIMS_Fulfillment_Required__c    
                                                  FROM Entitlement WHERE EndDate =: todayDate AND (
                                                  	Quote_Line__r.Upgrade_To__c = '' OR Quote_Line__r.Upgrade_To__c = null
                                                  )];
        System.debug('Expiring Entitlements Size: '+expiringEntitlements.size());
        Set<String> serialNumbers = new Set<String>();
        Set<String> tenantIds = new Set<String>();
        Set<String> products = new Set<String>();
        for(Entitlement ent: expiringEntitlements){
            System.debug('Expiring Entitlement: SN:'+ent.Serial_Number__c);
            System.debug('Expiring Entitlement: Tenant:'+ent.Tenant_ID__c);
            System.debug('Expiring Entitlement: Prod:'+ent.Product__c);
            System.debug('Expiring Entitlement End');
            serialNumbers.add(ent.Serial_Number__c);
            tenantIds.add(ent.Tenant_ID__c);
            products.add(ent.Product__c);
        }
        List<AggregateResult> latestEntsOfExpiringOnes = [SELECT MAX(Version_Number__c) latestVersionNumber, Serial_Number__c, Tenant_ID__c, Product__c 
                                                      FROM Entitlement WHERE Serial_Number__c IN :serialNumbers AND Tenant_ID__c IN :tenantIds AND Product__c IN :products   
                                                       GROUP BY Serial_Number__c, Tenant_ID__c, Product__c];
        Map<String, Double> tenSerProdToVersionNum = new Map<String, Double>();
        for(AggregateResult aggr: latestEntsOfExpiringOnes){
            String serialNum = String.valueOf(aggr.get('Serial_Number__c'));
            String tenantId = String.valueOf(aggr.get('Tenant_ID__c'));
            String product = String.valueOf(aggr.get('Product__c'));
            String versionNumStr = String.valueOf(aggr.get('latestVersionNumber'));
            Double versionNumber = null;
            if(String.isNotBlank(versionNumStr)){
                try{
                    versionNumber = Double.valueOf(versionNumStr);
                }catch(Exception e){
                    
                }
            }
            System.debug('Aggregate Expiring Entitlement: SN:'+serialNum);
            System.debug('Aggregate Expiring Entitlement: Tenant:'+tenantId);
            System.debug('Aggregate Expiring Entitlement: Prod:'+product);
            System.debug('Aggregate Expiring Entitlement: versionNumber:'+versionNumber);
            System.debug('Aggregate Expiring Entitlement End');
            tenSerProdToVersionNum.put(serialNum+'_'+tenantId+'_'+product, versionNumber);
        }
        System.debug('tenSerProdToVersionNum: '+tenSerProdToVersionNum);
        Map<String, List<Entitlement>> serNumTenGrpBUToEnts = new Map<String, List<Entitlement>>();
        for(Entitlement ent: expiringEntitlements){
            Double newVerNum = null;
            if(tenSerProdToVersionNum.containsKey(ent.Serial_Number__c+'_'+ent.Tenant_ID__c+'_'+ent.Product__c)){
                newVerNum = tenSerProdToVersionNum.get(ent.Serial_Number__c+'_'+ent.Tenant_ID__c+'_'+ent.Product__c);
            }
            if(newVerNum == ent.Version_Number__c){
                String bu = ent.Product__r.Business_Unit__c;
                if(String.isBlank(bu) && String.isNotBlank(ent.Product__r.Product_Business_Unit__c)){
                    bu = ent.Product__r.Product_Business_Unit__c;
                }
                String tg = ent.Product__r.Tenant_Group__c;
                if(String.isBlank(tg) && String.isNotBlank(ent.Product__r.Tenant_Product_Group__c)){
                    tg = ent.Product__r.Tenant_Product_Group__c;
                }
                String serNumTenGrpBU = ent.Serial_Number__c+':'+tg+':'+bu;
                if(!serNumTenGrpBUToEnts.containsKey(serNumTenGrpBU)){
                    serNumTenGrpBUToEnts.put(serNumTenGrpBU, new List<Entitlement>());
                }
                serNumTenGrpBUToEnts.get(serNumTenGrpBU).add(ent);
            }
        }
        System.debug('serNumTenGrpBUToEnts: '+serNumTenGrpBUToEnts);
        
        List<SBProvisioningService.ProvisioningEventModel> provisioningModels = new List<SBProvisioningService.ProvisioningEventModel>();
        
        for(String key: serNumTenGrpBUToEnts.keySet()){
            List<Entitlement> ents = serNumTenGrpBUToEnts.get(key);
            Entitlement ent = ents.get(0);
            String businessUnit = ent.Product__r.Business_Unit__c;
            if(String.isBlank(businessUnit) && String.isNotBlank(ent.Product__r.Product_Business_Unit__c)){
                businessUnit = ent.Product__r.Product_Business_Unit__c;
            }
            String tenantGroup = ent.Product__r.Tenant_Group__c;
            if(String.isBlank(tenantGroup) && String.isNotBlank(ent.Product__r.Tenant_Product_Group__c)){
                tenantGroup = ent.Product__r.Tenant_Product_Group__c;
            }
            Map<Boolean, List<Entitlement>> entsToSend = new Map<Boolean, List<Entitlement>>();
            for(Entitlement entLocal: ents){
                if(!entsToSend.containsKey(ent.Product__r.TIMS_Fulfillment_Required__c)){
                    entsToSend.put(ent.Product__r.TIMS_Fulfillment_Required__c, new List<Entitlement>());
                }
                entsToSend.get(ent.Product__r.TIMS_Fulfillment_Required__c).add(entLocal);
            }
            for(Boolean isTims: entsToSend.keySet()){
                provisioningModels.add(new SBProvisioningService.ProvisioningEventModel(
                    tenantGroup, businessUnit, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_EXPIRED, entsToSend.get(isTims),
                                         ent.Product__r.Provisioning_Service__c, isTims
                ));
            }
        }
        System.debug('provisioningModels: '+provisioningModels);
        for(SBProvisioningService.ProvisioningEventModel provModel: provisioningModels){
            System.debug('Provisioning Model: '+provModel);
        }
        
        if(provisioningModels.size() > 0){
            SBProvisioningHelper.publishAzureServiceBusEventViaQueue(provisioningModels);
        }
    }
}
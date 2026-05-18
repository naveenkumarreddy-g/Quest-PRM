global class SBEntitlementDomain {

    global static string RECORD_TYPE_NAME = 'Product';
    global static Id recordTypeId;

    global static Id getRecordTypeId() {

        if (recordTypeId != null) 
            return recordTypeId;

        Map<String, RecordType> rt = Utils.getRecordTypes('Entitlement');
        System.debug('SBEntitlementDomain.getRecordTypeId :: RT = '+rt);
        if (rt.containsKey(RECORD_TYPE_NAME)){
            recordTypeId = rt.get(RECORD_TYPE_NAME).Id;
        }

        return recordTypeId;
    }





    global Static Entitlement createEntitlementEx(String opportunityId, SBQQ__QuoteLine__c ql, OrderItem oi, String orderId, Boolean isTrial, Boolean isMigrated, Map<String, Object> entitlementProductMap) {       
        
        try {
            
            String productRegion = '';
            String productDeliveryMethod = ql.SBQQ__Product__r.Default_Delivery_Method__c;
            Boolean isAsset = ql.SBQQ__Product__r.Track_as_Asset__c;
            String assetConversionMethod = ql.SBQQ__Product__r.SBQQ__AssetConversion__c;        
            String productCode = ql.SBQQ__Product__r.ProductCode;
            Integer productQuantity = Integer.valueOf(ql.SBQQ__Quantity__c);
            
            System.debug('SBEntitlementDomain.createEntitlementEx :: ' + entitlementProductMap);

            String sourcePlatform = (String)SSUtil.getValueFromMap(entitlementProductMap, 'sourcePlatform');
            String serialNumber = (String)SSUtil.getValueFromMap(entitlementProductMap, 'serialNumber');
            String tenantId = (String)SSUtil.getValueFromMap(entitlementProductMap, 'tenantId');
            String instanceUrl = (String)SSUtil.getValueFromMap(entitlementProductMap, 'instanceUrl');
            String entitlementGroupId = (String)SSUtil.getValueFromMap(entitlementProductMap, 'entitlementGroupId');
            String eventType = (String)SSUtil.getValueFromMap(entitlementProductMap, 'eventType');
            String contractAction = (String)SSUtil.getValueFromMap(entitlementProductMap, 'contractAction');
            
            String quoteType = ql.SBQQ__Quote__r.SBQQ__Type__c;
            String parentEntitlementId = '';
            String parentAssetId = '';
            String parentSubscriptionId = '';
            if (quoteType.equalsIgnoreCase('RENEWAL')) {
                if (ql.SBQQ__RenewedSubscription__c != null) {
                    parentSubscriptionId = ql.SBQQ__RenewedSubscription__c;
                    parentEntitlementId = ql.SBQQ__RenewedSubscription__r.Entitlement_ID__c;
                    
                }            
                if (ql.SBQQ__RenewedAsset__c != null) {
                    parentAssetId = ql.SBQQ__RenewedAsset__c;
                    parentEntitlementId = ql.SBQQ__RenewedAsset__r.Entitlement_ID__c;
                }            
            }
            if (quoteType.equalsIgnoreCase('AMENDMENT')) {
                if (ql.SBQQ__UpgradedSubscription__c != null) {
                    parentSubscriptionId = ql.SBQQ__UpgradedSubscription__c;
                    parentEntitlementId = ql.SBQQ__UpgradedSubscription__r.Entitlement_ID__c;
                    
                }            
                if (ql.SBQQ__UpgradedAsset__c != null) {
                    parentAssetId = ql.SBQQ__UpgradedAsset__c;
                    parentEntitlementId = ql.SBQQ__UpgradedAsset__r.Entitlement_ID__c;
                }                        
            }
            
            
            if (String.isBlank(contractAction))
                contractAction = oi.SBQQ__ContractAction__c;
            System.debug('SBEntitlementDomain: createEntitlement: contractAction '+ contractAction);
            
            String productConfig = (String)SSUtil.getValueFromMap(entitlementProductMap, 'productConfig');
            String passthruConfig = (String)SSUtil.getValueFromMap(entitlementProductMap, 'passthruConfig');
            String licenseConfig = (String)SSUtil.getValueFromMap(entitlementProductMap, 'licenseConfig');
            String timsLicenseNumber = (String)SSUtil.getValueFromMap(entitlementProductMap, 'timsLicenseNumber');
            String evalRequestId = (String)SSUtil.getValueFromMap(entitlementProductMap, 'evalRequestId');
            String licenseType = (String)SSUtil.getValueFromMap(entitlementProductMap, 'licenseType');
            String versionNumber = (String)SSUtil.getValueFromMap(entitlementProductMap, 'versionNumber');
            Map<String, Entitlement> oiEntMap = (Map<String, Entitlement>) entitlementProductMap.get('oiEntMap');
            String legacySiebelAssetNumber = (String) entitlementProductMap.get('legacySiebelAssetNumber');
            
            
            System.debug('SBEntitlementDomain: createEntitlement: licenseType '+ licenseType + ', versionNumber ' + versionNumber);
            
            Entitlement entitlement = new Entitlement();        
            if (oi != null && oiEntMap != null && null != oiEntMap.get(oi.Id)) {
                entitlement.Id = oiEntMap.get(oi.Id).Id;	        
                entitlement.Entitlement_Id__c = oiEntMap.get(oi.Id).Entitlement_Id__c;  
            } else {
                entitlement.Entitlement_Id__c = SSGuidUtils.getGUID();  
            }
            
            entitlement.Entitlement_Group_Id__c = entitlementGroupId;
            System.debug('SBEntitlementDomain: createEntitlement: retrieving entitlement type');
            entitlement.Entitlement_Type__c = ql.SBQQ__Product__r.Entitlement_Type__c;     
            System.debug('SBEntitlementDomain: createEntitlement:  ql.SBQQ__Product__r.Entitlement_Type__c ' + ql.SBQQ__Product__r.Entitlement_Type__c);
            entitlement.Product_Type__c = ql.SBQQ__Product__r.Type__c;     
            System.debug('SBEntitlementDomain: createEntitlement: serialNumber ' + serialNumber);
            entitlement.Serial_Number__c = serialNumber;
            entitlement.Tenant_Id__c = tenantId; 
            System.debug('SBEntitlementDomain: createEntitlement: ql.SBQQ__Product__r.Id ' + ql.SBQQ__Product__r.Id);
            entitlement.Product__c = ql.SBQQ__Product__r.Id;
            entitlement.Is_Trial__c  = isTrial;
            entitlement.Sales_Order__c = orderId;
            System.debug('SBEntitlementDomain: createEntitlement: retrieving oi.Id ');
            System.debug('SBEntitlementDomain: createEntitlement: retrieving oi ' + oi);
            if (oi != null) {
                entitlement.Sales_Order_Item__c = oi.Id;
            }
            
            entitlement.Quote_Line__c = ql.ID;
            System.debug('SBEntitlementDomain: createEntitlement: ql.SBQQ__Quote__c ' + ql.SBQQ__Quote__c);
            
            entitlement.Quote__c = ql.SBQQ__Quote__c;
            entitlement.Business_Unit__c = ql.SBQQ__Product__r.Product_Business_Unit__c;
            if (!String.isBlank(opportunityId))
                entitlement.Opportunity__c = opportunityId;
            
            System.debug('SBEntitlementDomain: createEntitlement: opportunityId ' + opportunityId);
            
            
            if (ql.SBQQ__EffectiveStartDate__c != null) {
                entitlement.StartDate = ql.SBQQ__EffectiveStartDate__c;
                System.debug('Entitlement.StartDate'+entitlement.StartDate);
            } else if(oi.ServiceDate != null) {
                entitlement.StartDate = oi.ServiceDate;
            }        
            
            System.debug('SBEntitlementDomain: createEntitlement: retrieve end ddate ' + serialNumber);
            
            entitlement.EndDate = ql.SBQQ__EffectiveEndDate__c;
            System.debug('Entitlement.EndDate'+entitlement.EndDate);
            entitlement.Unit_of_Measure__c = ql.SBQQ__Product__r.QuantityUnitOfMeasure;
            entitlement.Quantity__c = Double.valueOf(productQuantity);                                                
            entitlement.Event_Type__c = eventType;
            entitlement.Quote_Type__c = ql.SBQQ__Quote__r.SBQQ__Type__c;
            entitlement.Contract_Action__c = contractAction;
            entitlement.Fulfillment_Status__c = SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_PENDING;
            entitlement.Product_Config__c = productConfig;
            entitlement.Passthru_Config__c = passthruConfig;
            entitlement.License_Config__c = licenseConfig;
            entitlement.TIMS_License_Number__c = timsLicenseNumber;
            entitlement.Instance_URL__c = instanceUrl;
            entitlement.Transaction_Source__c  = sourcePlatform;
            entitlement.accountId = ql.SBQQ__Quote__r.SBQQ__Account__c; 
            //entitlement.Parent_Account__c = quoteLine.SBQQ__Quote__r.SBQQ__Account__c;      
            entitlement.Support_Type__c = ql.SBQQ__Product__r.Support_Type__c;
            entitlement.Type = SBEntitlementConstants.ENTITLEMENT_SUPPORT_CHANNEL_PHONE;
            entitlement.Support_Level__c = ql.SBQQ__Product__r.Support_Level__c;
            entitlement.Is_Migrated__c = isMigrated;
            entitlement.recordTypeId = getRecordTypeId();
            
            if (!String.isBlank(evalRequestId))
                entitlement.Eval_Request__c = evalRequestId;
            if (String.isBlank(versionNumber))
                entitlement.Version_Number__c = 1; 
            else
                entitlement.Version_Number__c = Double.valueOf(versionNumber); 
            
            entitlement.License_Type__c = licenseType;
            
            if (String.isNotBlank(parentAssetId))
                entitlement.AssetId = parentAssetId;
            
            if (String.isNotBlank(parentSubscriptionId))
                entitlement.Subscription__c = parentSubscriptionId;
            
            
            /*
			if (!String.isBlank(entitlementModel.relatedEntitlementId)) {
				entitlement.Related_Entitlement__c = entitlementModel.relatedEntitlementId;
			}
			//CC Subscription
			*/                                                       
            String entitlementName = SBEntitlementConstants.ENTITLEMENT_NAME_PREFIX;        
            if (!String.isBlank(sourcePlatform))
                entitlementName += sourcePlatform + '-';
            entitlement.name = entitlementName + productCode + '-' + String.valueOf(System.now()); 
            System.debug('Entitlement Name: ##### ' + entitlement.name);
            
            String productId = entitlement.Product__c;
            Double versionNumberFinal = entitlement.Version_Number__c;
            entitlement.Legacy_Siebel_Asset_Number__c = legacySiebelAssetNumber;
            
            return entitlement;
        } catch (Exception ex) {
            System.debug('SBEntitlementDomain: createEntitlementEx: exception ex ' + ex.getMessage());
            return null;
        }
    }

    //method to group entitlements by Product Group. Used to determine if Serial #s need to be a generated
    //for a given Product group
    global static Map<String, List<Entitlement>> getEntitlementsByProdGroup(List<Entitlement> entitlementList) {
        //map for capturing the Entitlement list by Product Group 
        Map<String, List<Entitlement>> pgEntitlementMap = new Map<String, List<Entitlement>>();
        
        for (Entitlement entlmt : entitlementList) {
            String entlmtProdGroup = entlmt.Product__r.Tenant_Group__c;
            List<Entitlement> pgEntitlementList = new List<Entitlement>();
            if (pgEntitlementMap.containsKey(entlmtProdGroup)) {
                pgEntitlementList = (List<Entitlement>)pgEntitlementMap.get(entlmtProdGroup);
            }
            pgEntitlementList.add(entlmt);                
            pgEntitlementMap.put(entlmtProdGroup, pgEntitlementList);
        }
        return pgEntitlementMap;
    }
    
    //method to retrieve list of unique product groups based on entitlements passed
    global static List<String> getProdGroupListFromEntitlements(List<Entitlement> entitlementList) {
        List<String> productGroupList = new List<String>();
        if (entitlementList.size() > 0) {
            for (Entitlement eEntitlement: entitlementList) {
                String productGroup = eEntitlement.Product__r.Tenant_Group__c;
                if (!productGroupList.contains(productGroup)) {
                    productGroupList.add(productGroup);
                }
            }            
        }
        return productGroupList;
    }

    global static List<SBProvisioningService.ProvisioningEventModel> provisionTenant(String provisioningEventType, Map<String, List<Entitlement>> entitlementsByProdGroup, Map<String, Map<String, Object>> pgTransTypeMap, Map<String, Map<String, String>> pgServiceMap) {
        System.debug('SBEntitlementDomain: provisionTenant: entitlementsByProdGroup ' + entitlementsByProdGroup);
        System.debug('SBEntitlementDomain: provisionTenant: pgServiceMap ' + pgServiceMap);
        List<SBProvisioningService.ProvisioningEventModel> provisionModels = new List<SBProvisioningService.ProvisioningEventModel>();
        for(String tenantGroup : entitlementsByProdGroup.keySet()) {
            System.debug('SBEntitlementDomain: provisionTenant: tenantGroup ' + tenantGroup);
            List<Entitlement> entList = (List<Entitlement>)entitlementsByProdGroup.get(tenantGroup);
            System.debug('SBEntitlementDomain: provisionTenant: entList ' + entList);
            Map<String, List<Entitlement>> orderToEnt = new Map<String, List<Entitlement>>();
            Map<String, List<Entitlement>> evalReqToEnt = new Map<String, List<Entitlement>>();
            if(entList != null){
                for(Entitlement ent: entList){
                    if(String.isNotBlank(ent.Sales_Order__c)){
                        if(!orderToEnt.containsKey(ent.Sales_Order__c)){
                            orderToEnt.put(ent.Sales_Order__c, new List<Entitlement>());
                        }
                        orderToEnt.get(ent.Sales_Order__c).add(ent);
                    }else if(String.isNotBlank(ent.Eval_Request__c)){
                        if(!evalReqToEnt.containsKey(ent.Eval_Request__c)){
                            evalReqToEnt.put(ent.Eval_Request__c, new List<Entitlement>());
                        }
                        evalReqToEnt.get(ent.Eval_Request__c).add(ent);
                    }
                }
            }
            for(String orderId: orderToEnt.keySet()){
                List<Entitlement> entListLocal = orderToEnt.get(orderId);
                if(entListLocal != null && entListLocal.size() > 0){
                    provisionModels.addAll(provisionTenantForEnts(provisioningEventType, entListLocal, tenantGroup, pgServiceMap));
                }
            }
            for(String evaReqId: evalReqToEnt.keySet()){
                List<Entitlement> entListLocal = evalReqToEnt.get(evaReqId);
                if(entListLocal != null && entListLocal.size() > 0){
                    provisionModels.addAll(provisionTenantForEnts(provisioningEventType, entListLocal, tenantGroup, pgServiceMap));
                }
            }
        }
        return provisionModels;
    }
    
    global static List<SBProvisioningService.ProvisioningEventModel> provisionTenantForEnts(String provisioningEventType, List<Entitlement> entListLocal, String tenantGroup, Map<String, Map<String, String>> pgServiceMap){
        List<SBProvisioningService.ProvisioningEventModel> provisionModels = new List<SBProvisioningService.ProvisioningEventModel>();
        Map<String, String> productServiceMap = (Map<String, String>)pgServiceMap.get(tenantGroup);
        System.debug('SBEntitlementDomain: provisionTenant: productServiceMap ' + productServiceMap);
        String productEntitlementService = productServiceMap.containsKey('entitlementService') && productServiceMap.get('entitlementService') != null 
            ? (String)productServiceMap.get('entitlementService') : '';
        System.debug('SBEntitlementDomain: provisionTenant: productEntitlementService ' + productEntitlementService);
        String productProvisioningService = productServiceMap.containsKey('provisioningService') && productServiceMap.get('provisioningService') != null 
            ? (String)productServiceMap.get('provisioningService') : '';
        System.debug('SBEntitlementDomain: provisionTenant: productProvisioningService ' + productProvisioningService);
        String businessUnit = entListLocal[0].Business_Unit__c;
        String entitlementServiceUrl = '';
        System.debug('SBEntitlementDomain: provisionTenant: productProvisioningService ' + productProvisioningService);
        String activityId = productServiceMap.containsKey('activityId') && productServiceMap.get('activityId') != null 
            ? (String)productServiceMap.get('activityId') : '';
        String xRefId = productServiceMap.containsKey('xRefId') && productServiceMap.get('xRefId') != null 
            ? (String)productServiceMap.get('xRefId') : '';
        Map<Boolean, List<Entitlement>> entsToSend = new Map<Boolean, List<Entitlement>>();
        for(Entitlement ent: entListLocal){
            if(!entsToSend.containsKey(ent.Product__r.TIMS_Fulfillment_Required__c)){
                entsToSend.put(ent.Product__r.TIMS_Fulfillment_Required__c, new List<Entitlement>());
            }
            entsToSend.get(ent.Product__r.TIMS_Fulfillment_Required__c).add(ent);
        }
        for(Boolean isTims: entsToSend.keySet()){
            Map<String, List<Entitlement>> eventTypeToSend = new Map<String, List<Entitlement>>();
            List<Entitlement> ents = entsToSend.get(isTims);
            for(Entitlement ent: ents){
                String localProvType = provisioningEventType+'';
                if(localProvType == SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_CONVERT && ent.Version_Number__c < 2 && 
                  ent.Product__r.Tenant_Group__c == 'TIMS'){
                    localProvType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_NEW;
                }
                if(!eventTypeToSend.containsKey(localProvType)){
                    eventTypeToSend.put(localProvType, new List<Entitlement>());
                }
                eventTypeToSend.get(localProvType).add(ent);
            }
            for(String provEventType: eventTypeToSend.keySet()){
                List<Entitlement> entsToSendFinal = eventTypeToSend.get(provEventType);
                if(entsToSendFinal.size() > 0){
                    SBProvisioningService.ProvisioningEventModel model = new SBProvisioningService.ProvisioningEventModel(tenantGroup, businessUnit, 
                                                                                                                  provEventType,  entsToSendFinal, 
                                                                                                                  productProvisioningService, isTims,
                                                                                                                 activityId, xRefId);
            		provisionModels.add(model);
                }
            }
        }
        return provisionModels;
    }

}
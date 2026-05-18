global without sharing class PRVEntitlementHelper {
    
    global static String PRODUCT_TYPE_PRIMARY = 'Primary';
    global static String PRODUCT_TYPE_ADDON = 'Add-on';
    global static String PRODUCT_TYPE_SUPPORT = 'Support';
    global static Set<String> ALLOWED_PRODUCT_TYPES = new Set<String>{PRODUCT_TYPE_PRIMARY, PRODUCT_TYPE_ADDON, PRODUCT_TYPE_SUPPORT};
    global static String SRIAL_NUM_TEN_GRP_SEPERATOR = ':::::';
    global static List<String> validOrderStatesForProvisioning = new List<String>{
        GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT,
        GlobalConstant.ORDER_STATUS_FULFILLMENT_IN_PROGRESS 
    };
    global static String EXCLUDE_FROM_PROVISIONING = 'Provisioning';   
    global static String PROVISIONING_MODULE = 'PROVISIONING_MODULE';
    
    global static PRVEntitlementModel getEntitlementLicenseByEntId(String entitlementId) {
        Set<String> entIds = new Set<String>{entitlementId};
        String dbQuery = getEntSearchQueryForEntitlementIds(entIds);
        List<Entitlement> entitlementList = Database.query(dbQuery);
        System.debug('PRVEntitlementHelper: Entitlement List: '+entitlementList);
        PRVEntitlementModel finalResp = generateTotalSSEntitlementModel(entitlementList);
        if(finalResp.entitlements != null && finalResp.entitlements.size() > 0){
            finalResp.entitlement = finalResp.entitlements.get(0);
        }
        finalResp.entitlements = null;
        return finalResp;
    }
    global static PRVEntitlementModel getEntitlementLicenseTims(String TimsNumber) {
        Set<String> TimsNum = new Set<String>{TimsNumber};
        String dbQuery = getEntSearchQueryForTimsNumber(TimsNum);
        List<Entitlement> entitlementList = Database.query(dbQuery);
        System.debug('PRVEntitlementHelper: Entitlement List: '+entitlementList);
        PRVEntitlementModel finalResp = generateTotalSSEntitlementModel(entitlementList);
        if(finalResp.entitlements != null && finalResp.entitlements.size() > 0){
            finalResp.entitlement = finalResp.entitlements.get(0);
        }
        finalResp.entitlements = null;
        return finalResp;
    }
    global static PRVEntitlementModel getEntitlementLicense(String serialNumber, Double versionNumber) {
        return getEntitlementLicense(serialNumber, versionNumber, false);
    }

    global static PRVEntitlementModel getEntitlementLicense(String serialNumber, Double versionNumber, Boolean includeAll) {
        List<String> notExcludedFrom = null;
        if(includeAll != true){
           notExcludedFrom = new List<String>{'Provisioning'};
        }

        String dbQuery;
        dbQuery = getEntSearchQueryBySerialNoAndOrderGrpId(serialNumber, versionNumber, notExcludedFrom);
        List<Entitlement> entitlementList = new List<Entitlement>();
        entitlementList = Database.query(dbQuery);
        System.debug('PRVEntitlementHelper: Entitlement List: '+entitlementList);
        
        if (entitlementList.isEmpty()) {
            dbQuery = getEntSearchQueryBySerialNoAndOrderGrpId(serialNumber, -1, notExcludedFrom);
            entitlementList = Database.query(dbQuery);
            
            if(!entitlementList.isEmpty()){
                for(Entitlement ent: entitlementList){
                    ent.Version_Number__c = versionNumber;
                }
            }   
        }
        return generateTotalSSEntitlementModel(entitlementList);
    }
    
    global static PRVEntitlementModel updateEntitlementLicense(String serialNumber, Double versionNumber, PRVEntitlementModel entModel) {
        
        PRVEntitlementModel errorResponse = new PRVEntitlementModel();
        errorResponse.errors = new List<PRVEntitlementModel.EntitlementErrors>();
        
        try{
            if(versionNumber != null && versionNumber < 0 && String.isNotBlank(serialNumber)){
                List<AggregateResult> aggEnts = [SELECT MAX(Version_Number__c)versionMax FROM Entitlement WHERE Serial_Number__c =: serialNumber];
                //System.debug('Final Version Number: aggEnts: '+aggEnts);
                if(aggEnts.size() > 0){
                    try{
                        //System.debug('Final Version Number: aggEnts versionMax: '+aggEnts[0].get('versionMax'));
                        versionNumber = Double.valueOf(aggEnts[0].get('versionMax'));
                    }catch(Exception e){
                        
                    }
                }
            }
        }catch(Exception e){
            
        }
        String productConfig = null;
        if (String.isNotBlank(entModel.region)) {
            PRVEntitlementModel.SSEntitlementProductConfiguration prodConfig = new PRVEntitlementModel.SSEntitlementProductConfiguration();
            prodConfig.region = entModel.region;
            productConfig = JSON.serialize(prodConfig);
        }
        Set <String> entIds = new Set<String>();
        Map<String, PRVEntitlementModel.SSEntitlement> entModelMap = new Map<String, PRVEntitlementModel.SSEntitlement>();
        if (entModel.entitlements != null && entModel.entitlements.size() > 0) {
            for(PRVEntitlementModel.SSEntitlement entLocal: entModel.entitlements){
                entIds.add(entLocal.entitlementId);
                entModelMap.put(entLocal.entitlementId, entLocal);
            }
        }
        
        
        if(entIds.size() > 0){
            String dbQuery = getEntSearchQueryForEntIdsSerNumVerNum(entIds, serialNumber, versionNumber);
            List<Entitlement> entitlementList = Database.query(dbQuery);
            Set<String> evalReqIds = new Set<String>();
            List<Entitlement> updateEntitlements = new List<Entitlement>();
            Set<String> orderIds = new Set<String>();
            Set<String> orderStatusUpdates = new Set<String>();
            System.debug('entModelMap: '+entModelMap);
            Set<String> entitlementIds = new Set<String>();
            
            
            for (Entitlement ent : entitlementList) {
                if (entModelMap.containsKey(ent.Id)) {
                    PRVEntitlementModel.SSEntitlement entModelLocal = entModelMap.get(ent.Id);
                    Boolean updateEnt = false;
                    if (String.isBlank(ent.Product_Config__c) && String.isNotBlank(productConfig)) {
                        ent.Product_Config__c = productConfig;
                        updateEnt = true;
                    }
                    if (String.isNotBlank(entModelLocal.instanceUrl)) {
                        ent.Instance_URL__c = entModelLocal.instanceUrl;
                        updateEnt = true;
                    }else if (String.isNotBlank(entModel.instanceUrl)) {
                        ent.Instance_URL__c = entModel.instanceUrl;
                        updateEnt = true;
                    }
                    
                    if (entModelLocal.licenseConfig != null) {
                        try{
                            ent.License_Config__c = JSON.serialize(entModelLocal.licenseConfig);
                            updateEnt = true;
                        }catch(Exception e){}
                    }
                    if (String.isNotBlank(entModelLocal.timsLicenseNumber)) {
                        ent.TIMS_License_Number__c = entModelLocal.timsLicenseNumber;
                        updateEnt = true;
                    }
                    if (String.isNotBlank(entModel.provisioningStatus)) {
                        System.debug('entModel.provisioningStatus: '+entModel.provisioningStatus);
                        ent.Fulfillment_Status__c = entModel.provisioningStatus;
                        updateEnt = true;
                    }else if (String.isNotBlank(entModelLocal.provisioningStatus)) {
                        System.debug('entModelLocal.provisioningStatus: '+entModelLocal.provisioningStatus);
                        ent.Fulfillment_Status__c = entModelLocal.provisioningStatus;
                        updateEnt = true;
                    }
                    if (String.isNotBlank(entModel.errorType)) {
                        ent.Fulfillment_Error__c = entModel.errorType;
                        updateEnt = true;
                    }
                    System.debug('entModel.processedDate: '+entModel.processedDate);
                    if(ent.Fulfillment_Status__c == SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE && 
                       ent.Activation_Date__c == null){
                           if(String.isBlank(ent.Sales_Order__r.Status) || 
                              validOrderStatesForProvisioning.contains(ent.Sales_Order__r.Status)){
                                  if (entModel.processedDate != null) {
                                      ent.Activation_Date__c = entModel.processedDate;
                                      System.debug('ent.Activation_Date__c: '+ent.Activation_Date__c);
                                      updateEnt = true;
                                  }else if(ent.Activation_Date__c == null){
                                      ent.Activation_Date__c = Date.today();
                                      updateEnt = true;
                                  }
                              }else{
                                  ent.Activation_Date__c = ent.StartDate;
                                  updateEnt = true;
                              }
                       }
                    if (String.isNotBlank(entModel.responseMessage)) {
                        //Create new field Provisioning_Response_Message__c on Entitlement (not mentioned in Ent Model Confluence page)
                        ent.Provisioning_Response_Message__c = entModel.responseMessage;
                        updateEnt = true;
                    }
                    if (String.isNotBlank(entModel.tenantId)) {
                       if(ent.Tenant_ID__c != entModel.tenantId){
                        ent.Tenant_ID__c = entModel.tenantId;
                        updateEnt = true;
                       }
                    }
                    if (updateEnt) {
                        if(String.isNotBlank(ent.Eval_Request__c)){
                            evalReqIds.add(ent.Eval_Request__c);
                        }
                        //updateEntitlements.add(ent);
                        System.debug('ent.Fulfillment_Status__c: '+ent.Fulfillment_Status__c);
                        update ent;
                        System.debug('ent.Fulfillment_Status__c: '+ent.Fulfillment_Status__c);
                        if(String.isNotBlank(ent.Sales_Order__c)){
                            orderIds.add(ent.Sales_Order__c);
                        }
                        entitlementIds.add(ent.Id);
                        if(ent.Sales_Order__c!=null && 
                           ent.Sales_Order__r.Status == GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT){
                               orderStatusUpdates.add(ent.Sales_Order__c);
                           }
                    }
                }
            }
            
            System.debug('updateEntitlements: '+entitlementIds);
            if (!updateEntitlements.isEmpty()) {
                update updateEntitlements;
            }
            System.debug('orderStatusUpdates: '+orderStatusUpdates.size());
            if(orderStatusUpdates.size() > 0 ){
                List<Order> ordersStatusUpdateList = new List<Order>();
                for(String orderId: orderStatusUpdates){
                    ordersStatusUpdateList.add(new Order(
                        Id = orderId,
                        Status = GlobalConstant.ORDER_STATUS_FULFILLMENT_IN_PROGRESS
                    ));
                }
                if(ordersStatusUpdateList.size() > 0 ){
                    update ordersStatusUpdateList;
                }
            }
            
            if(entitlementIds.size() > 0){
                System.debug('PRVEntitlementHelper: coTermAndTrueUpEntitlements');
                String trueupEnabled = SBSettingsHelper.fetchSBConstantValue(PROVISIONING_MODULE, 'IS_TRUEUP_ENABLED_YES_OR_NO');
                System.debug('PRVEntitlementHelper: coTermAndTrueUpEntitlements: trueupEnabled: '+trueupEnabled);
                if(String.isBlank(trueupEnabled) || !(trueupEnabled.equalsIgnoreCase('no')) || Test.isRunningTest()){
                    coTermAndTrueUpEntitlements(entitlementIds);
                }
            }
            
            if(orderIds.size() > 0){
                System.debug('PRVEntitlementHelper: sendTIMSProvisioningEvent');
                sendTIMSProvisioningEvent(orderIds);
            }
            Set<String> allFulfilledOrderIds = new Set<String>();
            if(orderIds.size() > 0){
                System.debug('PRVEntitlementHelper: sendTrueUpEvents');
                allFulfilledOrderIds = sendTrueUpEvents(orderIds, evalReqIds);
                System.debug('PRVEntitlementHelper: sendTrueUpEvents: allFulfilledOrderIds: '+allFulfilledOrderIds);
            }
            
            if(entitlementIds.size() > 0){
                System.debug('PRVEntitlementHelper: sendWelcomeEmailEventIfNeeded');
                sendWelcomeEmailEventIfNeeded(allFulfilledOrderIds);
            }
            
            if(evalReqIds.size() > 0){
                System.debug('PRVEntitlementHelper: checkAndActivateEvalRequest');
                checkAndActivateEvalRequest(evalReqIds);
            }
            
            if(orderIds.size() > 0){
                System.debug('PRVEntitlementHelper: checkAndActivateOrder');
                checkAndActivateOrder(orderIds);
            }
            
            String dbQueryFinal;
            dbQueryFinal = getEntSearchQueryForEntIdsSerNumVerNum(entIds, serialNumber, versionNumber);
            List<Entitlement> updateEntitlementList = new List<Entitlement>();
            updateEntitlementList  = Database.query(dbQueryFinal);
            if(updateEntitlementList.isEmpty()){
                dbQueryFinal = getEntSearchQueryForEntIdsSerNumVerNum(entIds, serialNumber, null);
                updateEntitlementList = Database.query(dbQueryFinal);
                for(Entitlement ent: updateEntitlementList){
                ent.Version_Number__c = versionNumber;
                }
            }
            return generateTotalSSEntitlementModel(updateEntitlementList);
        }else{
            errorResponse.status = false;
            errorResponse.message = 'No Entitlements Found';
            errorResponse.entitlements = new List<PRVEntitlementModel.SSEntitlement>();
            return errorResponse;
        }
    }
    
        
    global static PRVEntitlementModel generateTotalSSEntitlementModel(List<Entitlement> entitlementList){
        PRVEntitlementModel entitlementModel = new PRVEntitlementModel();
        
        List<PRVEntitlementModel.SSEntitlement> entitlements = new List<PRVEntitlementModel.SSEntitlement>();
        
        List<PRVEntitlementModel.SSEntitlement> mainEntitlements = new List<PRVEntitlementModel.SSEntitlement>();
        
        Map<String, List<PRVEntitlementModel.SSEntitlement>> otherEntitlements = new Map<String, List<PRVEntitlementModel.SSEntitlement>>();
        otherEntitlements.put(PRODUCT_TYPE_ADDON, new List<PRVEntitlementModel.SSEntitlement>());
        otherEntitlements.put(PRODUCT_TYPE_SUPPORT, new List<PRVEntitlementModel.SSEntitlement>());
        
        Map<String, List<PRVEntitlementModel.SSEntitlement>> relatedEntitlements = new Map<String, List<PRVEntitlementModel.SSEntitlement>>();
        
        Set<String> entIds = new Set<String>();
        Set<String> evalReqs = new Set<String>();
        
        if (entitlementList != null && entitlementList.size() > 0) {
            for (Entitlement entitlementObj : entitlementList) {
                entIds.add(entitlementObj.Id);
                System.debug('entitlementObj.Entitlement_Type__c ' + entitlementObj.Entitlement_Type__c + ' entitlementList.size() '+ entitlementList.size());
                //Sending flat entitlement structure
                //if (String.isBlank(entitlementObj.Entitlement_Type__c) || entitlementObj.Entitlement_Type__c == PRODUCT_TYPE_PRIMARY) {
                entitlementModel = generateCoreSSEntitlementModel(entitlementObj);
                PRVEntitlementModel.SSEntitlement mainEntitlement = getEntitlementModel(entitlementObj);
                mainEntitlements.add(mainEntitlement);
                if(String.isNotBlank(entitlementObj.Eval_Request__c)){
                    evalReqs.add(entitlementObj.Eval_Request__c);
                }
                /*} else {
String key = entitlementObj.Version_Number__c + '~' + entitlementObj.Entitlement_Type__c;
if (!otherEntitlements.containsKey(key)) {
otherEntitlements.put(key, new List<PRVEntitlementModel.SSEntitlement>());
}
otherEntitlements.get(key).add(getEntitlementModel(entitlementObj));
}*/
                
            }
            if(mainEntitlements.size() <= 0){
                entitlementModel = generateCoreSSEntitlementModel(entitlementList.get(0));
                mainEntitlements.add(getEntitlementModel(entitlementList.get(0)));
            }
        }
        
        Map<String, Integer> evalReqToExtns = new Map<String, Integer>();
        if(evalReqs.size() > 0){
            List<Eval_Extn_Request__c> extns = [SELECT Id, Eval_Request__c FROM Eval_Extn_Request__c WHERE Eval_Request__c IN :evalReqs];
            for(Eval_Extn_Request__c extn: extns){
                if(!evalReqToExtns.containsKey(extn.Eval_Request__c)){
                    evalReqToExtns.put(extn.Eval_Request__c, 0);
                }
                evalReqToExtns.put(extn.Eval_Request__c, evalReqToExtns.get(extn.Eval_Request__c) + 1);
            }
            
        }
        
        //Sending flat entitlement structure
        /*String dbQuery = getEntSearchQueryForRelatedEntitlements(entIds);
System.debug('PRVEntitlementHelper.generateSSEntitlementModel getEntSearchQueryForRelatedEntitlements dbQuery ' + dbQuery);
List<Entitlement> relatedEnts = Database.query(dbQuery);
for(Entitlement entitlementObj: relatedEnts){
if (null != entitlementObj.Related_Entitlement__c) {
PRVEntitlementModel.SSEntitlement relatedEnt = getEntitlementModel(entitlementObj);
if(!relatedEntitlements.containsKey(entitlementObj.Related_Entitlement__c)){
relatedEntitlements.put(entitlementObj.Related_Entitlement__c, new List<PRVEntitlementModel.SSEntitlement>());
}
relatedEntitlements.get(entitlementObj.Related_Entitlement__c).add(relatedEnt);
}
}*/
        
        for (PRVEntitlementModel.SSEntitlement mainEntitlement : mainEntitlements) {
            if(String.isNotBlank(mainEntitlement.evalRequestId) && evalReqToExtns.containsKey(mainEntitlement.evalRequestId)){
                mainEntitlement.noOfEvalExtensionsDone = evalReqToExtns.get(mainEntitlement.evalRequestId);
            }
            String addOnKey = mainEntitlement.versionNumber + '~' + PRODUCT_TYPE_ADDON;
            if (otherEntitlements.containsKey(addOnKey)) {
                mainEntitlement.addOnEntitlements = otherEntitlements.get(addOnKey);
            }
            String supportKey = mainEntitlement.versionNumber + '~' + PRODUCT_TYPE_SUPPORT;
            if (otherEntitlements.containsKey(supportKey)) {
                mainEntitlement.supportEntitlements = otherEntitlements.get(supportKey);
            }
            mainEntitlement.relatedEntitlements = relatedEntitlements.get(mainEntitlement.entitlementId);
            entitlements.add(mainEntitlement);
        }
        
        entitlementModel.entitlements = entitlements;
        
        return entitlementModel;
    }
    
    global static PRVEntitlementModel generateCoreSSEntitlementModel(Entitlement ent) {
        PRVEntitlementModel model = new PRVEntitlementModel();
        //model.eventType = ent.Event_Type__c;
        model.tenantId = ent.Tenant_ID__c;
        model.serialNumber = ent.Serial_Number__c;
        model.businessUnit = ent.Business_Unit__c;
        model.productGroup = ent.Product__r.Product_Group__c;
        SSAccountModel salesAccount = new SSAccountModel();
        salesAccount.accountId = ent.AccountId;
        salesAccount.accountName = ent.Account.Name;
        salesAccount.accountSiebelRowId = ent.Account.Siebel_Row_Id__c;
        salesAccount.country = ent.Account.Country__r.Name;
        salesAccount.region = ent.Account.Global_Geographic_Region__c;
        
        model.salesAccount = salesAccount;
        
        model.entitlementGroupId = ent.Entitlement_Group_Id__c;
        //model.versionNumber = ent.Version_Number__c;
        model.opportunityId = ent.Opportunity__c;
        model.supportType = ent.Support_Type__c;
        
        return model;
    }
    
    
    global static PRVEntitlementModel.SSEntitlement getEntitlementModel(Entitlement ent) {
        PRVEntitlementModel.SSEntitlement sbEnt = new PRVEntitlementModel.SSEntitlement();
        sbEnt.entitlementId = ent.Id;
        sbEnt.entitlementName = ent.Name;
        sbEnt.isTrial = ent.Is_Trial__c;
        sbEnt.status = ent.Status;
        sbEnt.sku = ent.Product__r.ProductCode;
        sbEnt.productType = ent.Product_Type__c;
        sbEnt.typeOfSKU = ent.Product__r.Product_Type2__c;
        if(ent.Product__r.SBQQ__HasConsumptionSchedule__c){
            sbEnt.typeOfSKU = 'USAGE';            
        }else if(ent.Product__r.SBQQ__SubscriptionType__c == 'Renewable'){
            sbEnt.typeOfSKU = 'SUBSCRIPTION';    
        }
        sbEnt.productName = ent.Product__r.Name;
        sbEnt.productId = ent.Product__c;
        sbEnt.startDate = SSUtil.getYYYYMMDDFromdate(ent.StartDate);
        sbEnt.endDate = SSUtil.getYYYYMMDDFromdate(ent.EndDate);
        sbEnt.sourcePlatform = ent.Transaction_Source__c;
        sbEnt.licenseType = ent.License_Type__c;
        sbEnt.passThruConfig = ent.Passthru_Config__c;
        sbEnt.zuoraAccountId = ent.Legacy_Zuora_Account_ID__c;
        sbEnt.zuoraInitialSubscriptionId = ent.Legacy_Zuora_Initial_Subscription_ID__c;
        sbEnt.zuoraSubscriptionName = ent.Legacy_Zuora_Subscription_Name__c;
        sbEnt.legacySiebelAssetNumber = ent.Legacy_Siebel_Asset_Number__c;
        sbEnt.timsFulfillmentRequired = ent.Product__r.TIMS_Fulfillment_Required__c;
        sbEnt.siebelAssetProduct = ent.Product__r.Siebel_Asset_Product__c;
        sbEnt.siebelRowId = ent.Product__r.Siebel_Row_Id__c;
        sbEnt.chargeType = ent.Product__r.SBQQ__ChargeType__c;
        if(String.isNotBlank(sbEnt.chargeType) && sbEnt.chargeType.equalsIgnoreCase('onetime')){
            sbEnt.chargeType = SBEntitlementConstants.ENTITLEMENT_SUBSCRIPTION_TYPE_ONETIME;
        }
        if(String.isNotBlank(ent.License_Config__c)){
            try{
                sbEnt.licenseConfig = (Map<String, String>)JSON.deserialize(ent.License_Config__c, Map<String, String>.class);
            }catch(Exception e){}
        }
        
        sbEnt.responseRecord = '';
        sbEnt.entitlementGroupId = ent.Entitlement_Group_Id__c;
        sbEnt.tenantId = ent.Tenant_ID__c;
        sbEnt.serialNumber = ent.Serial_Number__c;
        sbEnt.timsLicenseNumber = ent.TIMS_License_Number__c;
        sbEnt.businessUnit = ent.Business_Unit__c;
        sbEnt.entitlementUrl = SSUtil.getSObjectUrl(ent.Id);
        sbEnt.responseRecordUrl = '';   
        sbEnt.versionNumber = ent.Version_Number__c;
        
        
        sbEnt.evalRequest = ent.Eval_Request__r.Name;
        sbEnt.evalRequestId = ent.Eval_Request__c;
        sbEnt.evalRequestUrl = SSUtil.getSObjectUrl(ent.Eval_Request__c);
        
        if(ent.Product__r.Max_Eval_Extension_Count__c != null && ent.Product__r.Max_Eval_Extension_Count__c > 0 
           && String.isNotBlank(ent.Eval_Request__c)){
               sbEnt.maxNoOfEvalExtensionsAllowed = Integer.valueOf(ent.Product__r.Max_Eval_Extension_Count__c);
           }
        
        sbEnt.quantity = ent.Quantity__c;
        sbEnt.isMigrated = ent.Is_Migrated__c;
        sbEnt.activationDate = ent.Activation_Date__c;
        sbEnt.contractAction = ent.Contract_Action__c;
        sbEnt.eventType = ent.Event_Type__c;
        sbEnt.transactionSource = ent.Transaction_Source__c;
        sbEnt.opportunity = ent.Opportunity__r.Name;
        sbEnt.opportunityUrl = SSUtil.getSObjectUrl(ent.Opportunity__c);
        sbEnt.salesOrder = ent.Sales_Order__r.Name;
        sbEnt.salesOrderUrl = SSUtil.getSObjectUrl(ent.Sales_Order__c);
        sbEnt.salesOrderItem = ent.Sales_Order_Item__r.Feature_Name__c;
        sbEnt.salesOrderItemUrl = SSUtil.getSObjectUrl(ent.Sales_Order_Item__c);
        if(String.isNotBlank(ent.Subscription__c)){
            List<Entitlement> actEntsForSub = [SELECT Id FROM Entitlement WHERE Subscription__c = :ent.Subscription__c AND 
                                               Version_Number__c < :ent.Version_Number__c AND Quantity__c != :ent.Quantity__c];
            if(actEntsForSub.size() <= 0){
                sbEnt.subscription = ent.Subscription__r.Name;
                sbEnt.subscriptionUrl = SSUtil.getSObjectUrl(ent.Subscription__c);
                sbEnt.subscriptionId = ent.Subscription__c;
            }
        }
        sbEnt.asset = ent.Asset.Name;
        sbEnt.assetUrl = SSUtil.getSObjectUrl(ent.AssetId);
        sbEnt.quoteType = ent.Quote_Type__c;
        sbEnt.quote = ent.Quote__r.Name;
        sbEnt.quoteUrl = SSUtil.getSObjectUrl(ent.Quote__c);
        sbEnt.quoteLine = ent.Quote_Line__r.Name;
        sbEnt.quoteLineUrl = SSUtil.getSObjectUrl(ent.Quote_Line__c);
        sbEnt.provisioningStatus = ent.Fulfillment_Status__c ;
        sbEnt.instanceUrl = ent.Instance_URL__c;
        sbEnt.fulfillmentError = ent.Fulfillment_Error__c;
        sbEnt.supportType = ent.Support_Type__c;
        sbEnt.supportLevel = ent.Support_Level__c;
        sbEnt.isAutoRegistration = ent.Product__r.Is_Auto_Registration__c;
        sbEnt.productDescription = ent.Product__r.Description;
        sbEnt.contacts = new List<SSContactModel>();
        
        if(ent.Quote__c != null && ent.Quote__r.Bill_To_Contact__c != null){
            SSContactModel contact = new SSContactModel(ent.Quote__r.Bill_To_Contact__r);
            contact.contactType = 'Billing';
            if(String.isBlank(contact.contactRole)){
                contact.contactRole = 'Bill To Contact';
            }
            sbEnt.contacts.add(contact);
        }
        if(ent.Sales_Order__c != null && ent.Sales_Order__r.End_User_Contact__c != null){
            SSContactModel contact = new SSContactModel(ent.Sales_Order__r.End_User_Contact__r);
            contact.contactType = 'EndUser';
            if(ent.Sales_Order__r.Type__c == GlobalConstant.ORDER_TYPE_SAAS || 
               ent.Sales_Order__r.Type__c == GlobalConstant.ORDER_TYPE_SHO || ent.Sales_Order__r.Type__c == GlobalConstant.ORDER_TYPE_HYBRID){
                   contact.contactRole = 'Provisioning Admin Contact';
               }else{
                   contact.contactRole = 'End Customer Contact';
               }
            sbEnt.contacts.add(contact);
        }else if(ent.Quote__c != null && ent.Quote__r.End_User_Contact__c != null){
            SSContactModel contact = new SSContactModel(ent.Quote__r.End_User_Contact__r);
            contact.contactType = 'EndUser';
            if(ent.Quote__r.SBQQ__Type__c == GlobalConstant.ORDER_TYPE_SAAS || 
               ent.Quote__r.SBQQ__Type__c == GlobalConstant.ORDER_TYPE_SHO || ent.Quote__r.SBQQ__Type__c == GlobalConstant.ORDER_TYPE_HYBRID){
                   contact.contactRole = 'Provisioning Admin Contact';
               }else{
                   contact.contactRole = 'End Customer Contact';
               }
            sbEnt.contacts.add(contact);
        }else if (ent.Eval_Request__c != null && ent.Eval_Request__r.Ship_To_Contact__c != null) {
            SSContactModel contact = new SSContactModel(ent.Eval_Request__r.Ship_To_Contact__r);
            contact.contactType = 'EndUser';
            contact.contactRole = 'End Customer Contact';
            sbEnt.contacts.add(contact);
        }
        
        if(ent.Quote__c != null && ent.Quote__r.SBQQ__PrimaryContact__c != null){
            SSContactModel contact = new SSContactModel(ent.Quote__r.SBQQ__PrimaryContact__r);
            contact.contactType = 'Primary';
            contact.contactRole = 'Primary Contact';
            sbEnt.contacts.add(contact);
        }
        if(ent.Quote__c != null && ent.Quote__r.Ship_To_Contact__c != null){
            SSContactModel contact = new SSContactModel(ent.Quote__r.Ship_To_Contact__r);
            contact.contactType = 'Shipping';
            contact.contactRole = 'Ship To Contact';
            sbEnt.contacts.add(contact);
        }else if (ent.Eval_Request__c != null && ent.Eval_Request__r.Ship_To_Contact__c != null) {
            SSContactModel contact = new SSContactModel(ent.Eval_Request__r.Ship_To_Contact__r);
            contact.contactType = 'Shipping';
            contact.contactRole = 'Ship To Contact';
            sbEnt.contacts.add(contact);
        }
        if(ent.Quote__r.SBQQ__Opportunity2__r.Owner.Email != null){
            SSContactModel contact = new SSContactModel();
            contact.contactRole = 'Opportunity Owner';
            contact.contactType = 'Internal';
            contact.email = ent.Quote__r.SBQQ__Opportunity2__r.Owner.Email;
            contact.firstName = ent.Quote__r.SBQQ__Opportunity2__r.Owner.FirstName;
            contact.lastName = ent.Quote__r.SBQQ__Opportunity2__r.Owner.LastName;
            sbEnt.contacts.add(contact);
        }
        if(ent.Quote__r.SBQQ__SalesRep__r.Email != null){
            SSContactModel contact = new SSContactModel();
            contact.contactRole = 'Sales Rep';
            contact.contactType = 'Internal';
            contact.email = ent.Quote__r.SBQQ__SalesRep__r.Email;
            contact.firstName = ent.Quote__r.SBQQ__SalesRep__r.FirstName;
            contact.lastName = ent.Quote__r.SBQQ__SalesRep__r.LastName;
            sbEnt.contacts.add(contact);
            
            SSContactModel salesRepMngr = new SSContactModel();
            salesRepMngr.contactRole = 'Sales Rep Manager';
            salesRepMngr.contactType = 'Internal';
            salesRepMngr.email = ent.Quote__r.SBQQ__SalesRep__r.Manager.Email;
            salesRepMngr.firstName = ent.Quote__r.SBQQ__SalesRep__r.Manager.FirstName;
            salesRepMngr.lastName = ent.Quote__r.SBQQ__SalesRep__r.Manager.LastName;
            sbEnt.contacts.add(salesRepMngr);
        }
        
        List<PRVEntitlementModel.SSEntitlementProductLicenseFeatures> licenseFeatures = new List<PRVEntitlementModel.SSEntitlementProductLicenseFeatures>();
        try {
            PRVEntitlementModel.SSEntitlementProductLicenseFeatures licenseFeature = new PRVEntitlementModel.SSEntitlementProductLicenseFeatures();
            licenseFeature.quantity = Integer.valueOf(ent.Quantity__c);
            licenseFeature.unitOfMeasure = ent.Unit_of_Measure__c;
            licenseFeatures.add(licenseFeature);
        } catch (Exception e) {
        }
        sbEnt.licenseFeatures = licenseFeatures;
        
        sbEnt.productConfiguration = ent.Product_Config__c;
        
        return sbEnt;
    }
    
    global static String getFieldsForEntitlementQuery(){
        return 'Id, Name, Product_Type__c, Entitlement_Group_Id__c, Serial_Number__c, Entitlement_Type__c,' +
            'Status, Fulfillment_Error__c, Passthru_Config__c, Legacy_Zuora_Account_ID__c, Product__r.Is_Auto_Registration__c,' +
            'Legacy_Zuora_Initial_Subscription_ID__c, Legacy_Zuora_Subscription_Name__c, Legacy_Siebel_Asset_Number__c, Product__r.Tenant_Group__c,' +
            'Instance_URL__c, Event_Type__c, Business_Unit__c, Product__r.Product_Group__c,Product__r.TIMS_Fulfillment_Required__c,' +
            'Version_Number__c, Opportunity__c, Support_Type__c, AccountId, Account.Name, Account.Siebel_Row_Id__c,Account.Country__r.Name,Account.Global_Geographic_Region__c, Provisioning_Response_Message__c, ' +
            'Quantity__c, Unit_of_Measure__c , TIMS_License_Number__c, Product__r.Description, '+
            'Is_Trial__c, Product__r.StockKeepingUnit, Product__r.Name, Product__c, StartDate, EndDate,' +
            'Transaction_Source__c, License_Type__c, License_Config__c, Product_Config__c,' +
            'Related_Entitlement__c, Product__r.ProductCode, Product__r.Business_Unit__c,'+
            'Eval_Request__c, Eval_Request__r.Ship_To_Contact__c, Eval_Request__r.Ship_To_Contact__r.Id, '+
            'Eval_Request__r.Ship_To_Contact__r.Email, Eval_Request__r.Ship_To_Contact__r.FirstName,'+
            'Eval_Request__r.Ship_To_Contact__r.LastName, Eval_Request__r.Ship_To_Contact__r.Phone,'+
            'Eval_Request__r.Ship_To_Contact__r.Email_Opt_in__c, Eval_Request__r.Ship_To_Contact__r.Role__c,'+
            'Eval_Request__r.Ship_To_Contact__r.Culture__c, '+
            'Eval_Request__r.Name,'+
            'Is_Migrated__c, Activation_Date__c, Contract_Action__c, Fulfillment_Status__c ,'+
            'Opportunity__r.Name, Sales_Order__r.Name, Sales_Order__c, Sales_Order_Item__r.Feature_Name__c, Sales_Order_Item__c,Sales_Order__r.Status,'+
            'Subscription__r.Name, Subscription__c, Asset.Name, AssetId, Quote_Type__c,'+
            'Quote__r.Name, Quote__r.Bill_To_Contact__c, Quote__c, Quote_Line__r.Name, Quote_Line__c, Support_Level__c, Eval_Request__r.Ship_To_Contact__r.Job_Title__c,'+
            'Quote__r.Bill_To_Contact__r.Id, Quote__r.Bill_To_Contact__r.Job_Title__c, '+
            'Quote__r.Bill_To_Contact__r.Email, Quote__r.Bill_To_Contact__r.FirstName,'+
            'Quote__r.Bill_To_Contact__r.LastName, Quote__r.Bill_To_Contact__r.Phone,'+
            'Quote__r.Bill_To_Contact__r.Email_Opt_in__c, Quote__r.Bill_To_Contact__r.Role__c,'+
            'Quote__r.Bill_To_Contact__r.Culture__c, Quote__r.SBQQ__Type__c, Sales_Order__r.Type__c,'+
            'Quote__r.End_User_Contact__c, Quote__r.SBQQ__PrimaryContact__c, Quote__r.Ship_To_Contact__c,'+
            'Quote__r.End_User_Contact__r.Id, Quote__r.End_User_Contact__r.Job_Title__c, '+
            'Quote__r.End_User_Contact__r.Email, Quote__r.End_User_Contact__r.FirstName,'+
            'Quote__r.End_User_Contact__r.LastName, Quote__r.End_User_Contact__r.Phone,'+
            'Quote__r.End_User_Contact__r.Email_Opt_in__c, Quote__r.End_User_Contact__r.Role__c,'+
            'Quote__r.End_User_Contact__r.Culture__c,'+
            'Sales_Order__r.End_User_Contact__r.Id, Sales_Order__r.End_User_Contact__r.Job_Title__c, '+
            'Sales_Order__r.End_User_Contact__r.Email, Sales_Order__r.End_User_Contact__r.FirstName,'+
            'Sales_Order__r.End_User_Contact__r.LastName, Sales_Order__r.End_User_Contact__r.Phone,'+
            'Sales_Order__r.End_User_Contact__r.Email_Opt_in__c, Sales_Order__r.End_User_Contact__r.Role__c,'+
            'Sales_Order__r.End_User_Contact__r.Culture__c, Sales_Order__r.End_User_Contact__c,'+
            'Quote__r.SBQQ__PrimaryContact__r.Id, Quote__r.SBQQ__PrimaryContact__r.Job_Title__c, '+
            'Quote__r.SBQQ__PrimaryContact__r.Email, Quote__r.SBQQ__PrimaryContact__r.FirstName,'+
            'Quote__r.SBQQ__PrimaryContact__r.LastName, Quote__r.SBQQ__PrimaryContact__r.Phone,'+
            'Quote__r.SBQQ__PrimaryContact__r.Email_Opt_in__c, Quote__r.SBQQ__PrimaryContact__r.Role__c,'+
            'Quote__r.SBQQ__PrimaryContact__r.Culture__c,'+
            'Quote__r.Ship_To_Contact__r.Id, Quote__r.Ship_To_Contact__r.Job_Title__c, '+
            'Quote__r.Ship_To_Contact__r.Email, Quote__r.Ship_To_Contact__r.FirstName,'+
            'Quote__r.Ship_To_Contact__r.LastName, Quote__r.Ship_To_Contact__r.Phone,'+
            'Quote__r.Ship_To_Contact__r.Email_Opt_in__c, Quote__r.Ship_To_Contact__r.Role__c,'+
            'Quote__r.Ship_To_Contact__r.Culture__c,'+
            'Quote__r.SBQQ__Opportunity2__r.Owner.FirstName, Quote__r.SBQQ__Opportunity2__r.Owner.LastName,'+
            'Quote__r.SBQQ__Opportunity2__r.Owner.Email, Quote__r.SBQQ__SalesRep__r.Email, Product__r.Max_Eval_Extension_Count__c, '+
            'Quote__r.SBQQ__SalesRep__r.FirstName, Quote__r.SBQQ__SalesRep__r.LastName, Quote__r.Bill_To_Contact__r.Siebel_Row_Id__c, '+
            'Sales_Order__r.End_User_Contact__r.Siebel_Row_Id__c, Quote__r.End_User_Contact__r.Siebel_Row_Id__c, '+
            'Quote__r.SBQQ__PrimaryContact__r.Siebel_Row_Id__c, Quote__r.Ship_To_Contact__r.Siebel_Row_Id__c, '+
            'Eval_Request__r.Ship_To_Contact__r.Siebel_Row_Id__c, Product__r.Siebel_Asset_Product__c, Product__r.Siebel_Row_Id__c, Product__r.Exclude_From__c, '+
            'Product__r.Product_Type2__c, Product__r.SBQQ__HasConsumptionSchedule__c, Product__r.SBQQ__SubscriptionType__c, Product__r.SBQQ__ChargeType__c, '+
            'Product__r.Entitlement_Service__c, Product__r.Provisioning_Service__c, Product__r.Entitlement_Product_Code__c, Tenant_Id__c, '+
            'Quote__r.SBQQ__SalesRep__r.Manager.FirstName,Quote__r.SBQQ__SalesRep__r.Manager.Email,Quote__r.SBQQ__SalesRep__r.Manager.LastName, ' +
            'CC_Subscription__r.Name, CC_Subscription__c';
        
    }
    
    global static String getEntSearchQueryBySerialNoAndOrderGrpId(String serialNumber, Double versionNumber, List<String> notExcludedFrom) {
        
        String sQuery = 'SELECT ' + getFieldsForEntitlementQuery() + ' FROM Entitlement WHERE  (Serial_Number__c = \''+serialNumber+'\' OR Tenant_ID__c = \''+serialNumber+'\')';
        Double finalVersionNumber = versionNumber;
        if(null != versionNumber && versionNumber <= 0){
            List<AggregateResult> aggEnts = [SELECT MAX(Version_Number__c)versionMax FROM Entitlement WHERE Serial_Number__c =: serialNumber];
            //System.debug('Final Version Number: aggEnts: '+aggEnts);
            if(aggEnts.size() > 0){
                try{
                    //System.debug('Final Version Number: aggEnts versionMax: '+aggEnts[0].get('versionMax'));
                    finalVersionNumber = Double.valueOf(aggEnts[0].get('versionMax'));
                }catch(Exception e){
                    //System.debug('Final Version Number: Ex: '+e.getMessage());
                    finalVersionNumber = null;
                }
            }else{
                finalVersionNumber = null;
            }
        }
        //System.debug('Final Version Number: '+finalVersionNumber);
        if (null != finalVersionNumber) {
            sQuery += ' AND Version_Number__c = '+finalVersionNumber;
        }
        
        if(notExcludedFrom != null && notExcludedFrom.size() > 0){
            List<String> finalValues = new List<String>();
            for(String nef: notExcludedFrom){
                finalValues.add('\''+nef+'\'');
            }
            sQuery += ' AND Product__r.Exclude_From__c excludes ('+String.join(finalValues, ',')+')';
        }
        
        sQuery += ' ORDER BY Product_Type__c desc limit 10000';
        return sQuery;
    }
    
    global static String getEntSearchQueryForEntitlementIds(Set<String> entIds) {
       
       String sQuery = 'SELECT '+getFieldsForEntitlementQuery()+
            ' FROM Entitlement WHERE Id IN :entIds ORDER BY Product_Type__c desc limit 10000';
        return sQuery;
                
    }
    
global static String getEntSearchQueryForTimsNumber(Set<String> TimsNum) {
       
       String sQuery = 'SELECT '+getFieldsForEntitlementQuery()+
            ' FROM Entitlement WHERE TIMS_License_Number__c IN :TimsNum ORDER BY Product_Type__c desc limit 10000';
        return sQuery;
                
    }    
    global static String getEntSearchQueryForEntIdsSerNumVerNum(Set<String> entIds, String serialNumber, Double versionNumber) {
        
        String sQuery = 'SELECT '+getFieldsForEntitlementQuery()+
            ' FROM Entitlement WHERE Id IN :entIds';
        if(serialNumber != null){
            sQuery += ' AND Serial_Number__c = :serialNumber';
        }
        if(versionNumber != null){
            sQuery += ' AND Version_Number__c = :versionNumber';
        }
        sQuery += ' ORDER BY Product_Type__c desc limit 10000';
        return sQuery;
    }
    
    
    global static String getEntSearchQueryForRelatedEntitlements(Set<String> entIds) {
        
        String sQuery = 'SELECT '+getFieldsForEntitlementQuery()+
            ' FROM Entitlement WHERE Related_Entitlement__c IN :entIds ORDER BY Product_Type__c desc limit 10000';
        return sQuery;
    }
    
    
    global static String getEntSearchQueryForSubscriptionIds(Set<String> subscriptionIds) {
        
        String sQuery = 'SELECT '+getFieldsForEntitlementQuery()+
            ' FROM Entitlement WHERE Subscription__c  IN :subscriptionIds';
        return sQuery;
    }
    
    global Static Entitlement createEntitlementForCCSub(String entitlementName,
                                                        SSCCProductModel prodModel,
                                                        Product2 product,
                                                        String evalRequestId,
                                                        String sourcePlatform,
                                                        String accountId,
                                                        String serialNumber,
                                                        String tenantId,
                                                        String entitlementGroupId,
                                                        Double versionNumber,
                                                        String passThruConfig,
                                                       String productConfig,
                                                       String leadId, 
                                                        String leadResponseId, 
                                                        String opptyId){       
                                                            System.Debug('PRVEntitlementHelper: insertEntitlementRequest: entitlementName: '+entitlementName);
                                                            System.Debug('PRVEntitlementHelper: insertEntitlementRequest: evalRequestId: '+evalRequestId);
                                                            System.Debug('PRVEntitlementHelper: insertEntitlementRequest: sourcePlatform: '+sourcePlatform);
                                                            System.Debug('PRVEntitlementHelper: insertEntitlementRequest: accountId: '+accountId);
                                                            System.Debug('PRVEntitlementHelper: insertEntitlementRequest: serialNumber: '+serialNumber);
                                                            System.Debug('PRVEntitlementHelper: insertEntitlementRequest: tenantId: '+tenantId);
                                                            System.Debug('PRVEntitlementHelper: insertEntitlementRequest: entitlementGroupId: '+entitlementGroupId);
                                                            System.Debug('PRVEntitlementHelper: insertEntitlementRequest: versionNumber: '+versionNumber);
                                                            Entitlement entitlement = new Entitlement();  
                                                            entitlement.Name = entitlementName;
                                                            entitlement.Entitlement_Group_Id__c = entitlementGroupId;
        String entitlementType = product.Entitlement_Type__c;
                                                            if(!ALLOWED_PRODUCT_TYPES.contains(entitlementType)){
                                                                entitlementType = PRODUCT_TYPE_PRIMARY;                                                     
                                                            }
                                                            entitlement.Entitlement_Type__c = entitlementType;
        entitlement.Product_Type__c = product.Type__c;
                                                            entitlement.Tenant_ID__c = tenantId;
                                                            entitlement.Serial_Number__c = serialNumber;
        entitlement.Product__c = product.Id;
                                                            entitlement.Is_Trial__c = true;
        entitlement.Eval_Product__c = prodModel.evalProductId;                                                    
        if(prodModel.startDate != null){
            entitlement.StartDate = prodModel.startDate;
                                                            }else{
                                                                entitlement.StartDate = Date.today();
                                                            }
        if(prodModel.endDate != null){
            entitlement.EndDate = prodModel.endDate;
                                                            }else{
                                                                entitlement.EndDate = (Date.today()).addDays(30);
                                                            }
        entitlement.Unit_of_Measure__c = product.QuantityUnitOfMeasure;                                         
        entitlement.Quantity__c = prodModel.quantity;
                                                            entitlement.Event_Type__c = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_NEW;
                                                            entitlement.Product_Config__c = productConfig;
                                                            entitlement.Passthru_Config__c = passThruConfig;
                                                            if(String.isNotBlank(sourcePlatform)){
                                                                entitlement.Transaction_Source__c = sourcePlatform;                                                  
                                                            }
                                                            if(String.isNotBlank(accountId)){
                                                                entitlement.AccountId = accountId;
                                                            }
        entitlement.Business_Unit__c = product.Business_Unit__c;
                                                            if(String.isBlank(entitlement.Business_Unit__c)){
            entitlement.Business_Unit__c = product.Product_Business_Unit__c;
                                                            }                                                   
                                                            entitlement.Is_Migrated__c = false;
                                                            entitlement.Eval_Request__c = evalRequestId;
                                                            entitlement.Version_Number__c = versionNumber;
                                                            entitlement.License_Type__c = 'Term';
                                                            entitlement.Entitlement_Id__c = SSGuidUtils.getGUID();                                                   
        if(String.isNotBlank(leadId)){
            entitlement.Lead__c = leadId;
                                                            } 
        if(String.isNotBlank(opptyId)){
            entitlement.Opportunity__c = opptyId;
                                                            }                                                     
                                                            insert entitlement;
                                                            return entitlement;
                                                            
                                                        }
    
    global static void checkAndActivateEvalRequest(Set<String> evalReqIds){
        String entQuery = 'SELECT Id, Serial_Number__c, Activation_Date__c, Fulfillment_Status__c, Eval_Request__c,'+
            ' Product__r.Exclude_From__c, EndDate FROM Entitlement WHERE Eval_Request__c IN :evalReqIds AND Product__r.Exclude_From__c excludes (\''+EXCLUDE_FROM_PROVISIONING+'\')';
        List<Entitlement> ents = Database.query(entQuery);
        Map<String, Boolean> evalReqIdToShouldActivate = new Map<String, Boolean>();
        Set<String> serialNumbersToActivate = new Set<String>();
        Map<String, Date> serialNumToActivationDate = new Map<String, Date>();
        Map<String, Date> serialNumToEndDate = new Map<String, Date>();
        Set<String> partialInEval = new Set<String>();
        for(Entitlement ent: ents){
            System.debug('checkAndActivateEvalRequest: entId: '+ent.Id);
            System.debug('checkAndActivateEvalRequest: Fulfillment_Status__c: '+ent.Fulfillment_Status__c);
            if(!evalReqIdToShouldActivate.containsKey(ent.Eval_Request__c)){
                evalReqIdToShouldActivate.put(ent.Eval_Request__c, true);
            }
            if(
                evalReqIdToShouldActivate.get(ent.Eval_Request__c) == true && 
                (
                    ent.Fulfillment_Status__c != SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE
                )
            ){
                evalReqIdToShouldActivate.put(ent.Eval_Request__c, false);
            }
            if(ent.Fulfillment_Status__c == SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE){
                partialInEval.add(ent.Eval_Request__c);
                serialNumbersToActivate.add(ent.Serial_Number__c);
                if(ent.Activation_Date__c != null){
                    serialNumToActivationDate.put(ent.Serial_Number__c, ent.Activation_Date__c);
                }else{
                    serialNumToActivationDate.put(ent.Serial_Number__c, Date.today());
                }
                serialNumToEndDate.put(ent.Serial_Number__c, ent.EndDate);
            }
        }
        System.debug('checkAndActivateEvalRequest: serialNumbersToActivate: '+serialNumbersToActivate);
        System.debug('checkAndActivateEvalRequest: serialNumToActivationDate: '+serialNumToActivationDate);
        List<Eval_Serial_Number__c> evalSerialNums = [SELECT Id, Software_Serial_Number__c, Serial_Number_Status__c, License_Activated_Date__c, 
                                                      License_Expiry_Date__c FROM Eval_Serial_Number__c WHERE Software_Serial_Number__c IN :serialNumbersToActivate];
        Map<String, Eval_Serial_Number__c> evalSerialNumsToUpdate = new Map<String, Eval_Serial_Number__c>();
        for(Eval_Serial_Number__c serNum: evalSerialNums){
            String serNumString = serNum.Software_Serial_Number__c;
            System.debug('checkAndActivateEvalRequest: serNumString: '+serNumString);
            if(String.isNotBlank(serNumString) && serialNumToActivationDate.containsKey(serNumString)){
                serNum.License_Activated_Date__c = serialNumToActivationDate.get(serNumString);
                if(serialNumToEndDate.containsKey(serNumString) && serialNumToEndDate.get(serNumString) != null){
                    serNum.License_Expiry_Date__c = serialNumToEndDate.get(serNumString);
                }
            }
            evalSerialNumsToUpdate.put(serNum.Id, serNum);
        }
        System.debug('checkAndActivateEvalRequest: evalSerialNumsToUpdate: '+evalSerialNumsToUpdate);
        if(evalSerialNumsToUpdate.values().size() > 0){
            update evalSerialNumsToUpdate.values();
        }
        System.debug('checkAndActivateEvalRequest: evalReqIdToShouldActivate: '+evalReqIdToShouldActivate);
        
        List<Eval_Extn_Request__c> evalReqExtensions = [SELECT Id, Eval_Request__c FROM Eval_Extn_Request__c WHERE Eval_Request__c IN :evalReqIds];
        Set<String> evalReqsWithExtensions = new Set<String>();
        for(Eval_Extn_Request__c extnReq: evalReqExtensions){
            if(String.isNotBlank(extnReq.Eval_Request__c)){
                evalReqsWithExtensions.add(extnReq.Eval_Request__c);
            }
        }
        
        List<Eval_Request__c> evals = [SELECT Id, Eval_Status__c  FROM Eval_Request__c WHERE Id IN :evalReqIds];
        List<Eval_Request__c> updateEvals = new List<Eval_Request__c>();
        for(Eval_Request__c eval: evals){
            if(eval.Eval_Status__c != SSConstants.EVAL_STATUS_IN_EVAL && 
               eval.Eval_Status__c != SSConstants.EVAL_STATUS_IN_EVAL_EXTN){
                   if(evalReqIdToShouldActivate.containsKey(eval.Id) &&
                      evalReqIdToShouldActivate.get(eval.Id) == true){
                          System.debug('checkAndActivateEvalRequest: eval.Id: '+eval.Id);
                          if(evalReqsWithExtensions.contains(eval.Id)){
                              eval.Eval_Status__c = SSConstants.EVAL_STATUS_IN_EVAL_EXTN;
                          }else{
                              eval.Eval_Status__c = SSConstants.EVAL_STATUS_IN_EVAL;
                          }
                          updateEvals.add(eval);
                      }else if(partialInEval.contains(eval.Id) && 
                               eval.Eval_Status__c != SSConstants.EVAL_STATUS_IN_PARTIAL_EVAL
                              ){
                                  eval.Eval_Status__c = SSConstants.EVAL_STATUS_IN_PARTIAL_EVAL;
                                  updateEvals.add(eval);
                              }
               }
        }
        if(updateEvals.size() > 0){
            update updateEvals;
        }
    }
    
    
    global static void checkAndActivateOrder(Set<String> orderIds) {
        System.debug('PRVEntitlementHelper.checkAndActivateOrder :: start');
        Set<String> orderInvalidStatuses = new Set<String>{GlobalConstant.ORDER_STATUS_CANCELLED};
        Set<String> validOrderStatesForActivation = new Set<String>{};
        String vStates = SBSettingsHelper.fetchSBConstantValue(PROVISIONING_MODULE, GlobalConstant.VALID_ORDER_STATUS_FOR_ACTIVATION);

        if (String.isNotBlank(vStates)) {
            List<String> statesLocal = vStates.split(',');
            for(String stateLocal: statesLocal) {
                if(String.isNotBlank(stateLocal)){
                    validOrderStatesForActivation.add(stateLocal.trim());
                }
            }
        } else {
            validOrderStatesForActivation = new Set<String>{
                GlobalConstant.ORDER_STATUS_OPEN,
                GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT,
                GlobalConstant.ORDER_STATUS_FULFILLMENT_IN_PROGRESS,
                GlobalConstant.ORDER_STATUS_COMPLIANCE_PASSED,
                GlobalConstant.ORDER_STATUS_DRAFT
            };
        }

        Set<String> validOrderTypes = new Set<String>{
            GlobalConstant.ORDER_TYPE_SHO,
            GlobalConstant.ORDER_TYPE_SAAS,
            GlobalConstant.ORDER_TYPE_SUB,
            GlobalConstant.ORDER_TYPE_HYBRID  
        };

        String entQuery = 'SELECT Id, Fulfillment_Status__c, Sales_Order__c, Product__r.Exclude_From__c FROM Entitlement WHERE Sales_Order__c IN :orderIds '+
            ' AND Sales_Order__r.Status IN :validOrderStatesForActivation AND Sales_Order__r.Type__c IN :validOrderTypes'; 
        List<Entitlement> ents = Database.query(entQuery);
        if (ents.size() > 0) {
            System.debug('PRVEntitlementHelper.checkAndActivateOrder :: ents ('+ents.size()+')');
            Map<String, Boolean> orderIdToShouldActivate = new Map<String, Boolean>();
            for(Entitlement ent: ents){
                if(!orderIdToShouldActivate.containsKey(ent.Sales_Order__c)){
                    orderIdToShouldActivate.put(ent.Sales_Order__c, true);
                }
                if(orderIdToShouldActivate.get(ent.Sales_Order__c) == true && 
                    ent.Fulfillment_Status__c != SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE
                && 
                (String.isBlank(ent.Product__r.Exclude_From__c) || !ent.Product__r.Exclude_From__c.contains(EXCLUDE_FROM_PROVISIONING))
                ){
                    orderIdToShouldActivate.put(ent.Sales_Order__c, false);
                }
            }
            List<Order> orders = [SELECT Id, Status, Process_Date__c, Quote_Type__c,Order_Type__c FROM Order WHERE Id IN :orderIds];
            List<Order> updateOrders = new List<Order>();
            Set<String> ordersActivated = new Set<String>();
            //For Amendments Order activation happens on process date instead of fulfillment flow
            //KES-709: all orders to send events on startDate (or process date in case of amendments), so this flow's same for all now
            for(Order ord: orders){
                if(orderIdToShouldActivate.containsKey(ord.Id) &&
                orderIdToShouldActivate.get(ord.Id) == true){
                    /*
                    if(ord.Order_Type__c == GlobalConstant.ORDER_TYPE_HYBRID){
                      ord.Status = GlobalConstant.ORDER_STATUS_SUBMISSION_REQUESTED;
                    }else{
                      ord.Status = SBEntitlementConstants.ORDER_STATUS_ACTIVATED;
                    } 
                    */
                    ord.Status = GlobalConstant.ORDER_STATUS_FULFILLMENT_COMPLETED;
                    ord.Fulfillment_complete_flag__c=true;
                    ordersActivated.add(ord.Id);
                    updateOrders.add(ord);
                }
            }
            if(updateOrders.size() > 0){
                update updateOrders;
            }
            List<OrderItem> ois = [SELECT Id, SBQQ__Status__c, Fulfillment_Status__c FROM OrderItem WHERE OrderId IN :ordersActivated];
            for(OrderItem oi: ois){
                oi.SBQQ__Status__c = SBEntitlementConstants.ORDER_STATUS_ACTIVATED;
                oi.Fulfillment_Status__c = SBEntitlementConstants.ORDER_ITEM_STATUS_COMPLETE;
            }
            update ois;
            //checkAndContractOrders(orderIds);
        } else {
            System.debug('PRVEntitlementHelper.checkAndActivateOrder :: no ents matching criteria');
        }
    }
    
    /*
    global static void checkAndContractOrders(Set<String> orderIds){
        List<Order> orders = [SELECT Id, Status, SBQQ__Contracted__c FROM Order WHERE Id IN :orderIds];
        List<Order> updateOrders = new List<Order>();
        for(Order order: orders){
            if(order.Status == SBEntitlementConstants.ORDER_STATUS_ACTIVATED && 
               !order.SBQQ__Contracted__c){
                   //This'll trigger Process Builder which contracts the order, 
                   //setting Contracted = true is failing sometime to create contracts
                   //this'll help for a 1 min delay
                   order.Process_Builder_Time_for_Contracting__c
                       = (DateTime.now()).addHours(-1).addMinutes(1); 
                   updateOrders.add(order);
               }
        }
        if(updateOrders.size() > 0){
            update updateOrders;
        }
    }
    */
    
    
    global static void updateOrderContractAmendmentStartDate(List<Order> orders){
        Set<String> orderIds = new Set<String>();
        for(Order order: orders){
            orderIds.add(order.Id);
        }
        List<Contract> contracts = [SELECT Id FROM Contract WHERE SBQQ__Order__c IN :orderIds];
        updateContractAmendmentStartDate(contracts); 
    }
    
    global static void updateContractAmendmentStartDate(List<Contract> contracts){
        Set<String> contractIds = new Set<String>();
        for(Contract contract: contracts){
            contractIds.add(contract.Id);
        }
        List<Contract> allcontracts = [SELECT Id, SBQQ__AmendmentStartDate__c, SBQQ__Order__r.EffectiveDate FROM Contract WHERE Id IN :contractIds];
        List<Contract> toUpdate = new List<Contract>();
        for(Contract contract: allcontracts){
            if(contract.SBQQ__Order__r.EffectiveDate != null && (
                contract.SBQQ__AmendmentStartDate__c == null || 
                contract.SBQQ__AmendmentStartDate__c < contract.SBQQ__Order__r.EffectiveDate
            )){
                contract.SBQQ__AmendmentStartDate__c = contract.SBQQ__Order__r.EffectiveDate;
                toUpdate.add(contract);
            }
        }
        if(toUpdate.size() > 0){
            update toUpdate;
        }
    }
    
    global static void coTermAndTrueUpEntitlements(Set<String> entitlementIds){
        //Get all SalesOrders and EvalReqIds
        List<Entitlement> ents = [SELECT Id, Fulfillment_Status__c, Activation_Date__c, Sales_Order__c, Eval_Request__c,
                                  Serial_Number__c, Tenant_ID__c, Product__r.Tenant_Group__c, StartDate, EndDate, Product__c   
                                  FROM Entitlement WHERE Id IN :entitlementIds];
        
        Map<String, Date> evalReqProdActivationDate = new Map<String, Date>();
        
        Set<String> evalReqIds = new Set<String>();
        Set<String> orderIds = new Set<String>();
        for(Entitlement ent: ents){
            if(String.isNotBlank(ent.Sales_Order__c)){
                orderIds.add(ent.Sales_Order__c);
            }else if(String.isNotBlank(ent.Eval_Request__c)){
                evalReqIds.add(ent.Eval_Request__c);
            }
            if(String.isNotBlank(ent.Eval_Request__c) && String.isNotBlank(ent.Product__c)){
                evalReqProdActivationDate.put(ent.Eval_Request__c+':::'+ent.Product__c, ent.Activation_Date__c);
            }
        }
        
        //Get all entitlements under orders / eval reqs for co-terming
        String whereEntQuery = 'Product__r.Exclude_From__c excludes (\''+EXCLUDE_FROM_PROVISIONING+'\')';
        if(evalReqIds.size() > 0){
            if(String.isNotBlank(whereEntQuery)){
                whereEntQuery += ' AND ';
            }
            whereEntQuery += 'Eval_Request__c IN :evalReqIds';
        }
        if(orderIds.size() > 0){
            if(String.isNotBlank(whereEntQuery)){
                whereEntQuery += ' AND ';
            }
            whereEntQuery += 'Sales_Order__c IN :orderIds';
        }
        List<Entitlement> entsAll = new List<Entitlement>();
        if(String.isNotBlank(whereEntQuery)){
            String finalEntQuery  = 'SELECT Id, Fulfillment_Status__c, Activation_Date__c, Sales_Order__c, Eval_Request__c,'+
                'Sales_Order_Item__c, Sales_Order_Item__r.EndDate,Quote__r.billingDayOfMonth__c, '+
                'Serial_Number__c, Tenant_ID__c, Product__r.Tenant_Group__c, StartDate, EndDate  '+
                'FROM Entitlement WHERE '+whereEntQuery;
            entsAll = Database.query(finalEntQuery);
        }
        
        //Get the last updated activation date for each order / eval req
        Map<String, Date> orderToStartDate = new Map<String, Date>();
        Map<String, Date> evalReqToStartDate = new Map<String, Date>();
        for(Entitlement ent: entsAll){
            System.debug('PRVEntitlementHelper: coTermAndTrueUpEntitlements: Activation date: '+ent.Id+' - '+ent.Activation_Date__c);
            if(ent.Activation_Date__c != null){
                if(String.isNotBlank(ent.Sales_Order__c) && (!orderToStartDate.containsKey(ent.Sales_Order__c) || 
                                                             orderToStartDate.get(ent.Sales_Order__c) < ent.Activation_Date__c)){
                                                                 if(ent.Activation_Date__c >= ent.StartDate){
                                                                     orderToStartDate.put(ent.Sales_Order__c, ent.Activation_Date__c);
                                                                 }else{
                                                                     orderToStartDate.put(ent.Sales_Order__c, ent.StartDate);
                                                                 }
                                                             }else if(String.isNotBlank(ent.Eval_Request__c) && (!evalReqToStartDate.containsKey(ent.Eval_Request__c) || 
                                                                                                                 evalReqToStartDate.get(ent.Eval_Request__c) < ent.Activation_Date__c)){
                                                                                                                     if(ent.Activation_Date__c >= ent.StartDate){
                                                                                                                         evalReqToStartDate.put(ent.Eval_Request__c, ent.Activation_Date__c);
                                                                                                                     }else{
                                                                                                                         evalReqToStartDate.put(ent.Eval_Request__c, ent.StartDate);
                                                                                                                     }
                                                                                                                 }
            }
        }
        System.debug('coTermAndTrueUpEntitlements: evalReqToStartDate:'+evalReqToStartDate);
        System.debug('coTermAndTrueUpEntitlements: orderToStartDate:'+orderToStartDate);
        
        //Check and coTerm CC Subscriptions and Eval Requests
        if(evalReqIds.size() > 0){
            
            List<Eval_Request__c> evals = [SELECT Id, Start_Date__c, Expiration_Date__c FROM Eval_Request__c WHERE Id IN :evalReqIds];
            List<Eval_Request__c> evalsToBeUpdated = new List<Eval_Request__c>();
            Map<String, Eval_Request__c> evalIdToEvalReq = new Map<String, Eval_Request__c>();
            for(Eval_Request__c eval: evals){
                Date newDate = null;
                system.debug('contains'+evalReqToStartDate.containsKey(eval.Id)+ 'start date'+eval.Start_Date__c+'greaterhtan'+ evalReqToStartDate.get(eval.Id));
                
                if(evalReqToStartDate.containsKey(eval.Id) && eval.Start_Date__c != null && 
                   evalReqToStartDate.get(eval.Id) > eval.Start_Date__c){
                       newDate = evalReqToStartDate.get(eval.Id);
                   }
                if(newDate != null){
                    Integer daysDiff = (eval.Start_Date__c).daysBetween(newDate);
                    eval.Start_Date__c = newDate;
                    eval.Expiration_Date__c = eval.Expiration_Date__c.addDays(daysDiff);
                    evalIdToEvalReq.put(eval.Id, eval);
                    evalsToBeUpdated.add(eval);
                }
            }
            if(evalsToBeUpdated.size() > 0){
                update evalsToBeUpdated;
            }
            
            if(evalIdToEvalReq.keySet().size() > 0){
                List<String> evalIds = new List<String>(evalIdToEvalReq.keySet());
                List<Eval_Serial_Number__c> evalSerialNums = [Select Id, Eval_Request__c, Product__c, License_Expiry_Date__c   
                                                              From Eval_Serial_Number__c 
                                                              Where Eval_Request__c IN : evalIds];
                List<Eval_Serial_Number__c> updatedSerNums = new List<Eval_Serial_Number__c>();
                for(Eval_Serial_Number__c serNum: evalSerialNums){
                    if(evalIdToEvalReq.containsKey(serNum.Eval_Request__c)){
                        serNum.License_Expiry_Date__c = evalIdToEvalReq.get(serNum.Eval_Request__c).Expiration_Date__c;
                        if(evalReqProdActivationDate.containsKey(serNum.Eval_Request__c+':::'+serNum.Product__c)){
                            serNum.License_Activated_Date__c = evalReqProdActivationDate.get(serNum.Eval_Request__c+':::'+serNum.Product__c);
                        }
                        updatedSerNums.add(serNum);
                    }
                }
                if(updatedSerNums.size() > 0){
                    update updatedSerNums;
                }
            }
        }
        
        Map<String, Entitlement> entsToUpdate = new Map<String, Entitlement>();
        List<String> entIdsUpdated = new List<String>();
        Map<String, Order> ordersToUpdateStartDate = new Map<String, Order>();
        for(Entitlement ent: entsAll){
            Date newDate = null;
            
            system.debug('PRVEntitlementHelper: coTermAndTrueUpEntitlements: contains '+evalReqToStartDate.containsKey(ent.Eval_Request__c)+ ' start date '+ent.StartDate+' greaterthan '+ evalReqToStartDate.get(ent.Eval_Request__c));
            
            if(String.isNotBlank(ent.Sales_Order__c) && orderToStartDate.containsKey(ent.Sales_Order__c) && ent.StartDate != null && 
               orderToStartDate.get(ent.Sales_Order__c) > ent.StartDate){
                   newDate = orderToStartDate.get(ent.Sales_Order__c);
               }else if(String.isNotBlank(ent.Eval_Request__c) && evalReqToStartDate.containsKey(ent.Eval_Request__c) && ent.StartDate != null && 
                        evalReqToStartDate.get(ent.Eval_Request__c) > ent.StartDate){
                            newDate = evalReqToStartDate.get(ent.Eval_Request__c);
                        }
            //Update ent and order with the new end dates 
            System.debug('Ent: '+ent.Id+' : Date: '+newDate);
            if(newDate != null){
                if(ent.StartDate != newDate){
                    Integer daysDiff = ent.StartDate.daysBetween(newDate);
                    ent.StartDate = newDate;
                    if(ent.EndDate != null){
                        ent.EndDate = ent.EndDate.addDays(daysDiff);
                    }
                    entsToUpdate.put(ent.Id, ent);
                    entIdsUpdated.add(ent.Id);
                }
                if(String.isNotBlank(ent.Sales_Order__c)){
                    if(ordersToUpdateStartDate.containsKey(ent.Sales_Order__c)){
                        Order localOrder = ordersToUpdateStartDate.get(ent.Sales_Order__c);
                        if(localOrder.EffectiveDate == null || localOrder.EffectiveDate > ent.StartDate){
                            localOrder.EffectiveDate = ent.StartDate;
                          /*  if(ent.Quote__r.billingDayOfMonth__c == null){
                                localOrder.blng__BillingDayOfMonth__c = String.valueOf(ent.StartDate.Day()); 
                            }*/
                        }
                        ordersToUpdateStartDate.put(ent.Sales_Order__c, localOrder);
                    }else{
                    // BTO-67
                    /*    if(ent.Quote__r.billingDayOfMonth__c == null){
                            ordersToUpdateStartDate.put(ent.Sales_Order__c, new Order(
                                Id = ent.Sales_Order__c,EffectiveDate = ent.StartDate,
                                blng__BillingDayOfMonth__c = String.valueOf(ent.StartDate.Day())));
                        } else{*/
                            ordersToUpdateStartDate.put(ent.Sales_Order__c, new Order(Id = ent.Sales_Order__c,EffectiveDate = ent.StartDate)); 
                       // }
                    }
                }
            }
        }
        System.debug('ordersToUpdateStartDate: '+ordersToUpdateStartDate);
        if(ordersToUpdateStartDate.keySet().size() > 0){
            try{
                List<OrderItem> ois = [SELECT Id, ServiceDate, OrderId FROM OrderItem WHERE OrderId IN : ordersToUpdateStartDate.keySet()];
                for(OrderItem oi: ois){
                    oi.ServiceDate = ordersToUpdateStartDate.get(oi.OrderId).EffectiveDate;
                }
                update ois;
            }catch(Exception e){}
            update ordersToUpdateStartDate.values();
        }
        if(entsToUpdate.values().size() > 0){
            //Send Trueups only to SAAS Products and only after all products fulfilments is done - basically one trueup after TIMS Provisioning if any
            String saasCriteria = getSAASEntCriteria();
            System.debug('entIdsUpdated: '+entIdsUpdated);
            System.debug('saasCriteria: '+saasCriteria);
            String whereQuery = 'Id IN :entIdsUpdated';
            if(String.isNotBlank(saasCriteria)){
                whereQuery += ' AND '+saasCriteria;
            }
            String trueupCriteria = getTRUEUPEntCriteria();
            if(String.isNotBlank(trueupCriteria)){
                whereQuery += ' AND '+trueupCriteria;
            }
            String entQuery = 'SELECT Id, Fulfillment_Status__c, Activation_Date__c, Sales_Order__c,Business_Unit__c, Version_Number__c,'+
                'Serial_Number__c, Tenant_ID__c, Product__r.Tenant_Group__c, Product__r.Product_Type2__c, StartDate, EndDate '+
                'FROM Entitlement WHERE '+whereQuery;
            System.debug('Ent Query: '+entQuery);
            List<Entitlement> entsForTrueUps = Database.query(entQuery);            
            for(Entitlement ent: entsForTrueUps){
                if(entsToUpdate.containsKey(ent.Id)){
                    entsToUpdate.get(ent.Id).Fulfillment_Status__c = SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_AWAITING_TRUEUP;
                }else{
                    entsToUpdate.put(ent.Id, new Entitlement(
                        Id = ent.Id,
                        Fulfillment_Status__c = SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_AWAITING_TRUEUP
                    ));
                }
            }
            update entsToUpdate.values();
        }
    }
    
    global static void sendTIMSProvisioningEvent(Set<String> orderIds){
        System.debug('sendTIMSProvisioningEvent: orderIds: '+orderIds);
        String saasCriteria = getSAASEntCriteria();
        Set<String> finalOrderIds = new Set<String>();
        Map<String, Boolean> salesOrderToAllSaasFulfilled = new Map<String, Boolean>();
        System.debug('sendTIMSProvisioningEvent: saasCriteria: '+saasCriteria);
        if(String.isNotBlank(saasCriteria)){
            String entQuery = 'SELECT Id, Serial_Number__c, Fulfillment_Status__c, Welcome_Email_Sent__c, '+
                'Activation_Date__c, Sales_Order__c, Product__r.Tenant_Group__c, Business_Unit__c, Version_Number__c, '+
                'Sales_Order__r.TIMS_Fulfilment_Requested__c FROM Entitlement WHERE Sales_Order__c IN :orderIds '+
                'AND Sales_Order__r.TIMS_Fulfilment_Requested__c = false AND '+
                'Product__r.Exclude_From__c excludes (\''+EXCLUDE_FROM_PROVISIONING+'\') AND '+saasCriteria;
            System.debug(entQuery);
            List<Entitlement> ents = Database.query(entQuery); 
            for(Entitlement ent: ents){
                if(!salesOrderToAllSaasFulfilled.containsKey(ent.Sales_Order__c)){
                    salesOrderToAllSaasFulfilled.put(ent.Sales_Order__c, true);
                }
                //Id ent is Completed or Awaiting Trueup means main fulfillment done
                if(salesOrderToAllSaasFulfilled.get(ent.Sales_Order__c) == true && 
                   ent.Fulfillment_Status__c != SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE &&
                   ent.Fulfillment_Status__c != SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_AWAITING_TRUEUP){
                       salesOrderToAllSaasFulfilled.put(ent.Sales_Order__c, false);
                   }
            }
        }
        System.debug('sendTIMSProvisioningEvent: salesOrderToAllSaasFulfilled: '+salesOrderToAllSaasFulfilled);
        for(String orderId : orderIds){
            if(!salesOrderToAllSaasFulfilled.containsKey(orderId) || salesOrderToAllSaasFulfilled.get(orderId) == true){
                finalOrderIds.add(orderId);
            }
        }
        System.debug('sendTIMSProvisioningEvent: finalOrderIds: '+finalOrderIds);
        String timsEntCriteria = getTIMSEntCriteria();
        System.debug('sendTIMSProvisioningEvent: timsEntCriteria: '+timsEntCriteria);
        if(String.isNotBlank(timsEntCriteria)){
            String pendingFulfilmentType = SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_PENDING;
            String entQuery = 'SELECT Id, Serial_Number__c, Fulfillment_Status__c, Welcome_Email_Sent__c,Event_Type__c, '+
                'Activation_Date__c, Sales_Order__c, Product__r.Tenant_Group__c, Business_Unit__c,Version_Number__c,'+  
                'Sales_Order__r.TIMS_Fulfilment_Requested__c FROM Entitlement WHERE Sales_Order__c IN :finalOrderIds '+
                'AND Sales_Order__r.TIMS_Fulfilment_Requested__c = false '+
                'AND Fulfillment_Status__c = :pendingFulfilmentType AND Product__r.Exclude_From__c excludes (\''+EXCLUDE_FROM_PROVISIONING+'\') AND '+timsEntCriteria;
            List<Entitlement> timsEnts = Database.query(entQuery);
            List<Entitlement> entsForFulfilmentStatusUpdate = new List<Entitlement>();
            Set<String> ordersForTimsRequestedUpdate = new Set<String>();
            Map<String, List<Entitlement>> tenantGroup_Ents = new Map<String, List<Entitlement>>();
            System.debug('sendTIMSProvisioningEvent: timsEnts: '+timsEnts.size());
            for(Entitlement ent: timsEnts){
                String tenantGroup = ent.Product__r.Tenant_Group__c;
                if(!tenantGroup_Ents.containsKey(tenantGroup)){
                    tenantGroup_Ents.put(tenantGroup, new List<Entitlement>());
                }
                tenantGroup_Ents.get(tenantGroup).add(ent);
                ent.Fulfillment_Status__c = SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_PENDING;
                entsForFulfilmentStatusUpdate.add(ent);
                ordersForTimsRequestedUpdate.add(ent.Sales_Order__c);
            }
            List<SBProvisioningService.ProvisioningEventModel> azureProvisioningEvents = new List<SBProvisioningService.ProvisioningEventModel>();
            for(String key: tenantGroup_Ents.keySet()){
                List<String> entIdsLocal = new List<String>();
                Entitlement entMain = new Entitlement();
                List<Entitlement> entsLocal = tenantGroup_Ents.get(key);
                if(entsLocal.size() > 0){
                    entMain = entsLocal.get(0);
                    String tenantGroup = key;
                    String transactionType = entMain.Event_Type__c;
                    String provisioningEventType = '';
                    if (transactionType.equalsIgnoreCase(SBConstants.TRANSACTION_TYPE_CONVERT))
                        provisioningEventType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_CONVERT;
                    else if (transactionType.equalsIgnoreCase(SBConstants.TRANSACTION_TYPE_AMENDMENT))
                        provisioningEventType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_AMEND;
                    else if (transactionType.equalsIgnoreCase(SBConstants.TRANSACTION_TYPE_RENEWAL))
                        provisioningEventType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_RENEWAL;
                    else
                        provisioningEventType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_NEW;
                    
                    azureProvisioningEvents.add(new SBProvisioningService.ProvisioningEventModel(tenantGroup, entMain.Business_Unit__c, provisioningEventType, entsLocal, null, true));
                }
            }
            if(!azureProvisioningEvents.isEmpty()){
                SBProvisioningService provService = new SBProvisioningService();
                for(SBProvisioningService.ProvisioningEventModel model: azureProvisioningEvents){
                    System.debug('PRVEntitlementHelper: TIMS: Ent Provision Event: '+model);
                    SBProvisioningHelper.publishAzureServiceBusEvent(JSON.serialize(model), null);
                }
            }  
            
            if(entsForFulfilmentStatusUpdate.size() > 0){
                update entsForFulfilmentStatusUpdate;
            }
            
            if(ordersForTimsRequestedUpdate.size() > 0){
                List<Order> ordersToBeUpdated = new List<Order>();
                for(String orderId: ordersForTimsRequestedUpdate){
                    ordersToBeUpdated.add(new Order(
                        Id = orderId,
                        TIMS_Fulfilment_Requested__c = true
                    ));
                }
                if(ordersToBeUpdated.size() > 0){
                    update ordersToBeUpdated;
                }
            }
        }
    }
    
    global static Set<String> sendTrueUpEvents(Set<String> orderIds, Set<String> evalReqIds){
        Set<String> allFulfilledOrderIds = new Set<String>();
        if((orderIds != null && orderIds.size() > 0) || (evalReqIds != null && evalReqIds.size() > 0)){
            System.debug('OrderIds: '+orderIds);
            System.debug('evalReqIds: '+evalReqIds);
            //Send Trueups only to SAAS Products and only after all products fulfilments is done - basically one trueup after TIMS Provisioning if any
            List<Entitlement> entsAll = [SELECT Id, Sales_Order__c, Eval_Request__c, Fulfillment_Status__c FROM Entitlement WHERE Sales_Order__c IN :orderIds OR Eval_Request__c IN :evalReqIds];
            
            //Check if all Products are fulfilled for an Order
            Map<String, Boolean> salesOrderToAllEntsFulfilled = new Map<String, Boolean>();
            for(Entitlement ent: entsAll){
                if(String.isNotBlank(ent.Sales_Order__c)){
                    if(!salesOrderToAllEntsFulfilled.containsKey(ent.Sales_Order__c)){
                        salesOrderToAllEntsFulfilled.put(ent.Sales_Order__c, true);
                    }
                    if(salesOrderToAllEntsFulfilled.get(ent.Sales_Order__c) == true && 
                       ent.Fulfillment_Status__c != SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE && 
                       ent.Fulfillment_Status__c != SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_AWAITING_TRUEUP){
                           System.debug('PRVEntitlementHelper: sendTrueUpEvents:'+ent.Id+' : FulfillmentStatus : '+ent.Fulfillment_Status__c);
                           salesOrderToAllEntsFulfilled.put(ent.Sales_Order__c, false);
                       }
                }
            }
            
            //Check if all Products are fulfilled for an Eval
            Map<String, Boolean> salesEvalToAllEntsFulfilled = new Map<String, Boolean>();
            for(Entitlement ent: entsAll){
                if(String.isNotBlank(ent.Eval_Request__c)){
                    if(!salesEvalToAllEntsFulfilled.containsKey(ent.Eval_Request__c)){
                        salesEvalToAllEntsFulfilled.put(ent.Eval_Request__c, true);
                    }
                    if(salesEvalToAllEntsFulfilled.get(ent.Eval_Request__c) == true && 
                       ent.Fulfillment_Status__c != SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE && 
                       ent.Fulfillment_Status__c != SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_AWAITING_TRUEUP){
                           System.debug('PRVEntitlementHelper: sendTrueUpEvents Evals:'+ent.Id+' : FulfillmentStatus : '+ent.Fulfillment_Status__c);
                           salesEvalToAllEntsFulfilled.put(ent.Eval_Request__c, false);
                       }
                }
            }
            
            for(String orderId: salesOrderToAllEntsFulfilled.keySet()){
                if(salesOrderToAllEntsFulfilled.get(orderId)){
                    allFulfilledOrderIds.add(orderId);
                }
            }
            System.debug('PRVEntitlementHelper: sendTrueUpEvents: allFulfilledOrderIds:'+allFulfilledOrderIds);
            
            
            Set<String> allFulfilledEvalIds = new Set<String>();
            for(String evalId: salesEvalToAllEntsFulfilled.keySet()){
                if(salesEvalToAllEntsFulfilled.get(evalId)){
                    allFulfilledEvalIds.add(evalId);
                }
            }
            System.debug('PRVEntitlementHelper: sendTrueUpEvents: allFulfilledEvalIds:'+allFulfilledEvalIds);
            
            String saasCriteria = getSAASEntCriteria();
            System.debug('saasCriteria: '+saasCriteria);
            String statusAwaitingTrueup = SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_AWAITING_TRUEUP;
            String whereQuery = 'Product__r.Exclude_From__c excludes (\''+EXCLUDE_FROM_PROVISIONING+'\') AND (Sales_Order__c IN :allFulfilledOrderIds OR Eval_Request__c IN :allFulfilledEvalIds) AND Fulfillment_Status__c = :statusAwaitingTrueup';
            if(String.isNotBlank(saasCriteria)){
                whereQuery += ' AND '+saasCriteria;
            }
            String entQuery = 'SELECT Id, Fulfillment_Status__c, Activation_Date__c, Sales_Order__c,Business_Unit__c, Version_Number__c,'+
                'Serial_Number__c, Tenant_ID__c, Product__r.Tenant_Group__c, Product__r.Product_Type2__c, StartDate, EndDate '+
                'FROM Entitlement WHERE '+whereQuery;
            System.debug('PRVEntitlementHelper: sendTrueUpEvents: Ent Query: '+entQuery);
            List<Entitlement> entsForTrueUps = Database.query(entQuery);
            Map<String, List<Entitlement>> serNum_TenGrp_Ents = new Map<String, List<Entitlement>>();
            //Update Entitlement Fulfilment status to pending for trueup sent ones
            List<Entitlement> fulfilmentPendingEnts = new List<Entitlement>();
            
            for(Entitlement ent: entsForTrueUps){
                String serNum_TenGrp = ent.Serial_Number__c+SRIAL_NUM_TEN_GRP_SEPERATOR+ent.Product__r.Tenant_Group__c;
                if(!serNum_TenGrp_Ents.containsKey(serNum_TenGrp)){
                    serNum_TenGrp_Ents.put(serNum_TenGrp, new List<Entitlement>());
                }
                if(String.isNotBlank(ent.Sales_Order__c) && allFulfilledOrderIds.contains(ent.Sales_Order__c)){
                    allFulfilledOrderIds.remove(ent.Sales_Order__c);
                }
                serNum_TenGrp_Ents.get(serNum_TenGrp).add(ent);
                fulfilmentPendingEnts.add(new Entitlement(
                    Id = ent.Id,
                    Fulfillment_Status__c = SBEntitlementConstants.ENTITLEMENT_FULFILLMENT_TRUEUP_REQUESTED
                ));
            }
            List<SBProvisioningService.ProvisioningEventModel> azureProvisioningEvents = new List<SBProvisioningService.ProvisioningEventModel>();
            for(String key: serNum_TenGrp_Ents.keySet()){
                List<String> entIdsLocal = new List<String>();
                Entitlement entMain = new Entitlement();
                List<Entitlement> entsLocal = serNum_TenGrp_Ents.get(key);
                if(entsLocal.size() > 0){
                    entMain = entsLocal.get(0);
                    List<String> serialNumTenantGrp = key.split(SRIAL_NUM_TEN_GRP_SEPERATOR);
                    String tenantGroup = '';
                    if(serialNumTenantGrp.size() > 0){
                        tenantGroup = serialNumTenantGrp.get(1);
                    }
                    azureProvisioningEvents.add(new SBProvisioningService.ProvisioningEventModel(tenantGroup, entMain.Business_Unit__c, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_TRUEUP, entsLocal, null, false));
                }
            }
            if(!azureProvisioningEvents.isEmpty()){
                SBProvisioningService provService = new SBProvisioningService();
                SBProvisioningHelper.publishAzureServiceBusEventViaQueue(azureProvisioningEvents);
                /*for(SBProvisioningService.ProvisioningEventModel model: azureProvisioningEvents){
System.debug('PRVEntitlementHelper: TrueupsAfterFulfillment: Ent Provision Event: '+model);
SBProvisioningHelper.publishAzureServiceBusEvent(JSON.serialize(model), null);
}*/
            }  
            
            if(fulfilmentPendingEnts.size() > 0){
                update fulfilmentPendingEnts;
            }
        }
        return allFulfilledOrderIds;
    }
    
    global static void sendWelcomeEmailEventIfNeeded(Set<String> orderIds){
        //Send Welcome Email Events only to SAAS Products
        System.debug('PRVEntitlementHelper: sendWelcomeEmailEventIfNeeded: orderIds: '+orderIds);
        String saasCriteria = getSAASEntCriteria();
        System.debug('PRVEntitlementHelper: sendWelcomeEmailEventIfNeeded: saasCriteria: '+saasCriteria);
        String sendToAllIrrespectiveOfTIMSFulfill = SBSettingsHelper.fetchSBConstantValue(PROVISIONING_MODULE, 'WELCOME_EMAIL_SEND_TO_ALL');
        System.debug('PRVEntitlementHelper: sendWelcomeEmailEventIfNeeded: sendToAllIrrespectiveOfTIMSFulfill: '+sendToAllIrrespectiveOfTIMSFulfill);
        if(String.isNotBlank(saasCriteria) || (String.isNotBlank(sendToAllIrrespectiveOfTIMSFulfill) && 
                                               sendToAllIrrespectiveOfTIMSFulfill == 'true')){
                                                   String fulfilmentCompleted = SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE;
                                                   
                                                   //Welcome Events FOR TIMS
                                                   String entQueryTIMS = 'SELECT Id, Serial_Number__c, Fulfillment_Status__c, Welcome_Email_Sent__c, Business_Unit__c, '+
                                                       'Activation_Date__c, Sales_Order__c, Product__r.Tenant_Group__c, Version_Number__c  '+  
                                                       'FROM Entitlement WHERE Sales_Order__c IN :orderIds AND Fulfillment_Status__c = :fulfilmentCompleted '+
                                                       'AND Welcome_Email_Sent__c = false AND Product__r.Exclude_From__c excludes (\''+EXCLUDE_FROM_PROVISIONING+'\')';
                                                   //We'll only check TIMS Email Required flag which's maintained in welcomeEmailCriteriaTIMS
                                                   /*if(String.isNotBlank(saasCriteria) && (String.isBlank(sendToAllIrrespectiveOfTIMSFulfill) || sendToAllIrrespectiveOfTIMSFulfill != 'true')){
entQueryTIMS += ('AND '+saasCriteria);
}*/
                                                   String welcomeEmailCriteriaTIMS = getWelcomeEmailCriteriaTIMS();
                                                   if(String.isNotBlank(welcomeEmailCriteriaTIMS)){
                                                       entQueryTIMS += (' AND '+welcomeEmailCriteriaTIMS);
                                                   }
                                                   List<Entitlement> entsTIMS = Database.query(entQueryTIMS);
                                                   System.debug('PRVEntitlementHelper: sendWelcomeEmailEventIfNeeded: entsTIMS: ' + entsTIMS);
                                                   Map<String, Entitlement> entsForWelcomeEmails = new Map<String, Entitlement>();
                                                   Map<String, Map<String, Entitlement>> serNum_TenGrp_Ents = new Map<String, Map<String, Entitlement>>();
                                                   for(Entitlement ent: entsTIMS){
                                                       System.debug('PRVEntitlementHelper: sendWelcomeEmailEventIfNeeded: entId: '+ent.Id);
                                                       String serNum_TenGrp = ent.Serial_Number__c+SRIAL_NUM_TEN_GRP_SEPERATOR+ent.Product__r.Tenant_Group__c;
                                                       if(!serNum_TenGrp_Ents.containsKey(serNum_TenGrp)){
                                                           serNum_TenGrp_Ents.put(serNum_TenGrp, new Map<String, Entitlement>());
                                                       }
                                                       serNum_TenGrp_Ents.get(serNum_TenGrp).put(ent.Id, ent);
                                                       ent.Welcome_Email_Sent__c = true;
                                                       entsForWelcomeEmails.put(ent.Id, ent);
                                                   }
                                                   List<SBProvisioningService.ProvisioningEventModel> azureProvisioningEvents = new List<SBProvisioningService.ProvisioningEventModel>();
                                                   for(String key: serNum_TenGrp_Ents.keySet()){
                                                       List<String> entIdsLocal = new List<String>();
                                                       Entitlement entMain = new Entitlement();
                                                       List<Entitlement> entsLocal = serNum_TenGrp_Ents.get(key).values();
                                                       if(entsLocal.size() > 0){
                                                           entMain = entsLocal.get(0);
                                                           List<String> serialNumTenantGrp = key.split(SRIAL_NUM_TEN_GRP_SEPERATOR);
                                                           String tenantGroup = '';
                                                           if(serialNumTenantGrp.size() > 0){
                                                               tenantGroup = serialNumTenantGrp.get(1);
                                                           }
                                                           azureProvisioningEvents.add(new SBProvisioningService.ProvisioningEventModel(tenantGroup, entMain.Business_Unit__c, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_WELCOME_EMAIL, entsLocal, null, true));
                                                       }
                                                   }
                                                   //Welcome Events FOR PRODUCT
                                                   String entQueryProduct = 'SELECT Id, Serial_Number__c, Fulfillment_Status__c, Welcome_Email_Sent__c, Business_Unit__c, '+
                                                       'Activation_Date__c, Sales_Order__c, Product__r.Tenant_Group__c, Version_Number__c  '+  
                                                       'FROM Entitlement WHERE Sales_Order__c IN :orderIds AND Fulfillment_Status__c = :fulfilmentCompleted '+
                                                       'AND Welcome_Email_Sent__c = false AND Product__r.Exclude_From__c excludes (\''+EXCLUDE_FROM_PROVISIONING+'\')';
                                                   if(String.isNotBlank(saasCriteria) && (String.isBlank(sendToAllIrrespectiveOfTIMSFulfill) || sendToAllIrrespectiveOfTIMSFulfill != 'true')){
                                                       entQueryProduct += ('AND '+saasCriteria);
                                                   }
                                                   String welcomeEmailCriteriaProduct = getWelcomeEmailCriteriaProduct();
                                                   if(String.isNotBlank(welcomeEmailCriteriaProduct)){
                                                       entQueryProduct += (' AND '+welcomeEmailCriteriaProduct);
                                                   }
                                                   List<Entitlement> entsProduct = Database.query(entQueryProduct);
                                                   Map<String, Map<String, Entitlement>> serNum_TenGrp_EntsProd = new Map<String, Map<String, Entitlement>>();
                                                   for(Entitlement ent: entsProduct){
                                                       System.debug('PRVEntitlementHelper: sendWelcomeEmailEventIfNeeded: entId: '+ent.Id);
                                                       String serNum_TenGrp = ent.Serial_Number__c+SRIAL_NUM_TEN_GRP_SEPERATOR+ent.Product__r.Tenant_Group__c;
                                                       if(!serNum_TenGrp_EntsProd.containsKey(serNum_TenGrp)){
                                                           serNum_TenGrp_EntsProd.put(serNum_TenGrp, new Map<String, Entitlement>());
                                                       }
                                                       serNum_TenGrp_EntsProd.get(serNum_TenGrp).put(ent.Id, ent);
                                                       ent.Welcome_Email_Sent__c = true;
                                                       entsForWelcomeEmails.put(ent.Id, ent);
                                                   }
                                                   for(String key: serNum_TenGrp_EntsProd.keySet()){
                                                       List<String> entIdsLocal = new List<String>();
                                                       Entitlement entMain = new Entitlement();
                                                       List<Entitlement> entsLocal = serNum_TenGrp_EntsProd.get(key).values();
                                                       if(entsLocal.size() > 0){
                                                           entMain = entsLocal.get(0);
                                                           List<String> serialNumTenantGrp = key.split(SRIAL_NUM_TEN_GRP_SEPERATOR);
                                                           String tenantGroup = '';
                                                           if(serialNumTenantGrp.size() > 0){
                                                               tenantGroup = serialNumTenantGrp.get(1);
                                                           }
                                                           azureProvisioningEvents.add(new SBProvisioningService.ProvisioningEventModel(tenantGroup, entMain.Business_Unit__c, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_WELCOME_EMAIL, entsLocal, null, false));
                                                       }
                                                   }
                                                   if(!azureProvisioningEvents.isEmpty()){
                                                       SBProvisioningService provService = new SBProvisioningService();
                                                       for(SBProvisioningService.ProvisioningEventModel model: azureProvisioningEvents){
                                                           System.debug('PRVEntitlementHelper: Welcome Email Events: Ent Provision Event: '+model);
                                                           SBProvisioningHelper.publishAzureServiceBusEvent(JSON.serialize(model), null);
                                                       }
                                                   }  
                                                   
                                                   if(entsForWelcomeEmails.values().size() > 0){
                                                       update entsForWelcomeEmails.values();
                                                   }
                                               }
    }
    
    global static String getSAASEntCriteria(){
        Map<String, String> provModuleConstants = SBSettingsHelper.fetchSBConstant(PROVISIONING_MODULE);
        String saasCriteria = '';
        if(provModuleConstants.containsKey('PROVISIONING_ENT_SAAS_CRITERIA1')){
            String saasCriteria1 = provModuleConstants.get('PROVISIONING_ENT_SAAS_CRITERIA1');
            if(String.isNotBlank(saasCriteria1)){
                saasCriteria += saasCriteria1;
            }
        }
        if(provModuleConstants.containsKey('PROVISIONING_ENT_SAAS_CRITERIA2')){
            String saasCriteria2 = provModuleConstants.get('PROVISIONING_ENT_SAAS_CRITERIA2');
            if(String.isNotBlank(saasCriteria2)){
                saasCriteria += ' '+saasCriteria2;
            }
        }
        if(provModuleConstants.containsKey('PROVISIONING_ENT_SAAS_CRITERIA3')){
            String saasCriteria2 = provModuleConstants.get('PROVISIONING_ENT_SAAS_CRITERIA3');
            if(String.isNotBlank(saasCriteria2)){
                saasCriteria += ' '+saasCriteria2;
            }
        }
        if (String.isNotBlank(saasCriteria)){
            return '('+saasCriteria+')';
        }else{
            return saasCriteria;
        }
    }
    
    global static String getTIMSEntCriteria(){
        Map<String, String> provModuleConstants = SBSettingsHelper.fetchSBConstant(PROVISIONING_MODULE);
        String timsCriteria = '';
        if(provModuleConstants.containsKey('PROVISIONING_ENT_TIMS_CRITERIA1')){
            String timsCriteria1 = provModuleConstants.get('PROVISIONING_ENT_TIMS_CRITERIA1');
            if(String.isNotBlank(timsCriteria1)){
                timsCriteria += timsCriteria1;
            }
        }
        if(provModuleConstants.containsKey('PROVISIONING_ENT_TIMS_CRITERIA2')){
            String timsCriteria2 = provModuleConstants.get('PROVISIONING_ENT_TIMS_CRITERIA2');
            if(String.isNotBlank(timsCriteria2)){
                timsCriteria += ' '+timsCriteria2;
            }
        }
        if(provModuleConstants.containsKey('PROVISIONING_ENT_TIMS_CRITERIA3')){
            String timsCriteria2 = provModuleConstants.get('PROVISIONING_ENT_TIMS_CRITERIA3');
            if(String.isNotBlank(timsCriteria2)){
                timsCriteria += ' '+timsCriteria2;
            }
        }
        if (String.isNotBlank(timsCriteria)){
            return '('+timsCriteria+')';
        }else{
            return timsCriteria;
        }
    }
    
    
    global static String getTRUEUPEntCriteria(){
        Map<String, String> provModuleConstants = SBSettingsHelper.fetchSBConstant(PROVISIONING_MODULE);
        String trueupCriteria = '';
        if(provModuleConstants.containsKey('PROV_TRUEUP_FOR_EVENT_TYPES_CRITERIA1')){
            String saasCriteria1 = provModuleConstants.get('PROV_TRUEUP_FOR_EVENT_TYPES_CRITERIA1');
            if(String.isNotBlank(saasCriteria1)){
                trueupCriteria += saasCriteria1;
            }
        }
        if(provModuleConstants.containsKey('PROV_TRUEUP_FOR_EVENT_TYPES_CRITERIA2')){
            String saasCriteria2 = provModuleConstants.get('PROV_TRUEUP_FOR_EVENT_TYPES_CRITERIA2');
            if(String.isNotBlank(saasCriteria2)){
                trueupCriteria += ' '+saasCriteria2;
            }
        }
        if (String.isNotBlank(trueupCriteria)){
            return '('+trueupCriteria+')';
        }else{
            return trueupCriteria;
        }
    }
    
    global static String getWelcomeEmailCriteriaProduct(){
        Map<String, String> provModuleConstants = SBSettingsHelper.fetchSBConstant(PROVISIONING_MODULE);
        String welcomeEmailCriteria = '';
        if(provModuleConstants.containsKey('ENTITLEMENT_WELCOME_EMAIL_CRITERIA_PROD1')){
            String saasCriteria1 = provModuleConstants.get('ENTITLEMENT_WELCOME_EMAIL_CRITERIA_PROD1');
            if(String.isNotBlank(saasCriteria1)){
                welcomeEmailCriteria += saasCriteria1;
            }
        }
        if(provModuleConstants.containsKey('ENTITLEMENT_WELCOME_EMAIL_CRITERIA_PROD2')){
            String saasCriteria2 = provModuleConstants.get('ENTITLEMENT_WELCOME_EMAIL_CRITERIA_PROD2');
            if(String.isNotBlank(saasCriteria2)){
                welcomeEmailCriteria += ' '+saasCriteria2;
            }
        }
        if (String.isNotBlank(welcomeEmailCriteria)){
            return '('+welcomeEmailCriteria+')';
        }else{
            return welcomeEmailCriteria;
        }
    }
    
    global static String getWelcomeEmailCriteriaTIMS(){
        Map<String, String> provModuleConstants = SBSettingsHelper.fetchSBConstant(PROVISIONING_MODULE);
        String welcomeEmailCriteria = '';
        if(provModuleConstants.containsKey('ENTITLEMENT_WELCOME_EMAIL_CRITERIA_TIMS1')){
            String saasCriteria1 = provModuleConstants.get('ENTITLEMENT_WELCOME_EMAIL_CRITERIA_TIMS1');
            if(String.isNotBlank(saasCriteria1)){
                welcomeEmailCriteria += saasCriteria1;
            }
        }
        if(provModuleConstants.containsKey('ENTITLEMENT_WELCOME_EMAIL_CRITERIA_TIMS2')){
            String saasCriteria2 = provModuleConstants.get('ENTITLEMENT_WELCOME_EMAIL_CRITERIA_TIMS2');
            if(String.isNotBlank(saasCriteria2)){
                welcomeEmailCriteria += ' '+saasCriteria2;
            }
        }
        if (String.isNotBlank(welcomeEmailCriteria)){
            return '('+welcomeEmailCriteria+')';
        }else{
            return welcomeEmailCriteria;
        }
    }
    
}
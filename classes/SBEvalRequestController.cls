/**
* This class is used to extend Eval request
*
* @author  Rishu Garg
* @version 1.0
* @since   2020-05-15 
*/
public without sharing class SBEvalRequestController {
    public SBEvalRequestController() {}
    public SBEvalRequestController(ApexPages.StandardController controller) {}
    public SBEvalRequestController(ApexPages.StandardSetController stdSetController) {}
    public static String SRIAL_NUM_TEN_GRP_SEPERATOR = ':::::';

    @AuraEnabled
    public static List<Map<String,Object>> getEvalProductList() {

        List<Map<String,Object>> ccProductOptionList = new List<Map<String,Object>>();

        List<ccrz__E_Product__c> trialCCProductList = 
            [SELECT Id, Name, ccrz__SKU__c, Source_Product__c  
            FROM ccrz__E_Product__c Where Source_Product__r.Is_Trial_SKU__c = true];
        for(ccrz__E_Product__c trialCCProduct : trialCCProductList){
            Map<String,Object> ccProductOptionObj = new Map<String,Object>();
            ccProductOptionObj.put('label', trialCCProduct.Name);
            ccProductOptionObj.put('value', trialCCProduct.ccrz__SKU__c); 
            ccProductOptionList.add(ccProductOptionObj);  
        }
        return ccProductOptionList;
    }


    @AuraEnabled
    public static Map<String,Object> getEvalRequestProductList(String req) {

        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(req);
        System.debug('reqData..'+reqData);
        String evalReqId = String.valueOf(reqData.get('evalReqId'));
        Map<String,Object> res = new Map<String,Object>();
        res.put('Status',true);

        List<SSCCProductModel> products  = new List<SSCCProductModel>();
        List<Eval_Product__c> evalProductList = 
            [SELECT Id, Name, Eval_Request__c, Product_Code__c, Quantity__c FROM Eval_Product__c
            WHERE Eval_Request__c=: evalReqId];
        for(Eval_Product__c evalProductObj : evalProductList){
            String evalSku = evalProductObj.Product_Code__c;
            SSCCProductModel productObj = new SSCCProductModel();
            productObj.sku = evalSku;
            productObj.quantity = Integer.valueOf(evalProductObj.Quantity__c);
            products.add(productObj);
        }
        res.put('products',products);
        return res;
    }


    @AuraEnabled
    public static String saveEvalReqExt(String req){
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(req);
        System.debug('reqData..'+reqData);
        String evalReqId = String.valueOf(reqData.get('evalReqId'));
        String extnTerm = String.valueOf(reqData.get('extnTerm'));
        String extnReason = String.valueOf(reqData.get('extnReason'));
        String productsStr = String.valueOf(reqData.get('products'));
        
        List<SSCCProductModel> products = (List<SSCCProductModel>) JSON.deserialize(productsStr, List<SSCCProductModel>.class);
        System.debug('products..'+products);
        Map<String,Object> res = new Map<String,Object>();
        res.put('Status',true);

        SSSubscriptionServiceExtensionModels.RequestModel reqModal = new SSSubscriptionServiceExtensionModels.RequestModel();
        reqModal.evalReqId = evalReqId;
        reqModal.reason = extnReason;
        reqModal.transactionType = 'Extend';
        if(String.isNotBlank(extnTerm)) {
            reqModal.extensionTerm = Integer.valueOf(extnTerm);
        }
        
        /*
        if(String.isNotBlank(extnQuantitiy)){
            List<SSCCProductModel> products  = new List<SSCCProductModel>();
            List<Eval_Product__c> evalProductList = 
                [SELECT Id, Name, Eval_Request__c, Product__c, Quantity__c FROM Eval_Product__c
                WHERE Eval_Request__c=: evalReqId];
            for(Eval_Product__c evalProductObj : evalProductList){
                String evalSku = evalProductObj.Product__c;
                SSCCProductModel productObj = new SSCCProductModel();
                productObj.sku = evalSku;
                productObj.quantity = Integer.valueOf(extnQuantitiy);
                products.add(productObj);
            }
            reqModal.products = products;
        }
        */
        reqModal.products = products;

        System.debug('reqModal..'+reqModal);

        SSSubscriptionServiceModels.ResponseModel resModal = SSTrialSubscriptionExtendService.amendExtendTrailSubscription(reqModal);
        System.debug('resModal..'+resModal);
        res.put('Status',resModal.status);
        res.put('msg',resModal.message);

        /*
        Savepoint sp = Database.setSavepoint();
        try{
            // Updating Eval serial Number for Eval product
            Date newSerialExpirationDate;
            List<Eval_Serial_Number__c> evalRequestSerialNoList = 
                [Select Id, License_Expiry_Date__c 
                From Eval_Serial_Number__c 
                Where Eval_Request__c =: evalReqId];
            if(!evalRequestSerialNoList.isEmpty()){
                for(Eval_Serial_Number__c evalRequestSerialNo : evalRequestSerialNoList){
                    if(evalRequestSerialNo.License_Expiry_Date__c == null)
                        newSerialExpirationDate = Date.today().addDays(Integer.valueOf(extnTerm));
                    else
                        newSerialExpirationDate = evalRequestSerialNo.License_Expiry_Date__c.addDays(Integer.valueOf(extnTerm));
                    evalRequestSerialNo.License_Expiry_Date__c = newSerialExpirationDate;
                }
                update evalRequestSerialNoList;
            }

            // Updating Eval request
            Date newExpirationDate;
            Eval_Request__c evalReqObj = 
                [Select Id,Expiration_Date__c,Approval_Status__c, Original_Expiry_Date__c 
                From  Eval_Request__c
                Where Id=: evalReqId limit 1];
            if(evalReqObj.Expiration_Date__c != null){
                newExpirationDate = evalReqObj.Expiration_Date__c.addDays(Integer.valueOf(extnTerm));
            }else if(evalReqObj.Original_Expiry_Date__c != null){
                newExpirationDate = evalReqObj.Original_Expiry_Date__c.addDays(Integer.valueOf(extnTerm));
            }else{
                newExpirationDate = Date.today().addDays(Integer.valueOf(extnTerm));   
            }
            evalReqObj.Expiration_Date__c = newExpirationDate;  
            evalReqObj.Approval_Status__c = 'Approved';
            evalReqObj.Eval_Status__c = SSConstants.EVAL_STATUS_IN_EVAL_EXTN;

            // Creating Eval ext request
            Eval_Extn_Request__c evalExtRequest = new Eval_Extn_Request__c();
            evalExtRequest.Extn_Reason__c = extnReason;
            evalExtRequest.Eval_Request__c = evalReqId;
            evalExtRequest.Extn_Term__c = extnTerm;
            evalExtRequest.New_Expiry_Date__c = newSerialExpirationDate;
            evalExtRequest.Approval_Status__c =SSEvalRequestHelper.EVAL_REQUEST_INITIAL_STATUS;
            
            //evalExtRequest.Approval_Status__c = 'Approved';
            insert evalExtRequest;

            // Updating Trail Subscription Date
            List<ccrz__E_Subscription__c> evalCCSubscriptionList = 
                [Select Id,ccrz__InstallmentLastDate__c
                From ccrz__E_Subscription__c 
                Where Eval_Request__c =: evalReqId];
            for(ccrz__E_Subscription__c evalCCSubscription : evalCCSubscriptionList){
                DateTime newCCSubInstallmentData = evalCCSubscription.ccrz__InstallmentLastDate__c.addDays(Integer.valueOf(extnTerm));
                evalCCSubscription.ccrz__InstallmentLastDate__c = newCCSubInstallmentData;
            }
            if(!evalCCSubscriptionList.isEmpty()){
                update evalCCSubscriptionList;
            }

            // Updating Entitilement End Date
            List<Entitlement> evalEntitlements =   
                [SELECT Id, EndDate,Version_Number__c,Serial_Number__c,Business_Unit__c, 
                CC_Subscription__r.ccrz__SubscriptionProduct__r.Source_Product__r.Tenant_Group__c 
                FROM Entitlement
                Where Eval_Request__c =: evalReqId];
            Map<String, List<Entitlement>> serNum_TenGrp_Ents = new Map<String, List<Entitlement>>();
            for(Entitlement evalEntitlement : evalEntitlements){
                String serNum_TenGrp = evalEntitlement.Serial_Number__c+SRIAL_NUM_TEN_GRP_SEPERATOR+evalEntitlement.CC_Subscription__r.ccrz__SubscriptionProduct__r.Source_Product__r.Tenant_Group__c;
                if(!serNum_TenGrp_Ents.containsKey(serNum_TenGrp)){
                    serNum_TenGrp_Ents.put(serNum_TenGrp, new List<Entitlement>());
                }
                serNum_TenGrp_Ents.get(serNum_TenGrp).add(evalEntitlement);
                Date newEntitlementEndDate = evalEntitlement.EndDate.addDays(Integer.valueOf(extnTerm));
                if(newExpirationDate < newEntitlementEndDate){
                    newExpirationDate = newEntitlementEndDate;
                }
                evalEntitlement.EndDate = newEntitlementEndDate; 
            }
            
            //Getting the max date from Entitlements
            evalReqObj.Expiration_Date__c = newExpirationDate;  
            update evalReqObj;
            
            List<SBProvisioningService.ProvisioningEventModel> azureProvisioningEvents = new List<SBProvisioningService.ProvisioningEventModel>();
            for(String key: serNum_TenGrp_Ents.keySet()){
                List<String> entIdsLocal = new List<String>();
                Entitlement entMain = new Entitlement();
                List<Entitlement> ents = serNum_TenGrp_Ents.get(key);
                if(ents.size() > 0){
                    entMain = ents.get(0);
                    List<String> serialNumTenantGrp = key.split(SRIAL_NUM_TEN_GRP_SEPERATOR);
                    String tenantGroup = '';
                    if(serialNumTenantGrp.size() > 0){
                        tenantGroup = serialNumTenantGrp.get(1);
                    }
                    azureProvisioningEvents.add(new SBProvisioningService.ProvisioningEventModel(tenantGroup, entMain.Business_Unit__c, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_TRIAL_EXTENSION, ents, null));
                }
            }

            // Publishing event
            if(!evalEntitlements.isEmpty()){
                update evalEntitlements;
                if(!azureProvisioningEvents.isEmpty()){
                    for(SBProvisioningService.ProvisioningEventModel model: azureProvisioningEvents){
                        System.debug('SBEvalRequestController: Eval Extension: Ent Provision Event: '+model);
                        SBProvisioningHelper.publishAzureServiceBusEvent(JSON.serialize(model), null);
                    }
                }
            }
        }catch(DmlException dmlExp){
            System.debug('SBEvalRequestController:saveEvalReqExt.'+dmlExp);
            Database.rollback(sp);
            res.put('Status',false);
            res.put('msg',dmlExp.getdmlMessage(0));     
        }
        catch(Exception e){
            System.debug('SBEvalRequestController:saveEvalReqExt.'+e);
            Database.rollback(sp);
            res.put('Status',false);
            res.put('msg',e.getMessage());     
        }
        */
        return JSON.serializePretty(res);
    } 

    @AuraEnabled
    public static List<Map<String, String>> getAccRecordTypes(String req){
        
        List<String> names = new List<String>();
        List<RecordTypeInfo> infos = Schema.Account.getSObjectType().getDescribe().getRecordTypeInfos();
        if (infos.size() > 1) {
            for (RecordTypeInfo i : infos) {
                if (i.isAvailable() && !i.isMaster())
                    names.add(i.getName());
            }
        } 
        else names.add(infos[0].getName());
        String sobjectName  = 'Account';
        List<RecordType> recordtypes  = Database.query('SELECT Id, Name FROM RecordType Where SobjectType =:sobjectName  AND Name IN:names');
        List<Map<String, String>> recordTypeList = new List<Map<String, String>>();
        for(RecordType rt : recordtypes){
            Map<String, String> recordtypemap = new Map<String, String>();
            recordtypemap.put('label',rt.Name);
            recordtypemap.put('value',rt.Id);
            recordTypeList.add(recordtypemap);
        }        
        return recordTypeList;
    }

     @AuraEnabled
    public static String checkContactAttached(String req){
        // obsolete method called from SBChangeAccount which is being removed as part of response deprecation 
        return '';
    }

    @AuraEnabled
    public static String updateResponseAccount(String req){
        // obsolete method called from SBChangeAccount which is being removed as part of response deprecation 
        return '';
    }
    
    @AuraEnabled
    public static List<ListView> getListViews() {
        List<ListView> listviews =
            [SELECT Id, Name FROM ListView WHERE SobjectType = 'Eval_Request__c'];
    
        // Perform isAccessible() check here
        return listviews;
    }
    
    @AuraEnabled
    public static String createNewEvalRequestInternal(String request){
        SSEvalRequestHelper.EvalReqModel req = (SSEvalRequestHelper.EvalReqModel)JSON.deserialize(request, SSEvalRequestHelper.EvalReqModel.class);
        SSEvalRequestHelper.SSEvalRequestResponse resp = SSEvalRequestHelper.createEvalRequestAndTrialSubs(req);
        return JSON.serializePretty(resp);
    }

	
    @AuraEnabled
    public static String createTrialSubscForOffBoarded(String selectedProducts){
        List<SSEvalRequestHelper.EvalReqOffboardedProductModel> products = (List<SSEvalRequestHelper.EvalReqOffboardedProductModel>)JSON.deserialize(selectedProducts, List<SSEvalRequestHelper.EvalReqOffboardedProductModel>.class);
        List<SSEvalRequestHelper.EvalReqOffboardedTrialSubsModel> resp = SSEvalRequestHelper.createTrialSubscriptionsForOffboarded(products);
        return JSON.serializePretty(resp);
    }
    
    
    @AuraEnabled
    public static String getOffboardedProductsOfEvalRequest(String evalRequestId){
        List<SSEvalRequestHelper.EvalReqOffboardedProductModel> respData = new List<SSEvalRequestHelper.EvalReqOffboardedProductModel>();
        List<Entitlement> ents = [SELECT Id, Fulfillment_Status__c, Product__c , Quantity__c , Opportunity__c,
                                 Eval_Request__c , Tenant_ID__c, AccountId, Product__r.StockKeepingUnit , Product__r.Name, 
                                 Eval_Request__r.Ship_To_Contact__c, Account.Name, Lead__c ,
                                 CC_Subscription__r.ccrz__InstallmentAddress__c, CC_Subscription__r.ccrz__OrderAddress__c,
                                 StartDate, EndDate, Eval_Request__r.Ship_To_Contact__r.Name, Serial_Number__c    
                                 FROM Entitlement WHERE Eval_Request__c =: evalRequestId AND Fulfillment_Status__c = 'Offboarded'];
        
        for(Entitlement ent: ents){
            SSEvalRequestHelper.EvalReqOffboardedProductModel prodModel = new SSEvalRequestHelper.EvalReqOffboardedProductModel();
            prodModel.name = ent.Product__r.Name;
            prodModel.productId = ent.Product__c;
            prodModel.productSKU = ent.Product__r.StockKeepingUnit;
            prodModel.quantity = ent.Quantity__c;
            prodModel.opportunityId = ent.Opportunity__c;
            prodModel.responseId = null;	
            prodModel.contactId = ent.Eval_Request__r.Ship_To_Contact__c;
            prodModel.contactUrl = SSUtil.getSObjectUrl(ent.Eval_Request__r.Ship_To_Contact__c);
            prodModel.accountId = ent.AccountId;
            prodModel.accountName = ent.Account.Name;
            prodModel.accountUrl = SSUtil.getSObjectUrl(ent.AccountId);
            prodModel.leadId = ent.Lead__c;
            prodModel.endDate = ent.EndDate;
            prodModel.startDate = ent.StartDate;
            prodModel.serialNumber = ent.Serial_Number__c;
            prodModel.tenantId = ent.Tenant_ID__c;
            prodModel.contactName = ent.Eval_Request__r.Ship_To_Contact__r.Name;
            if(String.isNotBlank(ent.CC_Subscription__r.ccrz__InstallmentAddress__c)){
                prodModel.contactAddressId = ent.CC_Subscription__r.ccrz__InstallmentAddress__c;
            }else{
                prodModel.contactAddressId = ent.CC_Subscription__r.ccrz__OrderAddress__c;
			}
            respdata.add(prodModel);
        }
        return JSON.serializePretty(respdata);
    }
    
    @AuraEnabled
    public static String getStateCountyInfo(String req) {
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(req);
        System.debug('reqData..'+reqData);
        String stateId = String.valueOf(reqData.get('stateId'));
        String countryId = String.valueOf(reqData.get('countryId'));

        Map<String,Object> res = new Map<String,Object>();
        res.put('Status',true);
        res.put('countryCode', '');
        res.put('stateCode', '');
        if(String.isNotBlank(countryId)){
            List<Country__c> countryList = [SELECT Id, Name, Country_Code__c FROM Country__c Where Id=: countryId];
            if(!countryList.isEmpty()){
                String code = countryList.get(0).Country_Code__c;
                res.put('countryCode', code);
            }
        }
        if(String.isNotBlank(stateId)){
            List<State__c> stateList = [SELECT Id, Name, VAL__c FROM State__c Where Id=: stateId];
            if(!stateList.isEmpty()){
                String code = stateList.get(0).VAL__c;
                res.put('stateCode', code);
            }
        }
        return JSON.serializePretty(res);
    }   

    @AuraEnabled
    public static String getDummyContactInfo() {
        String DUMMY_CONTACT_NAME = 'Default_SS_Contact Do_Not_Touch';
        String contactId = '';
        Map<String,Object> res = new Map<String,Object>();
        res.put('Status',true);
        //List<Contact> contactList = [Select Id From Contact Where Name=:DUMMY_CONTACT_NAME LIMIT 1];
        List<Contact> contactList = [Select Id From Contact Where Country__c != null AND State__c != null order by createddate desc LIMIT 1];
        if(!contactList.isEmpty()){
            contactId =  contactList.get(0).Id;
        }
        return contactId;
    }   

}
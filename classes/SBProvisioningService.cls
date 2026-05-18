global without sharing class SBProvisioningService implements ISBProvisioningService {
    
    global class ProvisioningEventModel{
        global String tenantGroup {set; get;}
        global String businessUnit {set; get;}
        global String eventType {set; get;}
        global List<String> entitlementIdList {set; get;}
        global String serialNumber {set; get;}
        global String entitlementService {set; get;}
        global String productProvisioningService {set; get;}
        global String provisioningRequestId {set; get;}
        global String activityId {set; get;}
        global String xRefId {set; get;}
        global String activityUrl {set; get;}
        global Boolean isTIMSLicensing {set; get;}
        global Boolean isTrial {set; get;}
        
        
        global ProvisioningEventModel(String tenantGroup, String businessUnit, String provisioningEventType, List<Entitlement> entitlementList,
                                     String productProvisioningService, Boolean isTims){
            this.setupModel(tenantGroup, businessUnit, provisioningEventType, entitlementList,
                                     productProvisioningService, isTims, '', '');
        }
        
        
        global ProvisioningEventModel(String tenantGroup, String businessUnit, String provisioningEventType, List<Entitlement> entitlementList,
                                     String productProvisioningService, Boolean isTims, String activityId, String xRefId){
            this.setupModel(tenantGroup, businessUnit, provisioningEventType, entitlementList,
                                     productProvisioningService, isTims, activityId, xRefId);
        }
        
        global ProvisioningEventModel(String tenantGroup, String businessUnit, String provisioningEventType, String activityId, String activityUrl,
                                     String xRefId){
            this.provisioningRequestId = SSGuidUtils.getGUID();
            this.tenantGroup = tenantGroup;
            this.businessUnit = businessUnit;
            this.eventType = provisioningEventType;
            this.activityId = activityId;
            this.activityUrl = activityUrl;
            this.xRefId = xRefId;
        }
        
        private void setupModel(String tenantGroup, String businessUnit, String provisioningEventType, List<Entitlement> entitlementList,
                                     String productProvisioningService, Boolean isTims, String activityId, String xRefId){
            this.provisioningRequestId = SSGuidUtils.getGUID();
            this.activityId = activityId;
            this.xRefId = xRefId;
            this.isTrial = false;
            String serialNumber = '';
            Double versionNumber = -1;
            Boolean useVersionNumber = false;
            Set<String> entitlementIds = new Set<String>();
            String entitlementServiceUrl = '';
            for (Entitlement ent : entitlementList) {
                entitlementIds.add(ent.Id);
                if(String.isNotBlank(ent.Serial_Number__c)){
                    serialNumber = ent.Serial_Number__c;
                }
                if(versionNumber != null && versionNumber < 0){
                    versionNumber = ent.Version_Number__c;
                    useVersionNumber = true;
                }else if(versionNumber != ent.Version_Number__c){
                    useVersionNumber = false;
                }
            }
            List<Entitlement> ents = [SELECT Id, Sales_Order__c, Eval_Request__c FROM Entitlement WHERE Id IN :entitlementIds AND (Sales_Order__c != '' OR Eval_Request__c != '')];
            if(ents.size() > 0){
                if(String.isNotBlank(ents.get(0).Eval_Request__c) && String.isBlank(ents.get(0).Sales_Order__c)){
                    this.isTrial = true;
                }
            }
            Boolean isWelcomeEmailEvent = provisioningEventType.equalsIgnoreCase(SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_WELCOME_EMAIL);
            if(isTims || isWelcomeEmailEvent){
                if(entitlementIds.size() > 0 && ents.size() > 0){
                    Entitlement ent = ents.get(0);
                    if(String.isNotBlank(ent.Sales_Order__c)){
                        if(isWelcomeEmailEvent){
                            if(isTims){
                                entitlementServiceUrl = URL.getSalesforceBaseUrl().toExternalForm() + SBEntitlementConstants.ORDER_SERVICE_URL_WELCOME_EMAIL.replaceAll('\\{orderId\\}', ent.Sales_Order__c);
                            }else{
                                entitlementServiceUrl = URL.getSalesforceBaseUrl().toExternalForm() + SBEntitlementConstants.ENTITLEMENT_SERVICE_URL + serialNumber;
                                if(useVersionNumber && versionNumber != null){
                                    try{
                                        entitlementServiceUrl += '/'+String.valueOf(versionNumber);
                                    }catch(Exception e){}
                                }
                            }
                        }else{
                            entitlementServiceUrl = URL.getSalesforceBaseUrl().toExternalForm() + SBEntitlementConstants.ORDER_SERVICE_URL.replaceAll('\\{orderId\\}', ent.Sales_Order__c);
                        }
                    }else if(String.isNotBlank(ent.Eval_Request__c)){
                        if(isWelcomeEmailEvent){
                            if(isTims){
                            	entitlementServiceUrl = URL.getSalesforceBaseUrl().toExternalForm() + SBEntitlementConstants.ORDER_SERVICE_URL_WELCOME_EMAIL.replaceAll('\\{orderId\\}', ent.Eval_Request__c);
                            }else{
                                entitlementServiceUrl = URL.getSalesforceBaseUrl().toExternalForm() + SBEntitlementConstants.ENTITLEMENT_SERVICE_URL + serialNumber;
                                if(useVersionNumber && versionNumber != null){
                                    try{
                                        entitlementServiceUrl += '/'+String.valueOf(versionNumber);
                                    }catch(Exception e){}
                                }
                            }
                        }else{
                            entitlementServiceUrl = URL.getSalesforceBaseUrl().toExternalForm() + SBEntitlementConstants.ORDER_SERVICE_URL.replaceAll('\\{orderId\\}', ent.Eval_Request__c);
                        }
                    }
                }
                if(isTims){
                    this.isTIMSLicensing = true;
                    this.tenantGroup = GlobalConstant.TENANT_GROUP_TIMS;
                }else{
                    this.isTIMSLicensing = false;
                }
            }else{
                this.isTIMSLicensing = false;
            }
            if(String.isBlank(entitlementServiceUrl)){
                entitlementServiceUrl = URL.getSalesforceBaseUrl().toExternalForm() + SBEntitlementConstants.ENTITLEMENT_SERVICE_URL + serialNumber;
                if(useVersionNumber && versionNumber != null){
                    try{
                        entitlementServiceUrl += '/'+String.valueOf(versionNumber);
                    }catch(Exception e){}
                }
            }
            if(String.isBlank(this.tenantGroup)){
                this.tenantGroup = tenantGroup;
            }     
            this.businessUnit = businessUnit;
            this.eventType = provisioningEventType;
            this.entitlementIdList = new List<String>(entitlementIds);
            this.serialNumber = serialNumber;
            this.entitlementService = entitlementServiceUrl;
            this.productProvisioningService = productProvisioningService;
        }
    }

    //Override used for handling the following Product specific Provisioning scenarios
    global Boolean publishRequest(String tenantGroup, String businessUnit, String provisioningEventType, List<Entitlement> entitlementList, Boolean isTims) {
        ProvisioningEventModel eventModel = new ProvisioningEventModel(tenantGroup, businessUnit, provisioningEventType, entitlementList, null, isTims);
        return publishRequestWithModel(eventModel);
    }
    
    global Boolean publishRequestWithModel(ProvisioningEventModel eventModel) {
        Boolean bResult = false;
        eventModel.productProvisioningService = null;
        System.debug('SBProvisioningService: publishRequestWithModel: Serial Number:');
        System.debug(eventModel.serialNumber);
        System.debug('SBProvisioningService: publishRequestWithModel: Tenant Group: ');
        System.debug(eventModel.tenantGroup);
        System.debug('SBProvisioningService: publishRequestWithModel: Business Unit: ');
        System.debug(eventModel.businessUnit);
        System.debug('SBProvisioningService: publishRequestWithModel: Event Type: ');
        System.debug(eventModel.eventType);
        System.debug('SBProvisioningService: publishRequestWithModel: Entitlement Service: ');
        System.debug(eventModel.entitlementService);
        System.debug('SBProvisioningService: publishRequestWithModel: Product Prov Service: ');
        System.debug(eventModel.productProvisioningService);
        System.debug('SBProvisioningService: publishRequestWithModel: Activity Id: ');
        System.debug(eventModel.activityId);
        System.debug('SBProvisioningService: publishRequestWithModel: Activity Url: ');
        System.debug(eventModel.activityUrl);
        String finalPayload = JSON.serialize(eventModel, true);
        System.debug('SBProvisioningService: publishRequestWithModel: finalPayload: ');
        System.debug(finalPayload);
        
        HttpResponse httpResponse = publishMessage(finalPayload, eventModel.tenantGroup);
        
        if (httpResponse != null && httpResponse.getStatusCode() == 201){
            bResult = true;
            try{
                if(eventModel.entitlementIdList != null && eventModel.entitlementIdList.size() > 0){
                    List<String> entIds = eventModel.entitlementIdList;
                    List<Entitlement> ents = [SELECT Id, Sales_Order__c, Eval_Request__c FROM Entitlement WHERE Id IN :entIds AND (Sales_Order__c != '' OR Eval_Request__c != '')];
                    String orderId = '';
                    String evalReqId = '';
                    if(ents.size() > 0){
                        orderId = ents.get(0).Sales_Order__c;
                        evalReqId = ents.get(0).Eval_Request__c;
                    }
                    SBProvisioningEventLogService.SBProvisioningEventLogServiceModel reqMod = new SBProvisioningEventLogService.SBProvisioningEventLogServiceModel();
                    reqMod.activityId = eventModel.activityId;
                    reqMod.eventType = eventModel.eventType;
                    reqMod.payload = finalPayload;
                    reqMod.provisioningRequestId = eventModel.provisioningRequestId;
                    reqMod.xRefId = eventModel.xRefId;
                    reqMod.orderId = orderId;
                    reqMod.evalReqId = evalReqId;
                    String reqBody = JSON.serialize(reqMod);
            		SSUtil.makeHttpRequest(reqBody, 'POST', 'provisioningEventLog');
                }
            }catch(Exception e){}
        }else{ 
            throw new SBException('Provisioning failure ' + httpResponse.getBody());
        }
        
        return bResult;
    } 
    
    
    global static HttpResponse publishMessage(String message, String tenantGroup) {
        Http http = new Http();
        HttpRequest httpRequest = new HttpRequest();
        HttpResponse httpResponse = new HttpResponse();
        List<SB_Rest_Service_Setting__mdt> sbRestServices = [SELECT End_Point__c, HttpMethod__c, Access_Key_Name__c, Access_Key__c, 
            Base_Domain__c FROM SB_Rest_Service_Setting__mdt WHERE MasterLabel = 'Azure Service Bus Event'];
        if(sbRestServices.size() > 0){
            SB_Rest_Service_Setting__mdt sbRestService = sbRestServices.get(0);
            String sharedAccessKeyName = sbRestService.Access_Key_Name__c;
            String sharedAccessKey = sbRestService.Access_Key__c;
            String serviceBusURL = sbRestService.Base_Domain__c+sbRestService.End_Point__c;
            Long expiryEpoch = ((DateTime.now().getTime()) / 1000) + 3600;
            String data = EncodingUtil.urlEncode(serviceBusURL, 'UTF-8') + '\n' + String.valueOf(expiryEpoch);
    
            Blob algorithm = Crypto.generateMac('hmacSHA256', Blob.valueOf(data), Blob.valueOf(sharedAccessKey));
            // algorithm.update(data);
    
            String signature = EncodingUtil.base64Encode(algorithm);
            String finalToken = 'SharedAccessSignature sr=' + EncodingUtil.urlEncode(serviceBusURL, 'UTF-8') + '&sig=' + EncodingUtil.urlEncode(signature, 'UTF-8') + '&se=' + EncodingUtil.urlEncode(String.valueOf(expiryEpoch), 'UTF-8') + '&skn=' + EncodingUtil.urlEncode(sharedAccessKeyName, 'UTF-8');
    
            httpRequest.setEndpoint(serviceBusURL);
            httpRequest.setMethod('POST');
            // sending a string, and content type doesn't seem to matter here
            httpRequest.setHeader('Content-Type', 'application/json');
            if(String.isNotBlank(tenantGroup)){
                httpRequest.setHeader('tenantGroup', tenantGroup);
            }
            httpRequest.setHeader('Authorization', finalToken);
            httpRequest.setBody(message);
            if(!Test.isRunningTest()){
                httpResponse = http.send(httpRequest);
            }else{
                httpResponse = new HttpResponse();
                httpResponse.setStatusCode(201);
            }
            System.debug(httpResponse.getStatusCode());
            System.debug(httpResponse.getBody());
        }
        return httpResponse;
    }
}
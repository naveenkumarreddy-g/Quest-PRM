public with sharing class SBTrialConversionController {

    @AuraEnabled(cacheable = false)
    public static List<EvalWrapper> getTrailEntitlements(ButtonGroupWrapper btnWrp) {
        System.debug('btnWrp..'+btnWrp);
        List<Entitlement> entitlements = queryEntitlements(btnWrp);
        return getEvalWrappers(entitlements);
    }

    @AuraEnabled(cacheable = false)
    public static List<Entitlement> queryEntitlements(ButtonGroupWrapper btnWrp){
        Opportunity opp = btnWrp.opportunity;
        Id accountId  =  opp.AccountId;
        String searchTerm = btnWrp.searchTerm;
        String FULFILLMENT_STATUS_OFFBOARDED = 'Offboarded';
        System.debug('accountId: '+accountId);
        String query = '';
        query += getEntitlementsBaseQuery();
        query = query + ' WHERE AccountId =:accountId';
        if(String.isNotBlank(searchTerm)){
            searchTerm = searchTerm.trim();
            //searchTerm = '%'+searchTerm+'%';
            query = query + ' AND Eval_Request__r.Ship_To_Contact__r.Email = :searchTerm';
        }
        
        query += ' AND Is_Trial__c = TRUE AND Product__c != NULL AND Fulfillment_Status__c !=:FULFILLMENT_STATUS_OFFBOARDED ';
        //query += ' ORDER BY Serial_Number__c, Createddate asc ';
        query += ' ORDER BY Createddate desc ';
        System.debug('query: '+query);
        List<Entitlement> entitlements = Database.query(query);
        return entitlements;
    }

    public static String getEntitlementsBaseQuery(){
        return 'SELECT Id,Name,' +
                'AccountId,'+
                'StartDate,' +
                'EndDate,' +
                'Product__c,' +
                'Product__r.ProductCode,' +
            	'Product__r.Description,' +
                'Product__r.Product_Group__c,' +
                'Serial_Number__c,' +
                'Tenant_Id__c,' +
                'Opportunity__c,' +
                'Eval_Request__c,' +
                'Eval_Request__r.Name,'+
                'Eval_Request__r.Eval_Status__c,'+
                'Quantity__c,' +
                'Status,' +
                'Entitlement_Group_Id__c,'+
                'CC_Subscription__c, '+
                'CC_Subscription__r.Name, '+
                'Account.Name '+
                ' FROM Entitlement';
    }
    public static List<EvalWrapper> getEvalWrappers(List<Entitlement> entitlements){
        Map<String,List<Entitlement>> groupEntitlementMap = new Map<String,List<Entitlement>>();
        List<EvalWrapper> evalWraps = new List<EvalWrapper>();
        Map<String,String> serialTenantMap = new Map<String,String>();
        Map<String,String> accountNameMap = new Map<String,String>();
        Map<String,String> contactNameMap = new Map<String,String>();
        groupEntitlementMap = getGroupEntitlementMap(entitlements,groupEntitlementMap,serialTenantMap, accountNameMap, contactNameMap);
        System.debug('serialTenantMap size: '+serialTenantMap.size());
        /*
        for(String serialNumber: serialTenantMap.keySet()){
            System.debug('serialNumber: '+serialNumber);
            if(serialTenantMap.containsKey(serialNumber)){
                System.debug('MktpQuoteRelatedListBtnGrpCtrlAE:getEvalWrappers:serialNumber value'+serialTenantMap.get(serialNumber));
            }
        }
        */

        List<Entitlement> paidEntitlements = [SELECT Id, Serial_Number__c FROM Entitlement WHERE Is_Trial__c = false AND Serial_Number__c IN: serialTenantMap.keySet()];
        for (Entitlement paidEntitlement : paidEntitlements) {
            groupEntitlementMap.remove(paidEntitlement.Serial_Number__c);
            serialTenantMap.remove(paidEntitlement.Serial_Number__c);
        }
        for(String serialNumber: groupEntitlementMap.keySet()){
            if(!String.isBlank(serialNumber)){
                EvalWrapper wrap = new EvalWrapper();
                wrap.entSerialNumber = serialNumber;
                wrap.evalModels = getEvalModels(groupEntitlementMap.get(serialNumber));
                wrap.entTenantId = serialTenantMap.get(serialNumber);
                wrap.entAccountName = accountNameMap.get(serialNumber);
                wrap.entContactName = contactNameMap.get(serialNumber);
                evalWraps.add(wrap);
                System.debug('wrap: '+wrap);
            }
        }
        return evalWraps ;
    }

    public static Map<String,List<Entitlement>> getGroupEntitlementMap(List<Entitlement> entitlements,Map<String,List<Entitlement>> groupEntitlementMap,Map<String,String> serialTenantMap, Map<String,String> accountNameMap, Map<String,String> contactNameMap){
        String currentId = '';
        String previousId = '';
        String currentTenant = '';
        String previousTenant = '';
        String previousAcc = '';
        String previousContact = '';
        List<Entitlement> entitlementsForMap = new List<Entitlement>();
        for (Entitlement ent : entitlements) {
            currentId = ent.Serial_Number__c;
            currentTenant = ent.Tenant_Id__c;
            if (String.isBlank(previousId) || currentId == previousId) {
                entitlementsForMap.add(ent);
            }
            if (!String.isBlank(previousId) && currentId != previousId) {
                groupEntitlementMap.put(previousId, entitlementsForMap);
                serialTenantMap.put(previousId,previousTenant);
                accountNameMap.put(previousId, previousAcc);
                contactNameMap.put(previousId, previousContact);
                entitlementsForMap = new List<Entitlement>();
                entitlementsForMap.add(ent);
            }
            previousId = ent.Serial_Number__c;
            previousTenant = ent.Tenant_Id__c;
            previousAcc = ent.Account.Name;
            previousContact = '';
        }
        if (!String.isBlank(previousId)) {
            groupEntitlementMap.put(previousId, entitlementsForMap);
            serialTenantMap.put(previousId,previousTenant);
            accountNameMap.put(previousId, previousAcc);
            contactNameMap.put(previousId, previousContact);
        }
        return groupEntitlementMap;
    }

    public static List<SBTrialConversionModel> getEvalModels(List<Entitlement> entitlements){
        List<SBTrialConversionModel> evals = new  List<SBTrialConversionModel>();
        for(Entitlement ent: entitlements){
            evals.add(generateSBTrialConversionModel(ent));
        }
        return evals;
    }

    public static SBTrialConversionModel generateSBTrialConversionModel(Entitlement entitlement){
        SBTrialConversionModel tcm = new SBTrialConversionModel();
        tcm.id = entitlement.Id;
        tcm.name = entitlement.Name;
        tcm.productId = entitlement.Product__c;
        tcm.productCode = entitlement.Product__r.ProductCode;
        tcm.productGroup = entitlement.Product__r.Product_Group__c;
        tcm.serialNumber = entitlement.Serial_Number__c;
        tcm.tenantId = entitlement.Tenant_Id__c;
        tcm.opportunityId = entitlement.Opportunity__c;
        tcm.accountId = entitlement.AccountId;
        tcm.evalRequest = entitlement.Eval_Request__c;
        tcm.status = entitlement.Status;
        tcm.entitlementGroupId = entitlement.Entitlement_Group_Id__c;
        tcm.startDate = entitlement.StartDate;
        tcm.endDate = entitlement.EndDate;
        tcm.selectedEntitlement = false;
        tcm.evalRequestName = entitlement.Eval_Request__r.Name;
        tcm.evalRequestStatus = entitlement.Eval_Request__r.Eval_Status__c;
        tcm.email = '';	
        tcm.quantity = Integer.valueOf(entitlement.Quantity__c);
        tcm.subscriptionId = entitlement.CC_Subscription__c;
        tcm.subscriptionName = entitlement.CC_Subscription__r.Name;
        tcm.productDescription = entitlement.Product__r.Description;
        return tcm;
    }
    public class EvalWrapper{
        @AuraEnabled public String entSerialNumber {get;set;}
        @AuraEnabled public String entTenantId {get; set;}
        @AuraEnabled public String entAccountName {get; set;}
        @AuraEnabled public String entContactName {get; set;}
        @AuraEnabled public List<SBTrialConversionModel> evalModels {get; set;}
    }

    @AuraEnabled(cacheable = false)
    public static ButtonGroupWrapper getButtonGroupWrapper(Id oppId) {
        Opportunity opp = new Opportunity();
        ButtonGroupWrapper btnWrapper = new ButtonGroupWrapper();
        opp =  [SELECT Id,
                Name,
                AccountId,
                Ship_to_Contact__r.Email,
                IsClosed
                FROM Opportunity where Id = :oppId];
        btnWrapper.opportunity = opp;
        btnWrapper.isNew = !opp.IsClosed  ? true : false;
        btnWrapper.isQuoteCreatable = getAccesstoQuote();
        btnWrapper.searchTerm = opp.Ship_to_Contact__r.Email;
        System.debug('btnWrapper: ' + btnWrapper);
        return btnWrapper;
    }

    public static Boolean getAccesstoQuote() {
        Schema.DescribeSObjectResult quoteDescribe = SBQQ__Quote__c.sObjectType.getDescribe();
        if(UserInfo.isCurrentUserLicensed('SBQQ') && quoteDescribe.isCreateable()){
            return true;
        }
        return false;
    }

    public class ButtonGroupWrapper{
        @AuraEnabled public Opportunity opportunity {get;set;}
        @AuraEnabled public Integer quoteCount {get;set;}
        @AuraEnabled public Boolean isQuoteCreatable {get;set;}
        @AuraEnabled public Boolean isNew {get;set;}
        @AuraEnabled public Boolean isRepExists {get;set;}
        @AuraEnabled public String cloudRepErrorMsg {get;set;}
        @AuraEnabled public String countErrorMsg {get;set;}
        @AuraEnabled public String searchTerm {get;set;}

    }

    @AuraEnabled
    public static List<Map<String,Object>> getSelectedProductList(String req) {
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(req);
        System.debug('reqData..'+reqData);
        List<String> entitlementIds = String.valueOf(reqData.get('entitlementIds')).split(',');

        List<Entitlement> selectedEntitlements  =[
            SELECT Id, Name, Opportunity__c, Product__c, Product__r.ProductCode From Entitlement
            Where Id IN: entitlementIds
        ];
        
        List<String> productSkuList = new List<String>();
        for(Entitlement selectedEntitlement : selectedEntitlements){
            productSkuList.add(selectedEntitlement.Product__r.ProductCode);
        } 
    
       List<Product2> trialCCProductList = 
            [SELECT Id, Name, ProductCode, Eval_Product_Code__c,Description  
            FROM  Product2 Where ProductCode IN: productSkuList AND IsActive = true];
        List<Map<String,Object>> ccProductOptionList = new List<Map<String,Object>>();
        for(Product2 trialCCProduct : trialCCProductList){
            Map<String,Object> ccProductOptionObj = new Map<String,Object>();
            ccProductOptionObj.put('label', trialCCProduct.Name+ ' (' + trialCCProduct.ProductCode +', '+ trialCCProduct.Description + ')');
            ccProductOptionObj.put('value', trialCCProduct.Id); 
            ccProductOptionList.add(ccProductOptionObj);  
        }
        return ccProductOptionList;
    }
}
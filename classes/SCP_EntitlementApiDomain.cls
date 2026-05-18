/**
 * @description: Built for the service cloud project, this class
 *               contains all of the custom Dto classes for the 
 *               Entitlement api integrations.  It also has the 
 *               business logic for loading the dto's per the 
 *               api payload spec
 *                    
**/
public inherited sharing class SCP_EntitlementApiDomain {
    /**
    * @description Internal custom exception used by this class for errors
    */
    public class ApiException extends Exception {}
    public class ApiNoRecordFoundException extends Exception {}
    
    /**
    * @description: Dto for the entitlement check details
    *               of one case
    **/
    public class EntitlementCheckDto {
        public String contactId {get;set;}
        public String accountId {get;set;}
        public String productId {get;set;}
        public String severity {get;set;}
        public String assetNumber {get;set;}
        public String endUserAccountId {get;set;}
        List<String> queryParams{get;set;}
        
        public EntitlementCheckDto(Case cse){
            this.queryParams = new List<String>();

            if(String.IsNotBlank(cse?.Contact?.Siebel_Row_Id__c)) {
                this.contactId = cse.Contact.Siebel_Row_Id__c;
                this.queryParams.add('contactId=' + EncodingUtil.urlEncode(this.contactId, 'UTF-8'));
            }
            if(String.IsNotBlank(cse?.Account?.Siebel_Row_Id__c)) {
                this.accountId = cse.Account.Siebel_Row_Id__c;
                this.queryParams.add('accountId=' + EncodingUtil.urlEncode(this.accountId, 'UTF-8'));
            }
            if(String.IsNotBlank(cse?.SCP_Support_Product__r?.Siebel_Row_Id__c)) {
                this.productId = cse.SCP_Support_Product__r.Siebel_Row_Id__c;
                this.queryParams.add('productId=' + EncodingUtil.urlEncode(this.productId, 'UTF-8'));
            }
            if(String.IsNotBlank(cse?.SCP_End_User_Account__r?.Siebel_Row_Id__c)) {
                this.endUserAccountId = cse.SCP_End_User_Account__r.Siebel_Row_Id__c;
                this.queryParams.add('endUserAccountId=' + EncodingUtil.urlEncode(this.endUserAccountId, 'UTF-8'));
            }
            if(String.IsNotBlank(cse?.Priority)) {
                this.severity = cse.Priority;
                this.queryParams.add('severity=' + EncodingUtil.urlEncode(this.severity, 'UTF-8'));
            }
            if(String.IsNotBlank(cse?.Asset?.Name)) {
                this.assetNumber = cse.Asset.Name;
                this.queryParams.add('assetNumber=' + EncodingUtil.urlEncode(this.assetNumber, 'UTF-8'));
            }
        }

        public void validate() {
            String errors = '';
            if(String.isBlank(this.contactId)) errors+='Contact Siebel Row Id; ';
            if(String.isBlank(this.accountId)) errors+='Account Siebel Row Id; ';
            if(String.isBlank(this.productId)) errors+='Support Product Siebel Row Id; ';

            if(String.isNotBlank(errors)) {
                String errorMessage = 'Missing the following required fields: '+ errors;
                throw new SCP_EntitlementApiDomain.ApiException('SCP_EntitlementApiDomain.EntitlementCheckDto.validate: ' + errorMessage);
            }
        }
    }

    /**
    * @description: Dto for the entitlement check response
    *               details of one case
    **/
    public class EntitlementCheckResponseDto {
        public DateTime CommitTime {get;set;}   //SCP_SLA_Commit_To__c
        public Boolean Entitled {get;set;}      //SCP_Entitlement_Status__c
        public String HardFailType {get;set;}   //SCP_Hard_Fail_Type__c
        public String Region {get;set;}         //SCP_Entitlement_Region__c
        public String SupportLevel {get;set;}   //SCP_Entitlement_Level__c
        public String Status {get;set;}         //Not used
        public String UpdatedAssetId {get;set;} //AssetId
        
        public EntitlementCheckResponseDto(){}   
    }

    /***********************************
     * Dynamic SOQL Query Field Lists
     **********************************/
    // List of Case fields for dynamic query
    private List<String> CASE_FIELDS = new List<String> {
        'Id',
        'AccountId',
        'Account.Siebel_Row_Id__c',
        'AssetId',
        'Asset.Name',
        'ContactId',
        'Contact.Siebel_Row_Id__c',
        'Contact.Email',
        'Priority',
        'SCP_End_User_Account__c',
        'SCP_End_User_Account__r.Siebel_Row_Id__c',
        'SCP_Entitlement_Last_Checked__c',
        'SCP_Entitlement_Status__c',
        'SCP_SLA_Commit_To__c',
        'SCP_Support_Product__c',
        'SCP_Support_Product__r.Siebel_Row_Id__c',
        'SCP_SLA_Status__c'
    };
    /*********************************
     * End SOQL field lists
     *********************************/
    
    /*********************************
     * Constants
     ********************************/
    private final String SERVERURLNAME = 'Quest_Rest_API';
    
    /*********************************
     * Instance variables
     ********************************/
    public Id caseId;
    private Case originalCase;
    private EntitlementCheckDto entitlementCheckDto;
    private EntitlementCheckResponseDto entitlementCheckResponseDto;

    /**
    * @description public method that creates the entitlement request and response objects and updates the case
    * @params - 
    **/
    public Case makeEntitlementCheckCall() {

        generateEntitlementCheckDto();

        String endpointUrl = ServerUrl__c.getValues(this.SERVERURLNAME).ServerUrl__c +
                            '/Entitlement/ToOpenCase' +
                            '?' + 
                            String.join(this.entitlementCheckDto.queryParams,'&');

        HttpResponse response = SCP_Utilities.makeHttpCall(
            SCP_Utilities.HTTPMETHOD_GET,
            endpointUrl,
            ServerUrl__c.getValues(this.SERVERURLNAME).APIKey__c,
            null
        );
        
        this.entitlementCheckResponseDto = (EntitlementCheckResponseDto) JSON.deserialize(response.getBody(), EntitlementCheckResponseDto.class);

        return updateCaseEntitlement();
    }

    /**
    * @description Generates the request body object
    * @params - 
    **/
    private void generateEntitlementCheckDto() {
        
        this.originalCase = SCP_Utilities.getCaseByCaseId(this.caseId, this.CASE_FIELDS);

        if(this.originalCase == null) {
            throw new ApiException('SCP_EntitlementApiDomain.generateEntitlementCheckDto Error: No case found with this ID');
        }

        this.entitlementCheckDto = new EntitlementCheckDto(this.originalCase);
        this.EntitlementCheckDto.validate();
    }

    /**
    * @description Updates existing case with Entitlement Check response details
    * @params - 
    **/
    private Case updateCaseEntitlement() {
        Case cse = new Case();
        cse.Id = this.caseId;

        String newStatus = parseEntitlementStatus(this.entitlementCheckResponseDto.Entitled);
        cse.SCP_Entitlement_Status__c = newStatus;

        DateTime newCommitTime = this.entitlementCheckResponseDto.CommitTime;

        //If first time checking, set all the values
        if (this.originalCase.SCP_Entitlement_Last_Checked__c  == null) {
            cse.SCP_Entitlement_Region__c = this.entitlementCheckResponseDto.Region;
            cse.SCP_Entitlement_Level__c = this.entitlementCheckResponseDto.SupportLevel;
            cse.SCP_Hard_Fail_Type__c = this.entitlementCheckResponseDto.HardFailType;
            cse.AssetId = findCaseAsset(this.entitlementCheckResponseDto.UpdatedAssetId, this.caseId);

            cse.SCP_SLA_Commit_To__c = newCommitTime != null && newCommitTime.year() == 1 ? null : newCommitTime;

            if(!this.entitlementCheckResponseDto.Entitled) {
                cse = closeCaseOnNoEntitlement(cse, this.entitlementCheckResponseDto.HardFailType);
            }

        } else {
            if(this.originalCase.SCP_Entitlement_Status__c == newStatus) {
                cse.SCP_Entitlement_Region__c = this.entitlementCheckResponseDto.Region;
                cse.SCP_Entitlement_Level__c = this.entitlementCheckResponseDto.SupportLevel;
                cse.SCP_Hard_Fail_Type__c = this.entitlementCheckResponseDto.HardFailType;
                cse.AssetId = findCaseAsset(this.entitlementCheckResponseDto.UpdatedAssetId, this.caseId);
                
                if(newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE 
                    && this.originalCase.SCP_SLA_Status__c == CaseTriggerHandler.SLASTATUS_PENDING
                    && newCommitTime < this.originalCase.SCP_SLA_Commit_To__c) {
                        
                        cse.SCP_SLA_Commit_To__c = newCommitTime != null && newCommitTime.year() == 1 ? null : newCommitTime;
                }
                else if(newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE) {
                    cse = closeCaseOnNoEntitlement(cse, this.entitlementCheckResponseDto.HardFailType);
                }
        
            } else if (this.originalCase.SCP_Entitlement_Status__c == CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE
                    && newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE) {

                        cse.SCP_Entitlement_Region__c = this.entitlementCheckResponseDto.Region;
                        cse.SCP_Entitlement_Level__c = this.entitlementCheckResponseDto.SupportLevel;
                        cse.SCP_Hard_Fail_Type__c = '';
                        cse.Status = CaseTriggerHandler.STATUS_NEW;
                        cse.OwnerId = SCP_Utilities.getQueueId(CaseTriggerHandler.QUEUE_API_TSE);
                        cse.SCP_SLA_Status__c = CaseTriggerHandler.SLASTATUS_PENDING;
                        cse.IsEscalated  = False;
                        cse.SCP_Root_Cause__c = '';
                        cse.Resolution__c = '';
                        cse.AssetId = findCaseAsset(this.entitlementCheckResponseDto.UpdatedAssetId, this.caseId);

                        cse.SCP_SLA_Commit_To__c = newCommitTime != null && newCommitTime.year() == 1 ? null : newCommitTime;

            } else if (this.originalCase.SCP_Entitlement_Status__c != CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE
                    && newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE) {

                        cse = closeCaseOnNoEntitlement(cse, this.entitlementCheckResponseDto.HardFailType);

            } else if (this.originalCase.SCP_Entitlement_Status__c == CaseTriggerHandler.ENTITLEMENTSTATUS_INCOMPLETE
                    && newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE) {

                        cse.SCP_Entitlement_Region__c = this.entitlementCheckResponseDto.Region;
                        cse.SCP_Entitlement_Level__c = this.entitlementCheckResponseDto.SupportLevel;
                        cse.SCP_Hard_Fail_Type__c = '';
                        cse.AssetId = findCaseAsset(this.entitlementCheckResponseDto.UpdatedAssetId, this.caseId);

                        cse.SCP_SLA_Commit_To__c = newCommitTime != null && newCommitTime.year() == 1 ? null : newCommitTime;
            }

        }

        cse.SCP_Entitlement_Last_Checked__c = DateTime.now();
        return cse;
    }

    private static String parseEntitlementStatus(Boolean entitled) {
        if(entitled) {
            return CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE;
        }
        else if(!entitled) {
            return CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE;
        }

        return CaseTriggerHandler.ENTITLEMENTSTATUS_INCOMPLETE;
    }

    private static Case closeCaseOnNoEntitlement(Case cse, String hardFailType) {
        
        cse.Status = CaseTriggerHandler.STATUS_CLOSED;
        cse.SCP_Hard_Fail_Type__c = hardFailType;
        cse.SCP_Root_Cause__c = 'Hard Fail';
        cse.SCP_SLA_Commit_To__c = null;
        cse.SCP_Entitlement_Region__c = '';
        cse.SCP_Entitlement_Level__c = '';
        
        if(String.isNotBlank(hardFailType)) {
            cse.Resolution__c = hardFailType;
        }
        else {
            cse.Resolution__c = 'There was no hard fail type returned from Siebel';
        }
        
        return cse;
    }

    private static Id findCaseAsset(String assetSiebelRowId, Id caseId) {
        if(String.isBlank(assetSiebelRowId))
            return null;

        try {
            Asset asset = SCP_Utilities.getAssetBySiebelRowId(assetSiebelRowId);
            return asset.Id;
        }
        catch (Exception ex) {
            IntegrationLogService.createIntegrationLogRecord(
                caseId, 
                null, 
                'Entitlement Check Asset Not Found in SFDC - Asset Siebel Row Id: ' + assetSiebelRowId,
                '',
                ex.getStackTraceString(),
                'Quest API: Entitlement Check',
                'QuestRestApi/api/Entitlement/ToStartCase', 
                true,
                '');
            
            return null;
        }
    }
}
/**
 * @description: Built for the service cloud project, this class
 *               contains all of the custom Dto classes for CFM api
 *               integrations.  It also has the business logic for 
 *               loading the dto's per the api payload spec.
 *               https://wiki.labs.quest.com/display/ISI/CFM+-+Integration
**/
public with sharing class CFM_ApiDomain {

    public class ApiException extends Exception{}

    /**
    * @description: Model for Top level JSON object for CFM callout to get access token.
    *               Can be used for quotes, orders, cases or knowledge article versions   
    *  
    **/
    public class CfmAttachmentDto {
        public Datetime timestamp {get;set;}
        public String clientId {get;set;}
        public String level {get;set;}
        public FileDto file {get;set;}
        public MetadataCommonDto MetadataCommon {get;set;}
        public MetadataSupportCaseDto metadataSupportCase {get;set;}

        public CfmAttachmentDto(String clientId, String level){
            this.clientId = clientId;
            this.level = level;
        }
    }
    
    /**
    * @description: Model for Case and Knowledge Article Version JSON object
    *    
    **/
    public class MetadataSupportCaseDto {
        public String srid {get;set;}
        public String solutionid {get;set;}
        public String sblrowid {get;set;}
        public String sblbizcom {get;set;}
        public Boolean readonly {get;set;}  
        
        public MetadataSupportCaseDto(Case cse) {
            this.srid = cse.CaseNumber;
            this.solutionid = null;
            this.sblrowid = cse.Id;
            this.sblbizcom = 'SR';
            this.readonly = false;
        }

        public MetadataSupportCaseDto(Knowledge__kav version) {
            this.srid = '0';
            this.solutionid = version.External_Article_Number__c;
            this.sblrowid = version.KnowledgeArticleId;
            this.sblbizcom = 'KB';
            this.readonly = false;
        }
    }

    /**
    * @description: Model for File JSON object
    *    
    **/
    public class FileDto {
        public Integer ClientId {get;set;}
        public String CreatedBy {get;set;}
        public String CreatedDate {get;set;}
        public Boolean Deleted {get;set;}
        public String FileName {get;set;}
        public Integer FileSize {get;set;}
        public Boolean IsPublic {get;set;}
        public String FileExtension {get;set;}
        public string Checksum {get;set;}
        
        public FileDto() {
            this.createdBy = UserInfo.getUserEmail();
        }

        public FileDto(ContentVersion version) {
            this.fileName = version.Title + '.' + version.FileExtension;
            this.FileSize = version.ContentSize;
            this.IsPublic = true;
            this.FileExtension = version.FileExtension;
            this.createdBy = UserInfo.getUserEmail();

            this.checksum = EncodingUtil.base64Encode(Crypto.generateDigest('MD5', version.versionData));
            
            system.debug('fileDto record checksum = ' + version.checksum);
            system.debug('fileDto calculated checksum = ' + this.checksum);
            
            this.checksum = EncodingUtil.urlEncode(this.checksum, 'UTF-8');
            system.debug('encoded: ' + this.checksum);
        }
    }

    /**
    * @description: Model for Api upload specific data
    *    
    **/
    public class MetadataCommonDto {
        public String Description {get;set;}
        public String Name {get;set;}
        public Boolean CloudKey {get;set;}
        public Boolean CDAdded {get;set;}
        public String LastModifiedOn {get;set;}

        public MetadataCommonDto(String description, String name) {
            this.Description = description;
            this.Name = name;
        }
    }

    /**
    * @description: Model for AWS Response preparing for file upload
    *    
    **/
    public class CfmUploadResponseDto {
        public String Bucket {get;set;} 
        public Boolean CDAdded {get;set;}
        public String Checksum {get;set;}
        public String ClientId {get;set;}
        public String CloudKey {get;set;}
        public String CreatedBy {get;set;}
        public String CreatedDate {get;set;}
        public String DocId {get;set;}
        public String DocType {get;set;}
        public FileDto File {get;set;}
        public String FileDescription {get;set;}
        public String FileExtension {get;set;}
        public String FileMimeType {get;set;}
        public String FileName {get;set;}
        public Integer FileSize {get;set;}
        public Boolean IsFile {get;set;}
        public Boolean IsPublic {get;set;}
        public Boolean IsRDFile {get;set;}
        public Boolean OnS3 {get;set;}
        public String SblBizCom {get;set;}
        public String SblRowId {get;set;}
        public String SolutionId {get;set;}
        public String SRId {get;set;}
        public String SRIdParent {get;set;}
        public String UploadUrl {get;set;}
        public String Url {get;set;}
        public MetadataCommonDto MetadataCommon {get;set;}

        public CfmUploadResponseDto(){}
    }

    /***
     * CONSTANTS
     */
    
    private final String CFM_KBCASEENCRYPTIONSERVICE = 'CFM_KbCaseEncryptionService';
    private final String CFM_APIBASEURL = 'CFM_ApiBaseUrl';
    private final String CFM_KBMANAGEIMAGESBASEURL = 'CFM_KbManageImagesBaseUrl';
    private final String CFM_KBCASEIFRAMEENDPOINT = 'CFM_KbCaseIframeEndpoint';

    /**
    * Instance variables
    *    
    **/
    Map<String,String> defaultHeaders = new Map<String,String>{'Content-Type' => 'application/json;charset=UTF-8'};
    Map<String,ServerUrl__c> serverUrlMap = ServerUrl__c.getAll();
    private CfmAttachmentDto cfmAttachmentDto;

    private List<CfmUploadResponseDto> cfmUploadResponseDtos = new List<CfmUploadResponseDto>();

    /**
    * @description: Shared function for making callout to CFM endpoint
    *               The instance variable for the dto will have already been
    *               populated by object type requesting the callout
    * @params - String http method
    * @return - HttpResponse of callout
    *    
    **/
    private HttpResponse makeTokenApiCall(String method) {
        return makeTokenApiCall(method, null);
    }

    /**
    * @description: Shared function for making callout to CFM endpoint
    *               The instance variable for the dto will have already been
    *               populated by object type requesting the callout
    * @params - String http method
    *           Map of http headers
    * @return - HttpResponse of callout
    *    
    **/
    private HttpResponse makeTokenApiCall(String method, Map<String,String> headers) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();

        // get the endpoint from custom setting
        String path = SCP_Utilities.ensureStringEndsInSlash(serverUrlMap.get(this.CFM_KBCASEENCRYPTIONSERVICE).ServerUrl__c);
        request.setEndpoint(path);
    
        // populate and request headers from instance map. This could be enhanced in
        // the future to allow for any customer headers to be passed in and use the
        // instance map as the default
        headers = headers!=null ? headers : this.defaultHeaders; 
        for(String header : headers.keySet()) {
            request.setHeader(header, headers.get(header));
        }

        // the endpoint only support post calls.  this could be enhanced in the future if more http calls are supported 
        request.setMethod(method); 
    
        if(method == 'POST' || method == 'PUT') {
            // set the body from the instance dto stripping out any null attributes
            request.setBody(JSON.serialize(this.cfmAttachmentDto,true));
        }
        
        HttpResponse response = http.send(request);

        if(response.getStatusCode()==200) {
            return response; 
        }
        else {
            throw new ApiException('CFM_ApiDomain.makeTokenApiCall Callout Error: ' + response.getBody());
        }
    }

    /**
    * @description: return a CFM iframe url for the passed in case
    * @params: Case
    *          level - the level of access for the requestor
    * @return: String
    *    
    **/
    public String getCaseUrl(Id caseId) {

        String clientId = serverUrlMap.get(this.CFM_KBCASEENCRYPTIONSERVICE).APIKey__c;
        String level = SCP_Utilities.canEditSCPCases() ? 'Admin' : 'ReadOnly';
        Case cse = SCP_Utilities.getCaseByCaseId(caseId,new List<String>{'Id','CaseNumber'});
        if(cse==null) {
            throw new CFM_ApiDomain.ApiException('CFM_ApiServiceLayer.getCaseUrl - No Case found for Id');
        }
        loadCfmAttachmentDto(clientId, level);
        loadMetadataSupportCaseDto(cse);
        loadFileDto();
        String token = this.getToken('POST');
        return serverUrlMap.get(this.CFM_KBCASEIFRAMEENDPOINT).ServerUrl__c+'?kbcase_token='+token;
    }

    /**
    * @description: return a CFM iframe url for the passed in knowledge article version
    * @params: versionId
    *          level - the level of access for the requestor
    * @return: String
    *    
    **/
    public String getKnowledgeVersionUrl(Id versionId) {
        String clientId = serverUrlMap.get(this.CFM_KBCASEENCRYPTIONSERVICE).APIKey__c;
        String level = SCP_Utilities.knowledgeUser() ? 'Admin' : 'ReadOnly';
        Knowledge__kav version = SCP_Utilities.getKnowledgeArticleVersionById(versionId,new List<String>{'Id', 'ArticleNumber','External_Article_Number__c','KnowledgeArticleId'});
        if(version==null) {
            throw new CFM_ApiDomain.ApiException('CFM_ApiServiceLayer.getKnowledgeVersionUrl - No Knowledge Article Version found for Id');
        }
        loadCfmAttachmentDto(clientId, level);
        loadMetadataSupportCaseDto(version);
        loadFileDto();
        String token = this.getToken('POST');
        return serverUrlMap.get(this.CFM_KBCASEIFRAMEENDPOINT).ServerUrl__c+'?kbcase_token='+token;
    }

    /**
    * @description: return a CFM iframe url for the passed in knowledge article version
    * @params: versionId
    *          level - the level of access for the requestor
    * @return: String
    *    
    **/
    public String getKnowledgeArticleManageImagesUrl(Id versionId) {
        Knowledge__kav version = SCP_Utilities.getKnowledgeArticleVersionById(versionId,new List<String>{'Id', 'ArticleNumber','External_Article_Number__c','KnowledgeArticleId'});
        if(version==null) {
            throw new CFM_ApiDomain.ApiException('CFM_ApiServiceLayer.getKnowledgeVersionUrl - No Knowledge Article Version found for Id');
        }
        String clientKey = serverUrlMap.get(this.CFM_KBMANAGEIMAGESBASEURL).APIKey__c;
        String oType = '1'; // default value for URL
        String oId = version.KnowledgeArticleId;
        String fId = version.External_Article_Number__c;
        String userAlias = SCP_Utilities.getUserDetails().Alias;
        String endpoint = serverUrlMap.get(this.CFM_KBMANAGEIMAGESBASEURL).ServerUrl__c;
        endpoint+='oid='+oId+'&otype='+oType+'&fid='+fId+'&clientkey='+clientKey+'&user='+userAlias;
        return endpoint;
    }

    /**********************************************************************************************************************
    * @description: uploads a ContentVersion to CFM Cloud attachments
    * @params: ContentVersion
    *          String - the level of access for the requestor to the file
    *    
    ***********************************************************************************************************************/
    public void uploadFile(ContentVersion version, Id parentId) {
        String clientId = serverUrlMap.get(this.CFM_KBCASEENCRYPTIONSERVICE).APIKey__c;
        String level = 'Contributor';
        String token = this.getToken('GET');
        
        //Fill the this.cfmAttachmentDto structure
        loadCfmAttachmentDto(clientId, level);
        loadFileDto(version);
        loadMetadataSupportCaseDto(version,parentId);
        
        //Pass this.cfmAttachmentDto structure to first endpoint, converts return body to cfmUploadResponseDtos
        loadUploadResponseDto(token);
        
        //Passes cfmUploadResponseDtos to the second endpoint
        uploadFileData(version);
    }

    /**
    * @description: fills the Response Dto from the call to AWS
    * @params: String token for call
    *    
    **/
    private void loadUploadResponseDto(String token) {
        Map<String,String> headers = new Map<String,String>{'Content-Type' => 'application/x-www-form-urlencoded'};
        HttpResponse response = makeUploadUrlApiCallout(token, 'POST', headers);
        this.cfmUploadResponseDtos = (List<CfmUploadResponseDto>) JSON.deserialize(response.getBody(), List<CfmUploadResponseDto>.class);
    }

    /**
    * @description: AWS call out preparing for the file upload.  Url to PUT the
    *               actual file content is returned in response object
    * @params - String token for aws
                String http method
    *           Map of http headers
    * @return - HttpResponse of callout
    *    
    **/
    private HttpResponse makeUploadUrlApiCallout(String token, String method, Map<String,String> headers) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();

        // get the endpoint from custom setting
        String path = SCP_Utilities.ensureStringEndsInSlash(serverUrlMap.get(this.CFM_APIBASEURL).ServerUrl__c);
        path += 'cloudfiles/kbcasefileupload/' + token;
        request.setEndpoint(path);
    
        // get the headers from passed in map
        for(String header : headers.keySet()) {
            request.setHeader(header, headers.get(header));
        }

        request.setTimeout(120000);

         // the endpoint only support post calls.  this could be enhanced in the future if more http calls are supported 
         request.setMethod(method); 
        
        system.debug('makeUploadUrlApiCallout sending checksum in first api call: ' + this.cfmAttachmentDto.file.checksum);
        
         // set the body from the instance dto stripping out any null attributes
         request.setBody(JSON.serialize(this.cfmAttachmentDto,true));
        
        system.debug('firt call json body: ' + request.getBody());
        
         HttpResponse response = http.send(request);
        
        system.debug('makeUploadUrlApiCallout response returned: ' + response);
        
         if(response.getStatusCode()==200) {
             return response; 
         }
         else {
             throw new ApiException('CFM_ApiDomain.makeUploadUrlApiCallout Callout Error: ' + response.getBody());
         }
    }

    /**
    * @description: Callout to AWS to upload the file data
    * @params: ContentVersion
    *    
    **/
    private void uploadFileData(ContentVersion version) {
        Map<String,String> headers = new Map<String,String>{'x-amz-server-side-encryption' => 'AES256', 'Content-Type' => 'binary/octet-stream', 
            				'Content-MD5' => EncodingUtil.base64Encode(Crypto.generateDigest('MD5', version.versionData))
            };
                                
        system.debug('uploadFileData before makeUploadFileAPICallout headers = ' + headers);
                                
        HttpResponse response = makeUploadFileApiCallout(version, 'PUT', headers);
    }

    /**
    * @description: Callout to AWS sending the file content
    *  
    * @params - ContentVersion sobject with the VersionData to send
                String http method
    *           Map of http headers
    * @return - HttpResponse of callout
    *    
    **/
    private HttpResponse makeUploadFileApiCallout(ContentVersion version, String method, Map<String,String> headers) {
        Http http = new Http();
        
        system.debug('makeUploadFileApiCallout start');
        
        // the aws response returns an array response objects with only one object.  
        cfmUploadResponseDto responseDto = this.cfmUploadResponseDtos[0];
        
        system.debug('makeUploadFileApiCallout after ' + responseDto);
        system.debug('makeUploadFileApiCallout converted first api call response to cfmUploadResponseDtos: ' + responseDto.checksum);
        
        HttpRequest request = new HttpRequest();
        request.setEndpoint(responseDto.UploadUrl);
        
        /// populate and request headers from map.
        for(String header : headers.keySet()) {
            request.setHeader(header, headers.get(header));
        }

        // the endpoint only support post calls.  this could be enhanced in the future if more http calls are supported 
        request.setMethod(method); 

        // set the body from the instance dto stripping out any null attributes
        request.setBodyAsBlob(version.VersionData);

        HttpResponse response = http.send(request);

        system.debug('makeUploadFileAPICallout response ' + response);
        
        if(response.getStatusCode()==200) {
            return response;
        }
        else {
            throw new ApiException('CFM_ApiDomain.makeUploadAttachmentApiCallout Callout Error: ' + response.getBody());
        }
    }

    /**
    * @description: return the token from the http response from CFM
    * @params: HttpResponse
    * @return: String
    *    
    **/
    private String getToken(String method) {

        HttpResponse response = this.makeTokenApiCall(method);
        String token = response.getBody().substringBetween('"', '"');

        if(String.isNotBlank(token)) {
            return token;
        }
        else {
            throw new ApiException('CFM_ApiDomain.getTokenFromResponse - No token returned in body.');
        }
    }

    /**
    * @description: Loads the top level JSON object for the callout.
    * @params: clientId - unique id for object type
    *          level - the level of access for the requestor
    *    
    **/
    private void loadCfmAttachmentDto(String clientId, String level) {
        this.cfmAttachmentDto = new cfmAttachmentDto(clientId,level);
    }

    /**
    * @description: Loads the file JSON object for the callout.
    *               Currently just defaults to the running user email address
    *    
    **/
    private void loadFileDto() {
        this.cfmAttachmentDto.file = new FileDto();
    }

    /**
    * @description: Loads the file JSON object for the callout.
    *               Currently just defaults to the running user email address
    *    
    **/
    private void loadFileDto(ContentVersion version) {
        this.cfmAttachmentDto.file = new FileDto(version);
    }

    /**
    * @description: Loads the loadCaseKbAttachmentDto JSON object for a case SObject.
    * @params: Case
    *    
    **/
    private void loadMetadataSupportCaseDto(Case cse) {
        this.cfmAttachmentDto.metadataSupportCase = new MetadataSupportCaseDto(cse);
    }

    /**
    * @description: Loads the loadCaseKbAttachmentDto JSON object for a 
    *               Knowledge Article Version SObject.
    * @params: Knowledge__kav
    *    
    **/
    private void loadMetadataSupportCaseDto(Knowledge__kav version) {
        this.cfmAttachmentDto.metadataSupportCase = new MetadataSupportCaseDto(version);
    }

    /**
    * @description: Loads the loadCaseKbAttachmentDto JSON object for the
    *               Parent of a content document.
    * @params: Knowledge__kav
    *    
    **/
    private void loadMetadataSupportCaseDto(ContentVersion version, Id parentId) {  
        
        if(SCP_Utilities.isCaseId(parentId)) {
            Case cse = SCP_Utilities.getCaseByCaseId(parentId,new List<String>{'Id','CaseNumber'});
            this.cfmAttachmentDto.metadataSupportCase = new MetadataSupportCaseDto(cse);
        }
        else {
            throw new ApiException('CFM_ApiDomain.loadCaseKbAttachmentDto - Invalid Content Document Parent object.');
        }
    }  
}
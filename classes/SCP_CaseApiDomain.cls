/**
 * @description: Built for the service cloud project, this class
 *               contains all of the custom Dto classes for the api
 *               integrations.  It also has the business logic for 
 *               loading the dto's per the api payload spec 
 *                    
 *   https://prodcloudoutlook.sharepoint.com/:x:/r/sites/ITPMO-SFDCServiceCloud/Shared%20Documents/General/Build/ApiFieldReview.xlsx?d=w02980de160494e739a2d77d59bfe540d&csf=1&web=1&e=5s3SWV   
**/
public with sharing class SCP_CaseApiDomain {
	/**
	* @description Internal custom exception used by this class for errors
	*/
	public class ApiException extends Exception {}
	public class ApiNoRecordFoundException extends Exception {}
  
	/**
	* @description: Dto for creating a new case
	**/
	public class CaseCreateDto {
	  public String AccountId;
	  public string AssetId;
	  public String AssetNum;
	  public string CaseType;    
	  public String CompanyName;
	  public String ContactId;
	  public String ContactMeBy;
	  public String CustomerTrackingNum;
	  public String Description ;
	  public String Email;
	  public String EndUserAccountId;
	  public String EnvironmentInfo;
	  public String HardFailType;
	  public Boolean IsFederal;  //SCP1-1130 LDW 5/26 moving this to distinct field from description
	  public String LicenseNumber;
	  public String Location;
	  public String Name;
	  public String Note;
	  public string Origin;
	  public string OwnerId;  //SCP1-1838 pass owner id for chat cases, always optional
	  public String Phone;
	  public String ProductId;
	  public String ProductVersionId;
	  public String Resolution;
	  public String RootCause;
	  public String Severity;
	  public String Source;
	  public string Status;
	  public String Title ;
	  public String ParentCaseId;
	  public string Comments;
	  public String Vulnerability;
	  public Boolean HasCVE;
	  public String CVE;
	  public String ReproductionSteps;
	  public String VersionsTested;
	  public String VulnerabilityEnabledByDefault;
	  public String WaysToExploited;
	  public String ProofOfConcept;
	  public Boolean PlanToDisclose;
	  public Date DiscloseDate; 
	  
	  public CaseCreateDto() {}
  
	  public void validate() {
		String errors = '';
  
		if(String.isNotBlank(this.ParentCaseId)) {
		  return;
		}
		else if(String.isBlank(this.CaseType)) {
		  errors+='CaseType; ';
		} else if (!SCP_Utilities.SCP_CASE_RECORD_TYPES.contains(this.CaseType)) {
		  throw new SCP_CaseApiDomain.ApiException(this.CaseType + ' is not a valid case record type');
		}
		
		if (this.CaseType == SCP_Utilities.TECHNICAL_SUPPORT && String.isBlank(this.HardFailType)) {                
		  if(String.isBlank(this.AccountId)) errors+='AccountId; ';
		  if(String.isBlank(this.ContactId)) errors+='ContactId; ';
		  if(String.isBlank(this.ProductId)) errors+='ProductId; ';
		  if(String.isBlank(this.ProductVersionId)) errors+='ProductVersionId; ';
		  if(String.isBlank(this.Severity)) errors+='Severity; ';
		  if(String.isBlank(this.Title)) errors+='Title; ';
		  if(String.isBlank(this.Origin)) errors+='Origin; ';
		}
		else if (this.CaseType == SCP_Utilities.TECHNICAL_SUPPORT && !String.isBlank(this.HardFailType)) {                
		  if(String.isBlank(this.AccountId)) errors+='AccountId; ';
		  if(String.isBlank(this.ContactId)) errors+='ContactId; ';
		  if(String.isBlank(this.ProductId)) errors+='ProductId; ';   
		  if(String.isBlank(this.RootCause)) errors+='RootCause; ';
		  if(String.isBlank(this.Resolution)) errors+='Resolution; ';
		}
		else if (this.CaseType == SCP_Utilities.EXTERNAL_VULNERABILITY) {
		  if(String.isBlank(this.ProductId)) errors+='ProductId; ';
		  if(String.isBlank(this.Origin)) errors+='Origin; ';
		  if(String.isBlank(this.Email)) errors+='Email; ';
		  if(String.isBlank(this.Name)) errors+='Name; ';
		}
		else if (this.CaseType == SCP_Utilities.LICENSING) {
		  //if(String.isBlank(this.ProductId)) errors+='ProductId; ';    SCP1-1756 no longer required for this case type
		  if(String.isBlank(this.Origin)) errors+='Origin; ';
		  if(String.isBlank(this.Email)) errors+='Email; ';
		  if(String.isBlank(this.Name)) errors+='Name; ';
		}
		else if (this.CaseType == SCP_Utilities.SUPPORT_ADMIN) {
		  //if(String.isBlank(this.ProductId)) errors+='ProductId; ';    SCP1-1756 no longer required for this case type
		  if(String.isBlank(this.Origin)) errors+='Origin; ';
		  if(String.isBlank(this.Email)) errors+='Email; ';
		  if(String.isBlank(this.Name)) errors+='Name; ';
		}
  
		if(String.isNotBlank(errors)) {
		  String errorMessage = 'Missing the following required fields: '+errors;
		  throw new SCP_CaseApiDomain.ApiException(errorMessage);
		}
	  }
  
	  /**
	  * @description - Concatenates fields in the CaseCreateDto into one description field
	  * @return - String
	  **/
	  private String caseDescription() {
		String description = this.Description;
	  
		description += String.isNotBlank(this.ContactMeBy) ? '\r\n\nContact Me By: ' + this.ContactMeBy : '';
		description += String.isNotBlank(this.Note) ? '\r\n\nNote: ' + this.Note : '';
		description += String.isNotBlank(this.Vulnerability) ? '\r\n\nVulnerability: ' + this.Vulnerability : '';
  
		return description;
	  }
  
	  /**
	  * @description - Concatenates fields in the CaseCreateDto into one detailed description field
	  * @return - String
	  **/
	  private String caseDetailedDescription() {
		String description = this.Description;
		
		description += String.isNotBlank(this.CVE) ? '<br/>CVE: ' + this.CVE : '';
		description += String.isNotBlank(this.ReproductionSteps) ? '<br/>Reproduction Steps: ' + this.ReproductionSteps : '';
		description += String.isNotBlank(this.VersionsTested) ? '<br/>Versions Tested: ' + this.VersionsTested : '';
		description += String.isNotBlank(this.VulnerabilityEnabledByDefault) ? '<br/>Vulnerability Enabled By Default: ' + this.VulnerabilityEnabledByDefault : '';
		description += String.isNotBlank(this.WaysToExploited) ? '<br/>Ways To Exploited: ' + this.WaysToExploited : '';
		description += String.isNotBlank(this.ProofOfConcept) ? '<br/>Proof Of Concept: ' + this.ProofOfConcept : '';
		  
		return description;
	  }
	}
  
	/**
	* @description: Dto for a new case creation response
	**/
	public class CaseCreateResponseDto {
	  public String CaseId;
	  public String CaseSource;
	  public String CaseNumber;
	  public String EntitlementStatus;
  
	  public CaseCreateResponseDto(Case cse) {
		
		this.CaseId = cse.Id;
		this.CaseSource = 'Salesforce';
		this.CaseNumber = cse.CaseNumber;
		this.EntitlementStatus = cse.SCP_Entitlement_Level__c;
	  }
	}
	
	public class CaseUpdateDto {
	  public String CaseId;
	  public String Comment;
	  public String UpdaterEmail;
	  public String Status;
	  public Boolean IsFileAttached;
      public boolean PrivateNote;	//21102 need ability to send internal note from portal
      public String Subject;		//21102 and subject to better identify it as the chat transcript
  
	  public CaseUpdateDto() {
          PrivateNote = false;
      }
  
	  public void validate() {
		String errors = '';
		if(String.isBlank(this.CaseId)) {
		  errors+='CaseId; ';
		} 
  
		if(String.isBlank(this.UpdaterEmail) && !this.PrivateNote) {	//21102 not required for private note
		  errors+='UpdaterEmail; ';
		}
		
		if(String.isNotBlank(errors)) {
		  String errorMessage = 'CaseUpdateDto.CaseUpdateDto.validate - The following fields are missing: ' +errors;
		  throw new SCP_CaseApiDomain.ApiException(errorMessage);
		}
	  }
  
	  private void setTaskFields(Task newTask) {
  
        if (this.PrivateNote) {		//21102 internal notes
        	newTask.Title__c = string.isblank(this.Subject) ? 'Internal Note' : this.subject;
            newTask.Subject = newTask.Title__c;
            newTask.Description = this.Comment;
        } else if(String.isNotBlank(this.Comment)) {
		  newTask.Title__c = 'Customer Comment';  //SCP1-1457
		  newTask.Subject = 'Customer Comment';
		  newTask.Description = this.Comment;
		}
		else if(String.isNotBlank(this.Status)) {
		  newTask.Title__c = 'Status Change by Customer to '+ this.Status;
		  newTask.Subject = 'Status Change by Customer to '+ this.Status;
		  newTask.Description = 'Customer changed the status to ' + this.Status;
		}
		else if(this.IsFileAttached) {
		  newTask.Title__c = 'Attachment Added by Customer';
		  newTask.Subject = 'Attachment Added by Customer';
		  newTask.Description = 'Customer updated an attachment from the portal.';
		}
		else {
		  throw new SCP_CaseApiDomain.ApiException('CaseUpdateDto.CaseUpdateDto.setTaskFields - Invalid combination of fields passed in.');
		}
	  }
	}
	
	/**
	* @description: Dto for returning a list of cases
	**/
	public class CaseListDto {
	  public String CaseId;
	  public String Status;
	  public String CaseNumber;
	  public String CaseType;
	  public String Title;
	  public String Created;
	  public String LastUpdated;
	  public String AccountId;
	  public String ContactId;
	  public String Severity;
	  public String ProductId;
	  public String ProductName;
	  public String Entitlement;
	  public String EntitlementStatus;
	  
  
	  public CaseListDto(Case cse) {
		this.CaseId = cse.Id;
		this.Status = cse.Status;
		//INC0030185 per douglas this should always return the case number, not legacy case number
		this.CaseNumber = cse.CaseNumber;
		this.Title = cse.Subject;
		this.Created = SCP_Utilities.getDateTimeAsString(cse.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.LastUpdated = SCP_Utilities.getDateTimeAsString(cse.LastModifiedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.AccountId = cse.Account.SFDC_Account_Id__c;
		this.ContactId = cse.Contact.SFDC_Contact_Id__c;
		this.Severity = cse.Priority;
		this.ProductId = cse.SCP_Support_Product__r.External_Id__c;
		this.ProductName = cse.SCP_Support_Product__r.Name;
		this.Entitlement = cse.SCP_Entitlement_Level__c;
		//BKFX-6235 per team if root cause is hard fail then this should always be false
		this.EntitlementStatus = cse.SCP_Root_Cause__c == 'Hard Fail' ? 'False' : cse.SCP_Entitlement_Status__c;
		//this.EntitlementStatus = cse.SCP_Entitlement_Status__c;
		this.CaseType = cse.RecordType.DeveloperName;
	  }
	}
  
	/**
	* @description: Dto for the Case Search details request
	* Populated from outside of SFDC data
	**/
	public class CaseSearchRequestDto {
	  
	  public String contactId;
	  public List<String> accountIds;
	  public String caseNumber;
	  public String productId;
	  public List<String> statuses;
	  public String titleContains;
	  public String severity;
	  public Datetime updatedSince;
	  
	  public CaseSearchRequestDto(Map<String, String> requestParams) {
  
		system.debug('caseSearchRequestDto - requestParams : ' + requestParams);
  
		for(String key : requestParams.keySet()) {
		  switch on key {
			when 'contactId' {
			  this.contactId = requestParams.get(key);
			}
			when 'accountIds' {
			  this.accountIds = (List<String>) JSON.deserialize(requestParams.get(key), List<String>.class);
			}
			when 'caseNumber' {
			  this.caseNumber = requestParams.get(key);
			}
			when 'productId' {
			  this.productId = requestParams.get(key);
			}
			when 'statuses' {
			  this.statuses = (List<String>) JSON.deserialize(requestParams.get(key), List<String>.class);
			}
			when 'titleContains' {
			  this.titleContains = requestParams.get(key);
			}
			when 'severity' {
			  this.severity = requestParams.get(key);
			}
			when 'updatedSince' {
			  this.updatedSince = DateTime.valueOfGmt(requestParams.get(key));
			}
		  }
		}
  
		system.debug('caseSearchRequestDto - this : ' + this);
	  }
  
	  public void validate() {
		if(String.isBlank(this.contactId)
		  && String.isBlank(this.caseNumber)
		  && (this.accountIds == null || this.accountIds.isEmpty())) {
  
		  String errorMessage = 'One of the following fields must be provided: contactId, accountIds, or caseNumber';
		  throw new SCP_CaseApiDomain.ApiException('SCP_CaseApiDomain.CaseSearchRequestDto.validate: ' + errorMessage);
		}
	  }
	}
  
	/**
	* @description: Dto for returning the details of one case
	*               nested in this will be tasks, email messages, 
	*               and linked knowledge articles
	**/
	public class CaseDetailDto {
	  
	  public String Id;
	  public String AccountId; //Siebel Row Id
	  public String AccountLocation;
	  public String AccountName;
	  public String CaseId;
	  public String CaseNumber;
	  public String CaseSource;
	  public String CaseType;
	  public String Closed; //DateTime
	  public String ContactEmail;
	  public String ContactFirstName;
	  public String ContactLastName;
	  public String ContactLocalFirstName;
	  public String ContactLocalLastName;
	  public String ContactPhone; //SCP1-1437
	  public String Created; // DateTime
	  public String CustomerTrackingNumber;
	  public String Details; // Description
	  public String EndUserAccountId;
	  public String EndUserAccountName;
	  public String EndUserFreeForm;
	  public String EntitlementRegion;
	  public String EntitlementStatus;
	  public String Environment;
	  public String InitialSlaContactTime; //datetime as string
	  public Boolean IsPremiere;
	  public String LastUpdated; // DateTime as string
	  public String OwnerId;
	  public String OwnerFirstName;
	  public String OwnerLastName;
	  public String Product;
	  public String ProductId;
	  public String ProductVersion;
	  public String ReliefTime; //datetime as string
	  public String Resolution;
	  public String RootCause;
	  public String SerialNumber;
	  public String Severity;
	  public String Status;
	  public String TechnicalAccountManager;
	  public String Title; //Subject
	  public String UserTimeZone;
	  public List<ActivityDto> Activities;
	  public List<CaseArticleDto> Kbs;
	  public List<CollaborationRequestDto> CollabRequests;
	  public List<CaseDetailDto> RelatedCases;
	  public List<CaseCommentsDto> Comments;      //SCP1-1759 additional case view detail
	  public List<NotesDto> Notes;          //SCP1-1759 additional case view detail
	  public List<ChatterFeedItemDto> ChatterItems;  //SCP1-1759 additional case view detail
	  
	  public CaseDetailDto(){}
  
	  public CaseDetailDto(Case cse) {
  
		this.AccountId = cse.Account.SFDC_Account_Id__c;
		this.AccountLocation = cse.SCP_Case_Site__c;
		this.AccountName = cse.Account.Name;
		this.CaseId = cse.Id;
		//INC0030185 per douglas this should always return the case number, not legacy case number
		this.CaseNumber = cse.CaseNumber;
		this.CaseSource = cse.Origin;
		this.CaseType = cse.RecordType.DeveloperName;
		this.Closed = SCP_Utilities.getDateTimeAsString(cse.ClosedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.ContactEmail = cse.Contact.Email;
		this.ContactFirstName = cse.Contact.FirstName;
		this.ContactLastName = cse.Contact.LastName;
		this.ContactLocalFirstName = cse.Contact.Local_First_Name__c;
		this.ContactLocalLastName = cse.Contact.Local_Last_Name__c;
		this.ContactPhone = cse.Contact.Phone;  //SCP1-1437
		this.Created = SCP_Utilities.getDateTimeAsString(cse.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.CustomerTrackingNumber = cse.SCP_Customer_Ticket_Number__c;
		this.Details = cse.Description;
		this.EndUserAccountId = cse.SCP_End_User_Account__r.SFDC_Account_Id__c;
		this.EndUserAccountName = cse.SCP_End_User_Account__r.Name;
		this.EntitlementRegion = cse.SCP_Entitlement_Region__c;
		//BKFX-6235 per team if root cause is hard fail then this should always be false
		this.EntitlementStatus = cse.SCP_Root_Cause__c == 'Hard Fail' ? 'False' : cse.SCP_Entitlement_Status__c;
		//this.EntitlementStatus = cse.SCP_Entitlement_Level__c;
		this.Environment = cse.SCP_Environment_Information__c;
		this.InitialSlaContactTime = SCP_Utilities.getDateTimeAsString(cse.SCP_SLA_Commit_To__c,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.IsPremiere = isPremierCase(cse);
		this.LastUpdated = SCP_Utilities.getDateTimeAsString(cse.LastModifiedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.OwnerFirstName = cse.Owner.FirstName;
		this.OwnerId = cse.OwnerId;
		this.OwnerLastName = cse.Owner.LastName;
		this.Product = cse.SCP_Support_Product__r.Name;
		this.ProductId = cse.SCP_Support_Product__r.External_Id__c;
		this.ProductVersion = cse.Support_Product_Version__r.Name;
		this.ReliefTime = SCP_Utilities.getDateTimeAsString(cse.SCP_Time_to_Relief_Date_Time__c,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.Resolution = cse.Resolution__c;
		this.RootCause = cse.SCP_Root_Cause__c;
		this.Severity = cse.Priority;
		this.Status = cse.Status;
		this.TechnicalAccountManager = getTechnicalAccountManager(cse).User.Name;
		this.Title = cse.Subject;
		this.UserTimeZone = cse.Contact.SCP_Timezone__c;
	  }
  
	  /** @description determines if case is a Premier 
	  *   @return Boolean - True if case is premier
	  */
	  private Boolean isPremierCase(Case cse) {
		return cse.SCP_Entitlement_Level__c == 'Premier';
	  }
  
	  /** @description - get the technical account manager for account
	  *   @return AccountTeamMember - TechnicalAccountManager
	  */
	  private AccountTeamMember getTechnicalAccountManager(Case cse) {
		return SCP_Utilities.getAccountTeamMemberByRole(cse.AccountId, 'TAM', new List<String>{'Id','Role__c','User.Name','TeamMemberRole'});
	  }
	}
  
	/**
	* @description: Dto for returning a activities for a case (Tasks and EmailMessages)
	**/
	public class ActivityDto 
	{
	  public String ActivityType;
	  public String CreatedDate;
	  public Boolean IsPublic;
	  public String Owner;
	  public String Title;
	  public ActivityDetailDto Details;
  
	  public ActivityDto(Task tsk) {
  
		this.ActivityType = tsk.Type;
		this.CreatedDate = SCP_Utilities.getDateTimeAsString(tsk.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.IsPublic = tsk.IsVisibleInSelfService;
		this.Owner = tsk.Owner.Name;
		this.Title = tsk.Subject;
  
		this.Details = new ActivityDetailDto(tsk);
	  }
  
	  public ActivityDto(EmailMessage msg) {
		this.ActivityType = msg.Incoming==true?'Inbound - Email': 'Outbound - Email';
		this.CreatedDate = SCP_Utilities.getDateTimeAsString(msg.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.IsPublic = true;
		this.Title = msg.Subject;
  
		this.Details = new ActivityDetailDto(msg);
	  }
	}
  
	/**
	* @description: Dto for returning the details of an activity
	**/
	public class ActivityDetailDto {
	  public String Comments;
	  public String EmailBody;
	  public String EmailFrom;
	  public String EmailTo;
	  // This will probably look different for different types of activties (i.e. email vs call vs note to contact)
  
	  public ActivityDetailDto(Task tsk) {
		this.Comments = tsk.Description;
	  }
  
	  public ActivityDetailDto(EmailMessage msg) {
		this.Comments = msg.Subject;
		this.EmailBody = msg.TextBody;
		this.EmailFrom = msg.FromAddress;
		this.EmailTo = msg.ToAddress;
	  }
	}
  
	/**
	* @description: Dto for returning a linked knowledge article
	**/
	public class CaseArticleDto {
	  public String KbNumber;
	  public String Title;
	  public Boolean IsPublic;
	  public Integer Version;
  
	  public CaseArticleDto(Knowledge__kav version) {
		this.KbNumber = version.External_Article_Number__c; // external article numbe
		this.Title = version.Title;
		this.IsPublic = version.IsVisibleInPkb;
	  }
	}
  
	/**
	* @description: Dto for returning a collaboration requests
	**/
	public class CollaborationRequestDto {
  
	  public String Id;
	  public String AdditionalInformation;    //SCP1-1759
	  public String CreatedDate;
	  public String ExternalTrackingId;
	  public String Details;
	  public String RequestNumber;
	  public String Owner;
	  public String Reproducible;
	  public String Resolution;
	  public String RootCause;
	  public String StepsTaken;
	  public String Type;
	  public List<ActivityDto> Activities;
	  public List<ChatterFeedItemDto> ChatterItems;  //SCP1-1759 additional case view detail
	  public List<NotesDto> Notes;          //SCP1-1759 additional case view detail
  
	  public CollaborationRequestDto(Collaboration_Request__c r) {
  
		this.AdditionalInformation = r.additional_information__c;  //SCP1-1759
		this.Id = r.Id;
		this.CreatedDate = SCP_Utilities.getDateTimeAsString(r.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.ExternalTrackingId = r.External_Tracking_ID__c;
		this.Details = r.Request_Details__c;
		this.RequestNumber = r.Name;
		this.Owner = r.Owner.Name;
		this.Reproducible = r.Reproducable__c;
		this.Resolution = r.Resolution__c;
		this.RootCause = r.Root_Cause__c;
		this.StepsTaken = r.Steps_Taken__c;
		this.Type = r.Type__c;
  
		this.Activities = new List<ActivityDto>();
		this.ChatterItems = new List<ChatterFeedItemDto>();         //SCP1-1759
		this.Notes = new List<NotesDto>();                      //SCP1-1759
	  }
	}
  
	/**
	* @description: Dto for returning case comments  //SCP1-1759 
	**/
	public class CaseCommentsDto {
  
	  public String Created;
	  public String CommentId;
	  public Boolean IsPublic;
	  public String Owner;
	  public String Title;
  
	  public CaseCommentsDto(CaseComment c) {
  
		this.Created = SCP_Utilities.getDateTimeAsString(c.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.CommentId = c.Id;
		this.IsPublic = c.IsPublished;
		this.Owner = c.CreatedBy.Name;
		this.Title = c.CommentBody;
	  }
	}
	
	/**
	* @description: Dto for returning case notes  //SCP1-1759
	**/
	public class NotesDto {
  
	  public String Created;
	  public String NoteId;
	  public Boolean IsPublic;
	  public String Owner;
	  public String Title;
	  public String Body;
  
	  public NotesDto(ContentNote c) {
  
		this.Created = SCP_Utilities.getDateTimeAsString(c.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.NoteId = c.Id;
		this.Owner = c.CreatedBy.Name;
		this.Title = c.Title;
		//this.Body = c.TextPreview;
		//BKFX-6205 LDW 10/28/22 have to get note body from the content field.  textPreview is only 255 characters. in a soql query
		//    the content field appears to be a URL to make another API call (/services/data/v55.0/sobjects/ContentNote/0693C000001ddKHQAY/Content)
		//    but using this encoding it appears to retrieve just with SOQL
		this.Body = EncodingUtil.base64Decode(EncodingUtil.base64Encode(c.content)).toString();
		this.IsPublic = false;
	  }
	}
  
	/**
	* @description: Dto for returning case chatter  //SCP1-1759
	**/
	public class ChatterFeedItemDto {
  
	  public String ChatterId;
	  public Boolean IsPublic;
	  public String Created;
	  public String Body;
	  public String Owner;
	  public String ParentId;
	  public String Type;
	  public String Title;
	  public String LinkUrl;
	  public String RelatedRecordId;
	  public List<ChatterFeedItemDto> Comments;
  
	  //I'm sure there's a better way but it doesn't seem to like a generic "FeedItem" when dealing with 
	  //case chatter and collaboration request chatter, when doing a sub-query to get each as "Feeds". 
	  public ChatterFeedItemDto(CaseFeed f) {
  
		this.ChatterId = f.Id;
		this.Created = SCP_Utilities.getDateTimeAsString(f.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.IsPublic = false;
		this.Body = getBody(f.Type, f.Title, f.LinkUrl, f.Body, f.Id);
		this.Owner = f.InsertedBy.name;
		this.ParentId = f.ParentId;
		this.Type = f.Type;
		this.Title = f.Title;
		this.LinkUrl = f.LinkUrl;
		this.RelatedRecordId = f.RelatedRecordId;
  
		this.Comments = new List<ChatterFeedItemDto>();
	  }
  
	  public ChatterFeedItemDto(Collaboration_Request__Feed f) {
  
		this.ChatterId = f.Id;
		this.Created = SCP_Utilities.getDateTimeAsString(f.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.IsPublic = false;
		this.Body = getBody(f.Type, f.Title, f.LinkUrl, f.Body, f.Id);
		this.Owner = f.InsertedBy.name;
		this.ParentId = f.ParentId;
		this.Type = f.Type;
		this.Title = f.Title;
		this.LinkUrl = f.LinkUrl;
		this.RelatedRecordId = f.RelatedRecordId;
  
		this.Comments = new List<ChatterFeedItemDto>();
	  }
  
	  //SCP1-2460 chatter feed comments
	  public ChatterFeedItemDto(FeedComment f) {
		this.ChatterId = f.Id;
		this.Created = SCP_Utilities.getDateTimeAsString(f.CreatedDate,SCP_Utilities.GMT_DATETIME_FORMAT);
		this.IsPublic = false;
		this.Body = f.CommentBody;
		this.Owner = f.InsertedBy.name;
		this.ParentId = f.FeedItemId;
	  }      
	  
	  public String getBody(string type, string title, string link, string body, id chatterId) {
		string msg = '';
		
		if (type == 'LinkPost')
		  msg = body + '<p>' + 'Title: ' + title + '</p><p>' + 'Link: ' + getURL(link) + '</p>';
		else if (type == 'QuestionPost')
		  msg = '<p>' + title + '</p>' + body;
		else if (type == 'ContentPost')
		  msg = body + '<p>' + 'File Name: ' + title + '</p>';
		else {
		  msg = body;
		}             
		msg += '<p>' + 'Chatter Link: ' + getURL(System.URL.getSalesforceBaseUrl().toExternalForm() + '/' + chatterId) + '</p>';
		
		return msg;
	  }
  
	  public string getURL(string link) {
		if (string.isblank(link)) return '';
  
		return '<a href="' + link + '" target="_blank">' + link + '</a>';
	  }
	}
  
	/**
	* @description: Wrapper class exposing sort functionality for sequential sorting of
	*               activities and email messages
	**/
	public class PortalActivityWrapper {
  
	  public PortalActivityWrapper(){}
  
	  public List<PortalActivity> portalActivities = new List<PortalActivity>();
  
	  public void addPortalActivity(SObject obj) {
		portalActivities.add(new portalActivity(obj));
	  }
  
	  public void sort() {
		portalActivities.sort();
	  }
	}
  
	/**
	* @description: Class implementing the sort functionality on create date
	**/
	public class PortalActivity implements Comparable {
	  
	  public SObject activity;
  
	  public PortalActivity(SObject obj) {
		this.activity = obj;
	  }
  
	  public Integer compareTo(Object compareTo) {
		PortalActivity portalActivity = (PortalActivity) compareTo;
		
		if((Datetime) portalActivity.activity.get('CreatedDate') > (Datetime) this.activity.get('CreatedDate')) return +1;
		if((Datetime) portalActivity.activity.get('CreatedDate') < (Datetime) this.activity.get('CreatedDate')) return -1;
		return 0;
	  }
	}
  
	/***********************************
	 * Dynamic SOQL Query Field Lists
	 **********************************/
	// List of Activity fields for dynamic query
	private List<String> ACTIVITY_FIELDS = new List<String> {
	  'Id',
	  'CallType',
	  'CreatedDate',
	  'Description',
	  'IsVisibleInSelfService',
	  'Owner.Name',
	  'RecordType.DeveloperName',
	  'Subject',
	  'TaskSubType',
	  'Title__c',
	  'Type',
	  'WhatId',
	  'WhoId'
	};
	// List of Case fields for dynamic query
	private List<String> CASE_FIELDS = new List<String> {
	  'Id',
	  'AccountId',
	  'Account.Name',
	  'Account.SFDC_Account_Id__c',
	  'CaseNumber',
	  'ClosedDate',
	  'Contact.Email',
	  'Contact.FirstName',
	  'Contact.LastName',
	  'Contact.Local_First_Name__c',
	  'Contact.Local_Last_Name__c',
	  'Contact.SFDC_Contact_Id__c',
	  'Contact.SCP_Timezone__c',
	  'Contact.Phone',  //SCP1-1437
	  'CreatedDate',
	  'Description',
	  'LastModifiedDate',
	  'Legacy_Case_Number__c',
	  'Origin',
	  'OwnerId',
	  'Owner.FirstName',
	  'Owner.LastName',
	  'Owner.Type',
	  'Priority',
	  'RecordType.DeveloperName',
	  'Resolution__c',
	  'Status',
	  'Subject',
	  'SCP_Case_Site__c',
	  'SCP_Customer_Ticket_Number__c',
	  'SCP_End_User_Account__r.Name',
	  'SCP_End_User_Account__r.SFDC_Account_Id__c',
	  'SCP_Entitlement_Level__c',
	  'SCP_Entitlement_Region__c',
	  'SCP_Entitlement_Status__c',
	  'SCP_Environment_Information__c',
	  'SCP_Root_Cause__c',
	  'SCP_Support_Product__c',
	  'SCP_Support_Product__r.Name',
	  'SCP_Support_Product__r.External_Id__c',
	  'Support_Product_Version__r.Name',
	  'SCP_SLA_Commit_To__c',
	  'SCP_Time_to_Relief_Date_Time__c'
	};
  
	// List of Case fields for dynamic query
	private List<String> CASE_PARENT_FIELDS = new List<String> {
	  'Id',
	  'AccountId',
	  'ContactId',
	  'Description',
	  'RecordTypeId',
	  'SCP_End_User_Account__c',
	  'SCP_Support_Product__c',
	  'Support_Product_Version__c',
	  'Subject'
	};
  
	// List of Case fields for dynamic query
	private List<String> CASE_ARTICLE_FIELDS = new List<String> {
	  'Id',
	  'ArticleLanguage',
	  'ArticleVersionNumber',
	  'CaseId',
	  'IsSharedByEmail',
	  'KnowledgeArticleId'
	};
  
	// List of collaboration request fields
	private List<String> COLLABORATION_REQUEST_FIELDS = new List<String> {
	  'Id',
	  'Additional_Information__c',
	  'CreatedDate',
	  'External_Tracking_ID__c',
	  'Request_Details__c',
	  'Name',
	  'Owner.Name',
	  'Owner.FirstName',
	  'Owner.LastName',
	  'Reproducable__c',
	  'Resolution__c',
	  'Root_Cause__c',
	  'Steps_Taken__c',
	  'Type__c'
	};
  
	// List of EmailMessage fields for dynamic query
	private List<String> EMAIL_MESSAGE_FIELDS = new List<String> {
	  'Id',
	  'CreatedDate',
	  'FromAddress',
	  'Incoming',
	  'ParentId',
	  'RelatedToId',
	  'Subject',
	  'TextBody',
	  'ToAddress'
	};
  
	// List of KnowledgeArticle fields for dynamic query
	private List<String> KNOWLEDGE_ARTICLE_VERSION_FIELDS = new List<String> {
	  'Id',
	  'ArticleCaseAttachCount',
	  'ArticleNumber',
	  'Article_Status__c',
	  'External_Article_Number__c',
	  'IsLatestVersion',
	  'IsVisibleInApp',
	  'IsVisibleInPkb',
	  'KnowledgeArticleId',
	  'Language',
	  'PublishStatus',
	  'Title',
	  'VersionNumber'
	};
  
	//List of CaseComment fields for dynamic query  SCP1-1759 
	/*
	*/
	private List<String> CASE_COMMENT_FIELDS = new List<String> {
	  'Id', 
	  'CreatedDate', 
	  'IsPublished', 
	  'CreatedBy.name', 
	  'CommentBody'
	};
	
	//List of Case Notes fields for dynamic query  SCP1-1759 
	private List<String> CONTENT_DOCUMENT_LINK_FIELDS = new List<String> {
	  'Id', 
	  'ContentDocumentId',
	  'ShareType',
	  'Visibility'
	};
	private List<String> CONTENT_DOCUMENT_NOTE_FIELDS = new List<String> {
	  'Id', 
	  'CreatedDate',
	  'CreatedBy.name',
	  'Title',
	  'TextPreview',
	  'Content',
	  'ContentSize'
	};
  
	//List of FeedItem fields for dynamic query     SCP1-1759
	// BKFX-6510 - fields for types besides TextPost
	private List<String> FEED_ITEM_FIELDS = new List<String> {
	  'Id',
	  'CreatedDate',
	  'Visibility',
	  'Body',
	  'InsertedBy.name',
	  'ParentId',
	  'Type',
	  'Title',
	  'LinkUrl',
	  'RelatedRecordId'
	};
  
	private List<String> FEED_ITEM_TYPES = new List<String> {
	  'TextPost',
	  'ContentPost',
	  'QuestionPost',
	  'LinkPost'
	};
  
	//List of FeedComment fields for dynamic query     SCP1-2460
	private List<String> FEED_COMMENT_ITEM_FIELDS = new List<String> {
	  'Id',
	  'CreatedDate',
	  'CommentBody',
	  'InsertedBy.name',
	  'FeedItemId'
	};
  
	//List of Case
	/*********************************
	 * End SOQL field lists
	 *********************************/
  
	/*********************************
	 * Constants
	 ********************************/
	private static final String DATE_FORMAT = 'yyyy-MM-dd\'T\'HH:mm:ss\'Z\'';
	public static final String VERSION = 'VERSION';
	public static final String SUBPRODUCT = 'SUBPRODUCT';
	public static final String MODULE = 'MODULE';
  
	/*********************************
	 * Instance variables
	 ********************************/
	
	public Id caseId;
	//public Id contactId;
	public String siebelRowId;
	public CaseCreateDto caseCreateDto;
	public CaseUpdateDto caseUpdateDto;
	public CaseSearchRequestDto caseSearchRequestDto;
	
	private List<Case> cases;
	private CaseDetailDto caseDetailDto;
	private Contact contact;
	private Case cse;
	private Task newTask;
  
	/**
	 * Description: Search for cases for a contact and return List of CaseListDtos
	 * @return: List<CaseListDto>
	 */
	public List<CaseListDto> searchForCases() {
  
	  List<CaseListDto> caseListDtos = new List<CaseListDto>();
	  // build dynamic query
	  String queryFields = String.join(this.CASE_FIELDS,', ');
	  
	  List<String> whereClauses = new List<String>();
  
	  system.debug('searchForCases - begin');
  
	  //SCP1-1954 exclude spam cases
	  whereClauses.add('SCP_Root_Cause__c not in (\'Duplicate Case\', \'Spam\', \'Testing\') ');
  
	  if(String.isNotBlank(this.caseSearchRequestDto.contactId)) {
		whereClauses.add('Contact.SFDC_Contact_Id__c = \'' + this.caseSearchRequestDto.contactId + '\'');
	  }
	  if(this.caseSearchRequestDto.accountIds != null && !this.caseSearchRequestDto.accountIds.isEmpty()) {
		List<String> accountIds = this.caseSearchRequestDto.accountIds;
		whereClauses.add('Account.SFDC_Account_Id__c IN :accountIds');
	  }
	  if(String.isNotBlank(this.caseSearchRequestDto.caseNumber)) {
		whereClauses.add('(Legacy_Case_Number__c = \'' + this.caseSearchRequestDto.caseNumber  + '\' OR CaseNumber = \'' + this.caseSearchRequestDto.caseNumber + '\')');
	  }
	  if(String.isNotBlank(this.caseSearchRequestDto.productId)) {    
		//8/29/22 ldw bug - was searching support product version with product's id.  no jira ticket yet.
		whereClauses.add('SCP_Support_Product__r.External_Id__c = \'' + this.caseSearchRequestDto.productId + '\'');
	  }
	  if(this.caseSearchRequestDto.statuses != null && !this.caseSearchRequestDto.statuses.isEmpty()) {
		List<String> statuses = this.caseSearchRequestDto.statuses;
		whereClauses.add('Status IN :statuses');
	  }
	  if(String.isNotBlank(this.caseSearchRequestDto.titleContains)) {
		whereClauses.add('Subject LIKE \'%' + this.caseSearchRequestDto.titleContains + '%\'');
	  }
	  if(String.isNotBlank(this.caseSearchRequestDto.severity)) {
		whereClauses.add('Priority = \'' + this.caseSearchRequestDto.severity + '\'');
	  }
	  if(this.caseSearchRequestDto.updatedSince != null) {
		Datetime updatedSince = (Datetime) this.caseSearchRequestDto.updatedSince;
		whereClauses.add('LastModifiedDate >= :updatedSince' );
	  }
  
	  String query = 'SELECT ' + queryFields + ' FROM Case ';
	  if(!whereClauses.isEmpty()) {
		query += 'WHERE ';
		query += String.join(whereClauses, ' AND ');
	  }
	  query += ' WITH SECURITY_ENFORCED ORDER BY LastModifiedDate DESC';
  
	  system.debug('searchForCases - query: ' + query);
  
	  //execute query
	  this.cases = System.Database.query(query);
  
	  for(Case cse : this.cases) 
	  {
		caseListDtos.add(new CaseListDto(cse));
	  }
	  return caseListDtos;
	}
	
	/**
	 * Description: Search for a case, its related activities, email, and linked knowledge articles 
	 *              and return a CaseDetailDto
	 * @return: CaseDetailDto
	 * 
	 * ** 9/23/22 BKFX-6108 - "Aggregate query has too many rows for direct assignment, use FOR loop"
	 *    This needs to be rewritten as separate queries.
	 */
	/*
	public CaseDetailDto searchForCase_OLD() {
  
	  String taskRecordType = 'SCP_Activities';
	  String queryFields = String.join(this.CASE_FIELDS,', ');
	  String activityWhereClause = 'WHERE TaskSubType = \'Task\' AND IsVisibleInSelfService = true AND RecordType.DeveloperName = :taskRecordType ';
	  
	  String taskSubQuery = ',(SELECT ' + String.join(this.ACTIVITY_FIELDS,', ');
	  taskSubQuery+= ' FROM Tasks ' + activityWhereClause + ' ORDER BY CreatedDate DESC)';
  
	  String emailMessageSubQuery = ',(SELECT ' + String.join(this.EMAIL_MESSAGE_FIELDS,', ');
	  emailMessageSubQuery+= ' FROM EmailMessages ORDER BY CreatedDate DESC )';
  
	  String caseArticleSubQuery = ',(SELECT ' + String.join(this.CASE_ARTICLE_FIELDS,', ');
	  caseArticleSubQuery += ' FROM CaseArticles ) ';
  
	  String collaborationRequestSubQuery = ',(SELECT Id';
	  collaborationRequestSubQuery += ' FROM Collaboration_Requests__r ORDER BY CreatedDate DESC ) ';
  
	  String relatedCasesSubQuery = ',(SELECT ' + String.join(this.CASE_FIELDS,', ');
	  relatedCasesSubQuery += ' FROM Cases ORDER BY CreatedDate DESC ) ';
  
	  //SCP1-1759 additional case detail 
	  String caseCommentsSubQuery = ', (SELECT ' + String.join(this.CASE_COMMENT_FIELDS, ', ');
	  caseCommentsSubQuery += ' FROM CaseComments ORDER BY CreatedDate DESC) ';
  
	  //SCP1-1759 additional case detail 
	  String caseNotesSubQuery = ', (SELECT ' + String.join(this.CONTENT_DOCUMENT_LINK_FIELDS, ', ');
	  caseNotesSubQuery += ' FROM ContentDocumentLinks ORDER BY SystemModstamp DESC) ';
  
	  //SCP1-1759 additional case detail
	  String caseFeedItemsSubQuery = ', (SELECT ' + String.join(this.FEED_ITEM_FIELDS, ', ');
	  caseFeedItemsSubQuery += ' FROM Feeds WHERE Type = \'TextPost\' ORDER BY CreatedDate DESC) ';
  
	  Id caseId = this.caseId;
	  String query = 'SELECT ' + queryFields;
	  query+= taskSubQuery;
	  query+= emailMessageSubQuery;
	  query+= caseArticleSubQuery;
	  query+= collaborationRequestSubQuery;
	  query+= relatedCasesSubQuery;
	  query+= caseCommentsSubQuery;
	  query += CaseNotesSubQuery;
	  query+= caseFeedItemsSubQuery;
	  query+= ' FROM Case ';
	  query += ' WHERE Id = :caseId LIMIT 1';
  
	  try {
		this.cases = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR => ' + e.getStackTraceString());
	  }
	  if(this.cases.size()<>1) {
		throw new SCP_CaseApiDomain.ApiNoRecordFoundException('SCP_CaseApiDomain.getCaseDetailDtoByCaseId - Case Not found for Id: ' + this.caseId);
	  }
  
	  this.cse = this.cases[0];
	  loadCaseDetailDto();
	  
	  return this.caseDetailDto;
	}
	*/
	public CaseDetailDto searchForCase() {
  
	  Id caseId = this.caseId;
	  String query = 'SELECT ' + String.join(this.CASE_FIELDS,', ');
	  query+= ' FROM Case WHERE Id = :caseId LIMIT 1';
  
	  try {
		this.cases = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR => ' + e.getStackTraceString());  // ** DO ** - handle error with integration log record
	  }
	  if(this.cases.size()<>1) {
		throw new SCP_CaseApiDomain.ApiNoRecordFoundException('SCP_CaseApiDomain.getCaseDetailDtoByCaseId - Case Not found for Id: ' + this.caseId);
	  }
  
	  this.cse = this.cases[0];
	  loadCaseDetailDto();
	  
	  return this.caseDetailDto;
	}
  
	/**
	* @description: Populates the CaseDetailDto class for the case
	* @params Case
	**/
	private void loadCaseDetailDto() {
  
	  // load the case detail dto
	  this.caseDetailDto = new CaseDetailDto(this.cse);
	  this.caseDetailDto.Kbs = new List<CaseArticleDto>();
	  this.caseDetailDto.Activities = new List<ActivityDto>();
	  this.caseDetailDto.CollabRequests = new List<CollaborationRequestDto>();
	  this.caseDetailDto.RelatedCases = new List<CaseDetailDto>();
	  this.caseDetailDto.Comments = new List<CaseCommentsDto>();
	  this.caseDetailDto.Notes = new List<NotesDto>();
	  this.caseDetailDto.ChatterItems = new List<ChatterFeedItemDto>();
  
	  loadCaseArticleDtos();
	  loadCollaborationCaseDtos();
	  loadRelatedCases();
	  loadCaseComments();
	  loadCaseNotes();
	  loadCaseChatterDtos();

	  //BKFX-7074 LDW 7/19 moving activities to last.  Cases with a lot of very large emails end up exceeding
	  //  the string limit when the structure is converted to JSON and returned in CaseAPI.  Moving this to last
	  //  to ensure that the rest of the case gets loaded before we start truncating email body.
	  loadCaseActivityDtos();
	}
  
	/**
	* @description Populates the ActivityDto for any tasks or email messsages
	*              Uses a Wrapper class to sort the two different SObject types
	*              in chronological order by created date
	* @params List<task>, List<EmailMessage>
	**/
	private void loadCaseActivityDtos() {
	  Id caseId = this.caseId;
	  List<Task> taskList = new List<Task>();
	  List<EmailMessage> emailList = new List<EmailMessage>();
  
	  //Cannot do sub-queries on the case, larger cases with lots of child activity error out
	  //BKFX-6245 LDW 10/28/22 remove the record type filter ( AND RecordType.DeveloperName = \'SCP_Activities\'), data migration loaded all historical public comments with default record type
	  String query = 'SELECT ' + String.join(this.ACTIVITY_FIELDS,', ');
	  String activityWhereClause = 'WHERE WhatId = :caseId and TaskSubType = \'Task\' AND IsVisibleInSelfService = true ';
	  query+= ' FROM Task ' + activityWhereClause + ' ORDER BY CreatedDate DESC';
  
	  try {
		taskList = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR querying for activities => ' + e.getMessage() + ' ' + e.getStackTraceString()); // ** DO ** handle error with integration log
	  }
  
	  query = 'SELECT ' + String.join(this.EMAIL_MESSAGE_FIELDS,', ');
	  query+= ' FROM EmailMessage WHERE RelatedToId = :caseId ORDER BY CreatedDate DESC';
	  
	  try {
		emailList = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR querying for emails => ' + e.getMessage() + ' ' + e.getStackTraceString());  // ** DO ** handle error with integration log
	  }
  
	  this.caseDetailDto.Activities = getActivityDtos(taskList, emailList);
	}
  
	/**
	* @description returns the ActivityDto for any tasks or email messsages
	*              Uses a Wrapper class to sort the two different SObject types
	*              in chronological order by created date
	* @params List<task>, List<EmailMessage>
	* @return List<ActivityDto> - list of activity dtos for tasks and emails passed in
	*
	**/
	public List<ActivityDto> getActivityDtos(List<Task> tasks, List<EmailMessage> emails) {
  
	  List<ActivityDto> activityDtos = new List<ActivityDto>();
	  PortalActivityWrapper wrapper = new PortalActivityWrapper();
	  for(Task tsk : tasks) {
		wrapper.addPortalActivity((SObject) tsk); 
	  }
  
	  for(EmailMessage msg : emails) {
		wrapper.addPortalActivity((SObject) msg);
	  }
  
	  wrapper.sort();
  
	  //BKFX-7074 LDW 7/19 cases with large amounts of emails and/or large email body content are causing
	  // us to exceed the 6MB string limit when converting this structure to JSON in the CaseAPI class.
	  // Heap errors are not catchable therefore the only way to prevent a fatal error is to try and
	  // prevent the structure from ever getting that big.  For email messages, if we're approaching the 
	  // limit (5MB out of 6MB limit) start replacing the email body with a "cannot display" message.  Emails
	  // are being displayed in reverse chronological order so the most recent ones should insert with full
	  // body, as we go down the list to older emails those may end up getting omitted.  Better than forcing a
	  // limit on each email body regardlesss of potential total size.

	  integer strLen = 0;
	  integer stringMax = 5000000;
	  try {
		stringMax = integer.valueof(Label.SCP_Case_API_String_Max);
	  } catch (Exception ex) { }

	  for(PortalActivity obj : wrapper.portalActivities) {
		if(obj.activity.getSObjectType() == Schema.Task.getSObjectType()) {
		  activityDtos.add(new ActivityDto((Task) obj.activity)); 
		}
		else if(obj.activity.getSObjectType() == Schema.EmailMessage.getSObjectType()) {
			activityDto em = new ActivityDto((EmailMessage) obj.activity);

			if (em.Details.EmailBody != null) {
				if (strLen + em.Details.EmailBody.length() > stringMax) {
					em.Details.EmailBody = 'Cannot display, exceeds data limit.';
				}
				strLen += em.Details.EmailBody.length();
			}
		  activityDtos.add(em);
		}
	  }
	  return activityDtos;
	}
  
	/**
	* @description populates the ActivityDto for any collaboration requests
	*              because we cannot get the activities in the regular case query,
	*              need to query the collaboration cases again to retrieve any tasks
	* @params List<task>, List<EmailMessage>
	**/
	private void loadCollaborationCaseDtos() {
	  Id caseId = this.caseId;
	  List<Collaboration_Request__c> collabList = new List<Collaboration_Request__c>();
  
	  String query = 'SELECT Id FROM Collaboration_Request__c WHERE Case__c = :caseId ORDER BY CreatedDate DESC ';
  
	  try {
		collabList = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR querying for collab requests => ' + e.getMessage() + ' ' + e.getStackTraceString());  // ** DO ** handle error with integration log
	  }
  
	  Set<Id> collaborationRequestIds = new Set<Id>();
	  for(Collaboration_Request__c request : collabList) {
		collaborationRequestIds.add(request.Id);
	  }
  
	  List<Collaboration_Request__c> requests = getCollaborationRequests(collaborationRequestIds, null, this.COLLABORATION_REQUEST_FIELDS);
  
	  if (requests == null || requests.size() == 0) return;
  
	  for(Collaboration_Request__c request : requests) {
		CollaborationRequestDto requestDto = new CollaborationRequestDto(request);
		requestDto.Activities = getActivityDtos(request.Tasks, new List<EmailMessage>());
		requestDto.ChatterItems = getCollabChatterFeedDtos(request.Feeds);
		requestDto.Notes = loadCollabNotes(request.ContentDocumentLinks);
		this.caseDetailDto.CollabRequests.add(requestDto);
	  }
	}
  
	  /**
	* @description retrieves the collaboration requests and activities 
	*              because we cannot get the activities in the regular case query,
	*              need to query the collaboration cases again to retrieve any tasks
	*              SCP1-1759 adding chatter
	* @params Set<Id> - collaboration request ids
	* @return List<Collaboration_Request__c>
	*
	**/
	public List<Collaboration_Request__c> getCollaborationRequests(Set<Id> requestIds, set<string> requestNums, List<string> crFields) {
  
	  system.debug('getCollaborationRequests : requestIds ' + requestIds);            
	  system.debug('getCollaborationRequests : requestNums ' + requestNums);            
	  system.debug('getCollaborationRequests : crFields ' + crFields);            
  
	  String taskSubQuery = ',(SELECT ' + String.join(this.ACTIVITY_FIELDS,', ');
	  String activityWhereClause = 'WHERE TaskSubType = \'Task\' ';
	  taskSubQuery+= ' FROM Tasks ' + activityWhereClause + ' ORDER BY CreatedDate DESC)';
  
	  //SCP1-1759 additional case detail
	  String crFeedItemsSubQuery = ', (SELECT ' + String.join(this.FEED_ITEM_FIELDS, ', ');
	  //crFeedItemsSubQuery += ' FROM Feeds WHERE Type = \'TextPost\' ORDER BY CreatedDate DESC) ';
	  crFeedItemsSubQuery += ' FROM Feeds WHERE Type in (\'' + String.join(this.FEED_ITEM_TYPES, '\',\'') + '\') ORDER BY CreatedDate DESC) ';
  
	  //SCP1-1759 additional case detail
	  String crNotesSubQuery = ', (SELECT ' + String.join(this.CONTENT_DOCUMENT_LINK_FIELDS, ', ');
	  crNotesSubQuery += ' FROM ContentDocumentLinks ORDER BY SystemModstamp DESC) ';
	  
	  String query = 'SELECT ' + String.join(crFields,', ');
	  query+= taskSubQuery;
	  query += crFeedItemsSubQuery;
	  query += crNotesSubQuery;
	  query += ' FROM Collaboration_Request__c ';
	  
	  if (requestIds != null && requestIds.size() > 0)
		query += ' WHERE Id IN :requestIds ORDER BY CreatedDate DESC';
	  else if (requestNums != null && requestNums.size() > 0)
		query += ' WHERE Name IN :requestNums ORDER BY CreatedDate DESC';
	  else
	  {
		system.debug('requestIds and requestNums are both null, exiting');
		return null;
	  }
  
	  system.debug('getCollaborationRequests : query ' + query);            
  
	  List<Collaboration_Request__c> ret = new list<collaboration_request__c>();
	  try {
		ret = database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR => ' + e.getMessage() + ' ' + e.getStackTraceString());
		throw new SCP_CaseApiDomain.ApiException('getCollaborationRequests unexpected error: ' + e.getMessage() + ' '+ e.getStackTraceString());
	  }
	  if(ret == null || ret.size() == 0) {
		System.debug('ERROR => record not found');
		throw new SCP_CaseApiDomain.ApiNoRecordFoundException('Collaboration Request Not found for Id: ' + requestIds + ' / Num: ' + requestNums);
	  }
  
	  return ret;
	}
  
	/**
	* @description Populates the Related Cases Dto for any child cases
	*            
	**/
	private void loadRelatedCases() {
	  Id caseId = this.caseId;
	  List<Case> caseList = new List<Case>();
  
	  String query = 'SELECT ' + String.join(this.CASE_FIELDS,', ');
	  query += ' FROM Case WHERE ParentID = :caseId ORDER BY CreatedDate DESC  ';
  
	  system.debug('loadRelatedCases ' + query);
	  
	  try {
		caseList = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR querying for related cases => ' + e.getMessage() + ' ' + e.getStackTraceString());  // ** DO ** handle error with integration log
	  }
  
	  for(Case cse : caseList) {
		this.caseDetailDto.RelatedCases.add(new caseDetailDto(cse));
	  }
	}
  
	/**
	* @description Populates the CaseCommentsDto for any case comments    SCP1-1759 
	*            
	**/
	private void loadCaseComments() {
	  Id caseId = this.caseId;
	  List<CaseComment> commentList = new List<CaseComment>();
  
	  String query = 'SELECT ' + String.join(this.CASE_COMMENT_FIELDS, ', ');
	  query += ' FROM CaseComment WHERE ParentId = :caseId ORDER BY CreatedDate DESC ';
  
	  system.debug('loadCaseComments: ' + query);
	  
	  try {
		commentList = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR querying for case comment => ' + e.getMessage() + ' ' + e.getStackTraceString());  // ** DO ** handle error with integration log
	  }
  
	  for(CaseComment c : commentList) {
		this.caseDetailDto.Comments.add(new CaseCommentsDto(c));
	  }
	}
  
	/**
	* @description Populates the NotesDto for any case notes    SCP1-1759
	*            
	**/
	private void loadCaseNotes() {
	  Id caseId = this.caseId;
	  List<ContentDocumentLink> notesList = new List<ContentDocumentLink>();
  
	  String query = 'SELECT ' + String.join(this.CONTENT_DOCUMENT_LINK_FIELDS, ', ');
	  query += ' FROM ContentDocumentLink WHERE LinkedEntityId = :caseId ORDER BY SystemModstamp DESC ';
  
	  try {
		notesList = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR querying for case notes => ' + e.getMessage() + ' ' + e.getStackTraceString());  // ** DO ** handle error with integration log
	  }
  
	  set<id> docIdSet = new set<id>();
	  //Get the ContentDocumentID from the sub-query on contentDocumentLinks
	  for(ContentDocumentLink c : notesList) {
		docIdSet.add(c.ContentDocumentId);
	  }
  
	  this.caseDetailDto.Notes.addall(getNotes(docIdSet));
	}
	private List<NotesDto> getNotes(Set<Id> noteIds) {
	  list<NotesDto> ret = new List<NotesDto>();
  
	  //Build the query
	  String query = 'SELECT ' + String.join(this.CONTENT_DOCUMENT_NOTE_FIELDS,', ');
	  query += ' FROM ContentNote WHERE Id in :noteIds and FileType = \'SNOTE\' order by CreatedDate DESC';
  
	  for (ContentNote note : database.query(query))
	  {
		NotesDto newN = new NotesDto(note);
		ret.add(newN);
	  }
  
	  return ret;
	}
  
	/**
	* @description Populates the ChatterFeedItemDto for any case feed items    SCP1-1759
	*            
	**/
	private void loadCaseChatterDtos() {
	  Id caseId = this.caseId;
	  List<CaseFeed> chatterList = new List<CaseFeed>();
  
	  String query = 'SELECT ' + String.join(this.FEED_ITEM_FIELDS, ', ');
	  //query += ' FROM CaseFeed WHERE ParentId = :caseId and Type = \'TextPost\' ORDER BY CreatedDate DESC ';
	  query += ' FROM CaseFeed WHERE ParentId = :caseId and Type in (\'' + String.join(this.FEED_ITEM_TYPES, '\',\'') + '\') ORDER BY CreatedDate DESC ';
  
	  try {
		chatterList = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR querying for case feed => ' + e.getMessage() + ' ' + e.getStackTraceString());  // ** DO ** handle error with integration log
	  }
	  
	  this.caseDetailDto.ChatterItems = getCaseChatterFeedDtos(chatterList);
	}    
	private List<ChatterFeedItemDto> getCaseChatterFeedDtos(List<CaseFeed> feeds) {
	  map<id,ChatterFeedItemDto> feedDtoMap = new Map<id,ChatterFeedItemDto>();
	  Set<id> feedIds = new set<id>();
  
	  for(CaseFeed f : feeds) {
		feedDtoMap.put(f.id, new ChatterFeedItemDto(f));
		feedIds.add(f.id);
	  }
  
	  getFeedCommentDtos(feedIds, feedDtoMap);
  
	  return FeedDtoMap.values();
	}
	public List<ChatterFeedItemDto> getCollabChatterFeedDtos(List<Collaboration_Request__Feed> feeds) {
	  Map<id, ChatterFeedItemDto> feedDtoMap = new Map<Id, ChatterFeedItemDto>();
	  Set<id> feedIds = new Set<ID>();
  
	  for(Collaboration_Request__Feed f : feeds) {
		feedDtoMap.put(f.id, new ChatterFeedItemDto(f));
		feedIds.add(f.id);
	  }
  
	  getFeedCommentDtos(feedIds, feedDtoMap);
  
	  return feedDtoMap.values();
	}
  
	private void getFeedCommentDtos(set<id> feedIdSet, Map<id, ChatterFeedItemDto> feedDtoMap)
	{
	  if (feedIdSet != null && feedIdSet.size() > 0) {
		//Feed Comments
		String crFeedCommentsQuery = 'SELECT ' + String.join(this.FEED_COMMENT_ITEM_FIELDS, ', ');
		crFeedCommentsQuery += ' FROM FeedComment WHERE FeedItemId in :feedIdSet ORDER BY FeedItemId, CreatedDate DESC ';
  
		system.debug('querying for feed comnents ' + crFeedCommentsQuery);
  
		List<FeedComment> feedCommentList = database.query(crFeedCommentsQuery);
  
		for (FeedComment fc : feedCommentList) {
		  if (FeedDtoMap.containsKey(fc.FeedItemId)) {
			FeedDtoMap.get(fc.FeedItemId).Comments.add(new ChatterFeedItemDto(fc));
		  }
		}
	  }
	}
  
	public List<NotesDto> loadCollabNotes(List<contentDocumentLink> docLinks) {
	  List<NotesDto> ret = new list<NotesDto>();
  
	  set<id> docIdSet = new set<id>();
	  //Get the ContentDocumentID from the sub-query on contentDocumentLinks
	  for(ContentDocumentLink c : docLinks) {
		docIdSet.add(c.ContentDocumentId);
	  }
  
	  return getNotes(docIdSet);
	}    
  
	/**
	* @description Populates the LinkedAricleDto with any linked articles
	**/
	private void loadCaseArticleDtos() {
	  Id caseId = this.caseId;
	  List<CaseArticle> articlesList = new List<CaseArticle>();
  
	  String query = 'SELECT ' + String.join(this.CASE_ARTICLE_FIELDS,', ');
	  query += ' FROM CaseArticle WHERE CaseId = :caseId ';
  
	  try {
		articlesList = System.Database.query(query);
	  }
	  catch(Exception e) {
		System.debug('ERROR querying for case articles => ' + e.getMessage() + ' ' + e.getStackTraceString());  // ** DO ** handle error with integration log
	  }
  
	  // exit if no linked articles
	  if(articlesList.isEmpty()) return;
  
	  Set<Id> knowledgeArticleIds = new Set<Id>();
	  List<Knowledge__kav> caseArticleVersions = new List<Knowledge__kav>();
	  Map<String,Knowledge__kav> articleVersionMap = new Map<String, Knowledge__kav>();
  
	  //build set for query filtering
	  for(CaseArticle article : articlesList) {
		knowledgeArticleIds.add(article.KnowledgeArticleId);
	  }
  
	  // need to query for the article version because get specfic attributes not on the CaseArticle
	  List<Knowledge__kav> articleVersions = getKnowledgeArticleVersions(knowledgeArticleIds);
  
	  // add in any linked articles
	  for(Knowledge__kav kav : articleVersions) {
		this.caseDetailDto.Kbs.add(new CaseArticleDto(kav));
	  }
	}
  
	/**
	* @description Returns list of article versions linked to a case
	* @params List<CaseArticle>
	* @return List<Knowledge__kav>
	**/
	private List<Knowledge__kav> getKnowledgeArticleVersions(Set<Id> knowledgeArticleIds) {
  
  
	  String whereClause = ' WHERE KnowledgeArticleId IN :knowledgeArticleIds ';
	  String ONLINE = 'Online';
	  String publishStatusOnline = ' AND PublishStatus = :ONLINE';
	  String baseQuery = 'SELECT ' + String.join(this.KNOWLEDGE_ARTICLE_VERSION_FIELDS,', ') + ' FROM Knowledge__kav ';
	  
	  // Query for the online versions
	  String query = baseQuery + whereClause + publishStatusOnline;
	  List<Knowledge__kav> articleVersions = System.Database.query(query);
  
	  return articleVersions;
	}
  
	/**
	* @description Creates a new case 
	* @params -
	* @return - CaseCreateResponseDto 
	**/
	public CaseCreateResponseDto createNewCase() {
	  
	  Case cse;
	  if(String.isBlank(this.caseCreateDto.ParentCaseId)) {
		cse = parseCaseCreateDto();
	  } else {
		cse = parseCaseCreateRelatedDto();
	  }
	  insert cse;
	  this.cse = cse;
	  
	  if(String.isNotBlank(this.CaseCreateDto.Comments)) {
		createRelatedCaseActivity();
	  }

      //ADO 14039 create lead if case is a hard fail
      if (!string.isblank(this.caseCreateDto.HardFailType))
	  	//LeadAPIServiceLayer.createLeadForCaseAPI(cse.Id, this.caseCreateDto);
	  	callCreateLeadFuture(cse.Id, JSON.serialize(this.caseCreateDto));
        
	  // new to requery case to get the case number for return payload
	  cse = SCP_Utilities.getCaseByCaseId(cse.Id, new List<String>{'Id','CaseNumber','SCP_Entitlement_Level__c'});
  
	  CaseCreateResponseDto responseDto = new CaseCreateResponseDto(cse); 
	  return responseDto;
	}
	
    @future(callout=true)
    public static void callCreateLeadFuture(id caseId, string data)
    {
        LeadAPIServiceLayer.createLeadForCaseAPI(caseId, (CaseCreateDto) JSON.deserialize(data, CaseCreateDto.class));
    }
    
	/**
	* @description - Parses a CaseCreateDto into a new instance of a Case SObject 
	* @return - Case
	**/
	private Case parseCaseCreateDto() {
	  Case cse = new Case();
  
	  // REFACTOR PHASE 2 -- does the below need to be so specific on the optional fields, it's now a lot of repetition
	  //                     because only one or two record types don't capture a particular field.  Does that matter on
	  //                     our end?  Severity on a support admin case for example is not being set because it's not
	  //                     optional or required.  Does it matter if we always just pass in whatever value we have and the
	  //                     calling layer can decide if/when they want to pass the value for whatever situation they have.
	  //                     this has been a continuing area of adjustment and it's taking so many cycles to just keep this
	  //                     logic so specific.  if it was open - populate the field if you have it - then it would be done.
  
	  //Required / Optional for all
	  cse.recordtypeid =  Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get(this.caseCreateDto.caseType).getRecordTypeId();       
	  cse.SCP_Support_Product__c = getSupportProductId();
	  cse.Description = this.caseCreateDto.caseDescription();
	  cse.Status = 'New';
	  cse.Origin = this.caseCreateDto.Origin;
	  if (!string.isblank(this.caseCreateDto.OwnerId)) cse.OwnerId = this.caseCreateDto.OwnerId;   //SCP1-1828 case owner for chat, always optional
  
	  //Required / Optional by case type
	  if (this.caseCreateDto.CaseType == SCP_Utilities.TECHNICAL_SUPPORT && String.isBlank(this.caseCreateDto.HardFailType)) {                
		cse.AccountId = getAccountId(this.caseCreateDto.AccountId);
		cse.AssetId = getAssetId();
		cse.ContactId = getContactId();
		cse.SCP_Customer_Ticket_Number__c = this.caseCreateDto.CustomerTrackingNum;
		cse.SCP_Environment_Information__c = this.caseCreateDto.EnvironmentInfo;
		cse.Support_Product_Version__c = getSupportProductVersionId();
		if(String.isNotBlank(this.caseCreateDto.EndUserAccountId)) {
		  cse.SCP_End_User_Account__c = getAccountId(this.caseCreateDto.EndUserAccountId);
		}            
		cse.Priority = this.caseCreateDto.Severity;
		cse.Subject = this.caseCreateDto.Title;
		cse.Language = 'EN_us';
	  }
	  else if (this.caseCreateDto.CaseType == SCP_Utilities.TECHNICAL_SUPPORT && !String.isBlank(this.caseCreateDto.HardFailType)) {                
		cse.ContactId = getContactId();
		cse.AccountId = getAccountId(this.caseCreateDto.AccountId);
		cse.Support_Product_Version__c = getSupportProductVersionId();
		if(String.isNotBlank(this.caseCreateDto.EndUserAccountId)) {
		  cse.SCP_End_User_Account__c = getAccountId(this.caseCreateDto.EndUserAccountId);
		}
		cse.Status = 'Closed';
		cse.Origin = 'Web';
		cse.Subject = this.caseCreateDto.Title; //'Hard Fail';  <-- SCP1-2142 not hard coded
		cse.SCP_Root_Cause__c = this.caseCreateDto.RootCause;
		cse.Resolution__c = this.caseCreateDto.Resolution;
		cse.SCP_Hard_Fail_Type__c = this.caseCreateDto.HardFailType;
	  }
	  else if (this.caseCreateDto.CaseType == SCP_Utilities.EXTERNAL_VULNERABILITY) {
		cse.Origin = 'Web';
		cse.SuppliedEmail = this.caseCreateDto.Email;
		cse.SuppliedName = this.caseCreateDto.Name;
		cse.SuppliedCompany = this.caseCreateDto.CompanyName;
		cse.SuppliedPhone = this.caseCreateDto.Phone;
		cse.SCP_Location_Time_Zone__c = this.caseCreateDto.Location;
		cse.SCP_Has_a_CVE_Been_Assigned__c = SCP_Utilities.convertBooleanToString(this.caseCreateDto.HasCVE);
		cse.SCP_Detailed_Description__c = this.caseCreateDto.caseDetailedDescription();
		cse.SCP_Planning_to_disclose_publicly__c = SCP_Utilities.convertBooleanToString(this.caseCreateDto.PlanToDisclose);
		Date newDiscloseDate = this.caseCreateDto.DiscloseDate;
		cse.SCP_If_yes_on_what_date__c = newDiscloseDate != null && newDiscloseDate.year() == 1 ? null : newDiscloseDate;
	  }
	  else if (this.caseCreateDto.CaseType == SCP_Utilities.LICENSING) {
		cse.ContactId = getContactId();
		cse.AccountId = getAccountId(this.caseCreateDto.AccountId);
		cse.Support_Product_Version__c = getSupportProductVersionId();
		cse.Subject = this.caseCreateDto.Title;
		cse.SuppliedEmail = this.caseCreateDto.Email;
		cse.SuppliedName = this.caseCreateDto.Name;
		cse.SuppliedCompany = this.caseCreateDto.CompanyName;
		cse.SuppliedPhone = this.caseCreateDto.Phone;
		cse.SCP_Location_Time_Zone__c = this.caseCreateDto.Location;
		cse.SCP_License_No__c = this.caseCreateDto.LicenseNumber;
		cse.SCP_US_Federal_From_Portal__c = this.caseCreateDto.IsFederal == null ? false : this.caseCreateDto.IsFederal;  //SCP1-1130
	  }
	  else if (this.caseCreateDto.CaseType == SCP_Utilities.SUPPORT_ADMIN) {
		cse.ContactId = getContactId();
		cse.AccountId = getAccountId(this.caseCreateDto.AccountId);
		cse.Support_Product_Version__c = getSupportProductVersionId();
		cse.Subject = this.caseCreateDto.Title;
		cse.SuppliedEmail = this.caseCreateDto.Email;
		cse.SuppliedName = this.caseCreateDto.Name;
		cse.SuppliedCompany = this.caseCreateDto.CompanyName;
		cse.SuppliedPhone = this.caseCreateDto.Phone;
		cse.SCP_License_No__c = this.caseCreateDto.LicenseNumber;
	  }
  
	  return cse;
	}
  
	private Id getSupportProductId() {
		//SCP1-1756 This is optional for some case record types, it cannot throw an error when it's missing.
		if (this.caseCreateDto.ProductId == null || this.caseCreateDto.ProductId == '') return null;

		Support_Product__c sp = SCP_Utilities.getSupportProductByExternalId(this.caseCreateDto.ProductId,new List<String>{'Id','External_Id__c'});

		if(sp==null) {
			throw new ApiNoRecordFoundException('No support product found for External Id: ' + this.caseCreateDto.ProductId);
		}

		return sp.Id;
	}
  
	private Id getSupportProductVersionId() {
		//This is optional for some case record types, it cannot throw an error when it's missing.
		if (this.caseCreateDto.ProductVersionId == null || this.caseCreateDto.ProductVersionId == '') return null;

		Support_Product_Version__c spa = SCP_Utilities.getSupportProductVersionByExternalId(this.caseCreateDto.ProductVersionId,new List<String>{'Id','External_Id__c'});
		
		if(spa==null) {
			throw new ApiNoRecordFoundException('No support product version found for External Id: ' + this.caseCreateDto.ProductVersionId);
		}
		return spa.Id;
	}
  
	private Id getAssetId() {
	  //This is optional for some case record types, it cannot throw an error when it's missing.
	  if (this.caseCreateDto.AssetNum == null || this.caseCreateDto.AssetNum == '') return null;
	  
	  Asset asset = SCP_Utilities.getAssetByName(this.caseCreateDto.AssetNum,new List<String>{'Id','Name'});
	  if(asset==null) {
		throw new ApiNoRecordFoundException('No asset found for Asset Number: ' + this.caseCreateDto.AssetNum);
	  }
	  return asset.Id;
	}
  
	private Id getAccountId(String extId) {
	  //This is optional for some case record types, it cannot throw an error when it's missing.
	  if (extId == null || extId == '') return null;
  
	  Account acct = SCP_Utilities.getAccountByExternalId(extId,new List<String>{'Id','SFDC_Account_Id__c'});
	  if(acct==null) {
		throw new ApiNoRecordFoundException('No account found for Id: ' + extId);
	  }
	  return acct.Id;
	}
  
	private Id getContactId() {
	  //This is optional for some case record types, it cannot throw an error when it's missing.
	  if (this.caseCreateDto.ContactId == null || this.caseCreateDto.ContactId == '') return null;
  
	  Contact con = SCP_Utilities.getContactByExternalId(this.caseCreateDto.ContactId,new List<String>{'Id','SFDC_Contact_Id__c'});
	  if(con==null) {
		throw new ApiNoRecordFoundException('No contact found for Contact Id: ' + this.caseCreateDto.ContactId);
	  }
	  return con.Id;
	}
  
	private Case parseCaseCreateRelatedDto() {
	  Case parentCse = SCP_Utilities.getCaseByCaseId(this.CaseCreateDto.ParentCaseId, this.CASE_PARENT_FIELDS);
	  
	  Case cse = new Case (
		ParentId = parentCse.Id,
		SCP_Customer_Ticket_Number__c = this.CaseCreateDto.CustomerTrackingNum,
		AccountId = parentCse.AccountId,
		ContactId = parentCse.ContactId,
		Description = parentCse.Description,
		Origin = 'Web',
		RecordTypeId = parentCse.RecordTypeId,
		SCP_End_User_Account__c = parentCse.SCP_End_User_Account__c,
		SCP_Support_Product__c = parentCse.SCP_Support_Product__c,
		Support_Product_Version__c = parentCse.Support_Product_Version__c,
		Subject = parentCse.Subject
	  );
  
	  return cse;
	}
  
	private void createRelatedCaseActivity() {
  
	  this.newTask = new Task();
	  this.newTask.Title__c = 'Customer Comment';  //SCP1-1457
	  this.newTask.Subject = 'Customer Comment';
	  this.newTask.Description = this.CaseCreateDto.Comments;
	  this.newTask.IsVisibleInSelfService = true;
	  this.newTask.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('SCP_Activities').getRecordTypeId();
	  this.newTask.Status = 'Completed';
	  this.newTask.Type = 'Notes';
	  this.newTask.WhatId = this.cse.Id;
	  this.newTask.WhoId = this.cse.ContactId;
	  this.newTask.ActivityDate = System.Date.today();
  
	  insert newTask;
  
	}
  
	/**
	* @description Updates a case 
	* 
	**/
	public void updateCase() {
  
	  Id caseId = Id.valueOf(this.caseUpdateDto.CaseId);
	  this.cse = SCP_Utilities.getCaseByCaseId(caseId, new List<String>{'Id','AccountId','ContactId','OwnerId', 'Owner.Type', 'Status'});
	  if(this.cse == null) {
		throw new ApiNoRecordFoundException('SCP_CaseApiDomain.updateCase - No case found for Id');
	  }
      if (!string.isblank(this.caseUpdateDto.UpdaterEmail))		//21105 won't have updater email on internal note
	  	this.contact = SCP_Utilities.getContactByEmailAndAccountId(this.caseUpdateDto.UpdaterEmail, this.cse.AccountId, new List<String>{'Id'});
  
	  setCaseUpdateFields();
  
	  try {
		createActivityForCase();
		update this.cse;
	  }
	  catch (Exception e) {
		system.debug('SCP_CaseApiDomain.updateCase - unknown exception: ' + e.getMessage() + ' ' + e.getStackTraceString());
		throw new ApiException('Case update failed: ' + e.getmessage());
	  }
	}
  
	private void createActivityForCase() {
  
	  this.newTask = new Task();
	  this.caseUpdateDto.setTaskFields(this.newTask);
	  if(this.contact == null) {
		this.newTask.Description += this.newTask.Description.length() > 0 ? '\n' : '';
		this.newTask.Description += 'Updater Email: ' + this.caseUpdateDto.UpdaterEmail;
	  }
      //21102 now passing public vs. private
      if (this.caseUpdateDto.PrivateNote) {
        this.newTask.IsVisibleInSelfService = false;
        this.newTask.Type = 'Notes'; 
      } else {
        this.newTask.IsVisibleInSelfService = true;
        this.newTask.Type = 'Notes - Portal'; // SCP-1281 distinguish between portal notes and internal notes for email confirmation logic
      }
	  this.newTask.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('SCP_Activities').getRecordTypeId();
	  this.newTask.Status = 'Completed';
	  this.newTask.WhatId = this.cse.Id;
	  this.newTask.WhoId = this.contact?.Id;
	  this.newTask.ActivityDate = System.Date.today();
  
	  if (this.cse.OwnerId != null && this.cse.Owner.Type == 'Queue') {
		system.debug('createActivityForCase - owner is queue, setting activity owner to quest integration');
		this.newTask.OwnerId = SCP_Utilities.getIntegrationUser().id;
	  }
	  else {
		system.debug('createActivityForCase - owner is user, setting activity owner to quest integration');
		this.newTask.OwnerId = this.cse.OwnerId;
	  }
  
	  insert newTask;
	}
  
	/**
	* @description move the CaseUpdateDto values to a case 
	**/
	public void setCaseUpdateFields() {
      //21105 for internal notes we don't need to update the case status
      if (this.caseUpdateDto.PrivateNote)
          return;

          // this is the default status for an update
	  cse.Status = 'Pending Agent Response';
        
	  // if the case was closed from the portal
	  // LDW #6475 10/10/24 can't overwrite root cause and resolution because that's updated by agent. Using sub-status instead.
	  // 	On reopen, also don't clear out the root cause and resolution, but clear out the sub-status.  Sub-status is tracked in audit.
	  // 	Validation rule prevents closure unless those fields are populated but integration user is in the PS to skip that.
	  
	  if(this.caseUpdateDto.Status == 'Closed') {
		cse.Status = 'Closed';
        cse.SCP_SubStatus__c = 'Customer Closed';
	  }
	  if(this.caseUpdateDto.Status == 'Reopen') {
		cse.Status = 'Pending Agent Response';
        cse.SCP_SubStatus__c = '';
	  }
	}
	
  }
/**
 * @description: Built for the service cloud project, this class
 *               contains all of the custom Dto classes for the api
 *               integrations.  It also has the business logic for 
 *               loading the dto's per the api payload spec 
 *                    
 * 	https://prodcloudoutlook.sharepoint.com/:x:/r/sites/ITPMO-SFDCServiceCloud/Shared%20Documents/General/Build/ApiFieldReview.xlsx?d=w02980de160494e739a2d77d59bfe540d&csf=1&web=1&e=5s3SWV   
**/
public with sharing class SCP_CollabRequestAPIDomain {
	/**
	* @description Internal custom exception used by this class for errors
	*/
	public class ApiException extends Exception {}
	public class ApiNoRecordFoundException extends Exception {}

	/**
	* @description: Dto for returning a collaboration requests
	**/
	public class CRDetailDto {

		public String crId;
		public String AccountId;
		public String AccountName;
		public String AccountLocation;
		public String AdditionalInformation;		
		public String CaseId;
		public String CaseNumber;
		public String ClosedDate;
		public String Created;
		public String Details;
		public String ExternalTrackingId;
		public String Owner;
		public String ProductId;
		public String Product;
		public String ProductModule;
		public String ProductVersion;
		public String Reproducible;
		public String Resolution;
		public String RequestId;
		public String RequestNumber;
		public String RequestType;
		public String Severity;
		public String Status;
		public String StepsTaken;
		public List<SCP_CaseApiDomain.ActivityDto> Activities;
		public List<SCP_CaseApiDomain.ChatterFeedItemDto> ChatterItems;	
		public List<SCP_CaseApiDomain.NotesDto> Notes;	        

		public CRDetailDto() {}

		public CRDetailDto(Collaboration_Request__c r) {

			this.crId = r.id;
			this.AccountId = r.case__r.account.SFDC_Account_Id__c;
			this.AccountName = r.case__r.account.name; 
			this.AccountLocation = r.case__r.account.site; 
			this.AdditionalInformation = r.additional_information__c; 
			this.CaseId = r.case__r.id; 
			this.CaseNumber = String.isNotBlank(r.Case__r.Legacy_Case_Number__c) ? r.Case__r.Legacy_Case_Number__c : r.Case__r.CaseNumber;
			this.ClosedDate = SCP_Utilities.getDateTimeAsString(r.Completed_Date__c,SCP_Utilities.GMT_DATETIME_FORMAT);
			this.Created = SCP_Utilities.getDateTimeAsString(r.createddate,SCP_Utilities.GMT_DATETIME_FORMAT);
			this.Details = r.Request_Details__c; 
			this.ExternalTrackingId = r.External_Tracking_ID__c; 
			this.Owner = r.owner.name; 
			this.ProductId = r.case__r.SCP_Support_Product__r.External_Id__c; 
			this.Product = r.case__r.SCP_Support_Product__r.name; 
			this.ProductModule = r.case__r.Support_Sub_Product_Module__r.Name; 
			this.ProductVersion = r.case__r.Support_Product_Version__r.Name; 
			this.Reproducible = r.Reproducable__c; 
			this.Resolution = r.Resolution__c; 
			this.RequestId = r.id; 
			this.RequestNumber = r.Name; 
			this.RequestType = r.Type__c; 
			this.Severity = r.Case_Priority__c;
			this.Status = r.Status__c;
			this.StepsTaken = r.Steps_Taken__c;

			this.Notes = new List<SCP_CaseApiDomain.NotesDto>();
			this.Activities = new List<SCP_CaseApiDomain.ActivityDto>();
			this.ChatterItems = new List<SCP_CaseApiDomain.ChatterFeedItemDto>();         
		}
	}

	/***********************************
	 * Dynamic SOQL Query Field Lists
	 **********************************/
	// List of collaboration request fields
	private List<String> COLLABORATION_REQUEST_FIELDS = new List<String> {
		'case__r.account.SFDC_Account_Id__c',
		'case__r.account.name',
		'case__r.account.site',
		'additional_information__c',
		'case__r.id',
		'case__r.legacy_case_number__c',
		'case__r.casenumber',
		'completed_date__c',
		'createddate',
		'Request_Details__c',
		'External_Tracking_ID__c',
		'owner.name',
		'case__r.SCP_Support_Product__r.External_Id__c',
		'case__r.SCP_Support_Product__r.name',
		'case__r.Support_Sub_Product_Module__r.Name',
		'case__r.Support_Product_Version__r.Name',
		'Reproducable__c',
		'Resolution__c',
		'id',
		'Name',
		'Type__c',
		'Case_Priority__c',
		'Status__c',
		'Steps_Taken__c'
	};

	//List of Collaboration Request
	/*********************************
	 * End SOQL field lists
	 *********************************/

	/*********************************
	 * Instance variables
	 ********************************/
	
	//search parameters - either id or num
	public Id crId;
	public string crNum;

	private List<Collaboration_Request__c> crs;
	private CRDetailDto crDetailDto;
	private Collaboration_Request__c cr;

	/**
	 * Description: Search for a CR, its related activities
	 *              and return a CRDetailDto
	 * @return: crDetailDto
	 */
	public CRDetailDto searchForCR() {

		SCP_CaseAPIDomain dom = new SCP_CaseApiDomain();

		Set<id> crIds = new set<id>();
		Set<string> crNums = new set<string>();
		if (this.crId != null) crIds.add(this.crId);
		else if (!string.isblank(this.crNum)) crNums.add(this.crNum);

		try {
			List<Collaboration_Request__c> requests = dom.getCollaborationRequests(crIds, crNums, this.COLLABORATION_REQUEST_FIELDS);

			if (requests != null && requests.size() > 0)
			{
				Collaboration_Request__c request = requests[0];
				this.crDetailDto = new crDetailDto(request);
				this.crDetailDto.Activities = dom.getActivityDtos(request.Tasks, new List<EmailMessage>());
				this.crDetailDto.ChatterItems = dom.getCollabChatterFeedDtos(request.Feeds);
				this.crDetailDto.Notes = dom.loadCollabNotes(request.ContentDocumentLinks);
			}
        }
        catch (SCP_CaseApiDomain.ApiException apiExc) {
			throw new SCP_CollabRequestAPIDomain.ApiException(apiExc.getMessage() + ' ' + apiExc.getStackTraceString());
        }
        catch (SCP_CaseApiDomain.ApiNoRecordFoundException noRecordExc) {
			throw new SCP_CollabRequestAPIDomain.ApiNoRecordFoundException(noRecordExc.getMessage());
        }
        catch (Exception e) {
			throw new SCP_CollabRequestAPIDomain.ApiException(e.getMessage() + ' ' + e.getStackTraceString());
        }

		return this.crDetailDto;
	}

}
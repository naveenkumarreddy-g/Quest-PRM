public class LeadAPIDomain {
    public class ApiException extends Exception {}
    public class BadDataException extends Exception {}
    
    public static string AT_FED_GOV = 'Federal/Central Government';
    public static string AT_SLED = 'State/Local Government';
    public static string AT_EDU = 'College/University';
    public static string AT_DEFAULT = 'Commercial';
    
    public static string SF_DAPI = '005a000000912FgAAI';
    public static string UNASSIGNED_QUEUE = '00G30000001oe3QEAQ';
    
    public static string DEFAULT_LEAD_RT = 'Default_Lead_Record_Type';
    public static string MKTG_LEAD_RT = 'Marketing_Lead_Record_Type';
    public static string TRIAL_LEAD_RT = 'Trial';

    public static string LS_SAAS_TRIAL = 'SaaS Trial';
    
    public static string VAL_BANNED_COUNTRY = 'COUNTRY BANNED';
    public static string VAL_DUPLICATE_REQ = 'PRE FL-DUPLICATE';
    
    public static List<String> LEAD_FIELDS = new List<String> {
        'Id',
            'Type__c',
            'Status',
            
            'Email',
            'FirstName',
            'LastName',
            'Phone',
            'Street__c',
            'Country__c',
            'Country_Name__c',
            'City__c ',
            'StateID__c',	//Passes either ID or text value, flow copies id to State__c ignores text
            'State_Name__c',
            'Zip_Postal_Code__c',
            'Company',
            'Title',
            'Industry__c',
            'Account_Type_2__c',
            'Registration_Date__c',
            'LeadSource',
            'Asset_Name__c',
            'Asset_Code__c',
            'Product_Interest__c',
            'Product_Interest_Name__c',
            'Product_Group__c',
            'Product_Group_Name__c',
            'Comment__c',
            'OwnerId',
            'Owner.Name',
            'Email_Opt_In__c',
            'Source_Info_Link__c',
            'Eloqua_Num_of_Employees__c',
            'Eloqua_Num_of_Employees_Override__c',
            'Eloqua_Employee_Range__c',
            'Eloqua_Sales_Volume__c',
            'Eloqua_Sales_Range__c',
            'RecordType.DeveloperName',
            'RecordTypeId',
            'Eloqua_Matched_Contact__c',
            'Campaign__c',
            'Job_Function__c',
            'Job_Level__c'
            };
                
	public static list<String> LEAD_ACTION_FIELDS = new List<String> {
        'Id',
            'Lead__c',
            'CreatedDate',
            
            'CMSID__c',
            'Registration_Date__c',
            'Lead_Source__c',
            'Asset_Name__c',
            'Asset_Code__c',
            'Campaign__c',
            'Campaign__r.Name',
            'Buyers_Journey__c',
            'Product_Interest__c',
            'Product_Interest__r.Name',
            'Product_Group__c',
            'Product_Group__r.Name',
            'Product_Hierarchy__c',
            'Product_Hierarchy__r.Name',
            'Source_Info_Link__c',
            'Routing_Type__c',
            'Preassignment_Owner_Id__c',
            'Auto_MQL__c',
            'Comments__c'
            };
                            
	public static list<String> CAMPAIGN_FIELDS = new List<String> {
        'Id',
            'LeadId',
            'CampaignId',
            'Campaign.Name',
            'Lead.Name'
            };
                                        
	public class ResponseDto {
        public string leadId;
        public string type;
        public string leadStatus;
        
        public string email;
        public string firstName;
        public string lastName;
        public string phone;
        public string countryID;
        public string countryName;
        public string street;
        public string city;
        public string stateID;
        public string stateName;
        public string zip;
        public string company;
        public string title;
        public string industry;
        public string accountType;
        public date registrationDate;
        public string leadSource;
        public string assetName;
        public string assetCode;
        public string productInterestID;
        public string productInterest;
        public string productGroupID;
        public string productGroup;
        public string comments;
        public string ownerId;
        public string owner;
        public boolean optIn;
        public string linkSource;
        public decimal employeeSize;
        public string employeeRange;
        public decimal companyRevenue;
        public string revenueRange;
        public string recordType; 
        public string recordTypeId;
        public string matchedContactId;
        public List<LeadActionDto> actions;
        public List<CampaignDto> campaigns;
        public string jobLevel;
        public string jobFunction;       

                                            
        public ResponseDto() { }
        
        public ResponseDto(Lead l) {
            this.leadId = l.Id;
            this.type = l.Type__c;
            this.leadStatus = l.Status;
            
            this.email = l.Email;
            this.firstName = l.FirstName;
            this.lastName = l.LastName;
            this.phone = l.Phone;
            this.countryID = l.Country__c;
            this.countryName = l.Country_Name__c;
            this.street = l.Street__c;
            this.city = l.City__c ;
            this.stateID = l.StateID__c;	//passes id or text, flow copies id to state__c ignores text
            this.stateName = l.State_Name__c;
            this.zip = l.Zip_Postal_Code__c;
            this.company = l.Company;
            this.title = l.Title;
            this.industry = l.Industry__c;
            this.accountType = l.Account_Type_2__c;
            this.registrationDate = l.Registration_Date__c;
            this.leadSource = l.LeadSource;
            this.assetName = l.Asset_Name__c;
            this.assetCode = l.Asset_Code__c;
            this.productInterestID = l.Product_Interest__c;
            this.productInterest = l.Product_Interest_Name__c;
            this.productGroupID = l.Product_Group__c;
            this.productGroup = l.Product_Group_Name__c;
            this.comments = l.Comment__c;
            this.ownerId = l.OwnerId;
            this.owner = l.owner.Name;
            this.optIn = l.Email_Opt_In__c;
            this.linkSource = l.Source_Info_Link__c;
            this.employeeSize = l.Eloqua_Num_of_Employees__c;
            this.employeeRange = l.Eloqua_Employee_Range__c;
            this.companyRevenue = l.Eloqua_Sales_Volume__c;
            this.revenueRange = l.Eloqua_Sales_Range__c;
            this.recordType = l.RecordType.DeveloperName; 
            this.recordTypeId = l.RecordTypeId;
            this.matchedContactId = l.Eloqua_Matched_Contact__c;
            this.jobFunction = l.Job_Function__c;
            this.jobLevel = l.Job_Level__c;
            
            actions = new List<LeadActionDto>();
            campaigns = new List<CampaignDto>();
        }
    }
    
    public class UpsertDto {
        public boolean skipDQ;	//ADO 18130 
        public boolean isTrialLead;
        public boolean isSalesLead;
        public boolean isMktgLead;
        public string leadId;
        public string email;
        public string firstName;
        public string lastName;
        public string phone;
        public string countryID;	//Copied to country__c only if starts with a0k
        public string countryCode;	//Trials
        public string street;		//Trials
        public string city;
        public string stateID;		//Copied to state__c only if starts with a0y
        public string stateName;	//Trials
        public string zip;
        public string company;
        public decimal companySize;
        public string title;
        public string industry;
        public string cmsid;
        public date registrationDate;
        public string leadSource;
        public string assetName;
        public string assetCode;
        public string campaignName;
        public string campaignId;
        public string buyersJourney;
        public string productInterestID;
        public string productGroupID;
        public string productHierarchyID;
        public string comments;
        public string preAssignmentOwnerID;
        public boolean optIn;
        public string linkSource;
        public decimal employeeSize;
        public string employeeRange;
        public decimal companyRevenue;
        public string recordType;	//Passing developer name
        public string matchedContactId;
        public string mdmAccountId;	//case --> lead
        public string accountType;	//case --> lead
        public string routingType;	//case --> lead
        public string type;			//case--> lead
        public boolean autoMQL;		//ADO 15783
        public string jobLevel;     //ADO 20329
        public string jobFunction;  //ADO 20329
        
        public void validate() {
            this.isTrialLead = false;
            this.isSalesLead = false;
            this.isMktgLead = false;
            this.optIn = false;
            
            System.debug(LoggingLevel.DEBUG, 'LeadAPIDomain.UpsertDto.validate ::  this = ' + this);
            
            //Validate differently for sales lead
            if (this.recordType == DEFAULT_LEAD_RT)
                this.isSalesLead = true;
            if (this.recordType == MKTG_LEAD_RT)
                this.isMktgLead = true;
            
            //Data validations
            validateRecordType();
            requiredFieldCheck();
            bannedCountryCheck();	//also populates id if code passed, code (as name) if id passed, when record found.  used in defaultStateZip
            badDataCheck();
            duplicateRequestCheck();
            
            //Default Field Values            
            defaultStateZip();            
            convertCountryStateCode();	//should go above with data validations but we can use the code fields to default values without querying again
            defaultProductGroup();		//19793 take product group from product interest if PG wasn't passed
            defaultProductInterest();
            defaultCampaign();
        }
        
        @TestVisible 
        private void validateRecordType() {
            Map<String,Schema.RecordTypeInfo> rtMapByName = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName();
            if (rtMapByName == null || string.isblank(this.recordType) || !rtMapByName.keyset().contains(this.recordType)) {
                throw new LeadAPIDomain.ApiException('\'' + this.recordType + '\' is not a valid lead record type');
            }
        }
        
        @TestVisible 
        private void requiredFieldCheck() {
            string errors = '';
            
            //Country is required for all, need to do at least a banned country check
            if (string.isblank(this.countryID) && string.isblank(this.countryCode))
                throw new LeadAPIDomain.ApiException('countryID or countryCode is required');

            //The rest is only marketing leads have required fields
            if (!this.isMktgLead) return;
                       
            if(String.isBlank(this.email)) errors+='Email; ';
            if(String.isBlank(this.firstName)) errors+='FirstName; ';
            if(String.isBlank(this.lastName)) errors+='LastName; ';
            if(String.isBlank(this.countryID)) errors+='CountryId; ';
            if(String.isBlank(this.company)) errors+='Company; ';
            if(this.registrationDate == null) errors+='RegistrationDate; ';
            if(String.isBlank(this.leadSource)) errors+='LeadSource; ';
            if(String.isBlank(this.assetName)) errors+='AssetName; ';
            if(String.isBlank(this.assetCode)) errors+='AssetCode; ';
            if(String.isBlank(this.campaignName)) errors+='CampaignName; ';
            
            //Only validate product hierarchy & product interest for non marketing (i.e. sales).  Most sales API callers don't 
            //	have product interest and we don't use it for assignment any longer.  Hierarchy only goes to the lead action
            //	but sales leads don't get a lead action.
            if (!this.isSalesLead && String.isBlank(this.productHierarchyID)) errors+='ProductHierarchyID; ';
            if (!this.isSalesLead && String.isBlank(this.productInterestID)) errors+='ProductInterestID; ';
            
            //19793 take product group from product interest if we can, so require only if product interest also blank
            if(String.isBlank(this.ProductInterestID) && String.isBlank(this.productGroupID)) errors+='ProductGroupID; ';
            
            if(String.isBlank(this.recordType)) errors+='RecordType; ';
            
            System.debug(LoggingLevel.DEBUG, 'LeadAPIDomain.UpsertDto.validate ::  errors = ' + errors);
            
            if(String.isNotBlank(errors)) {
                String errorMessage = 'Missing the following required fields: '+errors;
                throw new LeadAPIDomain.ApiException(errorMessage);
            }
            
        }
        
        @TestVisible 
        private void bannedCountryCheck() {
            
            system.debug('bannedCountryCheck: id ' + this.countryId + ', code ' + this.countryCode);
            
            //Can't accurately check for banned countries because for the most part they aren't even country
            //records.  Sudan is but it's inactive, the rest don't even exist.  If we want this accurate
            //and not just "invalid value check" then this should be part of the Heroku check and use the list
            //from the spreadsheet.  
            List<country__c> cList = [SELECT id, name, (select id, name, val__c from States__r) FROM country__c
                                         where active__c = true
                                         and (id = :this.countryId
                                         	or Name = :this.countryCode 
                                            or Country_Code__c = :this.countryCode) limit 1]; 

            if (cList == null || cList.size() == 0) 
                throw new LeadAPIDomain.BadDataException(VAL_BANNED_COUNTRY);
            
            //Else if found, populate id / code if missing.  Used in defaultStateZip
            if (string.isblank(this.countryId)) this.countryId = cList[0].Id;
            if (string.isblank(this.countryCode)) this.countryCode = cList[0].Name;
            
            //make sure state ID and name are populated as long as I've already queried for countries
            if (this.countryCode == 'United States') {
                map<string, string> statesIdMap = new map<string, string>();
                map<string, string> statesNameMap = new map<string, string>();
                for (state__c s : cList[0].states__r)
                {
                    statesNameMap.put(s.id, s.name);
                    statesIdMap.put(s.name, s.id);
                    statesIdMap.put(s.val__c, s.id);
                }
                
                if (!string.isblank(this.stateID) && statesNameMap.containskey(this.stateID)) {
                    this.stateName = statesNameMap.get(this.stateID);
                } else if (string.isblank(this.stateID) && !string.isblank(this.stateName) && statesIDMap.containskey(this.stateName)) {
					this.stateId = statesIdMap.get(this.stateName);                 	           
                }
            }
        }
        
        @TestVisible
        private void badDataCheck() {
            
            //ADO 18080 skip this only for SaaS trial leads
            if (this.skipDQ != null && this.skipDQ == true)
            {
                System.debug('LeadApiDomain.badDataCheck - skipping DQ Check (SaaS Trial, Lead from Case, etc.)'); 
            	return;
            }
            
            String domain = this.email;
            if (!string.isblank(this.email) & this.email.contains('@')) 
                domain = this.email.substring(this.email.indexOf('@') + 1);
            System.debug('LeadApiDomain.badDataCheck - Domain: ' + domain); 

            String serverURLName = 'LeadAPIBadDataCheck';
            String endPoint = ServerUrl__c.getValues(serverURLName).ServerUrl__c;
            String requestBody = '';
            requestBody += '{';
            requestBody += '"EmailDomain":"'+ domain +'",';
            requestBody += '"Company":"'+ this.company +'",';
            requestBody += '"FirstName":"'+ this.firstname +'",';
            requestBody += '"LastName":"'+ this.lastName +'",';
            requestBody += '"Email":"'+ this.email +'",';
            requestBody += '"PartnerDomain":"'+ domain +'",';
            requestBody += '"Phone":"'+ this.phone +'"';
            requestBody += '}';
            
            System.debug('LeadApiDomain.badDataCheck - serverURLName: ' + serverURLName); 
            System.debug('LeadApiDomain.badDataCheck - endPoint: ' + endPoint); 
            System.debug('LeadApiDomain.badDataCheck - requestBody: ' + requestBody); 
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            HttpResponse response = new HttpResponse();
            try{
                request.setEndpoint(endPoint);  
                request.setMethod('POST');
                request.setHeader('Content-Type', 'application/json');
                request.setHeader('x-api-key', ServerUrl__c.getValues(serverURLName).APIKey__c);
                request.setBody(requestBody);    
                
                System.debug('--- HTTP Request ---');
                System.debug('LeadApiDomain.badDataCheck - Endpoint: ' + request.getEndpoint());
                System.debug('LeadApiDomain.badDataCheck - Method: ' + request.getMethod());
                System.debug('LeadApiDomain.badDataCheck - Headers: ' + request.getHeader('x-api-key'));
                System.debug('LeadApiDomain.badDataCheck - Body: ' + request.getBody());
                
                response = http.send(request);
                System.debug('LeadApiDomain.badDataCheck - response ' + response);
            } catch(CalloutException ex) {
                System.debug('Exception Calling the Lead API Bad Data Check Api ' + ex.getMessage());
                IntegrationLogService.createIntegrationLogRecordAsync(
                    null, 
                    null, 
                    'LeadAPIDomain.badDataCheck - ' + ex.getMessage(), 
                    String.valueOf(requestBody), 
                    String.valueOf(response), 
                    'Quest API: Leads', 
                    endpoint, 
                    true,
                    ex.getStackTraceString()
                );
            }
            
            System.debug('LeadAPIDomain.badDataCheck: Status Code ' + response.getStatusCode());
            System.debug('LeadAPIDomain.badDataCheck: Body ' + response.getBody());
            
            // Parse the JSON into a Map
            Map<String, Object> resultMap = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            
            // Access specific fields
            String status = resultMap.containsKey('status') ? (String)resultMap.get('status') : '';
            string field = resultMap.containsKey('field') ? (String)resultMap.get('field') : '';
            String code = resultMap.containsKey('code') ? (String)resultMap.get('code') : '';
            
            // Use the values
            if (status == 'FAIL') {
                throw new LeadAPIDomain.BadDataException(code);
            }
            
        }
        
        @TestVisible 
        private void duplicateRequestCheck() {
            //For the given email, asset code and product interest, check to see if there are any other lead processes in the last 24 hours. 
            //If a lead has been processed for this combination, set the status of this record to PRE FL-DUPLICATE 
                     
            System.debug('LeadAPIDomain.duplicateRequestCheck');
            
            //Right now only marketing leads check for duplicates, so only look at leads of that record type.  And make sure they're not converted leads!
            if (!this.isMktgLead)
                return;
            
            if (string.isblank(this.email) || string.isblank(this.productInterestId) || string.isblank(this.assetCode))
                return;

           	Integer leadCount = [SELECT COUNT() FROM Lead_Action__c 
                                         WHERE lead__c != null
                                         and lead__r.recordtype.developername = :MKTG_LEAD_RT
                                 		 and lead__r.isconverted = false
                                         and email__c = :this.email 
                                         and Product_Interest__c = :this.productInterestId
                                         and asset_code__c = :this.assetCode
                                         and createdDate >= LAST_N_DAYS:1]; 
			
            if (leadCount > 0) 
                throw new LeadAPIDomain.BadDataException(VAL_DUPLICATE_REQ);
            
            System.debug('LeadAPIDomain.duplicateRequestCheck: not found');
        }
        
        @TestVisible 
        private void defaultStateZip() {
            //Marketing leads need to have countryId & stateId (required fields), other leads get countryCode 
            //and stateCode converted above. 

            system.debug('defaultStateZip before: ' + this.countryCode + ' ' + this.stateName + ' ' + this.zip);
            
			//These countries have a default for both state and zip. The default will be applied if either state or zip is missing.             
            if (this.countryId != null && (string.isblank(this.stateId) || string.isblank(this.zip))) {
                if (this.countryCode == 'Australia') {
                    this.stateName = 'New South Wales';
                    this.zip = '2000';
                } else if (this.countryCode == 'Canada') {
                    this.stateName = 'Quebec';
     				this.zip = 'G1A 0B1';               
                } else if (this.countryCode == 'China') {
                    this.stateName = 'Beijing';
                    this.zip = '100004';
                } else if (this.countryCode == 'India') {
                    this.stateName = 'Karnataka';
                    this.zip = '560002';
                } else if (this.countryCode == 'Mexico') {
                    this.stateName = 'Distrito Federal';
                    this.zip = '00810';
                } else if (this.countryCode == 'Germany') {
                    this.stateName = 'Berlin';
                    this.zip = '10115';
                } else if (this.countryCode == 'United Kingdom' && string.isblank(this.zip)) {
                    this.zip = 'N1 0AN';
                } else if (this.countryCode == 'France' && string.isblank(this.stateName)) {
                    this.stateName = 'Île-de-France';
                } else if (this.countryCode == 'United States' && !string.isblank(this.stateName) && string.isblank(this.zip)) {
                    if (this.stateName == 'California') 
                        this.zip = '95814';
                    else if (this.stateName == 'Pennsylvania') 
                        this.zip = '17101';
                    else if (this.stateName == 'Texas') 
                        this.zip = '78701';
                }
            }

            system.debug('defaultStateZip after: ' + this.countryCode + ' ' + this.stateName + ' ' + this.zip);
        }
        
        @TestVisible 
        private void convertCountryStateCode() {
            //CountryId is either required or populated via banned country check using countryCode...which throws errorif country not found.
            //So at this point we should always have a countryID.  lead api always sets country__c never countryId__c.  Only need to convert stateName.

            system.debug('convertCountryStateCode before: cId ' + this.countryID + ', cCode ' + this.countryCode + ', sId ' + this.stateId + ', sName ' + this.stateName);
            
            if (string.isblank(this.stateId) && !string.isblank(this.stateName)) {
                //Default ID field to text value in case we don't find matching record
                this.stateID = this.stateName;

                system.debug('convertCountryStateCode query: cId ' + this.countryID + ', cCode ' + this.countryCode + ', sId ' + this.stateId + ', sName ' + this.stateName);
                
                //Find matching record
                for (state__c s : [select id from state__c where name = :this.stateID and country__c = :this.countryID limit 1])
                    this.stateID = s.id;
            }    

            system.debug('convertCountryStateCode after: cId ' + this.countryID + ', cCode ' + this.countryCode + ', sId ' + this.stateId + ', sName ' + this.stateName);
        }
        
        @TestVisible
        private void defaultProductGroup() {
            //if no product group but we have product interest, get the PG id from the PI record
            if (string.isblank(this.productGroupID) && !string.isblank(this.ProductInterestID))
                this.productGroupId = findProductGroupId(this.productInterestId);
        }

        @TestVisible
        private void defaultProductInterest() {
            //if no product interest, find one from the product group trying generic 'ALL' first otherwise just the first one found
            if (string.isblank(this.productInterestID))
                this.productInterestId = findProductInterest(this.productGroupID, 'ALL');
            if (string.isblank(this.productInterestID))
                this.productInterestId = findProductInterest(this.productGroupID, null);
        }
        
        @TestVisible
        private void defaultCampaign() {
            //Campaign name has to be a valid campaign record matching on name, default to a dummy campaign.  Only error if neither are found
            this.campaignId = findCampaign(this.campaignName);
            if (string.isblank(this.campaignId)) 
                this.campaignId = findCampaign('Invalid Campaign');
            if (string.isblank(this.campaignId))
                throw new LeadAPIDomain.ApiException('Neither the passed campaign ' + this.campaignName + ' nor the \'Invalid Campaign\' records exist');
        }
        
        @TestVisible 
        private id findCampaign(string campName) {
            List<Campaign> cList = [Select Id from Campaign where Name = :campName];
            
            if (cList == null || cList.size() == 0)
                return null;
            else
                return cList[0].id;
        }
        
        @TestVisible
        private id findProductGroupId(string interestId)
        {
            if (string.isblank(interestId)) return null;
            
            string sql = 'select product_group__c from product_interest__c where id = :interestId and isActive__c = true order by name limit 1';
            
            for (product_interest__c pi : database.query(sql))
            {
                return pi.product_group__c;
            }
            
            return null;
        }
        
        @TestVisible 
        private id findProductInterest(string groupId, string interestName)
        {
            if (string.isblank(groupID)) return null;
            
            string sql = 'select id from product_interest__c where product_group__c = :groupId and isActive__c = true';
            if (!string.isblank(interestName)) sql += ' and name = :interestName';
            sql += ' order by name limit 1';
            
            for (product_interest__c pi : database.query(sql))
            {
                return pi.id;
            }
            
            return null;
        }
    }
    
    public class LeadActionDto {
        public string actionId;
        public string leadId;
        public dateTime createdDate;
        
        public string cMSID;
        public date registrationDate;
        public string leadSource;
        public string assetName;
        public string assetCode;
        public string campaignId;
        public string campaign;
        public string buyersJourney;
        public string productInterestID;
        public string productInterest;
        public string productGroupID;
        public string productGroup;
        public string productHierarchyID;
        public string productHierarchy;
        public string linkSource;
        public string routingType;
        public string preassignmentOwnerID;
        public boolean autoMQL;
        public string comments;
        
        public LeadActionDto(Lead_Action__c a) {
            this.actionId = a.Id;
            this.leadId = a.Lead__c;
            this.createdDate = a.CreatedDate;
            
            this.cMSID = a.CMSID__c;
            this.registrationDate = a.Registration_Date__c;
            this.leadSource = a.Lead_Source__c;
            this.assetName = a.Asset_Name__c;
            this.assetCode = a.Asset_Code__c;
            this.campaignId = a.Campaign__c;
            this.campaign = a.Campaign__r.Name;
            this.buyersJourney = a.Buyers_Journey__c;
            this.productInterestID = a.Product_Interest__c;
            this.productInterest = a.Product_Interest__r.Name;
            this.productGroupID = a.Product_Group__c;
            this.productGroup = a.Product_Group__r.Name;
            this.productHierarchyID = a.Product_Hierarchy__c;
            this.productHierarchy = a.Product_Hierarchy__r.Name;
            this.linkSource = a.Source_Info_Link__c;
            //ADO 15783
            this.routingType = a.Routing_Type__c;
            this.preassignmentOwnerID = a.Preassignment_Owner_Id__c;
            this.autoMQL = a.Auto_MQL__c;
            this.comments = a.Comments__c;
        }
    }
    
    public class CampaignDto {
        public string id;
        public string leadId;
        public string campaignId;
        public string leadName;
        public string campaignName;
        
        public CampaignDto(CampaignMember m) {
            this.id = m.Id;
            this.leadId = m.LeadId;
            this.campaignId = m.CampaignId;
            this.leadName = m.Lead.Name;
            this.campaignName = m.Campaign.Name;
        }
    }
    
    public static ResponseDto getLeadById(Id lId) {
        List<String> params = new List<String>();
        params.add('Id=\'' + lId + '\'');
        return getLead(params);
    }
    
    public static ResponseDto getLeadByEmail(string emailAddr) {
        List<String> params = new List<String>();
        params.add('Email=\'' + emailAddr + '\'');
        return getLead(params);
    }
    
    public static ResponseDto getLead(List<String> params) {
        
        ResponseDto res;
        
        String q = 'SELECT ' + String.join(LEAD_FIELDS, ',') + ' FROM Lead';
        
        if (params.size() > 0)
            q += ' WHERE ' + String.join(params, ' AND ');
        
        q += ' LIMIT 1';	//what if multiple per email, order by created desc to match insert check?  ** DO **
        
        System.debug(LoggingLevel.DEBUG, 'LeadAPIDomain.getLead ::  q = ' + q);
        
        List<Lead> leads = Database.query(q);
        if (leads.size() > 0) {
            res = new ResponseDto(leads[0]);
            string leadId = leads[0].Id;
            
            loadLeadActions(res, leadId);
            loadLeadCampaigns(res, leadId);
        }
        
        return res; 
    }
    
    private static void loadLeadActions(ResponseDto res, string leadId) {
        
        String q = 'SELECT ' + String.join(LEAD_ACTION_FIELDS, ',') + ' FROM Lead_Action__c';
        
        if (!String.IsBlank(leadId))
            q += ' WHERE Lead__c = \'' + leadId + '\'';
        
        System.debug(LoggingLevel.DEBUG, 'LeadAPIDomain.loadLeadActions ::  q = ' + q);
        
        for (Lead_Action__c a : Database.query(q))
        {
            res.actions.add(new LeadActionDto(a));
        }		
    }
    
    private static void loadLeadCampaigns(ResponseDto res, string leadId) {
        
        String q = 'SELECT ' + String.join(CAMPAIGN_FIELDS, ',') + ' FROM Campaignmember';
        
        if (!String.IsBlank(leadId))
            q += ' WHERE LeadId = \'' + leadId + '\'';
        
        System.debug(LoggingLevel.DEBUG, 'LeadAPIDomain.loadLeadCampaigns ::  q = ' + q);
        
        for (CampaignMember m : Database.query(q))
        {
            res.campaigns.add(new CampaignDto(m));
        }		
    }
    
    public static ResponseDto upsertLead(LeadAPIDomain.UpsertDto params) {
        
        ResponseDto res;
        
        System.debug(LoggingLevel.DEBUG, 'LeadAPIDomain.upsertLead ::  params = ' + params);
        
        //If no record type passed, use Default
        if (string.isblank(params.recordType)) 
            params.recordType = DEFAULT_LEAD_RT;
        
        //Validate inputs
        params.validate();
        
        Savepoint sp = Database.setSavepoint(); 
        try {
            //See if lead already exists 
            Lead existing = checkForExistingLead(params);
            
            //Set fields on the lead for insert or upsert
            Lead l = setLeadFields(existing, params);
            
            if (existing != null) {
                System.debug('LeadAPIDoman.upsertLead :: update lead = ' + l);
                update l;
                
            } else {
                
                System.debug('LeadAPIDoman.upsertLead :: insert lead = ' + l);
                insert l;
            }
            
            params.leadId = l.id;
            
            //create campaign member & lead action
            addToCampaign(params, existing);
            addLeadAction(params);
            
            //Return Lead
            res = LeadAPIDomain.getLeadById(l.Id);
            
        } catch (Exception objExp) {
            String errorMessage = 'Unknown error in upsertLead: ' + objExp.getMessage() + ' : ' + objExp.getStackTraceString();
            System.debug('LeadAPIDoman.upsertLead :: error = ' + errorMessage);
            
            Database.rollback(sp);
            Database.releaseSavepoint(sp);
            
            throw new LeadAPIDomain.ApiException(errorMessage);			
        }
        
        return res;
    }
    
    public static Lead checkForExistingLead(LeadAPIDomain.UpsertDto params) {
        String emailAddr = params?.email;
        String leadId = params?.leadId;
        string cond = '';
        String campaign = params?.campaignId;
        string campCond = '';	
        
        //Only check for existing leads if it's a marketing lead.
        if (params.recordType != MKTG_LEAD_RT) 
            return null;
        
        if (String.IsNotBlank(emailAddr))
            cond = 'Email = :emailAddr ';
        else if (String.IsNotBlank(leadId))
            cond = 'Id = :leadId ';
        
        
        if (String.IsNotBlank(campaign))
            campCond = 'CampaignId = :campaign ';
        
        //Only look at marketing leads, other record types aren't de-duped.  Make sure we're not getting a converted lead.
        String qs = 'SELECT Id, Type__c, Status, (select id from CampaignMembers where ' + campCond + ') '
            + 'FROM Lead ' 
            + 'WHERE isConverted = false and recordtype.developername =: MKTG_LEAD_RT and ' + cond + ' order by CreatedDate DESC LIMIT 1';	
        
        List<Lead> existingLeads = Database.query(qs);
        
        if (existingLeads.size() > 0) 
            return existingLeads[0];
        else 
            return null;
        
    }
    
    public static Lead setLeadFields(Lead existingLead, LeadAPIDomain.UpsertDto params) {
        Lead l = new Lead();
        
        //Update lead fields if new or if existing but not yet MQL.
        
        if (existingLead == null || (existingLead != null && existingLead.Type__c != 'MQL'))
        {
            l.Email = params?.email;
            l.FirstName = params?.firstName;
            l.LastName = params?.lastName;
            l.Phone = params?.phone;
            l.Country__c = params?.countryID;
            l.Street__c = params?.street;
            l.City__c  = params?.city;
            l.StateID__c = params?.stateID;	//if this is ID, flow moves it to State__c field.  If it's text, it's ignored.
            l.Zip_Postal_Code__c = params?.zip;
            l.Company = params?.company;
            l.Title = params?.title;
            l.Industry__c = params?.industry;
            l.Registration_Date__c = params?.registrationDate;
            l.LeadSource = params?.leadSource;
            l.Asset_Name__c = params?.assetName;
            l.Asset_Code__c = params?.assetCode;
            l.Product_Interest__c = params?.productInterestID;
            l.Product_Group__c = params?.productGroupID;
            l.Product_Hierarchy__c = params?.productHierarchyID;
            l.Comment__c = params?.comments;
            l.Source_Info_Link__c = params?.linkSource;
            l.Eloqua_Num_of_Employees__c = params?.employeeSize;
            l.Eloqua_Num_of_Employees_Override__c = params?.employeeRange;
            l.Eloqua_Sales_Volume__c = params?.companyRevenue;
            l.RecordTypeId = Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName().get(params?.recordType)?.getRecordTypeId();
            l.Eloqua_Matched_Contact__c = params?.matchedContactId;
            l.MDM_Account_Id__c = params?.mdmAccountId;	//case --> lead
            l.Account_Type_2__c = params?.accountType;	//case --> lead
            l.Campaign__c = params?.campaignId;
            l.Job_Level__c = params?.jobLevel;
            l.Job_Function__c = params?.jobFunction;

            if (params.recordType != MKTG_LEAD_RT) 
                l.Routing_Type__c = params?.routingType;	//case --> lead, don't set on lead for marketing - ADO 15783

            if (!string.isBlank(params?.type))	// apparently this can be blank
            	l.Type__c = params?.type;					//case --> lead
            
            //Need to derive account type value from domain if it wasn't passed in 
            if (string.isBlank(params?.accountType))
                l.Account_Type_2__c = setAccountType(params?.email);	
            
            if (params?.optIn != null)
                l.Email_Opt_In__c = (Boolean) Boolean.valueOf(params?.optIn);	
        }
        
        if (existingLead == null)
        {
            //For new leads, default Type to Inquiry (unless passed in), Status to New
            if (string.isblank(params?.type))
                l.Type__c = 'Inquiry';
            else
                l.Type__c = params?.type;
            
            l.Status = 'New';		
            
            //Owner is passed, else it's SF DAPI in order to be picked up by assignment
            //ADO 15783 - preassignment owner for marketing leads goes on the lead action not the lead
            if (String.IsNotBlank(params?.preAssignmentOwnerId) && params.recordType != MKTG_LEAD_RT)
                l.OwnerId = params?.preAssignmentOwnerID;	
            else
                l.OwnerId = UNASSIGNED_QUEUE;
            
        } else {
            //For existing leads, set id to update existing
            l.id = existingLead.id;
        }
        
        return l;
    }
    
    public static void addToCampaign(LeadAPIDomain.UpsertDto params, Lead existing) {
        //Add campaign member if it doesn't exist already
        if (params.campaignId != null && (existing == null || existing?.campaignMembers?.size() == 0)) {
            CampaignMember cm = newCampaignmemberObj(params);
            
            System.debug('LeadAPIDoman.addToCampaign :: associate to campaign = ' + cm);
            insert cm;
        }
    }
    
    public static void addLeadAction(LeadAPIDomain.UpsertDto params) {
        //Only marketing leads & trials get a lead action
        if (!canCreateLeadAction(params))
            return;
        
        Lead_Action__c a = newLeadActionObj(params);
        
        System.debug('LeadAPIDoman.addLeadAction :: lead action = ' + a);
        insert a;
    }
    
    public static boolean canCreateLeadAction(LeadAPIDomain.UpsertDto params) {
        if (params.recordType == MKTG_LEAD_RT || params.recordType == TRIAL_LEAD_RT)
            return true;
        
        return false;
    }
    
    public static Lead_Action__C newLeadActionObj(LeadAPIDomain.UpsertDto params) {
        Lead_Action__c a = new Lead_Action__c();
        a.Lead__c = params?.leadId;
        a.CMSID__c = params?.cmsid;
        a.Registration_Date__c = params?.registrationDate;
        a.Lead_Source__c = params?.leadSource;
        a.Asset_Name__c = params?.assetName;
        a.Asset_Code__c = params?.assetCode;
        a.Campaign__c = params?.campaignId;
        a.Buyers_Journey__c = params?.buyersJourney;
        a.Product_Interest__c = params?.productInterestID;
        a.Product_Group__c = params?.productGroupID;
        a.Product_Hierarchy__c = params?.productHierarchyID;
        a.Source_Info_Link__c = params?.linkSource;
        
        //ADO 15783 - new fields on lead action
        a.Routing_Type__c = params?.routingType;	
        if (String.IsNotBlank(params?.preAssignmentOwnerId))	
                a.Preassignment_Owner_Id__c = params?.preAssignmentOwnerID;
        if (params?.autoMQL != null)
        	a.Auto_MQL__c = params?.autoMQL;
        else
            a.Auto_MQL__c = false;
        a.Comments__c = params?.comments;
        
        System.debug('LeadAPIDoman.upsertLead :: insert leadAction = ' + a);
        
        return a;
        
    }
    
    public static CampaignMember newCampaignMemberObj(LeadAPIDomain.UpsertDto params) {
        
        CampaignMember cm = new CampaignMember();
        cm.LeadId = params?.leadId;
        cm.CampaignId = params?.campaignId;
        
        return cm;
        
    }
    
    public static string setAccountType(string email) {
        if (String.IsBlank(email)) return AT_DEFAULT;
        if (!email.Contains('@')) return AT_DEFAULT;
        
        String domain=(email.split('@').get(1)); 
        if (String.isBlank(domain)) return AT_DEFAULT;
        
        //Query
        string q = 'SELECT Account_Type__c from DomainToAccountTypeMap__c where Domain__c = :domain LIMIT 1';
        List<DomainToAccountTypeMap__c> recs = database.query(q);
        
        if (recs == null || recs.size() == 0)
        {
            if (domain.toLowerCase().endsWith('.mil')) return AT_FED_GOV;
            if (domain.toLowerCase().endsWith('.gov')) return AT_SLED;
            if (domain.toLowerCase().endsWith('.us')) return AT_SLED;
            if (domain.toLowerCase().endsWith('.k12')) return AT_EDU;
            if (domain.toLowerCase().endsWith('.edu')) return AT_EDU;
            
            return AT_DEFAULT;
        }
        
        return recs[0].Account_Type__c;
    }
}
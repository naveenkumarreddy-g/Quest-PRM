public without sharing class QST_OnboardingParterRegistrationLongForm {

    private static final String LEAD_RECORD_TYPE_DEVELOPER_NAME = 'Partner Registration PRM';

    public class SubmitResponse {
        @AuraEnabled public Boolean success;
        @AuraEnabled public Id recordId;
        @AuraEnabled public String message;
        

        public SubmitResponse(Boolean success, Id recordId, String message) {
            this.success = success;
            this.recordId = recordId;
            this.message = message;
        }
    }

    public class PicklistOption {
        @AuraEnabled public String label;
        @AuraEnabled public String value;

        public PicklistOption(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    public class AccountOption {
        @AuraEnabled public String label;
        @AuraEnabled public String value;

        public AccountOption(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    public class PicklistResponse {
        @AuraEnabled public List<PicklistOption> solutionAreaOptions;
        @AuraEnabled public List<PicklistOption> motionOfInterestOptions;
        @AuraEnabled public List<PicklistOption> geoServedOptions;
        @AuraEnabled public List<PicklistOption> heardAboutUsOptions;
    }

    public class LeadSubmitRequest {
        @AuraEnabled public String applicationStatus;
        @AuraEnabled public String isAssociatedWithExistingCompany;
        @AuraEnabled public String selectedParentAccountId;

        @AuraEnabled public String companyName;
        @AuraEnabled public String accountWebsite;
        @AuraEnabled public String accountPhone;
        @AuraEnabled public String accountFax;
        @AuraEnabled public String annualRevenue;
        @AuraEnabled public String numberOfEmployees;
        @AuraEnabled public String preferredDistributor;
        @AuraEnabled public String isDistributor;

        @AuraEnabled public List<String> solutionAreaOfInterest;
        @AuraEnabled public List<String> motionOfInterest;
        @AuraEnabled public List<String> geoServed;
        @AuraEnabled public String heardAboutUs;

        @AuraEnabled public String firstName;
        @AuraEnabled public String lastName;
        @AuraEnabled public String salutation;
        @AuraEnabled public String email;
        @AuraEnabled public String jobTitle;
        @AuraEnabled public String country;
        @AuraEnabled public String street;
        @AuraEnabled public String city;
        @AuraEnabled public String state;
        @AuraEnabled public String postalCode;
        @AuraEnabled public String phone;
        
        @AuraEnabled public String countryId;
		@AuraEnabled public String stateId;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Country__c> getCountries() {
        return [SELECT Id, Name, Country_Code__c FROM Country__c ORDER BY Name ASC];
    }

    @AuraEnabled(cacheable=true)
    public static PicklistResponse getLeadPicklistValues() {
        PicklistResponse response = new PicklistResponse();

        response.solutionAreaOptions = getPicklistOptions(Lead.Solution_Area__c);
        response.motionOfInterestOptions = getPicklistOptions(Lead.QST_PRM_Partner_Motions__c);
        response.geoServedOptions = getPicklistOptions(Lead.QST_PRM_Geo_Served__c);
        response.heardAboutUsOptions = getPicklistOptions(Lead.QST_PRM_How_did_you_hear_about_us__c);

        return response;
    }

    @AuraEnabled(cacheable=true)
    public static List<AccountOption> getParentAccountOptions() {
        List<AccountOption> options = new List<AccountOption>();

        for (Account acc : [
            SELECT Id, Name
            FROM Account
            WHERE Name != null
            ORDER BY Name ASC
            LIMIT 500
        ]) {
            options.add(new AccountOption(acc.Name, acc.Id));
        }

        return options;
    }

    @AuraEnabled
    public static SubmitResponse submitLead(String requestDataJson) {
        try {
            if (String.isBlank(requestDataJson)) {
                return new SubmitResponse(false, null, 'Request data is missing.');
            }

            LeadSubmitRequest requestData =
                (LeadSubmitRequest) JSON.deserialize(requestDataJson, LeadSubmitRequest.class);

            String validationError = validateRequest(requestData);

            if (validationError != null) {
                return new SubmitResponse(false, null, validationError);
            }

            Lead leadRecord = new Lead();

            leadRecord.FirstName = clean(requestData.firstName);
            leadRecord.LastName = clean(requestData.lastName);
            leadRecord.Salutation = clean(requestData.salutation);

            // Do not change entered email value.
            leadRecord.Email = clean(requestData.email);

            leadRecord.Title = clean(requestData.jobTitle);

            // Contact phone
            leadRecord.MobilePhone = clean(requestData.phone);

            leadRecord.Street = clean(requestData.street);
            leadRecord.City = clean(requestData.city);
           // leadRecord.State = clean(requestData.state);
           // 
            leadRecord.PostalCode = clean(requestData.postalCode);
            //leadRecord.Country = clean(requestData.country);

            leadRecord.Company = clean(requestData.companyName);
            leadRecord.Website = clean(requestData.accountWebsite);
            
            
            leadRecord.Country = clean(requestData.country);           // Name string → standard Lead field
            leadRecord.State   = clean(requestData.state);             // Name string → standard Lead field
            leadRecord.Country__c = String.isBlank(requestData.countryId) ? null : requestData.countryId;
			leadRecord.State__c   = String.isBlank(requestData.stateId)   ? null : requestData.stateId;     // Id → custom lookup field
			
            
            System.debug('countryId: ' + requestData.countryId);
            System.debug('country: ' + requestData.country);
            System.debug('stateId: ' + requestData.stateId);
            System.debug('state: ' + requestData.state);
            
            
            // Account phone and fax
            leadRecord.Phone = clean(requestData.accountPhone);
            leadRecord.Fax = clean(requestData.accountFax);

            leadRecord.AnnualRevenue = toDecimal(requestData.annualRevenue);
            leadRecord.NumberOfEmployees = toInteger(requestData.numberOfEmployees);

            leadRecord.Please_list_the_partner_distributor_name__c =
                clean(requestData.preferredDistributor);

            leadRecord.Solution_Area__c =
                toMultiPicklist(requestData.solutionAreaOfInterest);

            leadRecord.QST_PRM_Partner_Motions__c =
                toMultiPicklist(requestData.motionOfInterest);

            leadRecord.QST_PRM_Geo_Served__c =
                toMultiPicklist(requestData.geoServed);

            leadRecord.QST_PRM_How_did_you_hear_about_us__c =
                clean(requestData.heardAboutUs);

            leadRecord.Status = 'New';
            leadRecord.Registration_Status__c = 'Under Review';
            leadRecord.QST_PRM_Transaction_Type__c = 'Other';

           
               leadRecord.Registration_Type__c = 'Net New';

/*if (
    requestData.isAssociatedWithExistingCompany == 'Yes' &&
    !String.isBlank(requestData.selectedParentAccountId)
) {
    leadRecord.PartnerAccountId =
        requestData.selectedParentAccountId;
} */
            

            //Id recordTypeId = getLeadRecordTypeId();

            //if (recordTypeId != null) {
                leadRecord.RecordTypeId = '012VA000003xBDpYAM';
            //}
            //unwanted fields
			leadRecord.QST_PRM_Deal_Type__c = 'Build';
            leadRecord.Status= 'New';
            leadRecord.QST_PRM_Transaction_Type__c= 'Other';
            insert leadRecord;

            return new SubmitResponse(
                true,
                leadRecord.Id,
                'Application submitted successfully.'
            );

        } catch (Exception e) {
            return new SubmitResponse(
                false,
                null,
                'Error while submitting application: ' + e.getMessage()
            );
        }
    }

    private static String validateRequest(LeadSubmitRequest requestData) {
        if (requestData == null) {
            return 'Request data is missing.';
        }

       /* if (String.isBlank(requestData.isAssociatedWithExistingCompany)) {
            return 'Please select whether this entity is associated with an existing company/group.';
        }

        if (
            requestData.isAssociatedWithExistingCompany == 'Yes' &&
            String.isBlank(requestData.selectedParentAccountId)
        ) {
            return 'Parent Organization is required.';
        } */

        if (String.isBlank(requestData.companyName)) {
            return 'Company Name is required.';
        }

        if (String.isBlank(requestData.firstName)) {
            return 'First Name is required.';
        }

        if (String.isBlank(requestData.lastName)) {
            return 'Last Name is required.';
        }

        if (String.isBlank(requestData.email)) {
            return 'Email is required.';
        }

        return null;
    }

    private static List<PicklistOption> getPicklistOptions(Schema.SObjectField fieldToken) {
        List<PicklistOption> options = new List<PicklistOption>();

        for (Schema.PicklistEntry entry : fieldToken.getDescribe().getPicklistValues()) {
            if (entry.isActive()) {
                options.add(new PicklistOption(entry.getLabel(), entry.getValue()));
            }
        }

        return options;
    }

    private static Id getLeadRecordTypeId() {
        List<RecordType> recordTypes = [
            SELECT Id
            FROM RecordType
            WHERE SObjectType = 'Lead'
            AND DeveloperName = :LEAD_RECORD_TYPE_DEVELOPER_NAME
            LIMIT 1
        ];

        return recordTypes.isEmpty() ? null : recordTypes[0].Id;
    }

    private static String clean(String value) {
        return String.isBlank(value) ? null : value.trim();
    }

    private static String toMultiPicklist(List<String> values) {
        if (values == null || values.isEmpty()) {
            return null;
        }

        List<String> cleanedValues = new List<String>();

        for (String value : values) {
            if (!String.isBlank(value)) {
                cleanedValues.add(value.trim());
            }
        }

        return cleanedValues.isEmpty() ? null : String.join(cleanedValues, ';');
    }
    
    @AuraEnabled
    public static List<State__c> getStatesByCountry(String countryId) {  // String instead of Id
        if (String.isBlank(countryId)) return new List<State__c>();
        return [
            SELECT Id, Name 
            FROM State__c 
            WHERE Country__c = :countryId 
            ORDER BY Name ASC
        ];
    }

    private static Decimal toDecimal(String value) {
        if (String.isBlank(value)) {
            return null;
        }

        try {
            return Decimal.valueOf(value.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private static Integer toInteger(String value) {
        if (String.isBlank(value)) {
            return null;
        }

        try {
            return Integer.valueOf(value.trim());
        } catch (Exception e) {
            return null;
        }
    }
}
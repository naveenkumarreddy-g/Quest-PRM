public without sharing class QST_OnboardingPartnerRegistrationForm {
    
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
    
    public class DomainMatchSubmitRequest {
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
        @AuraEnabled public String selectedAccountId;
        @AuraEnabled public String countryId;
    	@AuraEnabled public String stateId;

    }
    
    // @AuraEnabled
    // public static SubmitResponse submitDomainMatchLead(String requestDataJson) {
    
    //     try {
    
    //         if (String.isBlank(requestDataJson)) {
    //             return new SubmitResponse(
    //                 false,
    //                 null,
    //                 'Request data is missing.'
    //             );
    //         }
    
    //         DomainMatchSubmitRequest requestData =
    //             (DomainMatchSubmitRequest) JSON.deserialize(
    //                 requestDataJson,
    //                 DomainMatchSubmitRequest.class
    //             );
    
    //         if (requestData == null) {
    //             return new SubmitResponse(
    //                 false,
    //                 null,
    //                 'Request data is missing.'
    //             );
    //         }
    
    //         if (String.isBlank(requestData.firstName)) {
    //             return new SubmitResponse(
    //                 false,
    //                 null,
    //                 'First Name is required.'
    //             );
    //         }
    
    //         if (String.isBlank(requestData.lastName)) {
    //             return new SubmitResponse(
    //                 false,
    //                 null,
    //                 'Last Name is required.'
    //             );
    //         }
    
    //         if (String.isBlank(requestData.email)) {
    //             return new SubmitResponse(
    //                 false,
    //                 null,
    //                 'Email is required.'
    //             );
    //         }
    
    //         String normalizedEmail =
    //             requestData.email.trim().toLowerCase();
    
    //         String domainToBeValidated =
    //             extractDomain(normalizedEmail);
    
    //         if (String.isBlank(domainToBeValidated)) {
    //             return new SubmitResponse(
    //                 false,
    //                 null,
    //                 'Invalid email domain.'
    //             );
    //         }
    
    //         List<Account> matchedAccounts = [
    //             SELECT Id,
    //                    Name,
    //                    Website,
    //                    Phone,
    //                    NumberOfEmployees
    //             FROM Account
    //             WHERE qst_prm_Email_Domain__c = :domainToBeValidated
    //             LIMIT 1
    //         ];
    
    //         if (matchedAccounts.isEmpty()) {
    //             return new SubmitResponse(
    //                 false,
    //                 null,
    //                 'No matching account found for this email domain.'
    //             );
    //         }
    
    //         Account matchedAccount = matchedAccounts[0];
    
    //         Lead leadRecord = new Lead();
    
    //         leadRecord.FirstName = requestData.firstName;
    //         leadRecord.LastName = requestData.lastName;
    //         leadRecord.Salutation = requestData.salutation;
    //         leadRecord.Email = normalizedEmail;
    //         leadRecord.Title = requestData.jobTitle;
    //         leadRecord.Phone = requestData.phone;
    
    //         leadRecord.Company = matchedAccount.Name;
    
    //         leadRecord.Street = requestData.street;
    //         leadRecord.City = requestData.city;
    //         leadRecord.State = requestData.state;
    //         leadRecord.PostalCode = requestData.postalCode;
    //         leadRecord.Country = requestData.country;
    
    //         leadRecord.Registration_Status__c = 'Under Review';
    //         leadRecord.Registration_Type__c = 'Domain Found';
    //         leadRecord.PartnerAccountId = matchedAccount.Id;
    //         leadRecord.RecordTypeId = '012VA000003xBDpYAM';
    //         //unwanted fields 
    // 		leadRecord.Solution_Area__c = 'Database Management';
    //         leadRecord.QST_PRM_Deal_Type__c = 'Build';
    //         leadRecord.Status= 'New';
    //         leadRecord.QST_PRM_Transaction_Type__c= 'Other';
    
    //         insert leadRecord;
    
    //         return new SubmitResponse(
    //             true,
    //             leadRecord.Id,
    //             'Application submitted successfully and created as Lead for vetting.'
    //         );
    
    //     } catch (Exception e) {
    
    //         return new SubmitResponse(
    //             false,
    //             null,
    //             'Error while submitting application: ' + e.getMessage()
    //         );
    //     }
    // }
    
    @AuraEnabled
    public static SubmitResponse submitDomainMatchLead(String requestDataJson) {
        
        try {
            
            if (String.isBlank(requestDataJson)) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'Request data is missing.'
                );
            }
            
            DomainMatchSubmitRequest requestData =
                (DomainMatchSubmitRequest) JSON.deserialize(
                    requestDataJson,
                    DomainMatchSubmitRequest.class
                );
            
            if (requestData == null) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'Request data is missing.'
                );
            }
            
            // Required Field Validations
            if (String.isBlank(requestData.firstName)) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'First Name is required.'
                );
            }
            
            if (String.isBlank(requestData.lastName)) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'Last Name is required.'
                );
            }
            
            if (String.isBlank(requestData.email)) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'Email is required.'
                );
            }
            
            if (String.isBlank(requestData.selectedAccountId)) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'Please select a company.'
                );
            }
            
            // Normalize Email
            String normalizedEmail =
                requestData.email.trim().toLowerCase();
            
            // Extract Domain
            String domainToBeValidated =
                extractDomain(normalizedEmail);
            
            if (String.isBlank(domainToBeValidated)) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'Invalid email domain.'
                );
            }
            
            // Fetch Selected Account
            List<Account> matchedAccounts = [
                
                SELECT Id,
                Name,
                Website,
                Phone,
                NumberOfEmployees,qst_prm_Email_Domain__c
                FROM Account
                WHERE Id = :requestData.selectedAccountId
            ];
            
            if (matchedAccounts.isEmpty()) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'Selected company not found.'
                );
            }
            
            Account matchedAccount = matchedAccounts[0];
            
            // Optional Security Validation
            // Ensures selected account belongs to same email domain
            
            String accountDomain =
                matchedAccount.qst_prm_Email_Domain__c;
            
            if (
                String.isBlank(accountDomain) ||
                accountDomain.trim().toLowerCase() != domainToBeValidated
            ) {
                
                return new SubmitResponse(
                    false,
                    null,
                    'Selected company does not match email domain.'
                );
            }
            
            // Create Lead
            Lead leadRecord = new Lead();
            
            leadRecord.FirstName = requestData.firstName;
            leadRecord.LastName = requestData.lastName;
            leadRecord.Salutation = requestData.salutation;
            
            leadRecord.Email = normalizedEmail;
            
            leadRecord.Title = requestData.jobTitle;
            leadRecord.Phone = requestData.phone;
            
            leadRecord.Company = matchedAccount.Name;
            
            leadRecord.Street = requestData.street;
            leadRecord.City = requestData.city;
            leadRecord.State = requestData.state;
            leadRecord.PostalCode = requestData.postalCode;
            leadRecord.Country = requestData.country;
            
            // Registration Details
            leadRecord.Registration_Status__c = 'Under Review';
            leadRecord.Registration_Type__c = 'Domain Found';
            
            // Account Mapping
            leadRecord.PartnerAccountId = matchedAccount.Id;
            

            leadRecord.Country__c = String.isBlank(requestData.countryId) ? null : requestData.countryId;
			leadRecord.State__c   = String.isBlank(requestData.stateId)   ? null : requestData.stateId;     // Id → custom lookup field
            
            // Record Type
            leadRecord.RecordTypeId = '012VA000003xBDpYAM';
            
            
            
            // Default Values
            leadRecord.Solution_Area__c = 'Database Management';
            leadRecord.QST_PRM_Deal_Type__c = 'Build';
            leadRecord.Status = 'New';
            leadRecord.QST_PRM_Transaction_Type__c = 'Other';
            
            insert leadRecord;
            
            return new SubmitResponse(
                true,
                leadRecord.Id,
                'Application submitted successfully and created as Lead for vetting.'
            );
            
        } catch (Exception e) {
            
            return new SubmitResponse(
                false,
                null,
                'Error while submitting application: ' + e.getMessage()
            );
        }
    }
    
    private static String extractDomain(String email) {
        
        if (String.isBlank(email)) {
            return null;
        }
        
        Integer atIndex = email.lastIndexOf('@');
        
        if (atIndex <= 0 || atIndex == email.length() - 1) {
            return null;
        }
        
        String domain =
            email.substring(atIndex + 1)
            .trim()
            .toLowerCase();
        
        if (!domain.contains('.')) {
            return null;
        }
        
        return domain;
    }
    
    
    @AuraEnabled(cacheable=true)
    public static List<Country__c> getCountries() {
        
        return [
            SELECT Id,
            Name,
            Country_Code__c
            FROM Country__c
            WHERE Active__c = true
            ORDER BY Name ASC
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<State__c> getStatesByCountry(String countryId) {
        
        if (String.isBlank(countryId)) {
            return new List<State__c>();
        }
        
        return [
            SELECT Id,
            Name
            FROM State__c
            WHERE Country__c = :countryId
            ORDER BY Name ASC
        ];
    }
    @AuraEnabled
    public static List<Account> getMatchedAccounts(String email) {
        
        System.debug('### INPUT EMAIL: ' + email);
        
        
        if (String.isBlank(email)) {
            System.debug('### EMAIL IS BLANK');
            return new List<Account>();
        }
        
        String normalizedEmail = email.trim().toLowerCase();
        
        String domainToBeValidated = extractDomain(normalizedEmail);
        
        System.debug('### NORMALIZED EMAIL: ' + normalizedEmail);
        System.debug('### EXTRACTED DOMAIN: ' + domainToBeValidated);
        
        if (String.isBlank(domainToBeValidated)) {
            System.debug('### DOMAIN IS BLANK - returning empty');
            return new List<Account>();
        }
        
        List<Account> results = [
            SELECT Id, Name, Website, Phone, NumberOfEmployees, Description 
            FROM Account
            WHERE qst_prm_Email_Domain__c = :domainToBeValidated
            ORDER BY Name
        ];
        
        System.debug('### QUERY RESULT COUNT: ' + results.size());
        System.debug('### QUERY RESULTS: ' + JSON.serialize(results));
        
        return results;
        
    }
@AuraEnabled(cacheable=true)
public static Integer debugCountryCount() {
    
    Integer countRecords = [SELECT COUNT() FROM Country__c];
    
    System.debug('Count: ' + countRecords);
    
    return countRecords;
}
    
}
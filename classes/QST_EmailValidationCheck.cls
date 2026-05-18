// Assuming Email_Domain__c is indexed
public without sharing class QST_EmailValidationCheck {

    private static final String SCENARIO_NEW_PARTNER = 'NEW_PARTNER';
    private static final String SCENARIO_EXISTING_COMPANY = 'EXISTING_COMPANY';
    private static final String SCENARIO_EXISTING_CONTACT = 'EXISTING_CONTACT';

    public class RegistrationValidationResponse {
        @AuraEnabled public String registrationType;
        @AuraEnabled public AccountDTO accountData;
        @AuraEnabled public ContactDTO contactData;
        @AuraEnabled public String message;

        public RegistrationValidationResponse() {
            this.registrationType = SCENARIO_NEW_PARTNER;
            this.accountData = new AccountDTO();
            this.contactData = new ContactDTO();
            this.message = 'No match found.';
        }
    }

    public class AccountDTO {
        @AuraEnabled public Id accountId;
        @AuraEnabled public String accountName;
        @AuraEnabled public String website;
        @AuraEnabled public Integer numberOfEmployees;
        @AuraEnabled public String phone;
    }

    public class ContactDTO {
        @AuraEnabled public Id contactId;
        @AuraEnabled public String firstName;
        @AuraEnabled public String lastName;
        @AuraEnabled public String email;
        @AuraEnabled public Id accountId;
    }

    @AuraEnabled(cacheable=true)
    public static RegistrationValidationResponse validateEmailForRegistration(String email) {
        RegistrationValidationResponse response = new RegistrationValidationResponse();

        try {
            if (String.isBlank(email)) {
                response.message = 'Email address is required.';
                return response;
            }

            email = email.trim().toLowerCase();
            String domainToBeValidated = extractDomain(email);
            System.debug('Extracted domain: ' + domainToBeValidated);

            if (String.isBlank(domainToBeValidated)) {
                response.message = 'Invalid email address.';
                return response;
            }

            // 1. Exact email match
            List<Contact> exactEmailContacts = [
                SELECT Id, FirstName, LastName, Email, AccountId,
                       Account.Id,
                       Account.Name,
                       Account.Website,
                       Account.NumberOfEmployees,
                       Account.Phone
                FROM Contact
                WHERE Email = :email
                LIMIT 1
            ];

            System.debug('Exact email match contacts found: ' + exactEmailContacts);

            if (!exactEmailContacts.isEmpty()) {
                Contact con = exactEmailContacts[0];

                response.registrationType = SCENARIO_EXISTING_CONTACT;
                response.message = 'Match found with same email.';

                response.contactData.contactId = con.Id;
                response.contactData.firstName = con.FirstName;
                response.contactData.lastName = con.LastName;
                response.contactData.email = con.Email;
                response.contactData.accountId = con.AccountId;

                if (con.AccountId != null && con.Account != null) {
                    response.accountData.accountId = con.Account.Id;
                    response.accountData.accountName = con.Account.Name;
                    response.accountData.website = con.Account.Website;
                    response.accountData.numberOfEmployees = con.Account.NumberOfEmployees;
                    response.accountData.phone = con.Account.Phone;
                }

                return response;
            }

            // 2. Domain match
            List<Account> domainMatchedAccounts = [
                SELECT Id, Name, Website, NumberOfEmployees, Phone
                FROM Account
                WHERE qst_prm_Email_Domain__c = :domainToBeValidated
                LIMIT 1
            ];

            System.debug('Domain matched accounts found: ' + domainMatchedAccounts);
            if (!domainMatchedAccounts.isEmpty()) {
                Account acc = domainMatchedAccounts[0];

                response.registrationType = SCENARIO_EXISTING_COMPANY;
                response.message = 'Match found with same domain.';

                response.accountData.accountId = acc.Id;
                response.accountData.accountName = acc.Name;
                response.accountData.website = acc.Website;
                response.accountData.numberOfEmployees = acc.NumberOfEmployees;
                response.accountData.phone = acc.Phone;

                response.contactData.email = email;
                response.contactData.accountId = acc.Id;

                return response;
            }

            // 3. New partner
            response.registrationType = SCENARIO_NEW_PARTNER;
            response.message = 'No matching contact or account found.';
            response.contactData.email = email;

            return response;

        } catch (Exception e) {
            response.registrationType = SCENARIO_NEW_PARTNER;
            response.message = 'Error while validating email: ' + e.getMessage();
            return response;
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

        String domain = email.substring(atIndex + 1).trim().toLowerCase();

        if (!domain.contains('.')) {
            return null;
        }

        return domain;
    }
}
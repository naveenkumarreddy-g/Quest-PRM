/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This base class of common, useful unit testing defines and utility methods  to aid in more
 * easily crafting unit testing of Apex classes and Visualforce pages.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global abstract with sharing class RVTestEngine {
    private static final Integer DEFAULTCreateNumber = 3;
    private static final String MaskTestName = '{0} {1}';
    private static final String MaskTestFullName = '{0} {1} {2}';
    
    // Counters for creating test objects in the database
    private static Integer CounterSFAccount = 0;
    private static Integer CounterSFContact = 0;
    private static Integer CounterSFLead = 0;
    private static Integer CounterSFOpportunity = 0;
    private static Integer CounterRVAccount = 0;
    private static Integer CounterRVMember = 0;
    private static Integer CounterRVAccountExtId = 1111;
    private static Integer CounterRVMemberExtId = 1111;
    
    // Use lazy loading of the UserData object for unit test
    global static RVUserData UserData = RVUnitTestCustomization.UserData;
    
    // Use lazy loading of the Reseller View existing SFDC object Id for RV Account objects from customization.
    // This field name may be different depending on the SFDC environment.
    global static String RVAccountExistingSFDCObjectIdFieldName {
        get {
            if (RVAccountExistingSFDCObjectIdFieldName == null) {
                // If unit testing check to see if unit test customization has specified the name of this field
                RVAccountExistingSFDCObjectIdFieldName =
                    RVUnitTestCustomization.onEventGetRVAccountExistingSFDCObjectIdFieldName();
            }
            return RVAccountExistingSFDCObjectIdFieldName;
        }
    }
    
    // Use lazy loading of the Reseller View existing SFDC object Id for RV Member objects from customization.
    // This field name may be different depending on the SFDC environment.
    global static String RVMemberExistingSFDCObjectIdFieldName {
        get {
            if (RVMemberExistingSFDCObjectIdFieldName == null) {
                RVMemberExistingSFDCObjectIdFieldName =
                    RVUnitTestCustomization.onEventGetRVMemberExistingSFDCObjectIdFieldName();
            }
            return RVMemberExistingSFDCObjectIdFieldName;
        }
    }
    
    // Cache the user profile Id for any tests and use only one SOQL query.
    private static Id CachedUserProfileId {
        get {
            if (CachedUserProfileId == null) {
                CachedUserProfileId = [SELECT Id FROM Profile WHERE Name = :RVTestDefines.TstValProfileName].Id;
            }
            return CachedUserProfileId;
        }
    }

    /***
     * Gets the Id of a user who belongs to the "Standard User" profile.
     */
    global static Id getStandardUserId() {
        return CachedUserProfileId;
    }

    /***
     * Called by subclass to add custom setting entries to the RVStaticSetting__c setting that
     * are particular to the functionality required of the subclass.
     */
    public static void addToRVStaticSettings(List<RVStaticSettings__c> settings) {
        // Add extra settings for subclassed functionality
        if (!(settings == null || settings.isEmpty())) {
            try {
                RVDMLHandler.insertRecords(settings);
            } catch (Exception ex) {
                //RVLog.exception(ex);
            }
        }
    }

    /***
     * The RVStaticSetting__c custom setting is a special case because it will be shared among every managed
     * package and so needs a way to add setting entries for subclasses of this base class.  To do this we
     * need to cache these settings; even though, they will also exist in the database.  This cuts down on
     * SOQL queries.
     */
    public static void initializeRVStaticSettings() {
        // The common static RV Settings custom settings
        insert new List<RVStaticSettings__c> {
            /***
             //
             // *** !!! WARNING !!! *** DO NOT change this class name value!!! Certain and painful death will follow.
             //
             These settings contain the name of the unit test customization class that the unit test engine and
             customization infrastructure will notify with events outside of the managed package, and the name of the
             unit test logging configuration customization class, which allows the configuration of logging information
             during unit testing, and the name of the unit test logging configuration Apex class. Should any Impartner
             software need some unit testing configuration in a SFDC environment then the Apex unit testing customization
             class needs to be created in customer's environment (in the global namespace outside of our managed package)
             and must:

             1. Be named exactly as hard-coded in the RVDefines.CLASSNAME_RVUnitTestCustomizationClassName define.
             2. Be defined as "global".
             3. Implement the RVUnitTestCustomizationInf interface

             Should you need to receive debug logging information from unit testing inside of the managed package then
             you will need to create the RVUnitTestLoggingConf Apex class (in the global namespace outside of our
             managed package) and must:

             1. Be named exactly as hard-coded in the RVDefines.CLASSNAME_RVUnitTestCustomizationClassDebugConfName define.
             2. Be defined as "global".
             3. Implement the RVUnitTestLoggingConfInf interface
             ***/
            new RVStaticSettings__c(Name = RVDefines.SETTING_CustomClassNameForUnitTesting, Value__c = RVDefines.CLASSNAME_RVUnitTestCustomizationClassName),
            new RVStaticSettings__c(Name = RVDefines.SETTING_CustomClassNameForUnitTestingLoggingConf, Value__c = RVDefines.CLASSNAME_RVUnitTestCustomizationClassDebugConfName)
            //
            // *** !!! WARNING !!! *** DO NOT change this class name value!!! Certain and painful death will follow.
            //
        };
    }

    /***
     * Initializes the ResellerView static custom settings.
     * Sends the onEventBeforeTestObjectGeneration event to allow customization to perform any pre-test setup.
     ***/
    global static void initEnvironment() {
        // The static RV Settings custom settings (for unit test customization class name which MUST be there)
        initializeRVStaticSettings();
    
        // This loads all minimally required custom settings and their default values
        RVCustomSettingInitializer.populateDefaultCustomSettings();
    
        // Send this event before any unit test objects are added to the database. Ask customization engine
        // whether it needs to perform some action before starting any testing, for example, adding custom settings
        // required for a particular SFDC environment, special object creation, etc.
        RVUnitTestCustomization.onEventBeforeTestObjectGeneration ();
    }
    
    //
    // Create Reseller View Account objects
    //

    /***
     * Create an RV Account.
     ***/
    global static rvpe__RVAccount__c createRVAccount() {
        return createRVAccount(true);
    }

    /***
     * Create an RV Account.
     ***/
    global static rvpe__RVAccount__c createRVAccount(Boolean fillWithTestData) {
        return createRVAccounts(1, fillWithTestData)[0];
    }

    /***
     * Create a default number of 3 RV Accounts.
     ***/
    global static List<rvpe__RVAccount__c> createRVAccounts() {
        return createRVAccounts(true);
    }

    /***
     * Create a specified number of RV Accounts.
     ***/
    global static List<rvpe__RVAccount__c> createRVAccounts(Integer numberOfAccounts) {
        return createRVAccounts(numberOfAccounts, true);
    }

    /***
     * Create a default number of 3 RV Accounts.
     ***/
    global static List<rvpe__RVAccount__c> createRVAccounts(Boolean fillWithTestData) {
        return createRVAccounts(DEFAULTCreateNumber, fillWithTestData);
    }

    /***
     * Create a number of RV Accounts that the numberOfAccounts parameter indicates.
     ***/
    global static List<rvpe__RVAccount__c> createRVAccounts(Integer numberOfAccounts, Boolean fillWithTestData) {
        List<rvpe__RVAccount__c> newRVAccounts = new List<rvpe__RVAccount__c>();
        
        for (Integer count = 0; count < numberOfAccounts; count++) {
            
            rvpe__RVAccount__c rvAccount = new rvpe__RVAccount__c(
                Name = formatTestName(RVTestDefines.TstValRVAccountName, String.valueOf(++CounterRVAccount)),
                rvpe__ExtAccountId__c = (++CounterRVAccountExtId)
            );
            
            if (fillWithTestData) {
                rvAccount.rvpe__Address1__c = RVTestDefines.TstValAddress1;
                rvAccount.rvpe__City__c = RVTestDefines.TstValCity;
                rvAccount.rvpe__StateProvince__c = RVTestDefines.TstValStateProvince;
                rvAccount.rvpe__ZipPostal__c = RVTestDefines.TstValZipPostal;
                rvAccount.rvpe__Country__c = RVTestDefines.TstValCountry;
                rvAccount.rvpe__Phone1__c = RVTestDefines.TstValPhone;
                rvAccount.rvpe__Fax1__c = RVTestDefines.TstValFax;
                rvAccount.rvpe__WebSite__c = RVTestDefines.TstValWebSite;
            }
            
            newRVAccounts.add(rvAccount);
        }
        
        return newRVAccounts;
    }
    
    //
    // Insert Reseller View Account object
    //
    global static void insertRVAccount(rvpe__RVAccount__c rvAccount) {
        if (rvAccount != null) {
            insertRVAccounts(new List<rvpe__RVAccount__c> {
                rvAccount
            });
        }
    }
    
    //
    // Insert Reseller View Account objects
    //
    global static void insertRVAccounts(List<rvpe__RVAccount__c> rvAccounts) {
        if (!(rvAccounts == null || rvAccounts.isEmpty())) {
            for (rvpe__RVAccount__c rvAccount : rvAccounts) {
                RVUnitTestCustomization.onEventBeforeRVAccountInsert (rvAccount);
            }
            
            RVDMLHandler.insertRecords(rvAccounts);
            
            if (RVUnitTestCustomization.onEventAfterRVAccountsInsert(rvAccounts)) {
                updateRVAccounts(rvAccounts);
            }
        }
    }
    
    //
    // Update Reseller View Account object
    //
    global static void updateRVAccount(rvpe__RVAccount__c rvAccount) {
        if (rvAccount != null) {
            updateRVAccounts(new List<rvpe__RVAccount__c> {
                rvAccount
            });
        }
    }
    
    //
    // Update Reseller View Account objects
    //
    global static void updateRVAccounts(List<rvpe__RVAccount__c> rvAccounts) {
        if (!(rvAccounts == null || rvAccounts.isEmpty())) {
            for (rvpe__RVAccount__c rvAccount : rvAccounts) {
                RVUnitTestCustomization.onEventBeforeRVAccountUpdate (rvAccount);
            }
            
            RVDMLHandler.updateRecords(rvAccounts);
            
            if (RVUnitTestCustomization.onEventAfterRVAccountsUpdate(rvAccounts)) {
                RVDMLHandler.updateRecords(rvAccounts);
            }
        }
    }
    
    //
    // Query RV Accounts in database
    // ----------------------------------------------------------------------------------------------------------------
    // These are convenience methods that guarantee that the sObjects returned will contain all modifyable fields of
    // each sObject. They also guarantee that the correct Reseller View existing SFDC Object Id field is included in the
    // SOQL query field name string, since this field may be different depend on the SFDC environment. This method will
    // obtain the Reseller View existing SFDC Object Id field from either of two places: from the RVCustomizeUnitTesting
    // Apex customization class, if we are in unit test mode and the customization class exists, or from the
    // "SOI Existing Obj Id Field for Account" RV static custom setting.
    // ----------------------------------------------------------------------------------------------------------------
    //
    
    // Return a single RV Account object by Id
    global static rvpe__RVAccount__c queryRVAccount(Id rvAccountId) {
        return (rvpe__RVAccount__c) queryForSObject(rvAccountId);
    }
    
    // Return one or more RV Accounts by type name
    global static List<rvpe__RVAccount__c> queryRVAccounts() {
        return (List<rvpe__RVAccount__c>) queryForSObjects(rvpe__RVAccount__c.getSObjectType().getDescribe().getName());
    }
    
    // Return one or more RV Accounts by Ids in an RV Account List
    global static List<rvpe__RVAccount__c> queryRVAccounts(List<rvpe__RVAccount__c> rvAccounts) {
        return (List<rvpe__RVAccount__c>) queryForSObjects(rvAccounts);
    }
    
    //
    // Create Reseller View Member objects
    //

    /***
     * Create an RV Member.
     ***/
    global static rvpe__RVMember__c createRVMember() {
        return createRVMember(true);
    }

    /***
     * Create an RV Member.
     ***/
    global static rvpe__RVMember__c createRVMember(Boolean fillWithTestData) {
        return createRVMembers(1, fillWithTestData)[0];
    }

    /***
     * Create a default number of 3 RV Members.
     ***/
    global static List<rvpe__RVMember__c> createRVMembers() {
        return createRVMembers(true);
    }

    /***
     * Create a specified number of RV Members.
     ***/
    global static List<rvpe__RVMember__c> createRVMembers(Integer numberOfMembers) {
        return createRVMembers(numberOfMembers, true);
    }

    /***
     * Create a default number of 3 RV Members.
     ***/
    global static List<rvpe__RVMember__c> createRVMembers(Boolean fillWithTestData) {
        return createRVMembers(DEFAULTCreateNumber, fillWithTestData);
    }

    /***
     * Create a number of RV Members that the numberOfMembers parameter indicates.
     ***/
    global static List<rvpe__RVMember__c> createRVMembers(Integer numberOfMembers, Boolean fillWithTestData) {
        List<rvpe__RVMember__c> newRVMembers = new List<rvpe__RVMember__c>();
        
        // First, create some RV Members
        List<rvpe__RVAccount__c> rvAccounts = createRVAccounts(numberOfMembers, fillWithTestData);
        insertRVAccounts(rvAccounts);
        
        for (rvpe__RVAccount__c rvAccount : rvAccounts) {
            CounterRVMember++;
            
            // Required fields
            String firstName = RVTestDefines.TstValFirstName;
            String lastName = RVTestDefines.TstValLastName + String.valueOf(CounterRVMember);
            String username = RVTestDefines.TstValUserName + String.valueOf(CounterRVMember);
            
            rvpe__RVMember__c rvMember = new rvpe__RVMember__c(
                Name = formatTestName(firstName, lastName),
                rvpe__FirstName__c = firstName,
                rvpe__LastName__c = lastName,
                rvpe__UserName__c = RVTestDefines.TstValUserName + String.valueOf(CounterRVMember),
                rvpe__RVAccount__c = rvAccount.Id,
                rvpe__ExtMemberId__c = CounterRVMemberExtId++
            );
            
            if (fillWithTestData) {
                rvMember.rvpe__FirstName__c = firstName;
                rvMember.rvpe__LastName__c = lastName;
                rvMember.rvpe__UserName__c = RVTestDefines.TstValUserName + String.valueOf(CounterRVMember);
                rvMember.rvpe__Address1__c = RVTestDefines.TstValAddress1;
                rvMember.rvpe__City__c = RVTestDefines.TstValCity;
                rvMember.rvpe__StateProvince__c = RVTestDefines.TstValStateProvince;
                rvMember.rvpe__ZipPostal__c = RVTestDefines.TstValZipPostal;
                rvMember.rvpe__Country__c = RVTestDefines.TstValCountry;
                rvMember.rvpe__Title__c = RVTestDefines.TstValTitle;
                rvMember.rvpe__Phone__c = RVTestDefines.TstValPhone;
                rvMember.rvpe__Fax__c = RVTestDefines.TstValFax;
                rvMember.rvpe__Mobile__c = RVTestDefines.TstValMobile;
                rvMember.rvpe__WebSite__c = RVTestDefines.TstValWebSite;
                rvMember.rvpe__RVAccount__c = rvAccount.Id;
            }
            
            newRVMembers.add(rvMember);
        }
        
        return newRVMembers;
    }
    
    //
    // Insert Reseller View Member object
    //
    global static void insertRVMember(rvpe__RVMember__c rvMember) {
        if (rvMember != null) {
            insertRVMembers(new List<rvpe__RVMember__c> {
                rvMember
            });
        }
    }
    
    //
    // Insert Reseller View Member objects
    //
    global static void insertRVMembers(List<rvpe__RVMember__c> rvMembers) {
        if (!(rvMembers == null || rvMembers.isEmpty())) {
            for (rvpe__RVMember__c rvMember : rvMembers) {
                RVUnitTestCustomization.onEventBeforeRVMemberInsert (rvMember);
            }
            
            RVDMLHandler.insertRecords(rvMembers);
            
            if (RVUnitTestCustomization.onEventAfterRVMembersInsert(rvMembers)) {
                updateRVMembers(rvMembers);
            }
        }
    }
    
    //
    // Update Reseller View Member object
    //
    global static void updateRVMember(rvpe__RVMember__c rvMember) {
        if (rvMember != null) {
            updateRVMembers(new List<rvpe__RVMember__c> {
                rvMember
            });
        }
    }
    
    //
    // Update Reseller View Member objects
    //
    global static void updateRVMembers(List<rvpe__RVMember__c> rvMembers) {
        if (!(rvMembers == null || rvMembers.isEmpty())) {
            for (rvpe__RVMember__c rvMember : rvMembers) {
                RVUnitTestCustomization.onEventBeforeRVMemberUpdate (rvMember);
            }
            
            RVDMLHandler.updateRecords(rvMembers);
            
            if (RVUnitTestCustomization.onEventAfterRVMembersUpdate(rvMembers)) {
                RVDMLHandler.updateRecords(rvMembers);
            }
        }
    }
    
    //
    // Query RV Members in database
    // ----------------------------------------------------------------------------------------------------------------
    // These are convenience methods that guarantee that the sObjects returned will contain all modifyable fields of
    // each sObject. They also guarantee that the correct Reseller View existing SFDC Object Id field is included in the
    // SOQL query field name string, since this field may be different depend on the SFDC environment. This method will
    // obtain the Reseller View existing SFDC Object Id field from either of two places: from the RVCustomizeUnitTesting
    // Apex customization class, if we are in unit test mode and the customization class exists, or from the
    // "SOI Existing Obj Id Field for Contact" RV static custom setting.
    // ----------------------------------------------------------------------------------------------------------------
    //
    
    // Return a single RV Member object by Id
    global static rvpe__RVMember__c queryRVMember(Id rvMemberId) {
        return (rvpe__RVMember__c) queryForSObject(rvMemberId);
    }
    
    // Return one or more RV Members by type name
    global static List<rvpe__RVMember__c> queryRVMembers() {
        return (List<rvpe__RVMember__c>) queryForSObjects(rvpe__RVMember__c.getSObjectType().getDescribe().getName());
    }
    
    // Return one or more RV Members by Ids in an RV Member List
    global static List<rvpe__RVMember__c> queryRVMembers(List<rvpe__RVMember__c> rvMembers) {
        return (List<rvpe__RVMember__c>) queryForSObjects(rvMembers);
    }
    
    //
    // Create standard SFDC Account objects
    //

    /***
     * Create an SF Account.
     ***/
    global static Account createAccount() {
        return createAccount(true);
    }

    /***
     * Create an SF Account.
     ***/
    global static Account createAccount(Boolean fillWithTestData) {
        return createAccounts(1, fillWithTestData)[0];
    }

    /***
     * Create a default number of 3 SF Accounts.
     ***/
    global static List<Account> createAccounts() {
        return createAccounts(true);
    }

    /***
     * Create a specified number of SF Accounts.
     ***/
    global static List<Account> createAccounts(Integer numberOfAccounts) {
        return createAccounts(numberOfAccounts, true);
    }

    /***
     * Create a default number of 3 SF Accounts.
     ***/
    global static List<Account> createAccounts(Boolean fillWithTestData) {
        return createAccounts(DEFAULTCreateNumber, fillWithTestData);
    }

    /***
     * Create a number of SF Accounts that the numberOfAccounts parameter indicates.
     * Create associated RV Members linked to SF Accounts.
     ***/
    global static List<Account> createAccounts(Integer numberOfAccounts, Boolean fillWithTestData) {
        List<Account> newSFAccounts = new List<Account>();
        
        for (Integer count = 0; count < numberOfAccounts; count++) {
            CounterSFAccount++;
            
            // Required fields
            String accountName = formatTestName(RVTestDefines.TstValSFDCAccountName, String.valueOf(CounterSFAccount));
            
            Account sfAccount = new Account(
                Name = accountName
            );
            
            if (fillWithTestData) {
                sfAccount.BillingStreet = RVTestDefines.TstValAddress1;
                sfAccount.BillingCity = RVTestDefines.TstValCity;
                sfAccount.BillingState = RVTestDefines.TstValStateProvince;
                sfAccount.BillingPostalCode = RVTestDefines.TstValZipPostal;
                sfAccount.BillingCountry = RVTestDefines.TstValCountry;
                sfAccount.Phone = RVTestDefines.TstValPhone;
                sfAccount.Fax = RVTestDefines.TstValFax;
                sfAccount.WebSite = RVTestDefines.TstValWebSite;
            }
            
            newSFAccounts.add(sfAccount);
        }
        
        return newSFAccounts;
    }
    
    //
    // Insert standard SFDC Account object
    //
    global static void insertAccount(Account sfAccount) {
        if (sfAccount != null) {
            insertAccounts(new List<Account> {
                sfAccount
            });
        }
    }
    
    //
    // Insert standard SFDC Account objects
    //
    global static void insertAccounts(List<Account> sfAccounts) {
        if (!(sfAccounts == null || sfAccounts.isEmpty())) {
            for (Account sfAccount : sfAccounts) {
                RVUnitTestCustomization.onEventBeforeAccountInsert (sfAccount);
            }
            
            RVDMLHandler.insertRecords(sfAccounts);
            
            if (RVUnitTestCustomization.onEventAfterAccountsInsert(sfAccounts)) {
                updateAccounts(sfAccounts);
            }
        }
    }
    
    //
    // Update standard SFDC Account object
    //
    global static void updateAccount(Account sfAccount) {
        if (sfAccount != null) {
            updateAccounts(new List<Account> {
                sfAccount
            });
        }
    }
    
    //
    // Update standard SFDC Account objects
    //
    global static void updateAccounts(List<Account> sfAccounts) {
        if (!(sfAccounts == null || sfAccounts.isEmpty())) {
            for (Account sfAccount : sfAccounts) {
                RVUnitTestCustomization.onEventBeforeAccountUpdate (sfAccount);
            }
            
            RVDMLHandler.updateRecords(sfAccounts);
            
            if (RVUnitTestCustomization.onEventAfterAccountsUpdate(sfAccounts)) {
                RVDMLHandler.updateRecords(sfAccounts);
            }
        }
    }
    
    //
    // Query Account in database
    // ----------------------------------------------------------------------------------------------------------------
    // This is a convenience method that guarantees that the sObjects returned will contain all
    // modifyable fields of each sObject.
    // ----------------------------------------------------------------------------------------------------------------
    //
    
    // Return a single Account object by Id
    global static Account queryAccount(Id rvMemberId) {
        return (Account) queryForSObject(rvMemberId);
    }
    
    // Return one or more Account by type name
    global static List<Account> queryAccounts() {
        return (List<Account>) queryForSObjects(Account.getSObjectType().getDescribe().getName());
    }
    
    // Return one or more Account by Ids in an Account List
    global static List<Account> queryAccounts(List<Account> rvAccounts) {
        return (List<Account>) queryForSObjects(rvAccounts);
    }
    
    //
    // Create standard SFDC Contact objects
    //

    /***
     * Create an SF Contact.
     ***/
    global static Contact createContact() {
        return createContact(true);
    }

    /***
     * Create an SF Contact.
     ***/
    global static Contact createContact(Boolean fillWithTestData) {
        return createContacts(1, fillWithTestData)[0];
    }

    /***
     * Create a default number of 3 SF Contacts.
     ***/
    global static List<Contact> createContacts() {
        return createContacts(true);
    }

    /***
     * Create a specified number of SF Contacts.
     ***/
    global static List<Contact> createContacts(Integer numberOfContacts) {
        return createContacts(numberOfContacts, true);
    }

    /***
     * Create a default number of 3 SF Contacts.
     ***/
    global static List<Contact> createContacts(Boolean fillWithTestData) {
        return createContacts(DEFAULTCreateNumber, fillWithTestData);
    }

    /***
     * Create a number of SF Contacts that the numberOfContacts parameter indicates.
     * Create associated RV Members linked to SF Contacts.
     ***/
    global static List<Contact> createContacts(Integer numberOfContacts, Boolean fillWithTestData) {
        List<Contact> newSFContacts = new List<Contact>();
        
        for (Integer count = 0; count < numberOfContacts; count++) {
            CounterSFContact++;
            
            // Required fields
            String firstName = RVTestDefines.TstValFirstName;
            String lastName = RVTestDefines.TstValLastName + String.valueOf(CounterSFContact);
            String emailAddress = RVTestDefines.TstValUserName;
            
            Contact sfContact = new Contact(
                FirstName = firstName,
                LastName = lastName,
                Email = emailAddress
            );
            
            if (fillWithTestData) {
                sfContact.MailingStreet = RVTestDefines.TstValAddress1;
                sfContact.MailingCity = RVTestDefines.TstValCity;
                sfContact.MailingState = RVTestDefines.TstValStateProvince;
                sfContact.MailingPostalCode = RVTestDefines.TstValZipPostal;
                sfContact.MailingCountry = RVTestDefines.TstValCountry;
                sfContact.Title = RVTestDefines.TstValTitle;
                sfContact.Phone = RVTestDefines.TstValPhone;
                sfContact.Fax = RVTestDefines.TstValFax;
                sfContact.MobilePhone = RVTestDefines.TstValMobile;
            }
            
            newSFContacts.add(sfContact);
        }
        
        return newSFContacts;
    }
    
    //
    // Insert standard SFDC Contact object
    //
    global static void insertContact(Contact sfContact) {
        if (sfContact != null) {
            insertContacts(new List<Contact> {
                sfContact
            });
        }
    }
    
    //
    // Insert standard SFDC Contact objects
    //
    global static void insertContacts(List<Contact> sfContacts) {
        if (!(sfContacts == null || sfContacts.isEmpty())) {
            for (Contact sfContact : sfContacts) {
                RVUnitTestCustomization.onEventBeforeContactInsert (sfContact);
            }
            
            RVDMLHandler.insertRecords(sfContacts);
            
            if (RVUnitTestCustomization.onEventAfterContactsInsert(sfContacts)) {
                updateContacts(sfContacts);
            }
        }
    }
    
    //
    // Update standard SFDC Contact object
    //
    global static void updateContact(Contact sfContact) {
        if (sfContact != null) {
            updateContacts(new List<Contact> {
                sfContact
            });
        }
    }
    
    //
    // Update standard SFDC Contact objects
    //
    global static void updateContacts(List<Contact> sfContacts) {
        if (!(sfContacts == null || sfContacts.isEmpty())) {
            for (Contact sfContact : sfContacts) {
                RVUnitTestCustomization.onEventBeforeContactUpdate (sfContact);
            }
            
            RVDMLHandler.updateRecords(sfContacts);
            
            if (RVUnitTestCustomization.onEventAfterContactsUpdate(sfContacts)) {
                RVDMLHandler.updateRecords(sfContacts);
            }
        }
    }
    
    //
    // Query Contact in database
    // ----------------------------------------------------------------------------------------------------------------
    // This is a convenience method that guarantees that the sObjects returned will contain all
    // modifyable fields of each sObject.
    // ----------------------------------------------------------------------------------------------------------------
    //
    
    // Return a single Contact object by Id
    global static Contact queryContact(Id rvMemberId) {
        return (Contact) queryForSObject(rvMemberId);
    }
    
    // Return one or more Contact by type name
    global static List<Contact> queryContacts() {
        return queryForSObjects(Contact.getSObjectType().getDescribe().getName());
    }
    
    // Return one or more Contact by Ids in an Contact List
    global static List<Contact> queryContacts(List<Contact> rvContacts) {
        return (List<Contact>) queryForSObjects(rvContacts);
    }

    /***
     * For unit testing in a environments where we cannot be certain whether the customer has Link-and-Sync installed.
     * If the customer does not have Link-and-Sync installed then certain custom settings that Link-and-Sync needs will
     * not be present and may cause unpredictable results.  Toggling this feature off/on will avoid these problems.
     * It also means that, if the custom setting is false, we have to create our own SFDC objects and link them instead
     * of relying on the Link-and-Sync feature to do it (which may or may not be present).
     */
    global static void enableStandardObjectIntegration() {
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_UseStandardObjectIntegration, 'true');
    }
    
    global static void disableStandardObjectIntegration() {
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_UseStandardObjectIntegration, 'false');
    }

    /***
     * These methods query sObjects from the database and include all modifyable fields in each sObject in
     * the result set.
     */
    
    // Return a single sObject by Id
    private static sObject queryForSObject(Id sObjectId) {
        sObject returnObj = null;
        if (sObjectId != null) {
            final String sObjectTypeName = sObjectId.getSobjectType().getDescribe().getName();
            String MaskSOQLQuery = 'SELECT {0} FROM {1} WHERE Id = :sObjectId';
            final String queryString = String.format(MaskSOQLQuery, new String[] {
                RVSoqlUtil.getSOQLFieldListStringBySObject(sObjectTypeName, true),
                sObjectTypeName
            });
            //RVLog.debug('RVTestEngine.queryForSObject.01', 'queryString: [' + queryString + ']');
            try {
                returnObj = Database.query(queryString);
            } catch (Exception ex) {
                //RVLog.exception(ex);
            }
        }
        return returnObj;
    }
    
    // Return one or more sObjects by Ids in an sObject List (essentially a refresh)
    private static List<sObject> queryForSObjects(List<sObject> sObjects) {
        List<sObject> returnObjs = new List<sObject>();
        if (sObjects != null) {
            final String sObjectTypeName = sObjects.getSobjectType().getDescribe().getName();
            final String MaskSOQLQuery = 'SELECT {0} FROM {1} WHERE Id IN :sObjects';
            final String queryString = String.format(MaskSOQLQuery, new String[] {
                RVSoqlUtil.getSOQLFieldListStringBySObject(sObjectTypeName, true),
                sObjectTypeName
            });
            //RVLog.debug('RVTestEngine.queryForSObjects.01', 'queryString: [' + queryString + ']');
            try {
                returnObjs = Database.query(queryString);
            } catch (Exception ex) {
                //RVLog.exception(ex);
            }
        }
        return returnObjs;
    }
    
    // Return one or more sObjects by sObject type name
    private static List<sObject> queryForSObjects(String sObjectTypeName) {
        List<sObject> returnObjs = new List<sObject>();
        if (sObjectTypeName != null) {
            final String MaskSOQLQuery = 'SELECT {0} FROM {1}';
            final String queryString = String.format(MaskSOQLQuery, new String[] {
                RVSoqlUtil.getSOQLFieldListStringBySObject(sObjectTypeName),
                sObjectTypeName
            });
            RVLog.debug('RVTestEngine.queryForSObjects.01', 'queryString: [' + queryString + ']');
            try {
                returnObjs.addAll(Database.query(queryString));
            } catch (Exception ex) {
                //RVLog.exception(ex);
            }
        }
        //RVLog.debug('RVTestEngine.queryForSObjects.END', 'returnObjs: [' + returnObjs + ']');
        return returnObjs;
    }
    
    // ----- Query sObjects methods -----------------------------------------------------------------------------------
    
    global static String formatTestName(String subName1, String subName2) {
        return String.format(MaskTestName, new String[] {
            subName1, subName2
        });
    }
}
/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class defines object field mapping definitions for the default object field mappings that are expected to be
 * present in the, "Reseller View Field Synch Mapping" custom setting.
 *
 * The LoadDefaultObjectFieldMappings() method guarantees that the RVSFDCSyncFieldMapping__c custom setting contains
 * the minimum default Object field mappings in order to run Standard Object Integration without having to load any
 * custom settings (unless other settings need to be added for customization purposes). Any default settings the
 * customer chooses to delete will simply be restored.  Prior to the next field synchronization, whatever default custom
 * settings are missing from the RVSFDCSyncFieldMapping__c setting will be loaded into the settings (into the database).
 * Customers can always deactivate whatever Object field mappings they do not want to use.  However, they will always
 * have the default settings.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVCustomSettingLoaderForFldMappings implements RVCustomSettingLoaderInf {

    // ===== Public Accessor BEGIN ====================================================================================

    /***
     * Ensure that the custom setting has the minimum required entries and default values.
     */
    public void ensureMinimalSettings() {
        LoadDefaultObjectFieldMappings();
    }

    /***
     * Ensure that the custom setting has any customized entry values the customer's environment requires.
     */
    public void applyCustomerSpecificSettings() {
        new CustomerFieldMappings().applyCustomerSpecificSettings();

    }

    // ===== Public Accessor END ======================================================================================

    /***
     * Ensures that the RVSFDCSyncFieldMapping__c contains the minimum set of default Object field mappings that it
     * needs to run as expected. If any default custom settings are not present in the database then add them.
     */
    public void LoadDefaultObjectFieldMappings() {
        // For each default mapping:
        // 1. Check to see if it is currently in the Database
        // 2. If currently in the database do nothing
        // 3. If not currently in the database add it
        List<RVSFDCSyncFieldMapping__c> settingsToInsert = new List<RVSFDCSyncFieldMapping__c>();

        for (FieldMapping defaultMapping : DefaultMappings.getMappingList()) {
            FieldMapping liveMapping = LiveMappings.lookupMapping(defaultMapping.MappingA, defaultMapping.MappingB);
            if (liveMapping == null) {
                // If a setting exists in the database that uses this default setting name then use a collision
                // name; otherwise, use the defaultMapping name.
                final String settingName =
                    (LiveMappings.LookupMappingByName.get(defaultMapping.Name) != null ?
                        getNameCollisionName() :
                        defaultMapping.Name);

                RVLog.debug('RVCustomSettingLoaderForFldMappings.LoadDefaultObjectFieldMappings.01', 'collision Name: ['+settingName+'] settingName: ['+settingName+'] defaultMapping.MappingA: ['+defaultMapping.MappingA+'] defaultMapping.MappingB: ['+defaultMapping.MappingB+']');

                settingsToInsert.add(
                    new RVSFDCSyncFieldMapping__c(
                        Name = settingName,
                        Active__c = defaultMapping.isActive,
                        ObjectAField__c = defaultMapping.MappingA,
                        ObjectBField__c = defaultMapping.MappingB
                    ));
           }
        }

        // Insert any default field mapping custom settings that are missing from the database
        if (!settingsToInsert.isEmpty()) {
            try {
                insert settingsToInsert;
            } catch (Exception ex) {
                // If a mapping has been entered previously into the database using a mapping that is reversed,
                // for example, from an SFDC object to an RV object, then we may experience an exception when
                // loading the default settings.  If so, log the exceptin but ignore it since the cannot do
                // anything about this.  Settings should be entered from RV to SFDC object, unless is is a
                // mapping between fields of the same type of object.
                RVLog.Exception(ex);
            }
        }
    }

    // ===== Public Accessor END ======================================================================================

    // Default Object Field mapping custom setting names
    public static final String DEFAULT_AccountBillingCity = 'Account Billing City';
    public static final String DEFAULT_AccountBillingCountry = 'Account Billing Country';
    public static final String DEFAULT_AccountBillingPostalCode = 'Account Billing Postal Code';
    public static final String DEFAULT_AccountBillingState = 'Account Billing State';
    public static final String DEFAULT_AccountBillingStreet = 'Account Billing Street 1';
    public static final String DEFAULT_AccountBillingToShippingCity = 'Account Billing-to-Shipping City';
    public static final String DEFAULT_AccountBillingToShippingCountry = 'Account Billing-to-Shipping Country';
    public static final String DEFAULT_AccountBillingToShippingState = 'Account Billing-to-Shipping State';
    public static final String DEFAULT_AccountBillingToShippingStreet = 'Account Billing-to-Shipping Street';
    public static final String DEFAULT_AccountBillingToShippingZip = 'Account Billing-to-Shipping Zip';
    public static final String DEFAULT_AccountFax = 'Account Fax';
    public static final String DEFAULT_AccountName = 'Account Name';
    public static final String DEFAULT_AccountOwner = 'Account Owner';
    public static final String DEFAULT_AccountPhone = 'Account Phone';
    public static final String DEFAULT_AccountWebsite = 'Account Website';
    public static final String DEFAULT_ContactEmail = 'Contact Email';
    public static final String DEFAULT_ContactFax = 'Contact Fax';
    public static final String DEFAULT_ContactFirstName = 'Contact First Name';
    public static final String DEFAULT_ContactLastName = 'Contact Last Name';
    public static final String DEFAULT_ContactMailingCity = 'Contact Mailing City';
    public static final String DEFAULT_ContactMailingCountry = 'Contact Mailing Country';
    public static final String DEFAULT_ContactMailingState = 'Contact Mailing State';
    public static final String DEFAULT_ContactMailingStreet = 'Contact Mailing Street';
    public static final String DEFAULT_ContactMailingToOtherCity = 'Contact Mailing-to-Other City';
    public static final String DEFAULT_ContactMailingToOtherCountry = 'Contact Mailing-to-Other Country';
    public static final String DEFAULT_ContactMailingToOtherState = 'Contact Mailing-to-Other State';
    public static final String DEFAULT_ContactMailingToOtherStreet = 'Contact Mailing-to-Other Street';
    public static final String DEFAULT_ContactMailingToOtherZip = 'Contact Mailing-to-Other Zip';
    public static final String DEFAULT_ContactMobilePhone = 'Contact Mobile Phone';
    public static final String DEFAULT_ContactOwner = 'Contact Owner';
    public static final String DEFAULT_ContactPhone = 'Contact Phone';
    public static final String DEFAULT_ContactPostalCode = 'Contact Postal Code';
    public static final String DEFAULT_ContactSalutation = 'Contact Salutation';
    public static final String DEFAULT_ContactTitle = 'Contact Title';

    private static final String MASKLookupKey = '{0}::{1}';
    private static final String MASKNameCollisionName = 'Name Collision {0}';
    private static Integer NameCollisions = 0;

    // Contains lookup Map of all default Object field copy mappings
    public static DefaultFieldMappings DefaultMappings {
        get {
            if (DefaultMappings == null) {
                DefaultMappings = new DefaultFieldMappings();
            }
            return DefaultMappings;
        }
    }

    // Contains lookup Map of all default Object field copy mappings
    public static LiveFieldMappings LiveMappings {
        get {
            if (LiveMappings == null) {
                LiveMappings = new LiveFieldMappings();
            }
            return (LiveMappings = new LiveFieldMappings());
        }
    }

    // Convenience method
    private static String getLookupKey(String MappingA, String MappingB) {
        final String lookupKey = String.format(MASKLookupKey, new String[]{
            MappingA, MappingB
        });
        return lookupKey;
    }

    /***
    // Convenience method.
     * Returns a name to use in place of a setting name in the event that the name is already in use (in the database).
     * This can happen when a default setting's name is in the database but that setting uses a different mapping than
     * the default setting.  Since the Name field has to be unique in the database and we want to have a custom with
     * the default mapping loaded also in the database we need to have a different and unique name to use for this
     * default setting.
     * Example: "Name Collision 1"
     */
    private static String getNameCollisionName() {
        return String.format(MASKNameCollisionName, new String[]{
            String.valueOf(++NameCollisions)
        });
    }

    //
    // Inner support classes
    //

    /***
     * Class holds a single Object field mapping
     */
    public class FieldMapping {
        public Boolean isActive { get; private set; }
        public String Name { get; private set; }
        public String MappingA { get; private set; }
        public String MappingB { get; private set; }

        public FieldMapping(String Name, String MappingA, String MappingB, Boolean isActive) {
            this.isActive = isActive;
            this.Name = Name;
            this.MappingA = MappingA;
            this.MappingB = MappingB;
        }

        public String getLookupKey() {
            return RVCustomSettingLoaderForFldMappings.getLookupKey(MappingA, MappingB);
        }
    }

    /***
     * Class holds a Lookup table of Object field mappings
     */
    private abstract class FieldMappings {
        public Map<String, FieldMapping> LookupMappingByAandBFields = new Map<String, FieldMapping>();
        public Map<String, FieldMapping> LookupMappingByName = new Map<String, FieldMapping>();

        public FieldMappings() {
        }

        protected void loadSetting(String Name, String MappingA, String MappingB) {
            loadSetting(Name, MappingA, MappingB, true);
        }

        protected void loadSetting(String Name, String MappingA, String MappingB, Boolean isActive) {
            FieldMapping mappingValue = new FieldMapping(Name, MappingA, MappingB, isActive);
            final String key = mappingValue.getLookupKey();
            LookupMappingByAandBFields.put(key, mappingValue);
            LookupMappingByName.put(Name, mappingValue);
        }

        public FieldMapping lookupMapping(String MappingA, String MappingB) {
            final String lookupKey = RVCustomSettingLoaderForFldMappings.getLookupKey(MappingA, MappingB);

            FieldMapping returnMapping = LookupMappingByAandBFields.get(lookupKey);
            if (returnMapping == null) {
                returnMapping = LookupMappingByAandBFields.get(RVCustomSettingLoaderForFldMappings.getLookupKey(MappingB, MappingA));
            }

            if (returnMapping == null) {    // Look for reversed mapping
                returnMapping = LookupMappingByAandBFields.get(RVCustomSettingLoaderForFldMappings.getLookupKey(MappingA, MappingB));
            }

            return returnMapping;
        }

        public List<FieldMapping> getMappingList() {
            return this.LookupMappingByAandBFields.values();
        }
    }

    /***
     * Contains a lookup table of Object field mappings that are the minimal default settings expected to be present
     * in the database.  If any of them are missing from the database then they need to be added.
     */
    public class DefaultFieldMappings extends FieldMappings {
        // Constructor
        public DefaultFieldMappings() {
            loadSetting(DEFAULT_AccountBillingCity, 'rvpe__RVAccount__c:rvpe__City__c', 'Account:BillingCity');
            loadSetting(DEFAULT_AccountBillingCountry, 'rvpe__RVAccount__c:rvpe__Country__c', 'Account:BillingCountry');
            loadSetting(DEFAULT_AccountBillingPostalCode, 'rvpe__RVAccount__c:rvpe__ZipPostal__c', 'Account:BillingPostalCode');
            loadSetting(DEFAULT_AccountBillingState, 'rvpe__RVAccount__c:rvpe__StateProvince__c', 'Account:BillingState');
            loadSetting(DEFAULT_AccountBillingStreet, 'rvpe__RVAccount__c:rvpe__Address1__c', 'Account:BillingStreet');
            loadSetting(DEFAULT_AccountBillingToShippingCity, 'Account:BillingCity', 'Account:ShippingCity');
            loadSetting(DEFAULT_AccountBillingToShippingCountry, 'Account:BillingCountry', 'Account:ShippingCountry');
            loadSetting(DEFAULT_AccountBillingToShippingState, 'Account:BillingState', 'Account:ShippingState');
            loadSetting(DEFAULT_AccountBillingToShippingStreet, 'Account:BillingStreet', 'Account:ShippingStreet');
            loadSetting(DEFAULT_AccountBillingToShippingZip, 'Account:BillingPostalCode', 'Account:ShippingPostalCode');
            loadSetting(DEFAULT_AccountFax, 'rvpe__RVAccount__c:rvpe__Fax1__c', 'Account:Fax');
            loadSetting(DEFAULT_AccountName, 'rvpe__RVAccount__c:Name', 'Account:Name');
            loadSetting(DEFAULT_AccountOwner, 'rvpe__RVAccount__c:OwnerId', 'Account:OwnerId');
            loadSetting(DEFAULT_AccountPhone, 'rvpe__RVAccount__c:rvpe__Phone1__c', 'Account:Phone');
            loadSetting(DEFAULT_AccountWebsite, 'rvpe__RVAccount__c:rvpe__WebSite__c', 'Account:Website');
            loadSetting(DEFAULT_ContactEmail, 'rvpe__RVMember__c:rvpe__Email__c', 'Contact:Email');
            loadSetting(DEFAULT_ContactFax, 'rvpe__RVMember__c:rvpe__Fax__c', 'Contact:Fax');
            loadSetting(DEFAULT_ContactMailingCity, 'rvpe__RVMember__c:rvpe__City__c', 'Contact:MailingCity');
            loadSetting(DEFAULT_ContactMailingCountry, 'rvpe__RVMember__c:rvpe__Country__c', 'Contact:MailingCountry');
            loadSetting(DEFAULT_ContactMailingState, 'rvpe__RVMember__c:rvpe__StateProvince__c', 'Contact:MailingState');
            loadSetting(DEFAULT_ContactMailingStreet, 'rvpe__RVMember__c:rvpe__Address1__c', 'Contact:MailingStreet');
            loadSetting(DEFAULT_ContactMailingToOtherCity, 'Contact:MailingCity', 'Contact:OtherCity');
            loadSetting(DEFAULT_ContactMailingToOtherCountry, 'Contact:MailingCountry', 'Contact:OtherCountry');
            loadSetting(DEFAULT_ContactMailingToOtherState, 'Contact:MailingState', 'Contact:OtherState');
            loadSetting(DEFAULT_ContactMailingToOtherStreet, 'Contact:MailingStreet', 'Contact:OtherStreet');
            loadSetting(DEFAULT_ContactMailingToOtherZip, 'Contact:MailingPostalCode', 'Contact:OtherPostalCode');
            loadSetting(DEFAULT_ContactOwner, 'rvpe__RVMember__c:OwnerId', 'Contact:OwnerId');
            loadSetting(DEFAULT_ContactPhone, 'rvpe__RVMember__c:rvpe__Phone__c', 'Contact:Phone');
            loadSetting(DEFAULT_ContactPostalCode, 'rvpe__RVMember__c:rvpe__ZipPostal__c', 'Contact:MailingPostalCode');
            loadSetting(DEFAULT_ContactSalutation, 'rvpe__RVMember__c:rvpe__Salutation__c', 'Contact:Salutation');
            loadSetting(DEFAULT_ContactMobilePhone, 'rvpe__RVMember__c:rvpe__Mobile__c', 'Contact:MobilePhone');
            loadSetting(DEFAULT_ContactTitle, 'rvpe__RVMember__c:rvpe__Title__c', 'Contact:Title');
            loadSetting(DEFAULT_ContactFirstName, 'rvpe__RVMember__c:rvpe__FirstName__c', 'Contact:FirstName');
            loadSetting(DEFAULT_ContactLastName, 'rvpe__RVMember__c:rvpe__LastName__c', 'Contact:LastName');
        }
    }

    /***
     * Contains a lookup table of Object field mappings currently present in the database.
     */
    private class LiveFieldMappings extends FieldMappings {
        // Constructor
        public LiveFieldMappings() {
            for (RVSFDCSyncFieldMapping__c customSetting : RVSFDCSyncFieldMapping__c.getAll().values()) {
                loadSetting(customSetting.Name, customSetting.ObjectAField__c, customSetting.ObjectBField__c);
            }
        }
    }

    /***
     * Contains a lookup table of Object field mappings that apply to a customer's SFDC environment. These will be
     * provided via the Apex custom setting customization class, if it is present in the environment.
     */
    private class CustomerFieldMappings extends FieldMappings {
        // Constructor
        public CustomerFieldMappings() {
            List<RVSFDCSyncFieldMapping__c> customerSettings =
                RVCustomSettingCustomization.onEventGetSettingsForRVSFDCSyncFieldMapping();

            if (!(customerSettings == null || customerSettings.isEmpty())) {
                for (RVSFDCSyncFieldMapping__c customerSetting : customerSettings) {
                    loadSetting(customerSetting.Name, customerSetting.ObjectAField__c, customerSetting.ObjectBField__c, customerSetting.Active__c);
                }
            }
        }

        public void applyCustomerSpecificSettings() {
            // For each default mapping:
            // 1. Check to see if it is currently in the Database
            // 2. If currently in the database then update any fields that are different
            // 3. If not currently in the database add it
            List<RVSFDCSyncFieldMapping__c> settingsToInsert = new List<RVSFDCSyncFieldMapping__c>();
            List<RVSFDCSyncFieldMapping__c> settingsToUpdate = new List<RVSFDCSyncFieldMapping__c>();

            RVLog.debug('RVCustomSettingLoaderForFldMappings.applyCustomerSpecificSettings.01', 'Begin...');

            for (FieldMapping customerMapping : this.getMappingList()) {
                FieldMapping liveMapping = LiveMappings.lookupMapping(customerMapping.MappingA, customerMapping.MappingB);

                RVLog.debug('RVCustomSettingLoaderForFldMappings.applyCustomerSpecificSettings.02', 'liveMapping: [' + liveMapping + ']');

                if (liveMapping == null) {
                    // If a setting exists in the database that uses this default setting name then use a collision
                    // name; otherwise, use the customerMapping name.
                    final String settingName =
                        (LiveMappings.LookupMappingByName.get(customerMapping.Name) != null ?
                            getNameCollisionName() :
                            customerMapping.Name);

                    RVLog.debug('RVCustomSettingLoaderForFldMappings.applyCustomerSpecificSettings.03', 'settingName: [' + settingName + ']');

                    settingsToInsert.add(
                        new RVSFDCSyncFieldMapping__c(
                            Name = settingName,
                            Active__c = customerMapping.isActive,
                            ObjectAField__c = customerMapping.MappingA,
                            ObjectBField__c = customerMapping.MappingB
                        ));
                } else {    // We are updating an existing mapping if any field values are different
                    RVSFDCSyncFieldMapping__c settingToUpdate = RVSFDCSyncFieldMapping__c.getAll().get(customerMapping.Name);

                    RVLog.debug('RVCustomSettingLoaderForFldMappings.applyCustomerSpecificSettings.04', 'settingToUpdate: [' + settingToUpdate + ']');

                    if (settingToUpdate != null) {
                        // The only fields that can be changed here are Name and Active__c
                        settingToUpdate.Name = customerMapping.Name;
                        settingToUpdate.Active__c = customerMapping.isActive;

                        settingsToUpdate.add(settingToUpdate);
                    }
                }
            }

            // Insert any default field mapping custom settings that are missing from the database
            if (!settingsToInsert.isEmpty()) {
                try {
                    RVLog.debug('RVCustomSettingLoaderForFldMappings.applyCustomerSpecificSettings.06', 'settingsToInsert: [' + settingsToInsert + ']');
                    insert settingsToInsert;
                } catch (Exception ex) {
                    // If a mapping has been entered previously into the database using a mapping that is reversed,
                    // for example, from an SFDC object to an RV object, then we may experience an exception when
                    // loading the default settings.  If so, log the exceptin but ignore it since the cannot do
                    // anything about this.  Settings should be entered from RV to SFDC object, unless is is a
                    // mapping between fields of the same type of object.
                    RVLog.Exception(ex);
                }
            }

            if (!settingsToUpdate.isEmpty()) {
                try {
                    update settingsToUpdate;
                    RVLog.debug('RVCustomSettingLoaderForFldMappings.applyCustomerSpecificSettings.07', 'settingsToUpdate: [' + settingsToUpdate + ']');
                } catch (Exception ex) {
                    // If a mapping name is too long it will throw an exception; however, this should not happen
                    // since the customer specific mapping will have come from a different environment and in that
                    // environment it will already have a legal name length.
                    RVLog.Exception(ex);
                }
            }
        }
    }
}
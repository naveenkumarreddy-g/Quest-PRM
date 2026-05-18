/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class will generate the textual content of an Apex customization class for customized custom settings. The
 * textual content will be sent either to a standard SFDC logging file or sent via Email to the recipient listed in
 * the "Logging Email Recipient" static custom setting.  The textual content generated may be copy-and-pasted into
 * an IDE editor to create an Apex custom seting customization class that contains all custom settings for a customer
 * that have changed to accommodate the customer's configuration requirements.  This Apex customization class may then
 * be included in and deployed with a change set to move the class to the customer's next environment.  Once this has
 * been completed, Impartner onbording or an admin employed by the customer may run the following Apex call in an
 * anonymously:
 *
 *      RVCustomSettingInitializer.applyCustomerSpecificSettings();
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVCustomSettingCustClassGen {

    private static final String MASKNewRVSFDCSyncRequiredFieldSettingLine =             '                new RVSFDCSyncRequiredFields__c(Name = #{0}#, Active__c = {1}, RVSObjectSchemaType__c = #{2}#, RVFieldSchemaType__c = #{3}#, DefaultValue__c = #{4}#),\n';
    private static final String MASKNewRVSFDCSyncConditionalRequiredFieldsSettingLine = '                new RVSFDCSyncConditionalRequiredFields__c(Name = #{0}#, Active__c = {1}, ObjectAField__c = #{2}#, ObjectAFieldValue__c = #{3}#, ObjectBField__c = #{4}#, ObjectBFieldValue__c = #{5}#),\n';
    private static final String MASKNewRVSFDCSyncFieldMappingSettingLine =              '                new RVSFDCSyncFieldMapping__c(Name = #{0}#, Active__c = {1}, ObjectAField__c = #{2}#, ObjectBField__c = #{3}#),\n';
    private static final String MASKNewRVStaticSettingLine =                            '                new RVStaticSettings__c(Name = #{0}#, Value__c = #{1}#, Description__c = #{2}#),\n';

    // These are custom settings that Impartner uses for debugging and trouble-shooting.  We don't want our customers
    // to have access to or even know about these settings so, if any of these settings have been added in a sandbox
    // environmenbt to faciliate the configuration of the managed package do not include them in the Apex customiation
    // class.
    public static final Map<String, String> LookupExcludedRVStaticSettings = new Map<String, String> {
        RVDefines.SETTING_DebugLoggingMaxEmails => RVDefines.SETTING_DebugLoggingMaxEmails,
        RVDefines.SETTING_DebugLoggingEmailRecipient => RVDefines.SETTING_DebugLoggingEmailRecipient,
        RVDefines.SETTING_DebugLoggingEnabled => RVDefines.SETTING_DebugLoggingEnabled,
        RVDefines.SETTING_DebugLoggingStamps => RVDefines.SETTING_DebugLoggingStamps,
        RVDefines.SETTING_DebugLoggingLevel => RVDefines.SETTING_DebugLoggingLevel,
        RVDefines.SETTING_DebugLoggingOutput => RVDefines.SETTING_DebugLoggingOutput,
        // These are unit test setting but just in case they creap in somehow...
        RVDefines.SETTING_CustomClassNameForUnitTesting => RVDefines.SETTING_CustomClassNameForUnitTesting,
        RVDefines.SETTING_CustomClassNameForUnitTestingLoggingConf => RVDefines.SETTING_CustomClassNameForUnitTestingLoggingConf
    };

    global static String generateCustomerSettingsCustomizationClass() {
        RVLog.debug('RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass.01', 'Begin...');

        String ApexClassContent = '';
        String newRVStaticSettingLines = '';
        String newRVSFDCSyncFieldMappingSettingLines = '';
        String newRVSFDCSyncRequiredFieldSettingLines = '';
        String newRVSFDCSyncConditionalRequiredFieldsSettingLines = '';

        // Generate the custom setting data that will inserted into the customization class text
        List<RVStaticSettings__c> rvStaticSettingDeltas = getRVStaticSettingDeltas();
        List<RVSFDCSyncFieldMapping__c> rvSFDCSyncFieldMappingDeltas = getRVSFDCSyncFieldMappingDeltas();

        // Generate the custom setting data that will inserted into the customization class text
        newRVSFDCSyncRequiredFieldSettingLines = formatNewRVSFDCSyncRequiredFieldSettingLines(RVSFDCSyncRequiredFields__c.getAll().values());
        newRVSFDCSyncConditionalRequiredFieldsSettingLines = formatNewRVSFDCSyncConditionalRequiredFields(RVSFDCSyncConditionalRequiredFields__c.getAll().values());
        newRVStaticSettingLines = formatNewRVStaticSettingLines(rvStaticSettingDeltas);
        newRVSFDCSyncFieldMappingSettingLines = formatNewRVSFDCSyncFieldMappingSettingLines(rvSFDCSyncFieldMappingDeltas);

        RVLog.debug('RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass.02_1', 'newRVSFDCSyncRequiredFieldSettingLines: [' + newRVSFDCSyncRequiredFieldSettingLines + ']');
        RVLog.debug('RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass.02_2', 'newRVSFDCSyncConditionalRequiredFieldsSettingLines: [' + newRVSFDCSyncConditionalRequiredFieldsSettingLines + ']');
        RVLog.debug('RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass.02_3', 'newRVStaticSettingLines: [' + newRVStaticSettingLines + ']');
        RVLog.debug('RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass.02_4', 'newRVSFDCSyncFieldMappingSettingLines: [' + newRVSFDCSyncFieldMappingSettingLines + ']');

        // Generate the textual representation of the customization class only if any custom settings are either new
        // or are existing default settings whose values have changed from the default values.
        if (String.isNotEmpty(newRVSFDCSyncRequiredFieldSettingLines) ||
            String.isNotEmpty(newRVSFDCSyncConditionalRequiredFieldsSettingLines) ||
            String.isNotEmpty(newRVStaticSettingLines) ||
            String.isNotEmpty(newRVSFDCSyncFieldMappingSettingLines)) {

            RVLog.debug('RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass.03_1', 'BEFORE...');

            // Formats the entire Apex custom setting customization class textual content
            ApexClassContent = manicureBuffer(
                String.format(RVCustomSettingCustClassTmpl.ClassTemplate, new String[] {
                    newRVSFDCSyncRequiredFieldSettingLines,
                    newRVSFDCSyncConditionalRequiredFieldsSettingLines,
                    newRVSFDCSyncFieldMappingSettingLines,
                    newRVStaticSettingLines
                }));

            RVLog.debug('RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass.03_2', 'ApexClassContent: [' + ApexClassContent + ']');
        }

        // This puts the Apex custom setting customization class textual content into a log file so the class can be
        // copy-and-pasted to an IDE editor and created in the SFDC environment.
        RVLog.debug('RVCustomizeCustomSettings.generateCustomerSettingsCustomizationClass.END', ApexClassContent);

        return ApexClassContent;
    }

    /***
     * Formats and returns a buffer that contains one or more lines of "new" setting lines for setting deltas for any
     * new "Reseller View Conditional Req Fields" settings.
     *
     * For Example:
     *      new RVSFDCSyncConditionalRequiredFields__c(Name = 'RV Account Partner Level 1', Active__c = true, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__PartnerLevel__c', ObjectAFieldValue__c = 'Distributor', ObjectBField__c = 'Account:Industry', ObjectBFieldValue__c = 'Shipping'),
     *      new RVSFDCSyncConditionalRequiredFields__c(Name = 'RV Account Partner Level 2', Active__c = true, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__PartnerLevel__c', ObjectAFieldValue__c = 'Distributor', ObjectBField__c = 'Account:AccountSource', ObjectBFieldValue__c = 'External Referral'),
     */
    private static String formatNewRVSFDCSyncConditionalRequiredFields(List<RVSFDCSyncConditionalRequiredFields__c> rvSFDCSyncRequiredFields) {
        String buffer = '';

        if (!(rvSFDCSyncRequiredFields == null || rvSFDCSyncRequiredFields.isEmpty())) {
            for (RVSFDCSyncConditionalRequiredFields__c deltaSetting : rvSFDCSyncRequiredFields) {

                String newLine = String.format(MASKNewRVSFDCSyncConditionalRequiredFieldsSettingLine, new String[] {
                    deltaSetting.Name,
                    String.valueOf(deltaSetting.Active__c),
                    deltaSetting.ObjectAField__c,
                    deltaSetting.ObjectAFieldValue__c,
                    deltaSetting.ObjectBField__c,
                    deltaSetting.ObjectBFieldValue__c
                });

                buffer += newLine;
            }
        }

        return manicureBuffer(buffer);
    }

    /***
     * Formats and returns a buffer that contains one or more lines of "new" setting lines for setting deltas for any
     * new "Reseller View Required Fields" settings.
     *
     * For Example:
     *      new RVSFDCSyncRequiredFields__c(Name = 'SF Account Rating', Active__c = true, RVSObjectSchemaType__c = 'Account', RVFieldSchemaType__c = 'Rating', DefaultValue__c = 'Warm'),
     *      new RVSFDCSyncRequiredFields__c(Name = 'SF Account Web Site', Active__c = true, RVSObjectSchemaType__c = 'Account', RVFieldSchemaType__c = 'Website', DefaultValue__c = 'www.somewhere.com'),
     */
    private static String formatNewRVSFDCSyncRequiredFieldSettingLines(List<RVSFDCSyncRequiredFields__c> rvSFDCSyncRequiredFields) {
        String buffer = '';

        if (!(rvSFDCSyncRequiredFields == null || rvSFDCSyncRequiredFields.isEmpty())) {
            for (RVSFDCSyncRequiredFields__c deltaSetting : rvSFDCSyncRequiredFields) {

                String newLine = String.format(MASKNewRVSFDCSyncRequiredFieldSettingLine, new String[] {
                    deltaSetting.Name,
                    String.valueOf(deltaSetting.Active__c),
                    deltaSetting.RVSObjectSchemaType__c,
                    deltaSetting.RVFieldSchemaType__c,
                    deltaSetting.DefaultValue__c
                });

                buffer += newLine;
            }
        }

        return manicureBuffer(buffer);
    }

    /***
     * Formats and returns a buffer that contains one or more lines of "new" setting lines for setting deltas for any
     * new or modified "Reseller View Field Synch Mapping" settings.
     *
     * For Example:
     *      new RVSFDCSyncFieldMapping__c(Name = 'Account Billing City', Active__c = false, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__City__c', ObjectBField__c = 'Account:BillingCity'),
     *      new RVSFDCSyncFieldMapping__c(Name = 'Account Billing Country', Active__c = false, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__Country__c', ObjectBField__c = 'Account:BillingCountry')
     */
    private static String formatNewRVSFDCSyncFieldMappingSettingLines(List<RVSFDCSyncFieldMapping__c> rvSFDCSyncFieldMappingDeltas) {
        String buffer = '';

        if (!(rvSFDCSyncFieldMappingDeltas == null || rvSFDCSyncFieldMappingDeltas.isEmpty())) {
            for (RVSFDCSyncFieldMapping__c deltaSetting : rvSFDCSyncFieldMappingDeltas) {

                String newLine = String.format(MASKNewRVSFDCSyncFieldMappingSettingLine, new String[] {
                    deltaSetting.Name,
                    String.valueOf(deltaSetting.Active__c),
                    deltaSetting.ObjectAField__c,
                    deltaSetting.ObjectBField__c
                });

                buffer += newLine;
            }
        }

        return manicureBuffer(buffer);
    }

    /***
     * Formats and returns a buffer that contains one or more lines of "new" setting lines for setting deltas for any
     * new or modified "Reseller View Static Settings" settings.
     *
     * For example:
     *      new RVStaticSettings__c(Name = 'Customization Class for Unit Testing', Value__c = 'RVCustomizeUnitTesting', Description__c = ''),
     *      new RVStaticSettings__c(Name = 'Customization Class for Logging Conf', Value__c = 'RVUnitTestLoggingConf', Description__c = '')
     */
    private static String formatNewRVStaticSettingLines(List<RVStaticSettings__c> rvStaticSettingDeltas) {
        String buffer = '';

        if (!(rvStaticSettingDeltas == null || rvStaticSettingDeltas.isEmpty())) {
            for (RVStaticSettings__c deltaSetting : rvStaticSettingDeltas) {

                if (LookupExcludedRVStaticSettings.get(deltaSetting.Name) == null) { // This is not a setting to exclude
                    String newLine = String.format(MASKNewRVStaticSettingLine, new String[] {
                        deltaSetting.Name,
                        deltaSetting.Value__c,
                        deltaSetting.Description__c
                    });

                    buffer += newLine;
                }
            }
        }

        return manicureBuffer(buffer);
    }

    /***
     * Polishes up the resulting Apex custom setting customization class textual content. Removes unwanted tokens and
     * replaces other tokens with syntactically valid text.
     */
    private static String manicureBuffer(String buffer) {
        if (String.isNotEmpty(buffer)) {
            // Remove the last comma from the list (which is synatically incorrect)
            buffer = buffer.removeEnd(RVDefines.HARD_RETURN).removeEnd(RVDefines.DefFieldDelimiter).
                replaceAll('#', '\'').replaceAll('null', '').replaceAll('~1', '{').replaceAll('~2', '}');
        }
        return buffer;
    }

    /***
     * Retuns a list of RVStaticSettings__c objects whose Name or other field value(s) have either changed from
     * the default value(s) or the setting is a new setting (not in the default settings definitions).
     */
    public static List<RVStaticSettings__c> getRVStaticSettingDeltas() {
        List<RVStaticSettings__c> deltaSettings = new List<RVStaticSettings__c>();

        Map<String, RVStaticSettings__c> lookupDefaultSettingByName = new Map<String, RVStaticSettings__c>();
        for (RVStaticSettings__c defaultSetting : RVCustomSettingLoaderForStatics.ExpectedRVStaticSettings) {
            lookupDefaultSettingByName.put(defaultSetting.Name, defaultSetting);
        }

        for (RVStaticSettings__c liveSetting : RVStaticSettings__c.getAll().values()) {
            RVStaticSettings__c defaultSetting = lookupDefaultSettingByName.get(liveSetting.Name);
            if (defaultSetting != null) {
                // Live setting is a default setting.  Is the live setting dirty?
                if (!liveSetting.Value__c.equalsIgnoreCase(defaultSetting.Value__c)) {
                    // This is a live setting has a field delta
                    deltaSettings.add(liveSetting);
                }
            } else {    // This is a new setting
                // This is a new setting
                deltaSettings.add(liveSetting);
            }
        }

        return deltaSettings;
    }

    /***
     * Retuns a list of RVSFDCSyncFieldMapping__c objects whose Name or other field value(s) have either changed
     * from the default value(s) or the setting is a new setting (not in the default settings definitions).
     */
    public static List<RVSFDCSyncFieldMapping__c> getRVSFDCSyncFieldMappingDeltas() {
        List<RVSFDCSyncFieldMapping__c> deltaSettings = new List<RVSFDCSyncFieldMapping__c>();

        for (RVSFDCSyncFieldMapping__c liveSetting : RVSFDCSyncFieldMapping__c.getAll().values()) {
            RVCustomSettingLoaderForFldMappings.FieldMapping fieldMapping =
                RVCustomSettingLoaderForFldMappings.DefaultMappings.LookupMappingByName.get(liveSetting.Name);

            if (fieldMapping != null) {
                // Found an existing default custom setting by name.  Do we have a delta?
                if (!livesetting.Name.equalsIgnoreCase(fieldMapping.Name) ||
                    !(liveSetting.Active__c == fieldMapping.isActive) ||
                    !liveSetting.ObjectAField__c.equalsIgnoreCase(fieldMapping.MappingA) ||
                    !liveSetting.ObjectBField__c.equalsIgnoreCase(fieldMapping.MappingB)) {

                    // This is a default setting that has a field change
                    deltaSettings.add(liveSetting);
                }
            } else {    // This is a new setting
                // This is a new setting
                deltaSettings.add(liveSetting);
            }
        }

        return deltaSettings;
    }
}
/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class defines object field mapping definitions for the default object field mappings that are expected to be
 * present in the, "Reseller View Dynamic Settings" custom setting.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVCustomSettingLoaderForDynamic implements RVCustomSettingLoaderInf {

    // ===== Public Accessor BEGIN ====================================================================================

    /***
     * Ensure that the custom setting has the minimum required entries and default values.
     */
    public void ensureMinimalSettings() {
    }

    /***
     * Ensure that the custom setting has any customized entry values the customer's environment requires.
     */
    public void applyCustomerSpecificSettings() {
    }

    // ===== Public Accessor END ======================================================================================
}
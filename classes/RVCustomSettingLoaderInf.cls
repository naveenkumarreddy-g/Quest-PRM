/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This interface devines methods that handle common functionality for loading cusotm settings and ensuring the
 * correct values for already loaded settings. More specific functionality for these purposes may be defined by
 * creating classes that implement this interface.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public interface RVCustomSettingLoaderInf {
    /***
     * Ensure that the custom setting has the minimum required entries and default values.
     */
    void ensureMinimalSettings();

    /***
     * Ensure that the custom setting has any customized entry values the customer's environment requires.
     */
    void applyCustomerSpecificSettings();
}
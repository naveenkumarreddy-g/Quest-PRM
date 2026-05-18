/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class is used for the customization of unit testing of Impartner products.  Customization is achieved by
 *  capturing and processing events from Impartner product unit tests.  This allows Impartner products to run in any
 *  SFDC environment without the modification of any unit test source code.
 *
 *  IMPORTANT NOTE:
 *  This class is used in unit testing during development.  Please do not remove this class from the code repository.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSFLinkCustomizationDummy implements RVSFLinkCustomizationInf {

    public static final String TstString_1 = 'Set in onEventBeforeObjectLinkEnforcement()...';
    public static final String TstString_2 = 'Set in onEventBeforeCreateSFObject()...';
    public static final String TstString_3 = 'Set in onEventAfterCreateSFObject()...';
    public static final String TstString_4 = 'Set in onEventAfterObjectLinkEnforcement()...';

    // Called before the Reseller View to SFDC object link-enforcement proceedure is started.
    // Return true if anything in the rvObjects collection has changed; otherwise, return false.
    public Boolean onEventBeforeObjectLinkEnforcement(RVUserData userData, List<sObject> rvObjects) {
        if (((CustomizationClass)userData.Data) == null) {
            System.assertNotEquals(null, userData);
            userData.Data = (Object) new CustomizationClass();
        }
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass)userData.Data).Message = TstString_1;
        return ((CustomizationClass)userData.Data).Sentinel;
    }

    // Called before a standard SFDC object is created
    public void onEventBeforeCreateSFObject(RVUserData userData, sObject rvObject, sObject sfObject){
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass)userData.Data).Message = TstString_2;
    }

    // Called after a standard SFDC object is created
    public void onEventAfterCreateSFObject(RVUserData userData, sObject rvObject, sObject sfObject) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass)userData.Data).Message = TstString_3;
    }

    // Called after the Reseller View to SFDC object link-enforcement proceedure is finished
    public void onEventAfterObjectLinkEnforcement(RVUserData userData, List<sObject> rvObjects, List<sObject> sfObjects) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass)userData.Data).Message = TstString_4;
    }

    //
    // Sample Internal Helper Class
    //

    public class CustomizationClass {
        public String Message { get; set; }
        public Boolean Sentinel { get; set; }

        public CustomizationClass() {
            this.Sentinel = false;
        }
    }
}
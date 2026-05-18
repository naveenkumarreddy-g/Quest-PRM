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
public with sharing class RVSFSyncCustomizationDummy implements RVSFSyncCustomizationInf {
    public static final String TstString_1 = 'Set in onEventBeforeRVSFFieldSync()...';
    public static final String TstString_2 = 'Set in onEventAfterRVSFFieldSync()...';

    public static final String TstStringWhoHasTheBall = 'Who has the ball?';

    // Called before a Reseller View to standard SFDC object field synchronization
    public void onEventBeforeRVSFFieldSync(RVUserData userData, sObject srcObject, sObject dstObject) {
        if (((CustomizationClass)userData.Data) == null) {
            System.assertNotEquals(null, userData);
            userData.Data = (Object) new CustomizationClass();
        }
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass)userData.Data).Message = TstString_1;

        // Test: transfer a field from the srcObject to the dstObject (remove from srcObject)
        if (!(srcObject == null || dstObject == null)) {
            if (srcObject.getSObjectType() == rvpe__RVAccount__c.getSObjectType() &&
                dstObject.getSObjectType() == Account.getSObjectType()) {

                rvpe__RVAccount__c rvAccount = (rvpe__RVAccount__c)srcObject;
                Account sfAccount = (Account)dstObject;

                sfAccount.BillingStreet = rvAccount.rvpe__Address1__c;
                rvAccount.rvpe__Address1__c = null;
            }
        }
    }

    // Called after a Reseller View to standard SFDC object field synchronization
    public void onEventAfterRVSFFieldSync(RVUserData userData, sObject srcObject, sObject dstObject) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass)userData.Data).Message = TstString_2;

        // Test: transfer a field from the dstObject to the srcObject (remove from dstObject)
        if (!(srcObject == null || dstObject == null)) {
            if (srcObject.getSObjectType() == rvpe__RVAccount__c.getSObjectType() &&
                dstObject.getSObjectType() == Account.getSObjectType()) {

                rvpe__RVAccount__c rvAccount = (rvpe__RVAccount__c)srcObject;
                Account sfAccount = (Account)dstObject;

                rvAccount.rvpe__Address2__c = sfAccount.BillingStreet;
                sfAccount.BillingStreet = null;
            }
        }
    }

    //
    // Sample Internal Helper Class
    //

    public class CustomizationClass {
        public String Message { get; set; }
    }
}
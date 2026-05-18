/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This interface defines event methods that are called during various stages of the forward/reverse synchronization
 *  to allow the fine customization of the SFDC environment before, during and after events occur.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global interface RVSFSyncCustomizationInf {
    //
    // Events from the process of synchronizing field values between RV and SF objects
    //

    // Called before a Reseller View to standard SFDC object field synchronization
    void onEventBeforeRVSFFieldSync(RVUserData userData, sObject srcObject, sObject dstObject);

    // Called after a Reseller View to standard SFDC object field synchronization
    void onEventAfterRVSFFieldSync(RVUserData userData, sObject srcObject, sObject dstObject);
}
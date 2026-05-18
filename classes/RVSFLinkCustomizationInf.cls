/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This interface defines event methods that are called during various stages of the RV-to-SF object link integrity
 *  enforcement to allow the fine customization of the SFDC environment before, during and after events occur.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
    global interface RVSFLinkCustomizationInf {
    //
    // Events from the process of enforcing linkage between RV and SF objects
    //

    // Called before the Reseller View to SFDC object link-enforcement proceedure is started.
    // Return true if anything in the rvObjects collection has changed; otherwise, return false.
    Boolean onEventBeforeObjectLinkEnforcement(RVUserData userData, List<sObject> rvObjects);

    // Called before a standard SFDC object is created
    void onEventBeforeCreateSFObject(RVUserData userData, sObject rvObject, sObject sfObject);

    // Called after a standard SFDC object is created
    void onEventAfterCreateSFObject(RVUserData userData, sObject rvObject, sObject sfObject);

    // Called after the Reseller View to SFDC object link-enforcement proceedure is finished
    void onEventAfterObjectLinkEnforcement(RVUserData userData, List<sObject> rvObjects, List<sObject> sfObjects);
}
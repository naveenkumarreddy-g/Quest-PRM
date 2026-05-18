/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class handles the instantiation of an RV Customization Class, if it exists in the SFDC environment
 *  and implements the RVSFLinkCustomizationInf interface.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSFLinkCustomization extends RVCustomizationClassLoader {

    private static final String ClassName = RVSFLinkAndSyncCustomSettingUtil.getCustomClassNameForRVSFLink();
    private static final RVSFLinkCustomization ClassLoader = new RVSFLinkCustomization(ClassName);
    private static final RVSFLinkCustomizationInf ClassInstance = (RVSFLinkCustomizationInf)ClassLoader.getInstance();

    // This needs to be visible for some cases in which the outside world has use for it.
    public static final RVUserData UserData = ClassLoader.UserData;

    // Constructor registers the Apex custom class name.
    public RVSFLinkCustomization(String classNameToRegister) {
        super(classNameToRegister);
    }

    // Perform verification that the Apex custom class imlements the expected interface.
    override public Boolean onEventVerifyClassInterfaceImplementation (Type classType) {
        RVLog.debug('RVSFLinkCustomization.onEventVerifyClassInterfaceImplementation', 'Implements Interface?: ['+((RVSFLinkCustomizationInf)classType.newInstance() != null)+']');
        return ((RVSFLinkCustomizationInf)classType.newInstance() != null);
    }

    //
    // Event processing entry points
    //

    // Called before the Reseller View to SFDC object link-enforcement proceedure is started.
    // Return true if anything in the rvObjects collection has changed; otherwise, return false.
    public static Boolean onEventBeforeObjectLinkEnforcement (List<sObject> rvObjects) {
        Boolean isDirty = false;
        RVLog.debug('RVSFLinkCustomization.onEventBeforeObjectLinkEnforcement.01', 'ClassInstance: ['+ClassInstance+']');
        RVLog.debug('RVSFLinkCustomization.onEventBeforeObjectLinkEnforcement.02', 'rvObjects: ['+rvObjects+']');
        if (ClassInstance != null) {
            isDirty = ClassInstance.onEventBeforeObjectLinkEnforcement(UserData, rvObjects);
        }
        RVLog.debug('RVSFLinkCustomization.onEventBeforeObjectLinkEnforcement.03', 'isDirty: ['+isDirty+']');
        return isDirty;
    }

    // Called before a standard SFDC object is created
    public static void onEventBeforeCreateSFObject (sObject rvObject, sObject sfObject) {
        RVLog.debug('RVSFLinkCustomization.onEventBeforeCreateSFObject.01', 'ClassInstance: ['+ClassInstance+']');
        RVLog.debug('RVSFLinkCustomization.onEventBeforeCreateSFObject.02', 'rvObject: ['+rvObject+'] sfObject: ['+sfObject+']');
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeCreateSFObject(UserData, rvObject, sfObject);
        }
    }

    // Called after a standard SFDC object is created
    public static void onEventAfterCreateSFObject (sObject rvObject, sObject sfObject) {
        RVLog.debug('RVSFLinkCustomization.onEventAfterCreateSFObject.01', 'ClassInstance: ['+ClassInstance+']');
        RVLog.debug('RVSFLinkCustomization.onEventAfterCreateSFObject.02', 'rvObject: ['+rvObject+'] sfObject: ['+sfObject+']');
        if (ClassInstance != null) {
            ClassInstance.onEventAfterCreateSFObject(UserData, rvObject, sfObject);
        }
    }

    // Called after the Reseller View to SFDC object link-enforcement proceedure is finished
    public static void onEventAfterObjectLinkEnforcement (List<sObject> rvObjects, List<sObject> sfObjects) {
        RVLog.debug('RVSFLinkCustomization.onEventAfterObjectLinkEnforcement.01', 'ClassInstance: ['+ClassInstance+']');
        RVLog.debug('RVSFLinkCustomization.onEventAfterObjectLinkEnforcement.02', 'rvObjects: ['+rvObjects+'] sfObject: ['+sfObjects+']');
        if (ClassInstance != null) {
            ClassInstance.onEventAfterObjectLinkEnforcement(UserData, rvObjects, sfObjects);
        }
    }
}
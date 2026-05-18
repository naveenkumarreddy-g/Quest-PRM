/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class handles the instantiation of an RV Customization Class, if it exists in the SFDC environment
 *  and implements the RVSFSyncCustomizationInf interface.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSFSyncCustomization extends RVCustomizationClassLoader {

    private static final String ClassName = RVSFLinkAndSyncCustomSettingUtil.getCustomClassNameForRVSFSync();
    private static final RVSFSyncCustomization ClassLoader = new RVSFSyncCustomization(ClassName);
    private static final RVSFSyncCustomizationInf ClassInstance = (RVSFSyncCustomizationInf)ClassLoader.getInstance();

    // This needs to be visible for some cases in which the outside world has use for it.
    public static final RVUserData UserData = ClassLoader.UserData;

    // Constructor registers the Apex custom class name.
    public RVSFSyncCustomization(String classNameToRegister) {
        super(classNameToRegister);
    }

    // Perform verification that the Apex custom class imlements the expected interface.
    override public Boolean onEventVerifyClassInterfaceImplementation (Type classType) {
        return ((RVSFSyncCustomizationInf)classType.newInstance() != null);
    }

    //
    // Event processing entry points
    //

    // Called before a Reseller View to standard SFDC object field synchronization
    public static void onEventBeforeRVSFFieldSync (sObject srcObject, sObject dstObject) {
        RVLog.debug('RVSFSyncCustomization.onEventBeforeRVSFFieldSync.01', 'ClassInstance: ['+ClassInstance+']');
        RVLog.debug('RVSFSyncCustomization.onEventBeforeRVSFFieldSync.02', 'srcObject: ['+srcObject+'] dstObject: ['+dstObject+']');
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeRVSFFieldSync(UserData, srcObject, dstObject);
        }
    }

    // Called after a Reseller View to standard SFDC object field synchronization
    public static void onEventAfterRVSFFieldSync (sObject srcObject, sObject dstObject) {
        RVLog.debug('RVSFSyncCustomization.onEventAfterRVSFFieldSync.01', 'ClassInstance: ['+ClassInstance+']');
        RVLog.debug('RVSFSyncCustomization.onEventAfterRVSFFieldSync.02', 'srcObject: ['+srcObject+'] dstObject: ['+dstObject+']');
        if (ClassInstance != null) {
            ClassInstance.onEventAfterRVSFFieldSync(UserData, srcObject, dstObject);
        }
    }
}
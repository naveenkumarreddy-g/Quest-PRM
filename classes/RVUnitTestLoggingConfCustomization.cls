/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class handles the instantiation of an RV Unit Test Logging Configuration Customization Class, if it exists in
 *  the SFDC environment and implements the RVUnitTestLoggingConfInf interface.
 *
 *  NOTE: This class needs to use the standard System.debug() method instead of the System.debug(LoggingLevel.DEBUG, ) method because, if
 *  the class has a problem then we will not have access to the System.debug(LoggingLevel.DEBUG, ) because this class initializes the use
 *  of that method. So for here we need to us System.debug() instead.
 *
 * WARNING. We have to use System.debug() here instead of System.debug(LoggingLevel.DEBUG, ).
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVUnitTestLoggingConfCustomization extends RVCustomizationClassLoader {

    // private static final String ClassName = RVDefines.CLASSNAME_RVUnitTestCustomizationClassDebugConfName;
    private static final String ClassName = RVCustomSettingUtil.getCustomClassNameForUnitTestingLoggingConf();
    private static final RVUnitTestLoggingConfCustomization ClassLoader = new RVUnitTestLoggingConfCustomization(ClassName);
    private static final RVUnitTestLoggingConfInf ClassInstance = (RVUnitTestLoggingConfInf)ClassLoader.getInstance();

    // This needs to be visible for some cases in which the outside world has use for it.
    public static final RVUserData UserData = ClassLoader.UserData;

    // Constructor registers the Apex custom class name.
    public RVUnitTestLoggingConfCustomization(String classNameToRegister) {
        super(classNameToRegister);
        //System.debug(LoggingLevel.DEBUG, 'RVUnitTestLoggingConfCustomization.constructor.01 classNameToRegister: ['+classNameToRegister+']');
        //System.debug(LoggingLevel.DEBUG, 'RVUnitTestLoggingConfCustomization.constructor.02 RVCustomSettingUtil.getCustomClassNameForUnitTestingLoggingConf(): ['+RVCustomSettingUtil.getCustomClassNameForUnitTestingLoggingConf()+']');
    }

    // Perform verification that the Apex custom class imlements the expected interface.
    override public Boolean onEventVerifyClassInterfaceImplementation (Type classType) {
        //System.debug(LoggingLevel.DEBUG, 'RVUnitTestLoggingConfCustomization.onEventVerifyClassInterfaceImplementation Implements Interface?: ['+((RVUnitTestLoggingConfInf)classType.newInstance() != null)+']');
        return ((RVUnitTestLoggingConfInf)classType.newInstance() != null);
    }

    //
    // Event processing entry points
    //

    // Called before any unit test activity to load the configuration for debug logging.
    public static void onEventGetLoggingConf(RVLoggingConf loggingConf) {
        //System.debug(LoggingLevel.DEBUG, 'RVUnitTestLoggingConfCustomization.onEventGetLoggingConf.01 ClassInstance: ['+ClassInstance+']');
        //System.debug(LoggingLevel.DEBUG, 'RVUnitTestLoggingConfCustomization.onEventGetLoggingConf.02 userData: ['+userData+'] loggingConf: ['+loggingConf+']');
        if (ClassInstance != null) {
            ClassInstance.onEventGetLoggingConf(UserData, loggingConf);
            //System.debug(LoggingLevel.DEBUG, 'RVUnitTestLoggingConfCustomization.onEventGetLoggingConf.03 userData: ['+userData+'] loggingConf: ['+loggingConf+']');
        }
    }
}
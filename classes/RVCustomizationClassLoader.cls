/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class handles the instantiation of an RV Customization Class, if it exists in the SFDC environment
 *  and implements the interface that the custom class is expected to implement.  Classes that support the
 *  loading of customization classes should sub-class off of this class and then perform the cast to the
 *  interface that the customization class implements in the onEventVerifyClassInterfaceImplementation event.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public abstract with sharing class RVCustomizationClassLoader {

    // Only classes subclassed from this base class know which interface the Apex customization class is expected to
    // implment. This event method asks the subclass to perform the verification that the customization class does
    // indeed implement the correct interface.
    public abstract Boolean onEventVerifyClassInterfaceImplementation (Type classType);

    // User data for customization events
    public RVUserData UserData = new RVUserData();

    // The mapping of Apex customization class details (class name, class type, class instance, etc.)
    // The Lookup key is the class name.
    private static Map<String, ClassDetails> ClassDetailsLookup = new Map<String, ClassDetails>();

    // The name of the Apex custmization class to attempt to instantiate.
    private String ClassName { get; set; }

    // Indicates whether the Apex customizatio class is available to be instantiated. We will assume that the class is
    // available on the first call to getInstance() until proven otherwise.
    private Boolean ClassIsAvailable = true;

    // Constructor will register the name of the customization class to instantiate.
    public RVCustomizationClassLoader(String className) {
        this.ClassName = className;
        RVLog.debug('RVCustomizationClassLoader.constructor', 'className: [' + className + '] this.ClassName: [' + this.ClassName + ']');
    }

    // Returns and Object instance of the Apex customization class if the class is present in the environment and
    // implements the expected class interface (to be verify by the sub class that inherits this abstract class).
    public Object getInstance() {
        Object classInstance = null;
        RVLog.debug('RVCustomizationClassLoader.getInstance.01', 'ClassIsAvailable: [' + ClassIsAvailable + '] Class Name: [' + this.ClassName + ']');

        // The ClassIsAvailable flag defaults to true so the first call to the getInstance() method will allow an
        // attempt to determine whether the Apex customization class has been instantiated or needs to be. The
        // ClassIsAvailable flag will remain true if the following conditions are met:
        //
        // 1. The class is present in the SFDC environment.
        // 2. The class implements the expected interface.
        // 3. The class has been successfully instantiated.
        //
        // The ClassIsAvailable flag will be set to false, disallowing any subsequent calls to the getInstance() method
        // to attempt an instantiation, when the following conditions are met:
        //
        // 1. The class is not present in the SFDC environment.
        // 2. The class is present in the environment but does not implement the expected interface.
        // 3. The class, for any reason, could not be successfully instantiated.

        if (ClassIsAvailable) {
            // Apex Customization class has not yet been instantiated. Try to instantiate it; however, if the class
            // cannot be instantiated, either because it is not present in the environment or is present but does
            // not implement the expected interface, the ClassIsAvailable flag will be set to false.

            // Lookup ClassDetails entry by className in the ClassDetailsLookup Map.
            ClassDetails clazzDetails = ClassDetailsLookup.get(className);
            RVLog.debug('RVCustomizationClassLoader.getInstance.02', 'clazzDetails: [' + clazzDetails + ']');

            if (clazzDetails == null) { // First time instantiation attempt
                // Apex Customization class has not yet been instantiated. Try to instantiate it; however, if the class
                // cannot be instantiated, either because it is not present in the environment or is present but does
                // not implement the expected interface, the ClassIsAvailable flag will be set to false.
                RVLog.debug('RVCustomizationClassLoader.getInstance.03', 'ClassName: [' + ClassName + ']');

                // The initInstance() method creates the class instance and adds a class details entry to the ClassDetailsLookup
                // lookup table. The presence of this entry in the ClassDetailsLookup lookup indicates to subsequent calls to
                // the getInstance() the the Apex customization class has been successfully instantiated previously.
                initInstance(ClassName);

                // Look up class details by class name.
                clazzDetails = ClassDetailsLookup.get(ClassName);
                RVLog.debug('RVCustomizationClassLoader.getInstance.04', 'clazzDetails: [' + clazzDetails + ']');

                if (clazzDetails != null) { // Was class successfully instantiated?
                    if (clazzDetails.ClassInstance != null) {
                        // The Apex customization class has been successfully instantiated.
                        // Save off the return value of the class instance.
                        classInstance = clazzDetails.ClassInstance;

                        RVLog.debug('RVCustomizationClassLoader.getInstance.03_1', 'clazzDetails: [' + clazzDetails + ']');
                        RVLog.debug('RVCustomizationClassLoader.getInstance.03_2', 'classInstance: [' + classInstance + ']');
                    }
                }

            } else {
                // Apex Customization class has been previously instantiated.
                classInstance = clazzDetails.ClassInstance;
                RVLog.debug('RVCustomizationClassLoader.getInstance.04', 'classInstance: [' + classInstance + ']');
            }
        }

        RVLog.debug('RVCustomizationClassLoader.getInstance.END', 'classInstance: [' + classInstance + ']');
        return classInstance;
    }

    public void initInstance(String className) {
        RVLog.debug('RVCustomizationClassLoader.initInstance.01', 'className: [' + className + ']');

        try {
            // Used as an entry in the ClassDetailsLookup lookup if the Apex customization class is successfully instantiated.
            ClassDetails clazzDetails = new ClassDetails();

            if (String.isNotEmpty(className)) {
                // Save class Name in class details
                clazzDetails.Name = ClassName;

                // Save class Type in class details
                clazzDetails.ClassType = Type.forName(ClassName);

                RVLog.debug('RVCustomizationClassLoader.initInstance.02_1', 'clazzDetails: [' + clazzDetails + ']');

                // Can this class be cast to the interface it is expected to implement? Only the subclass knows which
                // interface the Apex customization class is expected to implment. Ask the subclass to do the casting.
                Boolean implementsInf = onEventVerifyClassInterfaceImplementation(clazzDetails.ClassType);

                RVLog.debug('RVCustomizationClassLoader.initInstance.02_2', 'ClassType: [' + clazzDetails.ClassType + '] implementsInf: [' + implementsInf + ']');

                if (implementsInf) {
                    RVLog.debug('RVCustomizationClassLoader.initInstance.03_1', 'className: [' + clazzDetails.ClassType + ']');
                    try {
                        RVLog.debug('RVCustomizationClassLoader.initInstance.03_2', 'Implements Interface: [' + clazzDetails + ']');

                        // This instantiates the class and saves the class instance
                        clazzDetails.ClassInstance = clazzDetails.ClassType.newInstance();

                        // This mapping is made only if the customiation class has been successfully instantiated. The
                        // presence of the entry in the ClassDetailsLookup lookup will indicate to successive calls to
                        // the getInstance() method that the class has already been instantiated and to forgo any further
                        // attempto to instantiate it again.
                        ClassDetailsLookup.put(clazzDetails.Name, clazzDetails);

                        RVLog.debug('RVCustomizationClassLoader.initInstance.03_3', 'clazzDetails: [' + clazzDetails + ']');
                        RVLog.debug('RVCustomizationClassLoader.initInstance.03_4', 'ClassDetailsLookup: [' + ClassDetailsLookup + ']');
                    } catch (Exception ex) {
                        RVLog.debug('RVCustomizationClassLoader.initInstance.04', 'ClassIsAvailable: [' + ClassIsAvailable + ']');
                    }

                    RVLog.debug('RVCustomizationClassLoader.initInstance.05', 'ClassInstance: [' + clazzDetails.ClassInstance + ']');
                    RVLog.debug('RVCustomizationClassLoader.initInstance.06', 'ClassInstance: [' + clazzDetails.ClassInstance + ']');
                }
            }
        } catch (Exception e) {
            // This exception means that any of the following conditions could be true:
            //
            // 1. The class is not present in the SFDC environment.
            // 2. The class is present in the environment but does not implement the expected interface.
            // 3. The class, for any reason, could not be successfully instantiated.
            //
            // Setting the ClassIsAvailable flag here to false will instruct subsequent calls to getInstance() to forgo
            // any further attempts to instantiate the Apex customization class.
            ClassIsAvailable = false;
            RVLog.debug('RVCustomizationClassLoader.initInstance.END', 'Set ClassIsAvailable: [' + ClassIsAvailable + ']');
        }
    }

    //
    // Internal class with Apex customization class instance details
    //

    private class ClassDetails {
        public String Name { get; set; }
        public Type ClassType { get; set; }
        public Object ClassInstance { get; set; }

        public ClassDetails() {
        }
    }
}
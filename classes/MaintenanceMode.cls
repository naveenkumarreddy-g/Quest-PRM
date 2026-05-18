public class MaintenanceMode {
    public static final Boolean SYS = (Maintenance_Mode__c.getOrgDefaults()).System__c;
    public static final Boolean CPQ = (Maintenance_Mode__c.getOrgDefaults()).CPQ__c;
    public static final String PROFILES = (Maintenance_Mode__c.getOrgDefaults()).Profiles__c;
    public static Boolean BYPASS = false;
    public static Boolean TEST_BYPASS = true;

    public static Boolean checkCPQ() {

       if (Test.isRunningTest() && MaintenanceMode.TEST_BYPASS == true)
        return false;     

        List<String> profiles = new List<String>();
        if (MaintenanceMode.PROFILES != null && MaintenanceMode.PROFILES != '') {
            String profile = MaintenanceMode.PROFILES.replace(' ', '');
            profiles = profile.split(',');
        }
        if (MaintenanceMode.BYPASS == false && (!profiles.contains(UserInfo.getProfileId()) && (MaintenanceMode.CPQ == true || SBQQ.TriggerControl.isEnabled() == false))) {
            if (Trigger.IsExecuting) Trigger.New[0].addError('The system is currently in maintenance mode and record modification has been temporarily blocked');
            return true;
        }

        return false;
    }

}
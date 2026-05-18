@isTest
public class MaintenanceMode_Test {
	
    @testSetup
    static void setup() {
        Maintenance_Mode__c mm = new Maintenance_Mode__c(CPQ__c = true, Profiles__c = '', System__c = true);
        insert mm;
    }

    @isTest
    static void testMaintenanceMode() {

        MaintenanceMode.TEST_BYPASS = false;

        System.assertEquals(true, MaintenanceMode.checkCPQ());
    }

}
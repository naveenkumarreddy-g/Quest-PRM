@isTest
public class TestProductLineItemTrigger {

    @isTest
    static void testTriggerWithoutD40Value() {
        // Fetch record type from the org
        RecordType recordType = [SELECT Id FROM RecordType WHERE Name = 'Dell Referral Record Type' AND SobjectType = 'Deal_Reg_Line_Items__c' LIMIT 1];

		// Create a new instance of the custom setting for the "Trigger Switch" object
        Trigger_Switch__c triggerSwitchSetting = new Trigger_Switch__c();
        
        // Set the Name and the Trigger_Function__c field
        triggerSwitchSetting.Name = 'Prod_Line_Item_PI_Assignment';
        triggerSwitchSetting.Trigger_Function__c = true; // Set the checkbox to True

        // Insert the custom setting record
        insert triggerSwitchSetting;

        // Create a Deal_Reg_Line_Items__c record
        Deal_Reg_Line_Items__c DelLine = new Deal_Reg_Line_Items__c();
        DelLine.RecordTypeId = recordType.Id;
        DelLine.D40_Value__c = 'test D40 Value';
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
        insert pg;
		
        Product_Interest__c PI = TestGenerateData.createProductInterest('Test Product Interest');
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        d.Name = 'test D40 Value';
        d.Def_Product_Interest__c = PI.Id;
        insert d;

        Test.startTest();
        insert DelLine;
        Test.stopTest();

        // Fetch the inserted record
        List<Deal_Reg_Line_Items__c> fetchedRecord = [
            SELECT Id, Product_Group__c, Product_Interest__c, Product_Name__c
            FROM Deal_Reg_Line_Items__c
            WHERE Id = :DelLine.Id
            LIMIT 1
        ];
        system.debug('PG:'+DelLine.Product_Group__c+'PI :'+PI.Id+'PN:'+DelLine.Product_Name__c);
        system.debug('PG:'+fetchedRecord[0].Product_Group__c+'PI :'+fetchedRecord[0].Product_Interest__c+'PN:'+fetchedRecord[0].Product_Name__c);
        // Assert that no fields were updated as D40_Value__c was not set
        System.assertEquals(1, fetchedRecord.size(), 'Record is size Macthed');
        System.assertEquals(DelLine.Id, fetchedRecord[0].Id, 'Record Id Macthed');
        System.assertEquals(DelLine.Product_Group__c, fetchedRecord[0].Product_Group__c, 'Product_Group__c is Matched');
        System.assertEquals(PI.Id, fetchedRecord[0].Product_Interest__c, 'Product_Interest__c is Matched');
        System.assertEquals(DelLine.Product_Name__c, fetchedRecord[0].Product_Name__c, 'Product_Name__c is Matched');		
        /*System.assertEquals(null, fetchedRecord[0].Product_Group__c, 'Product_Group__c should remain null for records without D40_Value__c.');
        System.assertEquals(null, fetchedRecord[0].Product_Interest__c, 'Product_Interest__c should remain null for records without D40_Value__c.');
        System.assertEquals(null, fetchedRecord[0].Product_Name__c, 'Product_Name__c should remain null for records without D40_Value__c.');
		*/
    }
}
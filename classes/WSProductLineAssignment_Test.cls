/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 01-15-2025
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/
@IsTest
public class WSProductLineAssignment_Test{

	static testMethod void myUnitTestOne() {
		Trigger_Switch__c leadTriggerSetting = new Trigger_Switch__c(
            Name = 'LeadTrigger',
            Trigger_Function__c = true // Set the custom setting to true for the test
        );
        insert leadTriggerSetting;
  		Lead l = TestGenerateData.createLead('testLastName', 'New', 'email@email.net'); //  Lead
      List<Country__c> testCountryList = TestGenerateData.createCountries();
			List<State__c> testStateList = TestGenerateData.createStates(testCountryList[0]);
     	RecordType rTypeLead=[Select id, Name from RecordType Where Name='Deal Registration Lead Record Type'];
        l.RecordTypeId = rTypeLead.Id;
        l.state__c = testStateList[0].id; //[select id from state__c where name = 'California'].id;
        l.country__c = testCountryList[0].id; //[select id from country__c where name = 'United States'].id;
        l.Phone = '444-444-4444';
        l.Expected_Close_Date__c=System.today();
        l.Zip_Postal_Code__c = '99999';
        
      /*  for(integer i=1;i<=10;i++){
            l.put('Product' + i + '__c','a0u30000000z0L8AAI');
            l.put('Amount' + i + '__c',1);
        } */

        insert l;
        Deal_Reg_Line_Items__c li = new Deal_Reg_Line_Items__c();
    	li.Lead_Product_group__c = l.id;
        li.Run_Assignment__c = true;
        li.Sales_Owner__c = null;
    	insert li;
        WSProductLineAssignment.AssignLineItems(l.id);

	} // end of test method
}
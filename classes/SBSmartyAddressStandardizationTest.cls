@isTest
public class SBSmartyAddressStandardizationTest {
    @testSetup
    public static void setup(){
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
			new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
			new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
			new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
			new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
			new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
				new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
				new Trigger_Switch__c(Name='Subscription', Trigger_Function__c=false)
		};
		insert triggerSwitch;
        Country__c ctry = new Country__c(
        	name = 'India',
            ISO3__c = 'IND',
            ISO2__c = 'IN',
            Active__c = true
        );
        insert ctry;
        State__c state = new State__c(
        	name = 'Telangana',
            VAL__c = 'TS',
            Country__c = ctry.Id
        );
        insert state;
        Country__c ctry2 = new Country__c(
        	name = 'Unites States',
            ISO3__c = 'USA',
            ISO2__c = 'US',
            Active__c = true
        );
        insert ctry2;
        State__c state2 = new State__c(
        	name = 'Georgia',
            VAL__c = 'GA',
            Country__c = ctry2.Id
        );
        insert state2;
        List<Lead> leadListToInsert = new List<Lead>();
        Lead objLead = TestGenerateData.createLead('objLead', 'new', 
                                                   'QUEST_LeadTriggerTest@test.com.invalid');
        objLead.Zip_Postal_Code__c = '506005';
        objLead.State = 'Telangana';
        objLead.Country = 'India';
        objLead.Street__c = '33 Hitech city';
        objLead.City__c = 'Hyderabad';
        leadListToInsert.add(objLead);
        
        Lead objLead2 = TestGenerateData.createLead('objLead2', 'new2', 
                                                   'QUEST_LeadTriggerTest@test.com.invalid2');
        objLead2.Zip_Postal_Code__c = '30338';
        objLead2.PostalCode	= '30338';
        objLead2.State = 'Georgia';
        objLead2.Country = 'United States';
        objLead2.Street__c = '100 Ashford Gables';
        objLead2.Street = '100 Ashford Gables';
        objLead2.City__c = 'Dunwoody';
        objLead2.City = 'Dunwoody';
        leadListToInsert.add(objLead2);
        
        Insert leadListToInsert;
    }
	@isTest
    public static void testUSAddress(){
        List<Lead> leads = [SELECT Id FROM Lead];
        SBSmartyAddressStandardization.SBSmartyAddressModel addModel = null;
        if(leads.size() > 0){
            addModel = SBSmartyAddressStandardization.getLeadAddressDetails(leads.get(0).Id);
            //addModel = SBSmartyAddressStandardization.verifyAddressForLead(addModel.street, '', addModel.city, addModel.state, addModel.zipcode, addModel.country);
            SBSmartyAddressStandardization.verifyAddressForLead('100 Ashford Gables', '', 'Dunwoody', 'Georgia', '30338', 'United States');
        }
        if(leads.size() > 1){
            addModel = SBSmartyAddressStandardization.getLeadAddressDetails(leads.get(1).Id);
            addModel = SBSmartyAddressStandardization.verifyAddressForLead(addModel.street, addModel.street2, addModel.city, addModel.state, addModel.zipcode, addModel.country);
        }
        SBSmartyAddressStandardization.saveAddressForLead(leads.get(0).Id, '1000 AshfordGables Dr', '', 'Dunwoody', 'GA', '30338', 'US', 'Validated');
        SBSmartyAddressStandardization.saveLeadWithValidationStatus(leads.get(0).Id, 'Validated');
        SBSmartyAddressStandardization.getCountry('India');
        SBSmartyAddressStandardization.getCountry('IN');
        SBSmartyAddressStandardization.getCountry('IND');
        SBSmartyAddressStandardization.getCountry('Telangana');
        SBSmartyAddressStandardization.getCountry('TS');
        System.assert(addModel != null, 'Model returned');
    }
}
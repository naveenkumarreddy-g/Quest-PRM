@isTest
public class FlowQueryWithINClauseActionClass_Test {

    @TestSetup
    static void createData(){
        Country__c country = new Country__c(Name='Test' , Global_Geographic_Region__c ='APJ',Active__c=True);
        insert country;
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        Account acctId= new Account(Name = 'TestAccnt', City__c = 'Aliso Viejo',Country__c=country.id, Phone = '235-345-4564',Type = 'Commercial', recordtypeid = rtDefault, 
                                    Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acctId;
            insert new Contact[]{
               new Contact(FirstName = 'fName', LastName = 'lName', AccountId = acctId.id),
               new Contact(FirstName = 'fName1', LastName = 'lName1', AccountId = acctId.id),
               new Contact(FirstName = 'fName2', LastName = 'lName2', AccountId = acctId.id)    
            };
    }

    testmethod static void testCloneRecordMethod(){
	//	createData();
        FlowQueryWithINClauseActionClass.FlowInputParameters[] inputList = new FlowQueryWithINClauseActionClass.FlowInputParameters[]{};
        FlowQueryWithINClauseActionClass.FlowOutputParameters[] outputList = new FlowQueryWithINClauseActionClass.FlowOutputParameters[]{};
        
        /* Testing Exception */
        FlowQueryWithINClauseActionClass.FlowInputParameters invalidInput = new FlowQueryWithINClauseActionClass.FlowInputParameters();
        invalidInput.objectApiName = 'Acc';
        invalidInput.fieldsToQuery = 'Id,Name';
        invalidInput.filterField = 'Name';
        invalidInput.filteringValuesCollection = new String[]{'TestAccnt'};
        inputList.add(invalidInput);

        try {
            outputList = FlowQueryWithINClauseActionClass.filterRecords(inputList);
        } catch (Exception e) {
            System.debug(e.getMessage());
            System.assert(e.getMessage().contains('sObject type \'Acc\' is not supported'));
        }
        
        inputList.clear();

        /* Preparing Flow Action input list */
        FlowQueryWithINClauseActionClass.FlowInputParameters input1 = new FlowQueryWithINClauseActionClass.FlowInputParameters();
        input1.objectApiName = 'Contact';
        input1.fieldsToQuery = 'Id,Name';
        input1.filterField = 'Account_Name__c';
        input1.filteringValuesCollection = new String[]{'TestAccnt'};
                     
        inputList.add(input1);
       
        
        Test.startTest();
            outputList = FlowQueryWithINClauseActionClass.filterRecords(inputList);
        Test.stopTest();
		System.debug('Returned Records : ' +outputList[0].records.size());
        System.assert(outputList[0].records.size() == 3);
        
    }
    
}
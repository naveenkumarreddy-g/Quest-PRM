@isTest(SeeAllData=true)
public class CountReferenceTasksTest
{
    
    private static RecordType questLeadResponseTaskRecordType;
    

    // Used to initialize the custom settings data and initialization
    static
    {
      /*  List<Trigger_Switch__c> customSettingsOfTriggerSwitch = new List<Trigger_Switch__c>();
      //  customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Lead_Account_Group_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Lead_Territory_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Response_Account_Group_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Response_Territory_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='MergeLogicInResponseTrigger', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='CampaignMemberLogicInResponseTrigger', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='Activity_Territory_Assignment', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='TaskAfterSwitch', Trigger_Function__c=true) );
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='TaskBeforeSwitch', Trigger_Function__c=true) );
        insert customSettingsOfTriggerSwitch;
        
        List<NumberSetting__c> customSettingsOfNumberSetting = new List<NumberSetting__c>();
        customSettingsOfNumberSetting.add( new NumberSetting__c(Name='ResponseAssignmentBatchSize',ConfigNumber__c=21) );
        customSettingsOfNumberSetting.add( new NumberSetting__c(Name='ResponseUpdateAssignmentBatchSize',ConfigNumber__c=7) );
        insert customSettingsOfNumberSetting; 
        */

      
         questLeadResponseTaskRecordType = [Select id, SobjectType from RecordType where Name=:'Reference Used' and SobjectType='Task']; 
    }
 public static testMethod void test_01_ContactRollup()
      {
      
      Test.startTest();
        //Create accounts
        Account  newAccount = new Account();
     newAccount.Name = 'Test Account'; 
     insert newAccount;
     
     Contact con=new Contact();
     con.AccountId=newAccount.Id;
     con.FirstName='Test rec';
     con.LastName='Test contact';
     con.Currencyisocode='USD';
     con.phone='7982397990';
     con.RecordTypeId=schema.sObjecttype.Contact.getRecordTypeInfosByName().get('Default Contact Record').getRecordTypeId();
     insert con;
     
    Reference__c ref=new Reference__c();
    ref.Account__c=newAccount.Id;
    ref.ReferenceContact__c=con.Id;
    ref.Status__c='Happy';
    ref.Product_Family__c='Data Protection/KACE';
    insert ref;
        
         
       //questLeadResponseTaskRecordType = [Select id, SobjectType from RecordType where Name=:'Reference Used' and SobjectType='Task'];
      Task testTask = new Task(Subject='Test Subject 2', 
            whatId=ref.Id, CallObject='Test Call Object for Reference', 
            RecordTypeId=schema.sObjectType.Task.getRecordTypeInfosByName().get('Reference Used').getRecordTypeId());
      insert testTask;

        CountReferenceTasks.CountReferenceTasks(new List<Id>{ref.Id});
        
      Test.stopTest();
    }
}
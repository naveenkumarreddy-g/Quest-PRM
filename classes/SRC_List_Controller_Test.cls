@istest
public class SRC_List_Controller_Test {
    static testmethod void testsrcListController(){
        
        Trigger_Switch__c settings1 = Trigger_Switch__c.getInstance('TransferSRCResponseTrigger'); 
        
        if(settings1 == null) {
            settings1 = new Trigger_Switch__c();
            settings1.Name = 'TransferSRCResponseTrigger';   // 'TransferSRCResponseTrigger';
            settings1.Trigger_Function__c = false;
            insert settings1;
        }
        else if (!settings1.Trigger_Function__c)
        {
            settings1.Trigger_Function__c = false;
            update settings1;
        }
        
     profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' limit 1]; 
        
     User u = new User(
     ProfileId = p.Id,
     FirstName = 'First',
     LastName = 'last',
     Email = 'puser000@amamama.com',
     Username = 'puser000@amamama.com' + System.currentTimeMillis(),
     CompanyName = 'TEST',
     Title = 'title',
     Alias = 'alias',
     TimeZoneSidKey = 'America/Los_Angeles',
     EmailEncodingKey = 'UTF-8',
     LanguageLocaleKey = 'en_US',
     LocaleSidKey = 'en_US');
     insert u; 
     
  system.runas(u){       
        Sales_Rep_Configuration__c src = new Sales_Rep_Configuration__c();
        //src.Name = 'testSRC';
        src.Sales_Rep_Name__c = u.id;
        src.assignment_Object__c = 'Lead';
        insert src;
        
        ApexPages.StandardController stdcontroller = new ApexPages.StandardController(src);
        SRC_List_Controller srcListCrnt = new SRC_List_Controller(stdcontroller);
  }
        
                
  }

}
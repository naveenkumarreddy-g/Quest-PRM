@isTest
public class AutoPurgeGenericClassTest {
static testMethod void myTestMethod() {  
     //Insert custom metadata
     	//Metadata.AutoPurgeBatchSettings__mdt setting = new Metadata.AutoPurgeBatchSettings__mdt();
     /*	AutoPurgeBatchSettings__mdt setting = new AutoPurgeBatchSettings__mdt();
        setting.Object_Name__c = 'Errorlog__c';
        setting.Number_Of_Days__c = 30;
        setting.Do_Auto_Purge__c = true;
        insert setting;
       */ 
        List<Errorlog__c> newlist = new List<Errorlog__c>();
        for(decimal i=0; i<100;i++){
            Errorlog__c el = new Errorlog__c(Description__c='Test record',Severity__c='High',Source__c='Dev Console');
            el.createddate=Datetime.now().addDays(-365);
            newlist.add(el);
        }
        insert newlist;
          test.starttest();
    //	List<AutoPurgeBatchSettings__mdt> testSandboxRefreshMappings = (List<AutoPurgeBatchSettings__mdt>)Json.deserialize('[{"Label": "Errorlog__c","DeveloperName": "Errorlog__c","Object_Name__c": "Errorlog__c","Number_Of_Days__c": "180","Do_Auto_Purge__c" : "true"}]', List<AutoPurgeBatchSettings__mdt>.class); 
        CustomMetadataDAOTest.setMetadata(
            'select id,Label,DeveloperName,Object_Name__c,Number_Of_Days__c,Do_Auto_Purge__c from AutoPurgeBatchSettings__mdt  where  Do_Auto_Purge__c=true',
            (List<AutoPurgeBatchSettings__mdt>) Json.deserialize ('[{"Label": "Errorlog__c","DeveloperName": "Errorlog__c","Object_Name__c": "Errorlog__c","Number_Of_Days__c": "180","Do_Auto_Purge__c" : "true"}]', List<AutoPurgeBatchSettings__mdt>.class)
        );

  //  SandboxRefreshBatch.sandboxRefreshMappings = testSandboxRefreshMappings;

        AutoPurgeGenericClass myClass = new AutoPurgeGenericClass ();   
         String chron = '0 0 23 * * ?';        
         system.schedule('Test Sched', chron, myClass);
       test.stopTest();
    }
}
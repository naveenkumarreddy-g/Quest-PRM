/**
 * This class contains unit tests for 
 * CreateRelatedOpportunityController Apex Controller.
 */

@isTest
private  class TestCreateRelatedOpportunityController {

    static testMethod void testCreateRelatedOpportunity1() {
        
     RecordType rType=[Select id,Name from RecordType Where Name='Long Sales Process'];
     Account testAcc = TestGenerateData.createAccount();
     Opportunity testOpp = TestGenerateData.createOpportunity(testAcc.Id,null,rType.Id);
       
          
     ApexPages.currentpage().getParameters().put('id',testOpp.id);
     
     ApexPages.StandardController sc = new ApexPages.StandardController(testOpp); 
     CreateRelatedOpportunityController extensionController = new CreateRelatedOpportunityController(sc);  
     
     extensionController.createRelOpp() ;   
     Opportunity retrievedRelatedOppty =  [Select Id,RecordType.Name,StageName,Master_Opportunity__r.StageName,Probability,Master_Opportunity__r.Probability from Opportunity where Master_Opportunity__c =: testOpp.Id];
     //System.debug('extensionController.createRelOpp()'+[Select Id,RecordType.Name from Opportunity where Master_Opportunity__c =: testOpp.Id].RecordType.Name);
     /*As by Default, RecordType for Opportunity Long Sales Process,therefore the RecordType for newly created
     Related Opportunity is Related Opportunity-Long Sales Process*/ 
     system.assert(retrievedRelatedOppty.RecordType.Name == 'Related Opportunity-Long Sales Process');
     system.assert(retrievedRelatedOppty.StageName == retrievedRelatedOppty.Master_Opportunity__r.StageName);
     system.assert(retrievedRelatedOppty.Probability == retrievedRelatedOppty.Master_Opportunity__r.Probability);
    }
    
    static testMethod void testCreateRelatedOpportunity2() {
        
     RecordType rType=[Select id,Name from RecordType Where Name='Short Sales Process'];
     Account testAcc = TestGenerateData.createAccount();
     Opportunity testOpp = TestGenerateData.createOpportunity(testAcc.Id,null,rType.Id);
       
          
     ApexPages.currentpage().getParameters().put('id',testOpp.id);
     
     ApexPages.StandardController sc = new ApexPages.StandardController(testOpp); 
     CreateRelatedOpportunityController extensionController = new CreateRelatedOpportunityController(sc);  
     
     extensionController.createRelOpp() ;   
     Opportunity retrievedRelatedOppty =  [Select Id,RecordType.Name,StageName,Master_Opportunity__r.StageName,Probability,Master_Opportunity__r.Probability from Opportunity where Master_Opportunity__c =: testOpp.Id];
     //System.debug('extensionController.createRelOpp()'+[Select Id,RecordType.Name from Opportunity where Master_Opportunity__c =: testOpp.Id].RecordType.Name);
     /*As by Default, RecordType for Opportunity Long Sales Process,therefore the RecordType for newly created
     Related Opportunity is Related Opportunity-Short Sales Process*/ 
     system.assert(retrievedRelatedOppty.RecordType.Name == 'Related Opportunity-Short Sales Process');
     system.assert(retrievedRelatedOppty.StageName == retrievedRelatedOppty.Master_Opportunity__r.StageName);
     system.assert(retrievedRelatedOppty.Probability == retrievedRelatedOppty.Master_Opportunity__r.Probability);
    }
    
    
}
@isTest(SEEALLDATA=TRUE)
public class OpportunityVFController_Test {

    public string siebelUserName;
      public string qouteName;
     string OptyId;


    static testMethod void TestOptyVFController1() {
        User u = TestGenerateData.createUser('');
        system.runas(u){
        
        
            Test.startTest();
            
            
        
       
                Account testAcc = TestGenerateData.createAccount();
                Opportunity testOpp = createOpportunity(testAcc.Id);
               // Quote__c testQuote = TestGenerateData.createQuote(testOpp.Id);
                Test.setCurrentPageReference(new PageReference('RenewalOppQuoteDisplay'));
                ApexPages.currentpage().getParameters().put('id', String.valueOf(testOpp.id));
               // ApexPages.Standardcontroller stdController = new ApexPages.Standardcontroller(testQuote);
                 OpportunityVFController_Test ctrl = new  OpportunityVFController_Test();
                 
                 ApexPages.StandardController sc1 = new ApexPages.standardController(testOpp);
                  OpportunityVFController  controller  = new OpportunityVFController(sc1);

                 controller.autoRun();
               // System.assert(ctrl.siebelUserName == u.Siebel_UserName__c);
               // System.assert(ctrl.qouteName == testQuote.Siebel_Row_Id__c);
               
              
            Test.stopTest();
        }
        
    }
    
    static testMethod void TestOppVFController2() {
        User u = TestGenerateData.createUser('ENG');
        system.runas(u){
            Test.startTest();
                Account testAcc = TestGenerateData.createAccount();
                Opportunity testOpp = createOpportunity(testAcc.Id);
              //  Quote__c testQuote = TestGenerateData.createQuote(testOpp.Id);
                Test.setCurrentPageReference(new PageReference('RenewalOppQuoteDisplay'));
                ApexPages.currentpage().getParameters().put('id',String.valueOf(testOpp.id));
                 ApexPages.currentpage().getParameters().put('quotetype','Maintenance Renewal');
                
                //ApexPages.Standardcontroller stdController = new ApexPages.Standardcontroller(testQuote);
                  OpportunityVFController_Test ctrl = new  OpportunityVFController_Test();
                  
                  ApexPages.StandardController sc1 = new ApexPages.standardController(testOpp);
                  OpportunityVFController  controller  = new OpportunityVFController(sc1);


                 
                 controller.autoRun();
               // System.assert(ctrl.siebelUserName == u.Siebel_UserName__c);
              //  System.assert(ctrl.qouteName == testQuote.Siebel_Row_Id__c);
            Test.stopTest();
        }
        
    }
    
    static testMethod void TestOppVFController3() {
        User u = TestGenerateData.createUser('ENU');
        system.runas(u){
            Test.startTest();
                Account testAcc = TestGenerateData.createAccount();
                Opportunity testOpp = createOpportunity(testAcc.Id);
               // Quote__c testQuote = TestGenerateData.createQuote(testOpp.Id);
                Test.setCurrentPageReference(new PageReference('RenewalOppQuoteDisplay'));
                ApexPages.currentpage().getParameters().put('id',String.valueOf(testOpp.id));
                 ApexPages.currentpage().getParameters().put('quotetype','Maintenance Renewal');
               // ApexPages.Standardcontroller stdController = new ApexPages.Standardcontroller(testQuote);
               
                 OpportunityVFController_Test ctrl = new  OpportunityVFController_Test();
                 
                  ApexPages.StandardController sc1 = new ApexPages.standardController(testOpp);
                  OpportunityVFController  controller  = new OpportunityVFController(sc1);

                  System.assertNotEquals(null,controller.autoRun());
                  system.debug( ctrl.siebelUserName);
                 system.debug(ctrl.qouteName);
                 controller.autoRun();
                //System.assert(ctrl.siebelUserName == u.Siebel_UserName__c);
               // System.assert(ctrl.qouteName == testQuote.Siebel_Row_Id__c);
            Test.stopTest();
        }
        
    }
    
    static testMethod void TestOppVFController4() {
        User u = TestGenerateData.createUser('DEU');
        system.runas(u){
            Test.startTest();
                Account testAcc = TestGenerateData.createAccount();
                Opportunity testOpp = createOpportunity(testAcc.Id);
               // Quote__c testQuote = TestGenerateData.createQuote(testOpp.Id);
                Test.setCurrentPageReference(new PageReference('RenewalOppQuoteDisplay'));
                ApexPages.currentpage().getParameters().put('id',String.valueOf(testOpp.id));
                 ApexPages.currentpage().getParameters().put('quotetype','Maintenance Renewal');
               // ApexPages.Standardcontroller stdController = new ApexPages.Standardcontroller(testQuote);
                 OpportunityVFController_Test ctrl = new  OpportunityVFController_Test();
                  ApexPages.StandardController sc1 = new ApexPages.standardController(testOpp);
                  OpportunityVFController  controller  = new OpportunityVFController(sc1);

                 controller.autoRun();
            Test.stopTest();
        }
        
    }
    public Static Opportunity createOpportunity(Id accId){
       Opportunity testMasterOpp = new Opportunity();
       testMasterOpp.AccountId = accId;
       testMasterOpp.CloseDate = system.today().addDays(14);
       testMasterOpp.StageName = '01 - Prospecting';
       //testMasterOpp.Amount = 1000;
       testMasterOpp.Name = 'testOpp' ;
       testMasterOpp.Siebel_Row_Id__c='testSiebelId';
       insert testMasterOpp;
        system.debug('Opportunity created' + testMasterOpp.id);
        return testMasterOpp;
    }
}
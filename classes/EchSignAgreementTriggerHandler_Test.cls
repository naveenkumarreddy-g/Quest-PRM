@IsTest
private class EchSignAgreementTriggerHandler_Test {
    @testSetup static void testSetup() {
        
    }
    @isTest static void testBatch() {
        test.startTest();
        TestingFramework.testSetup();
        TestingFramework.loadData();
        SBQQ__QuoteDocument__c qDoc = TestingFramework.quoteDoc;
        EchSignAgreementTriggerHandler a = new EchSignAgreementTriggerHandler(null, null, null, null, null, null) ;
        a.onAfterInsertEvents();
        
        echosign_dev1__SIGN_Agreement__c aggremt = TestingFramework.agreement;
        aggremt.echosign_dev1__Status__c='Signed';
        echosign_dev1__SIGN_Agreement__c oldaggremt = TestingFramework.agreement;
        
        
        List<echosign_dev1__SIGN_Agreement__c> recordNewList = new List<echosign_dev1__SIGN_Agreement__c>();
        recordNewList.add(aggremt);
        List<echosign_dev1__SIGN_Agreement__c> recordOldList = new List<echosign_dev1__SIGN_Agreement__c>();
         recordOldList.add(oldaggremt);
        
        Map<Id,echosign_dev1__SIGN_Agreement__c> recordNewMap = new Map<Id,echosign_dev1__SIGN_Agreement__c>(recordNewList);
        Map<Id,echosign_dev1__SIGN_Agreement__c> recordOldMap = new Map<Id,echosign_dev1__SIGN_Agreement__c>(recordOldList);
        
        
        EchSignAgreementTriggerHandler b = new EchSignAgreementTriggerHandler(recordNewList, recordOldList, recordNewMap, recordOldMap, false, false) ;
        b.onAfterUpdateEvents();
        test.stopTest();
    }
}
@isTest
private class QuoteExtControllerOverrideTests {
    
    @testSetup  static void testController() {
        Q2CTestDataHelper.testSetup();
    }

    testMethod static void testSubmit() {
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        
        Test.startTest();
        QuoteExtControllerOverride con = new QuoteExtControllerOverride(new ApexPages.StandardController(quote));
        con.onSubmit();
        quote = [SELECT ApprovalStatus__c FROM SBQQ__Quote__c WHERE Id = :quote.Id LIMIT 1];
        Test.stopTest();
        
        System.assertEquals('Approved', quote.ApprovalStatus__c);
    }
    
    testMethod static void testRecall() {
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        
        
        Test.startTest();
        QuoteExtControllerOverride con = new QuoteExtControllerOverride(new ApexPages.StandardController(quote));
        con.onRecall();
        quote = [SELECT ApprovalStatus__c FROM SBQQ__Quote__c WHERE Id = :quote.Id LIMIT 1];
        Test.stopTest();
        
        System.assertEquals('Recalled', quote.ApprovalStatus__c);
    }

    testMethod static void testValidationRule() {
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        quote.internal_comment__c = '';
        quote.approvalstatus__c = '';
        update quote;
        
        sbaa__emailtemplate__c et = new sbaa__emailtemplate__c(name = 'test template', sbaa__templateid__c = 'some id');
        insert et;
        sbaa__approver__c ap = new sbaa__approver__c(name = userinfo.getName(), sbaa__user__c = userinfo.getuserid());
        insert ap;
        sbaa__approvalrule__c ar = new sbaa__approvalrule__c(name = 'Test Rule', sbaa__TargetObject__c = 'SBQQ__Quote__c', sbaa__approvalstep__c = 1, sbaa__active__c = true,
                                                            sbaa__approver__c = ap.id, email_template_reason__c = 'test', sbaa__requesttemplate__c = et.id,
                                                            sbaa__recalltemplate__c = et.id, sbaa__approvaltemplate__c = et.id, sbaa__rejectiontemplate__c = et.id);
        insert ar;
        
        Test.startTest();
        QuoteExtControllerOverride con = new QuoteExtControllerOverride(new ApexPages.StandardController(quote));
        con.onSubmit();
        Test.stopTest();
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        system.debug('*** ldw messages ' + msgs);
        
        boolean b = false;
        for(Apexpages.Message msg : msgs){
            if (msg.getDetail().containsignorecase('internal comments')) b = true;
        }
        system.assert(b);
        
        quote = [SELECT ApprovalStatus__c FROM SBQQ__Quote__c WHERE Id = :quote.Id LIMIT 1];
        System.assert(quote.ApprovalStatus__c == null || quote.ApprovalStatus__c == '', 'Approval status should be blank.');
    }
 
    testMethod static void testValidationRule_Pass() {
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        quote.internal_comment__c = 'Some comment here';
        quote.approvalstatus__c = '';
        update quote;
        
        sbaa__emailtemplate__c et = new sbaa__emailtemplate__c(name = 'test template', sbaa__templateid__c = 'some id');
        insert et;
        sbaa__approver__c ap = new sbaa__approver__c(name = userinfo.getName(), sbaa__user__c = userinfo.getuserid());
        insert ap;
        sbaa__approvalrule__c ar = new sbaa__approvalrule__c(name = 'Test Rule', sbaa__TargetObject__c = 'SBQQ__Quote__c', sbaa__approvalstep__c = 1, sbaa__active__c = true,
                                                            sbaa__approver__c = ap.id, email_template_reason__c = 'test', sbaa__requesttemplate__c = et.id,
                                                            sbaa__recalltemplate__c = et.id, sbaa__approvaltemplate__c = et.id, sbaa__rejectiontemplate__c = et.id);
        insert ar;
        
        Test.startTest();
        QuoteExtControllerOverride con = new QuoteExtControllerOverride(new ApexPages.StandardController(quote));
        con.onSubmit();
        Test.stopTest();
        
        quote = [SELECT ApprovalStatus__c FROM SBQQ__Quote__c WHERE Id = :quote.Id LIMIT 1];
        System.assert(quote.ApprovalStatus__c != null && quote.ApprovalStatus__c != '', 'Approval status should not be blank.');
    }
    
    testMethod static void testRuleError_Approver() {
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        quote.internal_comment__c = 'hi';
        quote.approvalstatus__c = '';
        update quote;
        
        sbaa__emailtemplate__c et = new sbaa__emailtemplate__c(name = 'test template', sbaa__templateid__c = 'some id');
        insert et;
        sbaa__approvalrule__c ar = new sbaa__approvalrule__c(name = 'Test Rule', sbaa__TargetObject__c = 'SBQQ__Quote__c', sbaa__approvalstep__c = 1, sbaa__active__c = true,
                                                            sbaa__approverfield__c = 'SalesRep_Mgr_DP__c', email_template_reason__c = 'test', sbaa__requesttemplate__c = et.id,
                                                            sbaa__recalltemplate__c = et.id, sbaa__approvaltemplate__c = et.id, sbaa__rejectiontemplate__c = et.id);
        insert ar;
        
        Test.startTest();
        QuoteExtControllerOverride con = new QuoteExtControllerOverride(new ApexPages.StandardController(quote));
        con.onSubmit();
        Test.stopTest();
        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        system.debug('*** ldw messages ' + msgs);
        
        boolean b = false;
        for(Apexpages.Message msg : msgs){
            if (msg.getDetail().containsignorecase('dynamic approver')) b = true;
        }
        system.assert(b);
        
        quote = [SELECT ApprovalStatus__c FROM SBQQ__Quote__c WHERE Id = :quote.Id LIMIT 1];
        System.assert(quote.ApprovalStatus__c == null || quote.ApprovalStatus__c == '', 'Approval status should be blank.');
    }
}
@istest(seealldata=false)
Public class RejectEmailClassTest{
    public static testMethod void testAttachments()
    {
        list<id> cselist = new list<id>();
        Contact con = new Contact(LastName='test lastName',FirstName='test firstName',Email='abhitest@abhitest.com',SSO_ID__c = 'testId',LeadSource='Other');
        insert con;
        
        recordtype re=[select id,name from recordtype where name='SPR Rebates'and sobjecttype ='Case' limit 1];
        test.starttest();
        Case cse=new Case();
        cse.Contactid= con.id;
        cse.Claim_Resubmission_Date__c=system.today();
        cse.rebate_type__c = 'SPR';
        cse.Payment_type__C = 'Check';
        cse.Region__c ='NOAM';
        cse.Claimed_Rebate_Amount__c=900;
        cse.Rebate_Status__c='New';
        cse.recordtypeid=re.id;
        cse.status='For Completion';
        cse.Credit_Memo_Debit_Memo_Check_Number__c = '1234';
        insert cse;
        
        Attachment attach=new Attachment();     
        attach.Name='Reject';
        Blob bodyBlob=Blob.valueOf('Unit Test Attachment Body');
        attach.body=bodyBlob;
        attach.parentId=cse.id;
        insert attach;
        
        cse.status='Processed Sent to Disbursement';
        update cse;
        cselist.add(cse.id);
        RejectEmailClass.RejectEmailwithattachments(cselist);
        test.stoptest();  
        List<Attachment> attachments=[select id, name from Attachment where parent.id=:cse.id];
        System.assertEquals(1, attachments.size());
    }
    
    public static testMethod void testduplicate()
    {
        list<string> cselist = new list<string>();
        list<string> cselist2 = new list<String>();
        Contact con = new Contact(LastName='test lastName',FirstName='test firstName',Email='abhitest@abhitest.com',SSO_ID__c = 'testId',LeadSource='Other');
        insert con;
        
        recordtype re=[select id,name from recordtype where name='SPR Rebates'and sobjecttype ='Case' limit 1];
        test.starttest();
        Case cse=new Case();
        cse.Contactid= con.id;
        cse.Claim_Resubmission_Date__c=system.today();
        cse.rebate_type__c = 'SPR';
        cse.Payment_type__C = 'Check';
        cse.Region__c ='NOAM';
        cse.Claimed_Rebate_Amount__c=900;
        cse.Rebate_Status__c='New';
        cse.recordtypeid=re.id;
        cse.status='For Completion';
        cse.subject='Test';
        cse.Credit_Memo_Debit_Memo_Check_Number__c = '1234';
        cse.duplicate_finder__C='Testabc2017';
        insert cse;
        String dupe =[Select duplicate_finder__C from case where id=:cse.id limit 1 ].duplicate_finder__C;
        cselist.add(dupe);
        SPRRebatesDuplicateFinderclass.Dupefinder(cselist);
        Case cs=new Case();
        cs.Contactid= con.id;
        cs.Claim_Resubmission_Date__c=system.today();
        cs.rebate_type__c = 'SPR';
        cs.Payment_type__C = 'Check';
        cs.Region__c ='NOAM';
        cs.Claimed_Rebate_Amount__c=900;
        cs.Rebate_Status__c='New';
        cs.recordtypeid=re.id;
        cs.status='For Completion';
        cs.Credit_Memo_Debit_Memo_Check_Number__c = '1234';
        cs.subject='Test';
        cs.duplicate_finder__C='Testabc2017';
        insert cs;
        String dupe1 =[Select duplicate_finder__C from case where id=:cs.id limit 1].duplicate_finder__C;
        cselist2.add(dupe1);
        SPRRebatesDuplicateFinderclass.Dupefinder(cselist2);
        
        test.stoptest();  
        case cases=[select id, inquiry_type__C from case where id=:cs.id];
        System.assertEquals('Duplicate Case', cases.inquiry_type__C);
    }   
}
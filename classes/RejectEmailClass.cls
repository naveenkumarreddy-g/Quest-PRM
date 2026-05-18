/*======================================================================================================= 
* Author : Hareesh Vennam
* Description: This Apex class is invoked from Process builder to send email attachments which contain only
*              name Reject
* Created Date: 12/15/2016
* Change History: -N/A 
========================================================================================================*/
Public class RejectEmailClass{
    @InvocableMethod(label='Email With Attachment for Cases')
    public Static void RejectEmailwithattachments(List<id> caseids) {
        list<Case> cases = [select id,status,subject,ContactEmail,CaseNumber,Account_Number__c,Rebate_Type__c,Claim_Period__c,E2CP_Case_Thread_Id__c,account.name,Approved_Amount__c,Rejected_Amount__c,Claim_Resubmission_Date__c from case where id in :caseids];
        list<Attachment> att = [select Name, Body, BodyLength from Attachment where ParentId in :caseids and name like '%reject%'];
        system.debug(caseids); 
        for(case c:cases){ 
                string textbody = '';
                textbody += 'Hello \n\n';
                textbody +=  'Processed Claim number:'+ c.CaseNumber +'details are as follows: \n\n';
                textbody += 'Account Name: \t'+c.account.name+'\n\n';
                textbody += 'Oracle Acct# '+ c.Account_Number__c +'\n\n';
                textbody += 'Bill to Customer name = \n\n';
                textbody += 'Approved Amount= USD\t'+ c.Approved_Amount__c + '\n\n';
                textbody += 'The Approved Amount of your claim has been sent to Disbursement. Processing time for disbursement is 5 business days from receipt of rebate Approved Amount. \n\n';
                textbody += 'Rejected Amount = USD \t '+c.Rejected_Amount__c +'\n\n'; 
                textbody += 'Claim Resubmission Date ='+ c.Claim_Resubmission_Date__c + '\n\n'; 
                textbody += 'In reviewing your Price Protection claim, we identified discrepancies of USD '
                             + c.Rejected_Amount__c+'.  Please see the attached details of the line(s) that were rejected.  If you would like to resubmit the rejections, please provide documentation to support your claim and submit a new claim/email prior to the claim resubmission deadline noted above.  Resubmissions received after the Claim Resubmission Date will not be honored and no further claim will be considered.  Processing time for resubmission of rejected lines is 10 business days from receipt of all necessary information.\n\n';
                textbody += 'Thank You, \n\n Rebates Team '; 
                
            OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = :label.SPR_Rebates_Email];   
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            if ( owea.size() > 0 ) {
            message.setOrgWideEmailAddressId(owea.get(0).Id);
            }
            message.toAddresses = new String[] { c.ContactEmail };
            message.ccaddresses = new String[]{label.SPR_Rebates_Email};
            message.subject = 'Claim Processed- Claim Number -'+ c.CaseNumber +'- Sub:'+c.Subject+' -'+  c.Rebate_Type__c+' - Claim Period ='+ c.Claim_Period__c+' - '+c.E2CP_Case_Thread_Id__c;   
            message.plainTextBody = textbody; 
            List<Messaging.Emailfileattachment> fileAttachments = new List<Messaging.Emailfileattachment>();
            for (Attachment a :att )
            {
                // Add to attachment file list
                Messaging.Emailfileattachment efa = new Messaging.Emailfileattachment();
                efa.setFileName(a.Name);
                efa.setBody(a.Body);
                fileAttachments.add(efa);
            }
            message.setFileAttachments(fileAttachments);
            system.debug(message);
            Messaging.SingleEmailMessage[] messages = 
                new List<Messaging.SingleEmailMessage> {message};
                    
                    Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
            if (results[0].success) {
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: '
                             + results[0].errors[0].message);
            }
        }
    }
  
}
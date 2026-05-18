public class ManualRenewalOrderEmail {
/*CSETHI- Its manual email sending from orders screen. Users cannot change the values on Activated value. The flow will take values and pass it here.
Its copy of existing but takes multiple i/p values. Other class is called from multiple places and bulkified.
Test Class- RenewalOrderEmail_Test
*/
    public static Messaging.SingleEmailMessage Ordermessage;
    public static List<Messaging.SingleEmailMessage> lstMsgs = new List<Messaging.SingleEmailMessage>();
    @InvocableMethod(label='Manual Renewal Order Email')
    public static void GetOrderDetails(OrderInputVariables[] OrderVals){
        list<string> Toemailid = new  list<string>();
         list<string> CCemailid = new  list<string>();
         
        EmailTemplate MailTemp;
        Map<Id, Order> OrderEmails= new Map<Id, Order>([SELECT Id, Status, Quote_Type__c, Business_Unit__c, Is_Rebill_Opportunity__c, End_User_Additional_Email__c, Renewal_Confirmation_Email__c, Type, End_User_Contact__c, End_User_Contact__r.Email, 
                                                        Quote_Source__c from Order where Id = : OrderVals[0].OrderId]);
			system.debug('CSETHI'+'Order -'+OrderEmails);
        string FromAddr;
        id sOrgId;
        for(Order Ord: OrderEmails.values()){
               system.debug('CSETHI- Manual Renewal Order Mail'+'ToEmail -'+Toemailid + ' CCEmail - ' + CCemailid);
                system.debug('CSETHI- Manual Renewal Order Mail'+'ToEmailVar -'+OrderVals[0].ToAddr + ' CCEmailVar - ' + OrderVals[0].CCAddr);
                if(OrderVals[0].UseFlowVal==true && ((OrderVals[0].ToAddr!=null && OrderVals[0].ToAddr!='') || (OrderVals[0].CCAddr!= null && OrderVals[0].CCAddr!=''))){
                    Toemailid.clear();
                    CCemailid.clear();
                    list<string> CCIds = new  list<string>();
                    if(OrderVals[0].CCAddr!=null){
                        if(OrderVals[0].CCAddr.indexOf(',')!= -1 || OrderVals[0].CCAddr.indexOf(';')!= -1)
                        	CCIds= OrderVals[0].CCAddr.split(',|\\;');
                        else
                            CCIds.add(OrderVals[0].CCAddr);
                        
                    }
                    if(OrderVals[0].ToAddr!=null && OrderVals[0].ToAddr!=''){
                       if(OrderVals[0].ToAddr.indexOf(',')!= -1 || OrderVals[0].ToAddr.indexOf(';')!= -1)
                           Toemailid =OrderVals[0].ToAddr.split(',|\\;');
                        else
                            Toemailid.add(OrderVals[0].ToAddr);
                       
                    }
                    if(OrderVals[0].CCAddr!=null && OrderVals[0].CCAddr!='' && (OrderVals[0].ToAddr==''))
                        Toemailid=CCIds;
                    else if(OrderVals[0].CCAddr!='' && OrderVals[0].ToAddr!=''){
                        CCemailid=CCIds;
                    }
                    
                                      
                }
                system.debug('CSETHI- Manual Renewal Order Mail'+'ToEmailFinal -'+Toemailid + ' CCEmailFinal - ' + CCemailid);
                if(Ord.Business_Unit__c=='Quest'){
                    MailTemp=[select id from EmailTemplate where DeveloperName = 'Renewal_Order_Completion_Mail'];
                    FromAddr='No-Reply@quest.com';
                    sOrgId= [select Id from OrgWideEmailAddress where Address = 'no-reply@quest.com' LIMIT 1].Id;
                }
                else{
                    MailTemp=[select id from EmailTemplate where DeveloperName = 'Renewal_Order_Completion_Mail_OI'];
                    FromAddr='No-Reply@OneIdentity.com';
                    sOrgId= [select Id from OrgWideEmailAddress where Address = 'no-reply@oneidentity.com' LIMIT 1].Id;
                    
                }
                 system.debug('CSETHI'+'Address -'+Toemailid + 'CC- ' + CCemailid + MailTemp + 'Value- '+Ord.End_User_Additional_Email__c);
                if(Ord.Renewal_Confirmation_Email__c!=	'Do Not Send Confirmation' && Ord.Renewal_Confirmation_Email__c!=null && (Toemailid.size()>0 || CCemailid.size()>0)){
                    Messaging.reserveSingleEmailCapacity(1);
                    Ordermessage = new Messaging.SingleEmailMessage();
                    Ordermessage.setTemplateId(MailTemp.Id);
                    Ordermessage.setWhatId(Ord.Id);
                    Ordermessage.setInReplyTo(FromAddr);
                   // sOrgId=Ordermessage.getOrgWideEmailAddressId();
                    Ordermessage.setOrgWideEmailAddressId(sOrgId);
                    Ordermessage.setTargetObjectId(UserInfo.getUserId());
                    Ordermessage.saveAsActivity = false;
                    if(Toemailid.size()>0)
                        Ordermessage.setToAddresses(Toemailid);
                    if(CCemailid.size()>0)
                        Ordermessage.setCcAddresses(CCemailid);
                    system.debug('CSETHI'+'Mail -'+Ordermessage );
                    lstMsgs.add(Ordermessage);
                   // Messaging.sendEmail(new Messaging.SingleEmailMessage[] { Ordermessage });
                }
            }
        
      try{
        if(lstMsgs.size()>0){
            // Send the emails in a transaction, then roll it back
            Savepoint sp = Database.setSavepoint();
            Messaging.sendEmail(lstMsgs);
            Database.rollback(sp);
            // For each SingleEmailMessage that was just populated by the sendEmail() method, copy its
            // contents to a new SingleEmailMessage. Then send those new messages.
            List<Messaging.SingleEmailMessage> lstMsgsToSend = new List<Messaging.SingleEmailMessage>();
            for (Messaging.SingleEmailMessage email : lstMsgs) {
                Messaging.SingleEmailMessage emailToSend = new Messaging.SingleEmailMessage();
                emailToSend.setToAddresses(email.getToAddresses());
                emailToSend.setPlainTextBody(email.getPlainTextBody());
                emailToSend.setHTMLBody(email.getHTMLBody());
                emailToSend.setSubject(email.getSubject());
                emailToSend.setCcAddresses(email.getCcAddresses());
                emailToSend.setInReplyTo(email.getInReplyTo());
                emailToSend.setReplyTo(email.getReplyTo());
                emailToSend.setOrgWideEmailAddressId(email.getOrgWideEmailAddressId());
                lstMsgsToSend.add(emailToSend);
                
               // Messaging.sendEmail(new Messaging.SingleEmailMessage[] { lstMsgsToSend });
            }
            if(!Test.isRunningTest()){
                Messaging.sendEmail(lstMsgsToSend);	system.debug('GK:Email has been sent::lstMsgsToSend: '+lstMsgsToSend);}
       	 }
     }
     catch(Exception e){
           System.debug('Send Mail Exception: ' + e.getMessage());
           
      }
    } 
	 /* Input parameters for the Apex action */
    public class OrderInputVariables{
        
        @InvocableVariable(label='OrderId' required = true)
        public ID OrderId;
        
        @InvocableVariable(label='UseFlowVal' required = false)
        public boolean UseFlowVal;
       
        @InvocableVariable(label='To Addr' required = false )
        public string ToAddr;
        
        @InvocableVariable(label='CC Addr' required = false)
        public string CCAddr;
		}
    
}
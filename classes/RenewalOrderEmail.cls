public class RenewalOrderEmail {
    public static Messaging.SingleEmailMessage Ordermessage;
    public static List<Messaging.SingleEmailMessage> lstMsgs = new List<Messaging.SingleEmailMessage>();

    @InvocableMethod(label='Renewal Order Email')
      public static void GetOrderDetails(list<Id> OrderId){
        EmailTemplate MailTemp;
        Map<Id, Order> OrderEmails= new Map<Id, Order>([SELECT Id, Status, Quote_Type__c, Business_Unit__c, Is_Rebill_Opportunity__c, End_User_Additional_Email__c, Renewal_Confirmation_Email__c, Type, End_User_Contact__c, End_User_Contact__r.Email, Quote_Source__c from Order where Id in : OrderId]);
			system.debug('CSETHI'+'Order -'+OrderEmails);
        string FromAddr;
        id sOrgId;
        for(Order Ord: OrderEmails.values()){
            list<string> Toemailid = new  list<string>();	//21325 reset on each loop because multiple orders are coming in and customers are getting the wrong emails
            list<string> CCemailid = new  list<string>();	// 
            if(Ord.Status== 'Activated' && Ord.Quote_Source__c!='Web' && Ord.Quote_Type__c== 'Renewal' && Ord.Renewal_Confirmation_Email__c!=null){
                if(Ord.Renewal_Confirmation_Email__c!=	'Do Not Send Confirmation' && Ord.Renewal_Confirmation_Email__c=='Send Renewal Confirmation' && Ord.Renewal_Confirmation_Email__c!=null && Ord.End_User_Contact__r.Email!=null) {
                  if(Ord.End_User_Contact__r.Email!=null)
                  	Toemailid.add(Ord.End_User_Contact__r.Email); 
                  if(Ord.End_User_Additional_Email__c!=null && (Ord.End_User_Additional_Email__c.indexOf(',')!= -1 || Ord.End_User_Additional_Email__c.indexOf(';')!=-1))
                    	CCemailid =Ord.End_User_Additional_Email__c.split(',|\\;');
                  //  else if(Ord.End_User_Additional_Email__c!=null && Ord.End_User_Additional_Email__c.indexOf(';')!=-1)
                    //    CCemailid =Ord.End_User_Additional_Email__c.split(';');
                    else if(Ord.End_User_Additional_Email__c!=null)
                        CCemailid.add(Ord.End_User_Additional_Email__c);
                } 
                else if(Ord.Renewal_Confirmation_Email__c!=	'Do Not Send Confirmation' && Ord.Renewal_Confirmation_Email__c=='Send to Addl Email Only' && Ord.Renewal_Confirmation_Email__c!=null && Ord.End_User_Additional_Email__c!=null ){
                    Toemailid.clear();
                	if(Ord.End_User_Additional_Email__c!=null && (Ord.End_User_Additional_Email__c.indexOf(',')!= -1 || Ord.End_User_Additional_Email__c.indexOf(';')!=-1))
                    	Toemailid =Ord.End_User_Additional_Email__c.split(',|\\;');
                   // else if(Ord.End_User_Additional_Email__c!=null && Ord.End_User_Additional_Email__c.indexOf(';')!=-1)
                    //    Toemailid =Ord.End_User_Additional_Email__c.split(';');
                    else if(Ord.End_User_Additional_Email__c!=null)
                        Toemailid.add(Ord.End_User_Additional_Email__c);
                }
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
                Messaging.sendEmail(lstMsgsToSend);	system.debug('GK:Email has been sent::lstMsgsToSend: '+lstMsgsToSend);	}
       	 }
     }
     catch(Exception e){
           System.debug('Send Mail Exception: ' + e.getMessage());
      }
    }  

}
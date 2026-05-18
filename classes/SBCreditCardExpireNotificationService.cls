public with sharing class SBCreditCardExpireNotificationService {
    
    public static Messaging.SingleEmailMessage emailForExpiredCard(CardExpire cardExpireObj,List<String> sendTo) {
        Messaging.SingleEmailMessage mail  =   new Messaging.SingleEmailMessage();
        
        if(sendTo.size() > 0 || cardExpireObj.billingContactEmail != null){
            if(String.isNotBlank(cardExpireObj.billingContactEmail)){
                sendTo.add(cardExpireObj.billingContactEmail);
            }
            mail.setToAddresses(sendTo);
            SBEmailService.setNoReplyFromEmail(mail, cardExpireObj.businessname);
            cardExpireObj.tmp.Subject = cardExpireObj.tmp.Subject.replaceAll('\\{\\{OrderId\\}\\}','');
            mail.setSubject(cardExpireObj.tmp.Subject);
            string body=SBRenewalNotificationBatch.emailBodyBasedOnCompany(cardExpireObj.tmp.HtmlValue,cardExpireObj.businessname);
            body = body.replace('[accountid]', cardExpireObj.accountid);
            body = body.replace('[FirstName]', cardExpireObj.FirstName);
            body = body.replace('[CardNumber]', cardExpireObj.CardNumber);
            body = body.replace('[CardExpDate]', cardExpireObj.CardExpDate);
            body=body.replaceAll('\\{!contactEmail\\}',sendTo[(sendTo.size() - 1)]);
            mail.setHtmlBody(body);
        }  
        return mail;
    }

    public class CardExpire {
        public EmailTemplate tmp;
        public String businessName;
        public String accountid; 
        public String billingContactEmail;
        public String FirstName;
        public String CardNumber;
        public String CardExpDate;
    }
}
public with sharing class SBFailedPaymentNotificationService {
    
    public static Messaging.SingleEmailMessage emailForFailedPayment(PaymentFailure paymentFail,List<String> sendTo) {
        Messaging.SingleEmailMessage mail  =   new Messaging.SingleEmailMessage();
        
        if(sendTo.size() > 0 || paymentfail.billingContactEmail != null){
            if(String.isNotBlank(paymentfail.billingContactEmail)){
                sendTo.add(paymentfail.billingContactEmail);
            }
            mail.setToAddresses(sendTo);
            paymentFail.tmp.Subject = paymentfail.tmp.Subject.replace('[Invoice No]', paymentFail.invoicename);
            mail.setSubject(paymentFail.tmp.Subject);
            string body=paymentFail.tmp.HtmlValue;
            body = body.replace('[AccountName]', paymentFail.accountname);
            body = body.replace('[Invoice No]', paymentFail.invoicename);
            body = body.replace('[TotalAmount]', paymentFail.invoiceamount);
            body = body.replace('[FirstName]', paymentFail.FirstName);
            body = body.replace('[LastName]', paymentFail.LastName);
            body = body.replace('[TodayDate]', paymentFail.TodayDate);
            body = body.replace('[CardNumber]', paymentFail.CardNumber);
            body = body.replace('[CardExpDate]', paymentFail.CardExpDate);
            body = body.replace('[CardType]', paymentFail.CardType);
            body = body.replace('[DueDate]', paymentFail.DueDate);
            body = body.replace('[accountid]', paymentFail.AccountId);
            body=body.replaceAll('\\{!contactEmail\\}',sendTo[(sendTo.size() - 1)]);

            String paymentPortalUrl = SBSettingsHelper.fetchSBConstantValue('INVOICE_PAYMENT', 'PAYMENT_PORTAL_URL');
                body=body.replaceAll('\\{!PaymentPortalUrl\\}', paymentPortalUrl);
                if(String.isNotBlank(paymentFail.paymentMethodId)){
                    body=body.replaceAll('\\{!paymentMethodId\\}', paymentFail.paymentMethodId);
                }
                body = SBRenewalNotificationBatch.emailBodyBasedOnCompany(body,paymentfail.businessname);
            mail.setHtmlBody(body);
        }  
        return mail;
    }

    public class PaymentFailure {
        public EmailTemplate tmp;
        public String businessName;
        public String accountName;
        public String invoiceName;
        public String invoiceAmount; 
        public String billingContactEmail;
        public String FirstName;
        public String LastName;
        public String DueDate;
        public String TodayDate;
        public String CardNumber;
        public String CardExpDate;
        public String CardType;
        public String AccountId;
        public String paymentMethodId;
    }
}
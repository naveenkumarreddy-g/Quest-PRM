public class OrderEmailNotificationHelper {
    /*
@Description:emailForNoPaymentMethod will send email to contacts if there is no payment method record found.
this method will execute when order record is created and if user selected auto payment on quote.
*/
   public static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('AUTO_RENEWAL_NOTIFICATIONS');
    public static void emailForNoPaymentMethod(List<String> orderIds) 
    {
        List<Order> finalOrders = [SELECT Id, Name, OrderNumber, Bill_To_Contact__c, Bill_To_Contact__r.FirstName, Bill_To_Contact__r.LastName, 
                                   Bill_To_Contact_Email__c, CreatedDate,Business_Unit__c, CurrencyIsoCode,
                                   Bill_To_Account__c, SBQQ__Quote__c     
                                   FROM Order WHERE Id IN :orderIds];
        EmailTemplate tmp = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'Order_No_Payment_Method_Notification'];
        List<Messaging.SingleEmailMessage> mails =   new List<Messaging.SingleEmailMessage>();
        List<EmailMessage> emailmessageList =   new List<EmailMessage>();
       for(Order order: finalOrders){
            Messaging.SingleEmailMessage mail  =   new Messaging.SingleEmailMessage();
            
            List<String> sendTo = new List<String>();
           if(Test.isRunningTest()){
                sendTo.add('test@test.com');
           }
            if(String.isNotBlank(order.Bill_To_Contact_Email__c)){
                sendTo.add(order.Bill_To_Contact_Email__c);
            }
            
            if(sendTo.size() > 0){
                mail.setToAddresses(sendTo);
                tmp.Subject = tmp.Subject.replaceAll('\\{\\{OrderId\\}\\}',order.OrderNumber);
                mail.setSubject(tmp.Subject);
                String body = tmp.HtmlValue;
                if(String.isNotBlank(order.Bill_To_Contact__r.FirstName)){
                    body = body.replaceAll('\\{!Contact.Name\\}', order.Bill_To_Contact__r.FirstName);
                }else if(String.isNotBlank(order.Bill_To_Contact__r.LastName)){
                    body = body.replaceAll('\\{!Contact.Name\\}', order.Bill_To_Contact__r.LastName);
                }else{
                    body = body.replaceAll('\\{!Contact.Name\\}', '');
                }
                body=body.replaceAll('\\{!Date\\}', order.CreatedDate.format('dd MMM yyyy'));
                body=body.replaceAll('\\{!AccountId\\}', String.valueOf(order.Bill_To_Account__c));
                body=body.replaceAll('\\{!ContactId\\}', String.valueOf(order.Bill_To_Contact__c));
                body=body.replaceAll('\\{!contactEmail\\}',sendTo[(sendTo.size() - 1)]);

                if(String.isNotBlank(order.CurrencyIsoCode)){
                    if(order.CurrencyIsoCode.equalsIgnoreCase('USD')){
                        body=body.replaceAll('\\{!CurrencyUSDOrNot\\}', 'usd');
                    }else{
                        body=body.replaceAll('\\{!CurrencyUSDOrNot\\}', 'non-usd');
                    }
                    body=body.replaceAll('\\{!CurrencyISOCode\\}', order.CurrencyIsoCode);
                }
                if(!Test.isRunningTest()){
                   // body = body.replaceAll('\\{\\{logoImageSrc\\}\\}', SBRenewalNotificationBatch.mapConstants.get('AUTO_RENEWAL_NOTIFICATION_OI_LOGO'));
                    String paymentPortalUrl = SBSettingsHelper.fetchSBConstantValue('INVOICE_PAYMENT', 'PAYMENT_PORTAL_URL');
                    body=body.replaceAll('\\{!PaymentPortalUrl\\}', paymentPortalUrl);
                }
                
                List<String> productNames = new List<String>();
                String quoteOfOrder = order.SBQQ__Quote__c;
                List<SBQQ__QuoteLine__c> Quotelines = [SELECT id, SBQQ__Product__r.Name, SBQQ__Product__r.Description  FROM SBQQ__QuoteLine__c 
                                                       WHERE SBQQ__Quote__c = :quoteOfOrder];
                for(SBQQ__QuoteLine__c ql: Quotelines){
                    if(String.isNotBlank(ql.SBQQ__Product__r.Name) || String.isNotBlank(ql.SBQQ__Product__r.Description)){
                        productNames.add('<li>'+
                                         ql.SBQQ__Product__r.Description+
                                         (String.isNotBlank(ql.SBQQ__Product__r.Name) ? 
                                            (' ( '+ql.SBQQ__Product__r.Name)+' ) ' : '')+
                                         '</li>');
                    }
                }
                body=body.replaceAll('\\{\\{ProductNames\\}\\}', '<ul>'+String.join(productNames, '')+'</ul>');
                
                body=SBRenewalNotificationBatch.emailBodyBasedOnCompany(body,order.Business_Unit__c);
                mail.setHtmlBody(body);
                SBEmailService.setNoReplyFromEmail(mail, order.Business_Unit__c);
                mails.add(mail);
            }      
        }
         try{
            
            Messaging.sendEmail(mails);
        }
        catch(Exception e)
        {
            System.debug('emailSenderNotification Exception'+ e);
        }
        
    }

}
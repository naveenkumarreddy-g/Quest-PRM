public class OrderConfirmationEmailNotification {
    
    public static Map<String, String> orderConfMapConstants = SBSettingsHelper.fetchSBConstant('ORDER_CONFIRMATION_EMAILS');
    @InvocableMethod
    Public static void emailSenderNotification(List<id> orderList)
    {
       String queryString = 'Select id ,createddate,SBQQ__Quote__r.name,OrderNumber,Bill_To_Contact__r.Name,Bill_To_Contact_Email__c,End_User_Contact_Email__c  ,OpportunityId, '+
                                    'Bill_To_Location__r.Street__c,Bill_To_Location__r.City__c,PO_Number__c,Bill_To_Location__r.Zip_Postal_Code__c,Bill_To_Location__r.State_Name__c, '+
                                    'Bill_To_Location__r.Country_Name__c,Ship_To_Location__r.Street__c,Ship_To_Location__r.City__c,Ship_To_Location__r.Zip_Postal_Code__c, '+
                                    'Ship_To_Location__r.State_Name__c, Ship_To_Location__r.Country_Name__c,Account.name, SBQQ__Quote__r.End_User_Additional_Email__c, Quote_Type__c, SBQQ__Quote__r.Renewal_Confirmation_Email__c,'+
                                    'EffectiveDate,EndDate,SBQQ__Quote__r.Business_Unit__c,(Select id,Serial_Number__c,Sales_Order_Item__c from Entitlements__r)  '+
                                    'FROM order WHERE Id IN:orderList';
        if(orderConfMapConstants.containsKey('ORDER_CONFIRMATION_EMAIL_CRITERIA') && String.isNotBlank(orderConfMapConstants.get('ORDER_CONFIRMATION_EMAIL_CRITERIA'))){
            queryString += ' AND (';
            queryString += orderConfMapConstants.get('ORDER_CONFIRMATION_EMAIL_CRITERIA');
            System.debug('Criteria1: '+orderConfMapConstants.get('ORDER_CONFIRMATION_EMAIL_CRITERIA'));
            if(orderConfMapConstants.containsKey('ORDER_CONFIRMATION_EMAIL_CRITERIA2') && String.isNotBlank(orderConfMapConstants.get('ORDER_CONFIRMATION_EMAIL_CRITERIA2'))){
                queryString += ' '+orderConfMapConstants.get('ORDER_CONFIRMATION_EMAIL_CRITERIA2');
                System.debug('Criteria2: '+orderConfMapConstants.get('ORDER_CONFIRMATION_EMAIL_CRITERIA2'));
            }
            queryString += ')';
        }
        List<order> orderRecords = Database.query(queryString);
       Map<Id,String> orderItemToSerialNumber = new Map<Id,String>();
        
        EmailTemplate tmp        = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'Order_Confirmation'];
        
        for (order singleOrder:orderRecords)
        {
            
            if(singleOrder.Entitlements__r!=null)
            {
                for(Entitlement ent:singleOrder.Entitlements__r)
                {
                    if(String.isNotBlank(ent.Sales_Order_Item__c) && String.isNotBlank(ent.Serial_Number__c)){
                        orderItemToSerialNumber.put(ent.Sales_Order_Item__c,ent.Serial_Number__c);
                    }
                }
            }
        }
        List<OrderItem> orderItems = [SELECT Id, OrderId, Quantity, Product_Description__c, Product_code__c, CurrencyIsoCode, EndDate,
                                      SBQQ__QuoteLine__r.SBQQ__UpgradedSubscription__r.Entitlement_ID__r.Serial_Number__c, 
                                      SBQQ__QuoteLine__r.SBQQ__RenewedSubscription__r.Entitlement_ID__r.Serial_Number__c,
                                      SB_SegmentKey__c, SBQQ__SegmentKey__c  
                                      FROM OrderItem WHERE OrderId  IN :orderList ORDER BY Order_Item_Number__c ASC];
        Map<id,List<OrderItem>> orderToItems = new  Map<id,List<OrderItem>>();
        Map<String, Date> oiKeyToMaxDate = new Map<String, Date>();
        for(OrderItem oi:orderItems)
        {
            if(!orderToItems.keySet().contains(oi.OrderId))
            {
                orderToItems.put(oi.OrderId,new List<OrderItem>());
            }
            orderToItems.get(oi.OrderId).add(oi);
            String segKey = String.isNotBlank(oi.SB_SegmentKey__c) ? oi.SB_SegmentKey__c : (String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : '');
            String mainKey = oi.OrderId+segKey;
            if(String.isNotBlank(segKey) && oi.EndDate != null && (!oiKeyToMaxDate.containsKey(mainKey) || oiKeyToMaxDate.get(mainKey) < oi.EndDate)){
                oiKeyToMaxDate.put(mainKey, oi.EndDate);
            }
        }
        
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        List<EmailMessage> emailmessageList = new List<EmailMessage>();
        Map<String,Order> emailSentUpdates = new Map<String,Order>();
        System.debug('orderRecords: '+orderRecords.size());
        for(order singleOrder: orderRecords)
        {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            string subjecttext= tmp.Subject+ '- PO# '+ singleOrder.PO_Number__c+ ' / Order# '+ singleOrder.OrderNumber;
            List<String> sendTo = new List<String>();
            List<String> sendCC = new List<String>();
            
            if(String.isNotBlank(singleOrder.Bill_To_Contact_Email__c)){
                sendTo.add(singleOrder.Bill_To_Contact_Email__c);
            }
            if(singleOrder.SBQQ__Quote__r.Renewal_Confirmation_Email__c.equalsIgnoreCase('Send to Addl Email Only')){
                sendTo.clear();
            }
            /* CRC: Temporarily commented to allow field type change rollback, 
               this removed field references - then second deployment will uncomment*/
            
            if(String.isNotBlank(singleOrder.SBQQ__Quote__r.End_User_Additional_Email__c)){
                if(sendTo.size() <= 0){
                    sendTo.addAll(singleOrder.SBQQ__Quote__r.End_User_Additional_Email__c.split(',|\\;'));
                }else{
                    sendCC.addAll(singleOrder.SBQQ__Quote__r.End_User_Additional_Email__c.split(',|\\;'));
                }
            }
            
           
            mail.setToAddresses(sendTo);
            if(sendCC.size() > 0){
                mail.setCcAddresses(sendCC);
            }
            System.debug('sendTo: '+sendTo);
            System.debug('sendCC: '+sendCC);
                        
           // mail.setSubject(tmp.Subject);
            mail.setSubject(subjecttext);
            string body=SBRenewalNotificationBatch.emailBodyBasedOnCompany(tmp.HtmlValue,singleOrder.SBQQ__Quote__r.Business_Unit__c);
            
           body = body.replace('[date]', string.valueof(system.today().format()));
           body = body.replace('[Account]', string.valueof(singleOrder.Account.name));
           body = body.replace('[Contact]', string.valueof(singleOrder.Bill_To_Contact__r.Name));
            String orderItemsHtml=' ';
            integer i=1;
            list<OrderItem> orderItemsOfThisOrder = orderToItems.get(singleOrder.Id);
            system.debug('singleOrder'+singleOrder.Id );
            if(orderItems!=null)
            {
                Set<String> oiFromSegmentInThisEmail = new Set<String>();
                For(OrderItem orderItem: orderItemsOfThisOrder)
                {
                    String segKey = (String.isNotBlank(orderItem.SB_SegmentKey__c) ? orderItem.SB_SegmentKey__c : (String.isNotBlank(orderItem.SBQQ__SegmentKey__c) ? orderItem.SBQQ__SegmentKey__c : ''));
                    String fullKeyForDate = orderItem.OrderId+segKey;
                    //If a line for this segmentkey in this order is added, we skip other lines with same info
                    if(String.isNotBlank(segKey)){
                        if(oiFromSegmentInThisEmail.contains(fullKeyForDate)){
                            continue;
                        }
                        oiFromSegmentInThisEmail.add(fullKeyForDate);
                    }
                    string productcode =  String.isNotBlank(orderItem.Product_code__c) ? orderItem.Product_code__c : '';
                    string productdesc =  String.isNotBlank(orderItem.Product_Description__c) ? orderItem.Product_Description__c : '';
                    string serialnumber = String.isNotBlank(orderItemToSerialNumber.get(orderItem.Id)) ? 
                                            orderItemToSerialNumber.get(orderItem.Id) : (
                                                String.isNotBlank(orderItem.SBQQ__QuoteLine__r.SBQQ__UpgradedSubscription__r.Entitlement_ID__r.Serial_Number__c) ? 
                                                orderItem.SBQQ__QuoteLine__r.SBQQ__UpgradedSubscription__r.Entitlement_ID__r.Serial_Number__c : 
                                                 (String.isNotBlank(orderItem.SBQQ__QuoteLine__r.SBQQ__RenewedSubscription__r.Entitlement_ID__r.Serial_Number__c) ? 
                                                  orderItem.SBQQ__QuoteLine__r.SBQQ__RenewedSubscription__r.Entitlement_ID__r.Serial_Number__c : ''
                                                 )
                                            );
                    orderItemsHtml +='<tr>'+
                                    '<td style="font-size:9pt;font-family:Verdana,sans-serif;padding: 5px;text-align: center;">'+ i+'</td>'+
                                    '<td style="font-size:9pt;font-family:Verdana,sans-serif;padding: 5px;">'+productcode +'</td>'+   
                                    '<td style="font-size:9pt;font-family:Verdana,sans-serif;padding: 5px;">'+productdesc +'</td>'+
                                    '<td style="font-size:9pt;font-family:Verdana,sans-serif;padding: 5px;">'+ orderItem.Quantity+'</td>'+
                                    '<td style="font-size:9pt;font-family:Verdana,sans-serif;padding: 5px;">'+ serialnumber+'</td>'+
                                     '<td style="font-size:9pt;font-family:Verdana,sans-serif;padding: 5px;">'+ string.valueof(String.isNotBlank(segKey) && oiKeyToMaxDate.containsKey(fullKeyForDate) ? oiKeyToMaxDate.get(fullKeyForDate).format() : orderItem?.EndDate?.format())+'</td>'+           
                                    '</tr>';
                    i=i+1;
                }
            }
            body = body.replace('[tabletr]', orderItemsHtml);
           
            if(String.isNotBlank(singleOrder.Bill_To_Contact__r.name)){
                body = body.replace('[User]', singleOrder.Bill_To_Contact__r.name);
            }else{
                body = body.replace('[User]', '');
            }
            body = body.replace('[OrderNumber]', singleOrder.OrderNumber);
            body = body.replaceAll('\\{\\{copyrightYear\\}\\}', String.valueOf((Date.today()).year()));
            mail.setHtmlBody(body);
            
            SBEmailService.setNoReplyFromEmail(mail, singleOrder.SBQQ__Quote__r.Business_Unit__c);
            
            if(sendTo.size() > 0){
                mails.add(mail);
            
                EmailMessage eMessage       = new EmailMessage();
                eMessage.ToAddress          = string.join(sendTo,',');
                eMessage.RelatedToid        = singleOrder.OpportunityId;
                eMessage.Status             = '3';
                eMessage.HtmlBody           = body;
                eMessage.Subject            = tmp.Subject;
                
                emailmessageList.add(eMessage);
                singleOrder.Renewal_Mail_Sent__c = true;
                singleOrder.Order_Confirmation_Email_Sent__c = true;
                emailSentUpdates.put(singleOrder.Id, singleOrder);
            }
            
            
        }
        try{
            
            Messaging.sendEmail(mails);
            insert emailmessageList;
            if(emailSentUpdates.values().size() > 0){
                update emailSentUpdates.values();
            }
        }
        catch(Exception e)
        {
            System.debug('emailSenderNotification Exception'+ e);
        }
    }

}
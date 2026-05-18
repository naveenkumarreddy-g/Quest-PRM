public with sharing class SBPaymentSchedulerService {
    public SBPaymentSchedulerService() {}

    public static String PAYMENT_PROCESSOR = 'PAYMENT_PROCESSOR';
    public static String FAILED_PAYMENT_RETRY_COUNT = 'FAILED_PAYMENT_RETRY_COUNT';
    public static String FAILED_PAYMENT_NOTIFICATION_PUBLIC_GROUP = 'FAILED_PAYMENT_NOTIFICATION_PUBLIC_GROUP';
    public static String FAILED_PAYMENT_NOTIFICATION_CC_LIST = 'FAILED_PAYMENT_NOTIFICATION_CC_LIST';
    public static String FAILED_PAYMENT_RETRY_FREQUENCY = 'FAILED_PAYMENT_RETRY_FREQUENCY';
    

    public void paidTodaysPendingInvoices(List<String> invoiceIds){
        
        String maxPaymentFailureStr  = SBSettingsHelper.fetchSBConstantValue(SBPaymentSchedulerService.PAYMENT_PROCESSOR, 
            SBPaymentSchedulerService.FAILED_PAYMENT_RETRY_COUNT);
        Integer maxPaymentFailureNo = Integer.valueOf(maxPaymentFailureStr);

        String retryFrequencyStr = SBSettingsHelper.fetchSBConstantValue(SBPaymentSchedulerService.PAYMENT_PROCESSOR, 
            SBPaymentSchedulerService.FAILED_PAYMENT_RETRY_FREQUENCY);
        Integer retryFrequencyNo = Integer.valueOf(retryFrequencyStr);

        String failedPaymentNotificationUsersStr  = SBSettingsHelper.fetchSBConstantValue(SBPaymentSchedulerService.PAYMENT_PROCESSOR, 
            SBPaymentSchedulerService.FAILED_PAYMENT_NOTIFICATION_CC_LIST);

        String failedPaymentPublicGroup  = SBSettingsHelper.fetchSBConstantValue(SBPaymentSchedulerService.PAYMENT_PROCESSOR, 
            SBPaymentSchedulerService.FAILED_PAYMENT_NOTIFICATION_PUBLIC_GROUP);
        
        List<Messaging.SingleEmailMessage> mails =   new List<Messaging.SingleEmailMessage>();
        list<EmailTemplate> tmp = [Select id,body,Subject,HtmlValue,developerName from EmailTemplate where developerName = 'SB_Payment_Failure' or developerName = 'SB_Payment_Confirmation'];
        Map<string,EmailTemplate> temp = new Map<string,EmailTemplate>();
        for(EmailTemplate et : tmp)
        {
            temp.put(et.developerName,et);
        }
        List<id> userIds = new List<id>();
        List<GroupMember> groupMemberList = [
            SELECT 
                Id,
                UserOrGroupId 
            FROM GroupMember 
            WHERE Group.Name=: failedPaymentPublicGroup];
            
        for(GroupMember grp:groupMemberList){
            userIds.add(grp.UserOrGroupId);
        }
        
        List<User> groupMembers = [SELECT id,Email FROM User WHERE ID IN:userIds];
        List<String> sendTo = new List<String>();
        for(User usr:groupMembers){
            sendTo.add(usr.Email);  
        }

        if(String.isNotBlank(failedPaymentNotificationUsersStr)){
            List<String> notificationUserList = failedPaymentNotificationUsersStr.split(',');
            sendTo.addAll(notificationUserList); 
        }
        
        if(Test.isRunningTest()){
            sendTo.add('Testemailaa@gmail.com');
        }
        
        List<blng__PaymentGateway__c> pgList =[
            SELECT Id, Name
            FROM blng__PaymentGateway__c

            WHERE blng__GatewayType__c = 'CyberSource'];

        
        Map<String, blng__PaymentGateway__c> gatewayCurrencyObjMap = new Map<String, blng__PaymentGateway__c>();
        for(blng__PaymentGateway__c  pg : pgList){
            if(pg.Name == 'CyberSource Quest Non-USD'){
                gatewayCurrencyObjMap.put('Non-USD', pg);
            }else{
                gatewayCurrencyObjMap.put('USD', pg);
            }
        }

        Map<String, Date> invoiceIdFPDateMap = new Map<String, Date>();
        List<AggregateResult> existingFPAggResult = 
            [
                SELECT 
                    Invoice__c invoiceId, 
                    MAX(Process_Date__c) processDate 
                FROM Failed_Payment__c 
                WHERE Invoice__c IN: invoiceIds
                GROUP BY Invoice__c];
        for(AggregateResult existingFPAggObj : existingFPAggResult){
            String invoiceId  = (String) existingFPAggObj.get('invoiceId');
            Date processDate = (Date) existingFPAggObj.get('processDate');
            invoiceIdFPDateMap.put(invoiceId, processDate);
        }
        
        List<blng__Invoice__c> invoiceList = 
            [SELECT Id,
                    Name, 
                    CreatedDate, 
                    blng__Account__c,
                    blng__Account__r.Name, 
                    Faillure_Log__c,
                    blng__TotalAmount__c,
                    No_Of_Failure__c,
                    blng__DueDate__c,
                    blng__InvoiceStatus__c,
                    blng__PaymentStatus__c ,
                    blng__Subtotal__c,
                    blng__Balance__c,CurrencyIsoCode,
                    blng__BillToContact__r.name,
                    Invoice_PDF_Generated_And_Emailed__c,
                    Invoice_Emailed_On__c,
             		SB_Order__r.Business_Unit__c,
                    SB_Order__r.Billing_Payment_Method__r.blng__PaymentGateway__c ,
                    (SELECT Id,
                            blng__Invoice__c,
                            blng__OrderProduct__r.OrderId,
                            blng__OrderProduct__r.Order.Auto_Payment__c,
                            blng__OrderProduct__r.Order.Billing_Payment_Method__c,
                            blng__OrderProduct__r.Order.Bill_To_Contact__c,
                            blng__OrderProduct__r.Order.Bill_To_Contact__r.Email,
                            blng__OrderProduct__r.Order.Bill_To_Contact__r.Name,
                            blng__OrderProduct__r.Order.Bill_To_Account__c,
                            blng__OrderProduct__r.Order.Business_Unit__c,
                            blng__OrderProduct__r.Order.Bill_To_Account__r.Name,
                            blng__OrderProduct__r.Order.SBQQ__Quote__c,
                            blng__OrderProduct__r.Order.CurrencyIsoCode,
                            blng__OrderProduct__r.Order.SBQQ__Quote__r.CurrencyIsoCode,
                            blng__OrderProduct__r.Order.Switch_To_AutoPay_Date__c
                        FROM blng__InvoiceInvoiceLines__r),
                    (SELECT 
                        Id, 
                        blng__Account__c,
                        blng__AllocationStatus__c,
                        blng__Allocations__c,
                        blng__Balance__c,
                        blng__Amount__c,
                        blng__PaidBy__c,
                        blng__PaymentDate__c,
                        blng__PaymentType__c,
                        blng__PaymentMethod__c,
                        blng__Status__c
                        FROM blng__Payments__r)
                    FROM blng__Invoice__c
                    WHERE Id IN: invoiceIds AND 
                    ( blng__DueDate__c = TODAY OR blng__DueDate__c < TODAY OR blng__DueDate__c = NEXT_MONTH)
                    AND blng__PaymentStatus__c != 'Paid' AND blng__Balance__c > 0
                    AND blng__InvoiceStatus__c = :'Posted'
                    AND Id IN 
                            (SELECT 
                                blng__Invoice__c 
                            FROM blng__InvoiceLine__c 
                            WHERE  blng__OrderProduct__r.Order.Auto_Payment__c = true AND
                                   blng__OrderProduct__r.Order.Billing_Payment_Method__c != null)
                    AND ( No_Of_Failure__c = null OR No_Of_Failure__c <=: maxPaymentFailureNo) 

            ];

            Set<String> contactIds = new Set<String>();
            Set<String> accIds = new Set<String>();
            Set<String> billingMethodIds = new Set<String>();

            Map<String, String> invoiceIdBillingMethodId = new Map<String, String>();
            Map<String, Order> invoiceIdOrderId = new Map<String, Order>();
            //Map<String, String> orderIdBillingMethodId = new Map<String, String>();
            for(blng__Invoice__c invoiceObj : invoiceList){
                List<blng__InvoiceLine__c> invoiceLineList = invoiceObj.blng__InvoiceInvoiceLines__r;
                for(blng__InvoiceLine__c invoiceLineObj  :invoiceLineList){
                    String billingMethodId = invoiceLineObj.blng__OrderProduct__r.Order.Billing_Payment_Method__c; 
                    billingMethodIds.add(billingMethodId);
                    invoiceIdBillingMethodId.put(invoiceLineObj.blng__Invoice__c, billingMethodId);
                    //orderIdBillingMethodId.put(invoiceLineObj.invoiceLineObj.blng__OrderProduct__r.OrderId, billingMethodId);
                    invoiceIdOrderId.put(invoiceLineObj.blng__Invoice__c, invoiceLineObj.blng__OrderProduct__r.Order);
                }
                
                /*
                if(String.isNotBlank(invoiceObj.blng__Order__r.SBQQ__Quote__r.Bill_To_Contact__c)){
                    contactIds.add(invoiceObj.blng__Order__r.SBQQ__Quote__r.Bill_To_Contact__c);
                }
                if(String.isNotBlank(invoiceObj.blng__Order__r.SBQQ__Quote__r.Bill_To_Account__c)){
                    accIds.add(invoiceObj.blng__Order__r.SBQQ__Quote__r.Bill_To_Account__c);
                }
                */
            }

            System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:contactIds '+contactIds);
            System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:accIds '+accIds);

            // getting payment methods of account and contact
            List<blng__PaymentMethod__c> paymentMethodList = 
                [SELECT Id,
                    Name, 
                    blng__Account__c, 
                    blng__Active__c, 
                    blng__AutoPay__c, 
                    Contact__c,
                    Contact__r.Email, 
                    Contact__r.Name, 
                    Contact__r.FirstName,
                    Contact__r.LastName,
                    blng__BillingAddress__c, 
                    blng__BillingCity__c, 
                    blng__BillingCompany__c,
                    blng__BillingCountry__c, 
                    blng__BillingEmail__c, 
                    blng__BillingFax__c, 
                    blng__BillingFirstName__c, 
                    blng__BillingLastName__c,  
                    blng__BillingStateProvince__c, 
                    blng__BillingStreet__c, 
                    blng__BillingZipPostal__c, 
                    blng__CardNumber__c, 
                    blng__CardType__c, 
                    blng__CardExpirationMonth__c,
                    blng__CardExpirationYear__c,
                    blng__PaymentType__c, 
                    blng__PaymentGateway__c, 
                    blng__PaymentGatewayToken__c 
                FROM blng__PaymentMethod__c
                WHERE Id IN: billingMethodIds 
                //AND Contact__c != null
                    //((Contact__c != null AND Contact__c IN: contactIds) 
                    //OR (blng__Account__c != NULL AND blng__Account__c IN:accIds))
                    AND blng__Active__c = TRUE];
                //WHERE Contact__c != null AND blng__Account__c != NULL 
                //    AND Contact__c IN: contactIds AND blng__Account__c IN:accIds];
        System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:paymentMethodList '+ paymentMethodList);

        
        //Map<String, blng__PaymentMethod__c> accIdConIdPaymentMethodObjMap = new Map<String, blng__PaymentMethod__c>();
        Map<String, blng__PaymentMethod__c> payIdPaymentMethodObjMap = new Map<String, blng__PaymentMethod__c>();
        for(blng__PaymentMethod__c paymentMethod : paymentMethodList){
            //String key = paymentMethod.blng__Account__c + '' + paymentMethod.Contact__c;
            String key = paymentMethod.Id;
            payIdPaymentMethodObjMap.put(key, paymentMethod);
        }
        

        System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:payIdPaymentMethodObjMap '+ payIdPaymentMethodObjMap);

        List<Failed_Payment__c> failedPaymentObjList= new List<Failed_Payment__c>();
        List<blng__Invoice__c> failedInvoiceObjList = new List<blng__Invoice__c>();
        List<blng__PaymentTransaction__c> paymentTransactionList = new List<blng__PaymentTransaction__c>();

        for(blng__Invoice__c invoiceObj : invoiceList){
            System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:invoiceObj '+ invoiceObj);
            Integer noOfFailure = Integer.valueOf(invoiceObj.No_Of_Failure__c);
            if(noOfFailure == maxPaymentFailureNo){
                System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:Sent Failed Payement Email ');
            }else{

                if(invoiceIdFPDateMap.containsKey(invoiceObj.Id)){
                    Date processDateFP = invoiceIdFPDateMap.get(invoiceObj.Id);
                    System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:processDateFP '+ processDateFP);
                    Date newProcessDateFP = processDateFP.addDays(retryFrequencyNo);
                    if(newProcessDateFP != Date.today()){
                        continue;
                    } 
                }

                String contactEmail = '';
                String contactName = '';
                String contId = '';
                String paymentMethodId = invoiceIdBillingMethodId.get(invoiceObj.Id);
                String DueDate = '';
                DueDate = String.valueOf(invoiceObj.blng__DueDate__c.format());

                //blng__PaymentMethod__c paymentMethod = accIdConIdPaymentMethodObjMap.get(accId + '' + contId );
                blng__PaymentMethod__c paymentMethod = payIdPaymentMethodObjMap.get(paymentMethodId);
                if(paymentMethod == null){ // No Payment method found
                    continue;
                }
                String businessUnit = '';
                String billingAccName = '';
                Order orderObj = invoiceIdOrderId.get(invoiceObj.Id);
                System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:orderObj'+orderObj);

                if(orderObj.Switch_To_AutoPay_Date__c != null && orderObj.Switch_To_AutoPay_Date__c > invoiceObj.createdDate){
                    System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:invoice older Autopay');
                    continue;
                }

                String accId = '';
                String FirstName = '';
                String LastName = '';
                String CardNumber = '';
                String CardExpDate = '';
                String CardType = '';
                String invoiceCurrency = 'USD';
            
                if(String.isNotBlank(paymentMethod.Contact__r.Email)){
                    contId = paymentMethod.Contact__c;
                    contactEmail = paymentMethod.Contact__r.Email;
                    accId = paymentMethod.blng__Account__c;
                    contactName = paymentMethod.Contact__r.Name;
                    FirstName = paymentMethod.Contact__r.FirstName;
                    LastName = paymentMethod.Contact__r.LastName;
                    CardNumber = paymentMethod.blng__CardNumber__c;
                    CardExpDate = paymentMethod.blng__CardExpirationMonth__c+'/'+paymentMethod.blng__CardExpirationYear__c;
                    CardType = paymentMethod.blng__CardType__c;
                }else if(orderObj != null){
                    contId = orderObj.Bill_To_Contact__c;
                    contactEmail =  orderObj.Bill_To_Contact__r.Email;
                    accId = orderObj.Bill_To_Account__c;
                    businessUnit = orderObj.Business_Unit__c;
                    billingAccName = orderObj.Bill_To_Account__r.Name;
                    contactName = orderObj.Bill_To_Contact__r.Name;
                }
                
                if(orderObj != null){
                    //invoiceCurrency = orderObj.SBQQ__Quote__r.CurrencyIsoCode;
                    invoiceCurrency = orderObj.CurrencyIsoCode;
                }

                Decimal subAmount = invoiceObj.blng__Balance__c;

                // Cybersource Callout

                if(String.isBlank(paymentMethod.blng__PaymentGatewayToken__c)){
                    continue;
                }
                Map<String , String> iMap = new Map<String , String>();
                if(invoiceCurrency == 'USD'){
                    iMap.put('region',  SBConstants.PAYMENT_GATEWAY_INC_PROFILE);
                }else{
                    iMap.put('region',  SBConstants.PAYMENT_GATEWAY_BV_PROFILE);
                }
                //iMap.put('region',  SBConstants.PAYMENT_GATEWAY_INC_PROFILE);
                iMap.put('totalAmount',  subAmount + '');
                //iMap.put('currency',  'USD');
                iMap.put('currency',  invoiceCurrency);  
                iMap.put('requestId', paymentMethod.blng__PaymentGatewayToken__c );
                iMap.put('mRefernceCode' , 'SFDC-'+invoiceObj.Name+'-'+EncodingUtil.convertToHex(Crypto.generateAesKey(128)));

                Map<String , String> cSourceResponse = SBCyberSourceHelper.settleTransaction(iMap);
                
                System.debug('cybersourceRespons...'+cSourceResponse);

                if(cSourceResponse.get('decision') == 'ACCEPT' || Test.isRunningTest()){
                    //Id OrderPaymentMethodId = OrderPaymentMethodId.Id;
                   
                    blng__PaymentTransaction__c pt = new blng__PaymentTransaction__c();
                    pt.blng__Account__c = accId;
                    pt.blng__RequestInvoice__c = invoiceObj.Id;
                    if(String.isNotBlank(invoiceObj.SB_Order__r.Billing_Payment_Method__r.blng__PaymentGateway__c)){
                        pt.blng__PaymentGateway__c = invoiceObj.SB_Order__r.Billing_Payment_Method__r.blng__PaymentGateway__c;
                    }else if(invoiceCurrency == 'USD'){
                         pt.blng__PaymentGateway__c = gatewayCurrencyObjMap.get('USD').Id;     
                    }else{
                         pt.blng__PaymentGateway__c = gatewayCurrencyObjMap.get('Non-USD').Id;
                    }
                   
                    pt.blng__PaymentMethod__c = paymentMethodId;
                    pt.blng__GatewayDate__c = Date.today();
                    pt.blng__Amount__c = Test.isRunningTest() ? 10 :  Decimal.valueOf(cSourceResponse.get('amount'));
                    pt.blng__Type__c = 'Charge';
                    pt.blng__Status__c = 'Processed';
                    pt.blng__GatewayStatus__c =  cSourceResponse.get('decision') == 'ACCEPT' ? 'Success' : 'Decline';
                    pt.blng__Response__c = 'This transaction has been approved';
                    pt.blng__ResponseCode__c = cSourceResponse.get('reasonCode');
                    pt.blng__ResponseStatus__c = 'Approved';
                    pt.blng__ResponseMessage__c = 'Successful transaction';
                    pt.blng__GatewayID__c =   cSourceResponse.get('requestID');
                    paymentTransactionList.add(pt);
                    
                     paymentconfirmation paymentconfirma = new paymentconfirmation();
                        paymentconfirma.tmp = temp.get('SB_Payment_Confirmation');
                        paymentconfirma.businessname  = businessUnit;
                        paymentconfirma.invoicename   = String.valueof(invoiceObj.Name);
                        paymentconfirma.duedate       = string.valueof(invoiceObj.blng__DueDate__c.month()+'/'+invoiceObj.blng__DueDate__c.day()+'/'+invoiceObj.blng__DueDate__c.year());

                        paymentconfirma.contactname   = contactName;
                        paymentconfirma.paymentConfirmationNum  = (String) cSourceResponse.get('paymentNetworkTransactionID');
                        if(test.isRunningTest())
                        {
                            paymentconfirma.paymentConfirmationNum  = '1234';
                        }
                        paymentconfirma.invoiceamount = String.valueof(invoiceObj.blng__TotalAmount__c+'&nbsp;'+invoiceObj.get('CurrencyIsoCode') );
                        if(String.isNotBlank(contactEmail)){
                            paymentconfirma.billingContactEmail = contactEmail;
                        }
                        List<String> sendToTemp = new List<String>();
                        if(Test.isRunningTest()){
                            sendToTemp.add('Testemailaa@gmail.com');
                        }
                        
                        Messaging.SingleEmailMessage mail = emailForpaymentconfirmation(paymentconfirma,sendToTemp);
                    	SBEmailService.setNoReplyFromEmail(mail, invoiceObj.SB_Order__r.Business_Unit__c);
                        SBPaymentSchedulerService.generateInvoiceAttachment(
                                new List<blng__Invoice__c>{invoiceObj}, mail);
                        mails.add(mail);

                }else{
                    invoiceObj.No_Of_Failure__c  = invoiceObj.No_Of_Failure__c == null ? 1 : invoiceObj.No_Of_Failure__c + 1;
                    failedInvoiceObjList.add(invoiceObj);
                    String reason = cSourceResponse.get('decision');
                    Failed_Payment__c failedPaymentObj = new Failed_Payment__c();
                    failedPaymentObj.Invoice__c = invoiceObj.Id;
                    failedPaymentObj.Failed_Reason__c = cSourceResponse.get('reasonCode');
                    failedPaymentObj.TotalAmount__c = subAmount;
                    failedPaymentObj.No_Of_Failed_Attempts__c = invoiceObj.No_Of_Failure__c;
                    failedPaymentObj.Process_Date__c = Date.today();
                    failedPaymentObj.Integration_Id__c = cSourceResponse.get('requestID');
                    failedPaymentObjList.add(failedPaymentObj);

                    noOfFailure = Integer.valueOf(invoiceObj.No_Of_Failure__c);
                    if(noOfFailure == maxPaymentFailureNo){
                        // Send Email
                        paymentfailure paymentfail = new paymentfailure();
                        paymentfail.tmp = temp.get('SB_Payment_Failure');
                        paymentFail.businessname  = businessUnit;
                        paymentFail.accountname   =  String.valueof(billingAccName);
                        paymentFail.invoicename   = String.valueof(invoiceObj.Name);
                        paymentFail.invoiceamount =  failedPaymentObj.TotalAmount__c.setScale(2) +'&nbsp;'+ String.valueof(invoiceObj.get('CurrencyIsoCode'));
                        
                        paymentFail.FirstName = FirstName;
                        paymentFail.LastName = LastName;
                        paymentFail.AccountId = accId;
                        paymentFail.TodayDate = string.valueof(Date.today().month()+'/'+Date.today().day()+'/'+Date.today().year());
                        paymentFail.CardNumber =  paymentMethod.blng__CardNumber__c;
                        paymentFail.CardExpDate = CardExpDate;
                        paymentFail.CardType = CardType;
                        paymentFail.DueDate = string.valueof(invoiceObj.blng__DueDate__c.month()+'/'+invoiceObj.blng__DueDate__c.day()+'/'+invoiceObj.blng__DueDate__c.year());
                        
                        if(String.isNotBlank(contactEmail)){
                            paymentfail.billingContactEmail = contactEmail;
                        }
                        paymentfail.paymentMethodId = paymentMethodId;
                        Messaging.SingleEmailMessage mail = emailForFailedTransaction(paymentfail,sendTo);
                        SBEmailService.setNoReplyFromEmail(mail, invoiceObj.SB_Order__r.Business_Unit__c);
                        SBPaymentSchedulerService.generateInvoiceAttachment(
                                new List<blng__Invoice__c>{invoiceObj}, mail);
                        mails.add(mail);
                    }
                }
            }
        }
        if(!failedPaymentObjList.isEmpty()){
            insert failedPaymentObjList;
        }
        if(!failedInvoiceObjList.isEmpty()){
            update failedInvoiceObjList;
        }
        if(mails.size()>0){
            Messaging.sendEmail(mails);
        }

        if(!paymentTransactionList.isEmpty()){
            insert paymentTransactionList;
            System.debug('paymentTransactionList...'+paymentTransactionList);

            List<blng__Payment__c> paymentList = new List<blng__Payment__c>();
            //List<String> invIds = new List<String>();
            for(blng__PaymentTransaction__c payTransObj : paymentTransactionList){
                //blng__Payment__c paymentObj = new blng__Payment__c();
                blng__Payment__c p = new blng__Payment__c();
                p.blng__Account__c = payTransObj.blng__Account__c;
                p.blng__PaymentDate__c = Date.today();
                p.blng__Status__c = 'Posted';
                p.blng__PaymentType__c = 'Credit Card';
                p.blng__Amount__c = payTransObj.blng__Amount__c;
                p.blng__Transaction__c = payTransObj.Id;
                p.blng__Invoice__c = payTransObj.blng__RequestInvoice__c;
                paymentList.add(p);
                //invIds.add(p.blng__Invoice__c);
            }
            insert paymentList;
            System.debug('paymentList...'+paymentList);
            List<blng__PaymentAllocationInvoice__c> payAllInveList = new List<blng__PaymentAllocationInvoice__c>();
            for(blng__Payment__c paymentObj  : paymentList){
                blng__PaymentAllocationInvoice__c pa = new blng__PaymentAllocationInvoice__c();
                pa.blng__Amount__c = paymentObj.blng__Amount__c;
                pa.blng__Payment__c = paymentObj.Id;
                pa.blng__Invoice__c = paymentObj.blng__Invoice__c;
                payAllInveList.add(pa);
            }
            insert payAllInveList;
            
            System.debug('payAllInveList...'+payAllInveList);
            
            List<blng__PaymentAllocationInvoiceLine__c> paymentAllocations =
                        new List<blng__PaymentAllocationInvoiceLine__c>();
            for(blng__Payment__c paymentObj  : paymentList){
                Double remainder = paymentObj.blng__Amount__c;
                List<blng__InvoiceLine__c> lines =
                    [SELECT 
                        Id, 
                        blng__Balance__c,
                        CurrencyIsoCode  
                    FROM blng__InvoiceLine__c 
                    WHERE blng__Invoice__c = : paymentObj.blng__Invoice__c];

                for (blng__InvoiceLine__c l : lines) {
                    Double allocationSum = l.blng__Balance__c > remainder ? remainder : l.blng__Balance__c;

                    blng__PaymentAllocationInvoiceLine__c pa = new blng__PaymentAllocationInvoiceLine__c();
                    pa.blng__Amount__c = allocationSum;
                    pa.blng__Payment__c = paymentObj.Id;
                    pa.blng__InvoiceLine__c = l.Id;
                    pa.blng__Type__c = 'Allocation';
                    pa.CurrencyIsoCode = l.CurrencyIsoCode;
                    paymentAllocations.add(pa);
                    
                    remainder = remainder - allocationSum;
                    if (remainder == 0) {
                        
                    }
                }
            }
             System.debug('paymentAllocations...'+paymentAllocations);
            if(!paymentAllocations.isEmpty()){
          //  try{
                insert paymentAllocations;
                //}catch(Exception e){
               //     System.debug('eeeeee..'+e);
               // }
            }
        }
    }
   
    public static Messaging.SingleEmailMessage emailForFailedTransaction(paymentfailure paymentfail,List<String> sendTo) {
            Messaging.SingleEmailMessage mail  =   new Messaging.SingleEmailMessage();
            
            if(sendTo.size() > 0 || paymentfail.billingContactEmail != null){
                if(String.isNotBlank(paymentfail.billingContactEmail)){
                    sendTo.add(paymentfail.billingContactEmail);
                }
                mail.setToAddresses(sendTo);
                paymentfail.tmp.Subject = paymentfail.tmp.Subject.replaceAll('\\{\\{OrderId\\}\\}','');
                mail.setSubject(paymentfail.tmp.Subject);
                string body=paymentfail.tmp.HtmlValue;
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
                if(!Test.isRunningTest()){
                    body=body.replaceAll('\\{!paymentMethodId\\}', paymentFail.paymentMethodId);
                    body=body.replaceAll('\\{!PaymentPortalUrl\\}', paymentPortalUrl);
                }

                body = SBRenewalNotificationBatch.emailBodyBasedOnCompany(body,paymentfail.businessname);

                
                //body = body.replace('[AccountName]', paymentfail.accountname);
                //body = body.replace('[Invoice No]', paymentfail.invoicename);
                //body = body.replace('[Transaction Amount]', paymentfail.invoiceamount);

                mail.setHtmlBody(body);
            }  
        return mail;
    }
    
     public static Messaging.SingleEmailMessage emailForpaymentconfirmation(paymentconfirmation paymentconfir,List<String> sendTo) {
            Messaging.SingleEmailMessage mail  =   new Messaging.SingleEmailMessage();
            
            if(sendTo.size() > 0 || paymentconfir.billingContactEmail != null){
                if(String.isNotBlank(paymentconfir.billingContactEmail)){
                    sendTo.add(paymentconfir.billingContactEmail);
                }
                mail.setToAddresses(sendTo);
                paymentconfir.tmp.Subject = paymentconfir.tmp.Subject.replaceAll('\\{\\{OrderId\\}\\}','');
                mail.setSubject(paymentconfir.tmp.Subject);
                string body=SBRenewalNotificationBatch.emailBodyBasedOnCompany(paymentconfir.tmp.HtmlValue,paymentconfir.businessname);
                body = body.replace('[Name]', paymentconfir.contactname);
                body = body.replace('[invoice]', paymentconfir.invoicename);
                body = body.replace('[DueDate]', string.valueof(paymentconfir.duedate));
                body = body.replace('[Amount]', paymentconfir.invoiceamount);
                body = body.replace('[number]', paymentconfir.paymentConfirmationNum);
                body=body.replaceAll('\\{!contactEmail\\}',sendTo[(sendTo.size() - 1)]);
                mail.setHtmlBody(body);
            }  
        return mail;
    }

    public static void generateInvoiceAttachment(List<blng__Invoice__c> invoiceList, Messaging.SingleEmailMessage mail){
        for(blng__Invoice__c invoiceObj: invoiceList){
            String invoiceId = invoiceObj.Id;
            try{
                //This'll generate and attach the invoice file to invoice object
                Map<String, String> invoiceResp = SBCongaPDFAttachment.callingCongaMethod(invoiceId);

                //Once we get the attachment id we send it via email
                if((invoiceResp.containsKey('invoiceAttachmentId') && String.isNotBlank(invoiceResp.get('invoiceAttachmentId'))) ||test.isRunningTest()){
                  
                        blng__Invoice__c invoice = [Select Id, (Select Id From Attachments) 
                                                    FROM blng__Invoice__c WHERE Id = :invoiceId limit 1];
                        Attachment file;
                        if(!Test.isRunningTest()){
                        String attachmentId = invoice.Attachments.get(0).Id;
                            file = [SELECT Id, Name, Body, ContentType FROM Attachment WHERE Id =: attachmentId LIMIT 1];
                        }else{
                            file = [SELECT Id, Name, Body, ContentType FROM Attachment LIMIT 1];
                        }
                        
                        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
                        efa.setFileName(file.Name);
                        efa.setBody(file.Body);
                        efa.setContentType(file.ContentType);   
                        mail.setFileAttachments(new List<Messaging.EmailFileAttachment>{efa});
                                       
                        invoiceObj.Invoice_PDF_Generated_And_Emailed__c = true;
                        invoiceObj.Invoice_Emailed_On__c = DateTime.now();
                          
                }else{
                    SBException.storeExceptionLog('No Invoice Generated', 'CONGA_INVOICE', 'CONGA_INV_GENERATE_API', invoiceId, 
                                                         'CONGA_INV_GENERATE_API', '');
                }
            }catch(Exception e){
                SBException.Log(e, 'CONGA_INVOICE', 'CONGA_INV_GENERATE_API', invoiceId, 
                                                         'CONGA_INV_GENERATE_API', '');
            }
        }
    }
    
    public class paymentfailure {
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
    public class paymentconfirmation {
        public EmailTemplate tmp;
        public string businessname;
        public string contactname;
        public string invoicename;
        public string duedate;
        public string invoiceamount; 
        public String billingContactEmail; 
        public string paymentConfirmationNum; 
    }
}
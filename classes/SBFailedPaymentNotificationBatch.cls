global with sharing class SBFailedPaymentNotificationBatch implements Database.Batchable<sObject>,Database.AllowsCallouts {
    List<String> failedPaymentIds = new List<String>();

    global SBFailedPaymentNotificationBatch(){}
    global SBFailedPaymentNotificationBatch(List<String> failedPaymentIds){
        this.failedPaymentIds = failedPaymentIds;
    }

    String query = 'SELECT Id,Name,Invoice__c '+
        ' FROM Failed_Payment__c'+
        ' WHERE Process_Date__c = TODAY ';
        //' WHERE id IN: testIds';

    public Database.QueryLocator start(Database.BatchableContext BC){
        if(!failedPaymentIds.isEmpty()){
            query += ' AND Id IN:failedPaymentIds';
        }
        System.debug('SBFailedPaymentNotificationBatch:start:query: '+ query);
        return Database.getQueryLocator(query);
    }
   
    public void execute(Database.BatchableContext BC, List<sObject> scope){
        System.debug('SBFailedPaymentNotificationBatch:execute:scope: '+ scope);
        List<String> failedPaymentIds = new List<String>();
        Set<String> invoiceIds = new Set<String>();
        for(Failed_Payment__c s : (List<Failed_Payment__c>) scope){
            failedPaymentIds.add(s.Id); 
            invoiceIds.add(s.Invoice__c);
        }

        List<Failed_Payment__c> failedPaymentList = [
            SELECT
                Id,
                Invoice__c,
                Invoice__r.Name,
                Invoice__r.blng__DueDate__c,
                Failed_Reason__c,
                TotalAmount__c,
                No_Of_Failed_Attempts__c,
                Process_Date__c,
                Integration_Id__c,
                Invoice__r.CurrencyIsoCode
                FROM Failed_Payment__c
                WHERE Id IN: failedPaymentIds
        ];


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
                    blng__Balance__c,
                    Invoice_PDF_Generated_And_Emailed__c,
                    Invoice_Emailed_On__c,  
             		SB_Order__r.Business_Unit__c,
                    (SELECT Id,
                            blng__Invoice__c,
                            blng__OrderProduct__r.OrderId,
                            blng__OrderProduct__r.Order.Auto_Payment__c,
                            blng__OrderProduct__r.Order.Billing_Payment_Method__c,
                            blng__OrderProduct__r.Order.Bill_To_Contact__c,
                            blng__OrderProduct__r.Order.Bill_To_Contact__r.Email,
                            blng__OrderProduct__r.Order.Bill_To_Account__c,
                            blng__OrderProduct__r.Order.Business_Unit__c,
                            blng__OrderProduct__r.Order.Bill_To_Account__r.Name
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
                    WHERE Id IN: invoiceIds 
            ];
        
        Map<String, String> invoiceIdBillingMethodId = new Map<String, String>();
        Map<String, Order> invoiceIdOrderId = new Map<String, Order>();
        Set<String> billingMethodIds = new Set<String>();
        Map<String, blng__Invoice__c> invoiceIdObjMap = new  Map<String, blng__Invoice__c>();
        for(blng__Invoice__c invoiceObj : invoiceList){
            invoiceIdObjMap.put(invoiceObj.Id, invoiceObj);
            List<blng__InvoiceLine__c> invoiceLineList = invoiceObj.blng__InvoiceInvoiceLines__r;
            for(blng__InvoiceLine__c invoiceLineObj  :invoiceLineList){
                String billingMethodId = invoiceLineObj.blng__OrderProduct__r.Order.Billing_Payment_Method__c; 
                billingMethodIds.add(billingMethodId);
                invoiceIdBillingMethodId.put(invoiceLineObj.blng__Invoice__c, billingMethodId);
                invoiceIdOrderId.put(invoiceLineObj.blng__Invoice__c, invoiceLineObj.blng__OrderProduct__r.Order);
            }
        }

        List<blng__PaymentMethod__c> paymentMethodList = 
            [SELECT Id,
                Name, 
                blng__Account__c, 
                blng__Active__c, 
                blng__AutoPay__c, 
                Contact__c,
                Contact__r.FirstName,
                Contact__r.LastName,
                Contact__r.Email, 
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
            WHERE Id IN: billingMethodIds AND blng__Active__c = TRUE];
        
        Map<String, blng__PaymentMethod__c> payIdPaymentMethodObjMap = new Map<String, blng__PaymentMethod__c>();
        for(blng__PaymentMethod__c paymentMethod : paymentMethodList){
            String key = paymentMethod.Id;
            payIdPaymentMethodObjMap.put(key, paymentMethod);
        }


        List<Messaging.SingleEmailMessage> mails =   new List<Messaging.SingleEmailMessage>();
        EmailTemplate tmp = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'SB_Payment_Failure'];

        for(Failed_Payment__c failedPaymentObj : failedPaymentList){
            String invoiceId = failedPaymentObj.Invoice__c;
            blng__Invoice__c invoiceObj = invoiceIdObjMap.get(invoiceId);
            String contactEmail = '';
            String contId = '';
            String DueDate = '';
            DueDate = String.valueOf(failedPaymentObj.Invoice__r.blng__DueDate__c.format());
            String paymentMethodId = invoiceIdBillingMethodId.get(invoiceId);

            blng__PaymentMethod__c paymentMethod = payIdPaymentMethodObjMap.get(paymentMethodId);
            if(paymentMethod == null){ // No Payment method found
                continue;
            }
            String businessUnit = '';
            String billingAccName = '';
            Order orderObj = invoiceIdOrderId.get(invoiceId);
            String FirstName = '';
            String LastName = '';
            String CardNumber = '';
            String CardExpDate = '';
            String CardType = '';
            System.debug('SBPaymentSchedulerService:paidTodaysPendingInvoices:orderObj'+orderObj);
            String accId = '';
            
            if(String.isNotBlank(paymentMethod.Contact__r.Email)){
                contId = paymentMethod.Contact__c;
                contactEmail = paymentMethod.Contact__r.Email;
                accId = paymentMethod.blng__Account__c;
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
            }


            // Send Email
            List<String> sendTo = new List<String>();
            SBFailedPaymentNotificationService.PaymentFailure paymentFail = new SBFailedPaymentNotificationService.PaymentFailure();
            paymentFail.tmp = tmp;
            paymentFail.businessname  = businessUnit;
            paymentFail.accountname   = billingAccName;
            paymentFail.invoicename   = String.valueof(failedPaymentObj.Invoice__r.Name);
            paymentFail.invoiceamount =  failedPaymentObj.TotalAmount__c.setScale(2) +'&nbsp;'+ String.valueof(failedPaymentObj.Invoice__r.get('CurrencyIsoCode'));
            paymentFail.FirstName = FirstName;
            paymentFail.LastName = LastName;
            paymentFail.AccountId = accId;
            paymentFail.TodayDate = string.valueof(Date.today().month()+'/'+Date.today().day()+'/'+Date.today().year());
            paymentFail.CardNumber =  paymentMethod.blng__CardNumber__c;
            paymentFail.CardExpDate = CardExpDate;
            paymentFail.CardType = CardType;
            paymentFail.DueDate = DueDate;
            paymentFail.paymentMethodId = paymentMethodId;
            if(String.isNotBlank(contactEmail)){
                sendTo.add(contactEmail);
                //sendTo.add('rishu.garg@quest.com');
            }
            if(Test.isRunningTest()){
                sendTo.add('test@quest.com');
            }
            Messaging.SingleEmailMessage mail = SBFailedPaymentNotificationService.emailForFailedPayment(paymentFail,sendTo);
            SBEmailService.setNoReplyFromEmail(mail, invoiceObj.SB_Order__r.Business_Unit__c);
            SBPaymentSchedulerService.generateInvoiceAttachment(
                    new List<blng__Invoice__c>{invoiceObj}, mail);
            mails.add(mail);
        }
        if(!mails.isEmpty()){
            Messaging.sendEmail(mails);
        }
    }
   
    public void finish(Database.BatchableContext BC){} 
}
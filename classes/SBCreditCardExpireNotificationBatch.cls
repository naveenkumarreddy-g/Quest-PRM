global with sharing class SBCreditCardExpireNotificationBatch implements Database.Batchable<sObject> {
    
    List<String> paymentMethodIds = new List<String>();
    global SBCreditCardExpireNotificationBatch(){}
    global SBCreditCardExpireNotificationBatch(List<String> paymentMethodIds){
        this.paymentMethodIds = paymentMethodIds;
    }

    public Date expirationDate = SBCreditCardExpireNotificationBatch.getCardExpirationData();

    String query = 'SELECT Id,Name'+
        ' FROM blng__PaymentMethod__c'+
        ' WHERE blng__Active__c = true AND Contact__c != null';
        //' (Expiration_Date__c > TODAY AND Expiration_Date__c <=: expirationDate) AND id=:testId ';
        //' WHERE id IN: testIds';

    public Database.QueryLocator start(Database.BatchableContext BC){
        if(!Test.isRunningTest())
            query += ' AND (Expiration_Date__c > TODAY AND Expiration_Date__c <=: expirationDate)';
        
        if(!paymentMethodIds.isEmpty()){
            query += ' AND Id IN: paymentMethodIds';
        }
        System.debug('SBCreditCardExpireNotificationBatch:start:query: '+ query);
        System.debug('expirationDate:start:expirationDate: '+ expirationDate);
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<sObject> scope){
        System.debug('SBCreditCardExpireNotificationBatch:execute:scope: '+ scope);

        List<String> paymentMethodIds = new List<String>();
        for(blng__PaymentMethod__c s : (List<blng__PaymentMethod__c>) scope){
            paymentMethodIds.add(s.Id); 
        }
        
        List<blng__PaymentMethod__c> paymentMethodList = 
            [SELECT Id,
                Name, 
                blng__Account__c, 
                blng__Active__c, 
                blng__AutoPay__c, 
                Contact__c,
                Contact__r.Email, 
                Contact__r.Name,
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
                blng__CardType__c, 
                blng__PaymentType__c, 
                Expiration_Date__c,
                blng__CardNumber__c,
                Next_Expiration_Notification_Date__c
            FROM blng__PaymentMethod__c
            WHERE Id IN: paymentMethodIds];

        List<Messaging.SingleEmailMessage> mails =   new List<Messaging.SingleEmailMessage>();
        EmailTemplate tmp = [Select id,body,Subject,HtmlValue from EmailTemplate where developerName = 'SB_Credit_Card_Expire'];

        Date expDate = getCardExpirationData();

        List<blng__PaymentMethod__c> updatablePaymentMethodObjs = new List<blng__PaymentMethod__c>();
        for(blng__PaymentMethod__c paymentMethodObj : paymentMethodList){
            Date paymentMethodExpDate = paymentMethodObj.Expiration_Date__c;
            Date todayDate = Date.today();
            if(paymentMethodObj.Next_Expiration_Notification_Date__c == null){
                paymentMethodObj.Next_Expiration_Notification_Date__c =todayDate;
            }

            if(paymentMethodObj.Next_Expiration_Notification_Date__c == todayDate){
                // Send Email
                List<String> sendTo = new List<String>();

                SBCreditCardExpireNotificationService.CardExpire cardExpireObj = new SBCreditCardExpireNotificationService.CardExpire();
                cardExpireObj.tmp = tmp;
                cardExpireObj.businessname  = 'Quest';
                cardExpireObj.FirstName   = paymentMethodObj.Contact__r.Name;
                cardExpireObj.accountid   = paymentMethodObj.blng__Account__c;
                cardExpireObj.CardNumber   = paymentMethodObj.blng__CardNumber__c;
                cardExpireObj.CardExpDate   = string.valueof(paymentMethodObj.Expiration_Date__c.month()+'/'+paymentMethodObj.Expiration_Date__c.day()+'/'+paymentMethodObj.Expiration_Date__c.year());
                String contactEmail = paymentMethodObj.Contact__r.Email;
                if(String.isNotBlank(contactEmail)){
                    sendTo.add(contactEmail);
                    //sendTo.add('rishu.garg@quest.com');
                }
                if(Test.isRunningTest()){
                    sendTo.add('test@quest.com');
                }
                mails.add(SBCreditCardExpireNotificationService.emailForExpiredCard(cardExpireObj,sendTo));
                paymentMethodObj.Next_Expiration_Notification_Date__c = paymentMethodObj.Next_Expiration_Notification_Date__c.addDays(3);
                updatablePaymentMethodObjs.add(paymentMethodObj);
            }
            
        }
        if(!updatablePaymentMethodObjs.isEmpty()){
            update updatablePaymentMethodObjs;
        }
        if(!mails.isEmpty()){
            Messaging.sendEmail(mails);
        }
    }
    
    public void finish(Database.BatchableContext BC){} 


    public static Date getCardExpirationData(){
        String cardExpirationDays  = SBSettingsHelper.fetchSBConstantValue(SBConstants.CARD_EXPIRATION_MODULE_NAME, SBConstants.CARD_EXPIRATION_DAYS);
        Date expirationDate = Date.today().addDays(Integer.valueOf(cardExpirationDays));
        return expirationDate;
    }
}
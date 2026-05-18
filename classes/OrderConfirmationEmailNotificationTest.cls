@IsTest
public class OrderConfirmationEmailNotificationTest {
    
     @testSetup
    static void setup(){
        
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),


            new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
            
        };
        insert triggerSwitch;
        //AccountTAHelper.skipTerritoryAssignment = true;
        OrderItemTriggerHandler.triggerEnabled = false;
        
        Account acc = SBSSTestUtils.createAccount();
        Contact con = SBSSTestUtils.createContact(acc.Id);
        Opportunity opp = SBSSTestUtils.createOpportunity(acc.Id);
        OpportunityContactRole oppContactRole = SBSSTestUtils.createOppContactRole(opp.Id, con.id);
        blng__BillingRule__c billingRule = SBSSTestUtils.createBillingRule();
        blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
        blng__RevenueRecognitionRule__c revRecRule = SBSSTestUtils.createRevenueRecognitionRule();
        Product2 product = SBSSTestUtils.createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
       // product.SBQQ__SubscriptionType__c='Renewable';
      //  update product;
        SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
        opp.SBQQ__Contracted__c = true;
        update opp;
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        OrderItem oi = SBSSTestUtils.createOrderItem(product.Id, order.Id, taxRule.Id);


        oi.SBQQ__QuoteLine__c = ql.Id;
        oi.SBQQ__DefaultSubscriptionTerm__c=12;
        oi.EndDate= oi.ServiceDate.adddays(300);
        update oi;
        order.Bill_To_Contact__c = con.Id;
        order.Ship_To_Contact__c = con.Id;
        order.SBQQ__Contracted__c = true;
        update order;
        
        
    }
        
        @istest 
        Public static void emailSenderNotificationTest()
        {
            Order orderRecord = [SELECT id,OpportunityId FROM Order Limit 1];
            Test.startTest();
            SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
                'NO_REPLY_EMAILS' => new List<SB_Constant__mdt>{
                    new SB_Constant__mdt(
                        MasterLabel = 'NO_REPLY_EMAIL_OI',
                        Value__c = 'no-reply@oneidentity.com'
                    ),
                        new SB_Constant__mdt(
                            MasterLabel = 'NO_REPLY_EMAIL_QUEST',
                            Value__c = 'no-reply@quest.com'
                        )
                }
            };
                OrderConfirmationEmailNotification.orderConfMapConstants = new Map<String, String>{
                    'ORDER_CONFIRMATION_EMAIL_CRITERIA' => 'Id != null',
                    'ORDER_CONFIRMATION_EMAIL_CRITERIA2' => ' '
                };
            OrderConfirmationEmailNotification.emailSenderNotification(new list<id>{orderRecord.id});
            RenewalOrderLinesController rolc = new RenewalOrderLinesController();
            rolc.InputOrderID = orderRecord.Id;
            rolc.GetRenewalOrderLines();
            SBQQ.TriggerControl.disable();
            orderRecord.Consolidate_Order_Confirmation_Email__c = true;
            update orderRecord;
            SBQQ.TriggerControl.enable();
            rolc.GetRenewalOrderLines();
            Test.stopTest();
            List<EmailMessage> emailMessageList = [SELECT Id,FromAddress, ToAddress,Subject,TextBody,relatedtoid FROM EmailMessage where relatedtoid=:orderRecord.OpportunityId];
            System.assertEquals(emailMessageList[0].relatedtoid, orderRecord.OpportunityId);
        }

}
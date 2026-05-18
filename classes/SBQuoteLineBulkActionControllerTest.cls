@istest
public class SBQuoteLineBulkActionControllerTest {
    
      @testSetup
    static void setup(){
        User user = SBSSTestUtils.createSysAdminUser();

        System.runAs(user){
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
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                 new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
                
            };
            insert triggerSwitch;
            
            OrderItemTriggerHandler.triggerEnabled = false;
            
            Account acc = SBSSTestUtils.createAccount();
            Contact con = SBSSTestUtils.createContact(acc.Id);
            Opportunity opp = SBSSTestUtils.createOpportunity(acc.Id);
            OpportunityContactRole oppContactRole = SBSSTestUtils.createOppContactRole(opp.Id, con.id);
            blng__BillingRule__c billingRule = SBSSTestUtils.createBillingRule();
            blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
            blng__RevenueRecognitionRule__c revRecRule = SBSSTestUtils.createRevenueRecognitionRule();
            Product2 product = SBSSTestUtils.createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
            product.Product_Type2__c = 'MAINTENANCE RENEWAL';
            product.Product_Group__c = 'ON DEMAND MIGRATION ADVANCED SUITE';
            update product;
            /*SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
            q.Order_Fulfillment_Type__c ='SAAS Only';
            update q;*/
             SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = Test.getStandardPricebookId(),
            Quote_Name__c = 'TestOrderQuote',
             Order_Fulfillment_Type__c ='SAAS Only',
            Siebel_Row_Id__c='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id,
            Business_Unit__c='One Identity'
        );
        insert q;
            SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
            opp.SBQQ__Contracted__c = true;
            update opp;
            Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
            OrderItem oi = SBSSTestUtils.createOrderItem(product.Id, order.Id, taxRule.Id);


            oi.SBQQ__QuoteLine__c = ql.Id;
            oi.SBQQ__DefaultSubscriptionTerm__c = 12;
            update oi;
            order.SBQQ__Contracted__c = true;
            update order;
            
            //Create Contract
            Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
            insert contract;
            
           
        }
         
    }

    @istest
    static void getQuoteLinesData()
    {
        test.startTest();
        SBQQ__Quote__c quote =[SELECT id from SBQQ__Quote__c limit 1];
        SBQQ__QuoteLine__c ql =[SELECT id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:quote.id LIMIT 1];
        ql.SBQQ__RequiredBy__c = null;
        ql.SBQQ__Bundle__c = true;
        update ql;
        Map<String,Object> reqData = new Map<String,Object>();
        reqData.put('quoteId',quote.id);
        reqData.put('opertaion','DATEANDAPPLYDISCOUNT');
        reqData.put('offset', 0);
        SBQuoteLineBulkActionController.getQuoteLinesData(JSON.serialize(reqData));
        test.stopTest();
    }
    
     @istest
    static void applyDiscount()
    {
        test.startTest();
        SBQQ__Quote__c quote =[SELECT id from SBQQ__Quote__c limit 1];
        SBQQ__QuoteLine__c ql =[SELECT id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:quote.id LIMIT 1];
       
        Map<String,Object> reqData = new Map<String,Object>();
        reqData.put('quoteId',quote.id);
        reqData.put('lineItemsIds',ql.id+',');
        reqData.put('quoteLineId',ql.id);
        reqData.put('discountValue',10);
        SBQuoteLineBulkActionController.applyDiscount(JSON.serialize(reqData));
        test.stopTest();
    }
    
    @istest
    static void applyDate()
    {
        test.startTest();
        SBQQ__Quote__c quote =[SELECT id from SBQQ__Quote__c limit 1];
        SBQQ__QuoteLine__c ql =[SELECT id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:quote.id LIMIT 1];
       
        Map<String,Object> reqData = new Map<String,Object>();
        reqData.put('quoteId',quote.id);
        reqData.put('lineItemsIds',ql.id+',');
        reqData.put('quoteLineId',ql.id);
        reqData.put('startDate',system.today());
        reqData.put('endDate',system.today().adddays(2));
        SBQuoteLineBulkActionController.applyDate(JSON.serialize(reqData));
        test.stopTest();
    }
     @istest
    static void addPPM()
    {
        test.startTest();
        SBQQ__Quote__c quote =[SELECT id from SBQQ__Quote__c limit 1];
        SBQQ__QuoteLine__c ql =[SELECT id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:quote.id LIMIT 1];
       
        Map<String,Object> reqData = new Map<String,Object>();
        reqData.put('quoteId',quote.id);
        reqData.put('lineItemsIds',ql.id+',');
        reqData.put('quoteLineId',ql.id);
        SBQuoteLineBulkActionController.addPPM(JSON.serialize(reqData));
        test.stopTest();
    }
    
     @istest
    static void bulkUpdate()
    {
        test.startTest();
        SBQQ__Quote__c quote =[SELECT id from SBQQ__Quote__c limit 1];
        SBQQ__QuoteLine__c ql =[SELECT id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:quote.id LIMIT 1];
       
        Map<String,Object> reqData = new Map<String,Object>();
        reqData.put('quoteId',quote.id);
        reqData.put('lineItemsIds',ql.id+',');
        reqData.put('quoteLineId',ql.id);        
        reqData.put('startDate',system.today());
        reqData.put('endDate',system.today().adddays(2));        
        reqData.put('discountValue',10);
        SBQuoteLineBulkActionController.bulkUpdate(JSON.serialize(reqData));
        test.stopTest();
    }

    @istest
    static void addPPMV1()
    {
        test.startTest();
        new SBQuoteLineBulkActionController();
        SBQQ__Quote__c quote =[SELECT id from SBQQ__Quote__c limit 1];
        SBQQ__QuoteLine__c ql =[SELECT id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:quote.id LIMIT 1];
       
        List<Product2> productList = [SELECT ID From Product2];
        SBQQ__QuoteLine__c ql1 = SBSSTestUtils.createQuoteLine(quote.Id, productList[0].Id);
        ql1.SBQQ__RequiredBy__c = ql.Id;
        ql1.Quote_Line_Type__c = 'Maintenance';
        update ql1;
        SBQQ__ProductOption__c p = SBTestDataFactory.createProductOption(productList[0].Id);
        Map<String,Object> reqData = new Map<String,Object>();
        reqData.put('quoteId',quote.id);
        reqData.put('lineItemsIds',ql.id+','+ ql1.id);
        reqData.put('quoteLineId',ql.id);
        SBQuoteLineBulkActionController.addPPM(JSON.serialize(reqData));
        test.stopTest();
    }
}
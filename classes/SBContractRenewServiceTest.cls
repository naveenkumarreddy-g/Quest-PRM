@istest
public class SBContractRenewServiceTest {
     
  @istest
    public static void queryContractsForRenewalTest()
    {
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
            
             Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
            );
          insert standardPricebook;
            
            Account acc = SBSSTestUtils.createAccount();
            Contact con = SBSSTestUtils.createContact(acc.Id);
            Opportunity opp = SBSSTestUtils.createOpportunity(acc.Id);
            OpportunityContactRole oppContactRole = SBSSTestUtils.createOppContactRole(opp.Id, con.id);
            blng__BillingRule__c billingRule = SBSSTestUtils.createBillingRule();
            blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
            blng__RevenueRecognitionRule__c revRecRule = SBSSTestUtils.createRevenueRecognitionRule();
            Product2 product = SBSSTestUtils.createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
            SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
            q.Merged_Quote_Id__c =q.id;
            update q;
            SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
            opp.SBQQ__Contracted__c = true;
            update opp;
            Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
            OrderItem oi = SBSSTestUtils.createOrderItem(product.Id, order.Id, taxRule.Id);


            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            order.SBQQ__Contracted__c = true;
            update order;
            
            Contract contr= new Contract();
            contr.AccountId = acc.id;
            contr.Status    = 'Draft';
            contr.StartDate = system.today();
            contr.EndDate   = system.today().addyears(1);
            contr.ContractTerm= 12;
            contr.SBQQ__Quote__c= q.id;
            contr.SBQQ__Order__c= order.id;
            contr.SBQQ__Opportunity__c= opp.id;
            contr.Ship_To_Contact__c= con.id;
            contr.Bill_To_Contact__c= con.id;
            contr.Bill_To_Account__c= acc.id;
            contr.Ship_To_Account__c= acc.id;
            contr.Pricebook2Id = standardPricebook.id;
            contr.SBQQ__AmendmentPricebookId__c = standardPricebook.id;
            contr.SBQQ__RenewalPricebookId__c = standardPricebook.id;
            insert contr;
            
            SBQQ__Subscription__c subsc = new SBQQ__Subscription__c();
            subsc.SBQQ__Contract__c =contr.id;
            subsc.SBQQ__QuoteLine__c = ql.id;
            subsc.SBQQ__Account__c =acc.id;
            subsc.SBQQ__Product__c =product.id;
            subsc.SBQQ__SubscriptionStartDate__c =system.today();
            subsc.SBQQ__Quantity__c =1;
            insert subsc;
            
            
        test.startTest();
        QuoteLineModel obqlm = new QuoteLineModel();
            obqlm.record = ql;
            obqlm.amountDiscountProrated = true;
            obqlm.parentGroupKey = 1;
            obqlm.parentItemKey = 1;
            obqlm.key = 1;
            obqlm.upliftable = true;
            obqlm.configurationType =  'Test';
            obqlm.configurationEvent =  'Test';
            obqlm.reconfigurationDisabled = true;
            obqlm.descriptionLocked = true;
            obqlm.productQuantityEditable = true;
            obqlm.productQuantityScale = 1;
            obqlm.dimensionType =  'Test';
            obqlm.productHasDimensions = true;
            obqlm.targetCustomerAmount = 1;
            obqlm.targetCustomerTotal = 1;
    
            QuoteLineModel[] lineItem = new QuoteLineModel[1];
            lineItem[0] = obqlm;
            
            List<QuoteModel> lstQM = new List<QuoteModel>();
            QuoteModel obqm = new QuoteModel();
            obqm.record = q;
            obqm.lineItems = lineItem;
            //QuoteLineGroupModel[] lineItemGroups;
            obqm.nextKey = 1;
            obqm.applyAdditionalDiscountLast = true;
            obqm.applyPartnerDiscountFirst = true;
            obqm.channelDiscountsOffList = true;
            obqm.customerTotal = 1;
            obqm.netTotal = 1;
            obqm.netNonSegmentTotal = 1;
            lstQM.add(obqm);
            
            QuoteModel[] q1 = new QuoteModel[1];
            q1[0] = obqm;
            List<Contract> ccId = new List<Contract>();
            ccId.add(contr);
            SBContractRenewService obClass = new SBContractRenewService();
            //obClass.createRenewQuote(String.valueOf(contr.Id),JSON.serialize(lstQM));
            SBContractRenewService.callRenewQuoteAPI(q1,String.valueOf(contr.Id),ccId);
        Test.stopTest();
        }
    }
}
@isTest
public class SBEntitlementDomainTest {

    @isTest
    public static void mainTest(){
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
                new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = true),
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false)
        };
        insert triggerSwitch;
                        
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;            
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert oppSelected;
        SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, oppSelected.Id, con.Id);
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        Product2 prod = SBSSTestUtils.createProduct();
        prod.Tenant_Group__c = 'TIMS';
        update prod;
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, prod.Id);
        blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
        PricebookEntry obe = SBSSTestUtils.createStandardPricebookEntry(prod.Id, 'USD');
        blng__FinanceBook__c fb = SBSStestUtils.createFinanceBook();
        blng__LegalEntity__c le = SBSSTestUtils.createLegalEntity();
        blng__GLRule__c glr = SBSSTestUtils.createGLRule();
        blng__BillingRule__c br = SBSSTestUtils.createBillingRule();
        blng__RevenueRecognitionRule__c rrr = SBSSTestUtils.createRevenueRecognitionRule();
        blng__BillingTreatment__c bt = SBSSTestUtils.createBillingTreatment(br.Id, fb.Id, glr.Id, le.Id);
        prod.blng__BillingRule__c = br.Id;
        prod.blng__TaxRule__c = taxRule.Id;
        prod.blng__RevenueRecognitionRule__c = rrr.Id;
        SBQQ.TriggerControl.disable();
        OrderItem oi = SBSSTestUtils.createOrderItem(prod.Id, order.Id, taxRule.Id, br.Id, rrr.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        update oi;
        SBQQ.TriggerControl.enable();
        Contract testContract = new Contract(AccountId = acc.Id, Type__c = 'Other', 
                                             StartDate = Date.today(), ContractTerm = 10,
                                            SBQQ__Order__c=order.Id);
        insert testContract;

        SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            String sentQuery= 'SELECT Id, Name, Entitlement_Id__c, Entitlement_Group_Id__c,Quote_Line__c, '
                               + 'Related_Entitlement__c, Sales_Order__c, Sales_Order_Item__c, Opportunity__c, '
                               + 'Subscription__c, Eval_Request__c, Business_Unit__c, '
                               + 'Product__r.ProductCode, Product__r.Name, Product__r.Entitlement_Type__c, '
                               + 'Product__r.Entitlement_Product_Code__c, Product__r.Entitlement_Service__c, '
                               + 'Product__r.Tenant_Group__c, Product__r.Provisioning_Service__c, '
                               + 'Product__r.Business_Unit__c, Product__c,  Product_Type__c, '
                               + 'AccountId,  Is_Trial__c,  '
                               + 'Serial_Number__c, Tenant_Id__c,  Instance_Url__c, Product_Config__c, TIMS_License_Number__c, '
                               + ' Quantity__c,  Passthru_Config__c, License_Config__c,'
                               + 'StartDate, EndDate, Status, Version_Number__c, '
                       + 'Unit_of_Measure__c, Type, Transaction_Source__c, Contract_Action__c, Product__r.TIMS_Fulfillment_Required__c  '
                               + 'FROM Entitlement ';
        List<Entitlement> entitlemets = Database.query(sentQuery);
        SBEntitlementDomain.provisionTenant('NEW', new Map<String, List<Entitlement>>{
            'TIMS' => entitlemets
                }, new Map<String, Map<String, Object>>(), new Map<String, Map<String, String>>{
                    'TIMS' => new Map<String, String>{
                        
                    }
                });
    }
    
}
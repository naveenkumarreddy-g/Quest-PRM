@isTest
public class SSOrderHelperTest
{
    public static testMethod void test1()
    {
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
                    new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
                    new Trigger_Switch__c (Name = 'Account', Trigger_Function__c = false),
                    new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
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
            
            SBQQ__Quote__c q = new SBQQ__Quote__c (
                SBQQ__PricebookId__c = Test.getStandardPricebookId(),
                SBQQ__PriceBook__c = Test.getStandardPricebookId(),
                SBQQ__Primary__c = true,
                SBQQ__Type__c = 'Amendment',
                SBQQ__Account__c = acc.Id,
                SBQQ__Opportunity2__c= oppSelected.Id,
                Bill_To_Account__c=acc.id,
                Ship_To_Account__c=acc.id,
                Business_Unit__c = 'One Identity',
                Active__c=true,
                SBQQ__PaymentTerms__c = 'Net 30',
                Payment_Terms__c = 'Net 30',
                CurrencyIsoCode = oppSelected.CurrencyIsoCode,
                Effective_Through_End_Date__c = System.today().addDays(60),
                Q2C_Created__c = true,
                Quote_Source__c = 'Direct',
                Document_Type__c='Standard',
                Status_Siebel__c='draft',
                SBQQ__StartDate__c = Date.today(),
                SBQQ__EndDate__c = System.today().addDays(180),
                SBQQ__PrimaryContact__c = con.id,
                SBQQ__Status__c = 'Draft',
                Bill_To_Contact__c = con.id,
                Ship_To_Contact__c = con.id,
                End_User_Account__c = acc.id,
                End_User_Contact__c = con.id,
                SBQQ__SubscriptionTerm__c = 12,
                Siebel_Row_Id__c = 'VatTest'
            );
            insert q;

            
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        Product2 prod = SBSSTestUtils.createProduct();
        prod.ProductCode = 'QOD-SAAS-PK';
        update prod;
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
        SBQQ.TriggerControl.enable();
        
        SSOrderHelper.getOrderDetails(String.valueOf(order.Id), null);
        String s = SSOrderHelper.getOrderQueryFields();
        String s2 = SSOrderHelper.getOrderItemQueryFields();
        SSOrderHelper.ExtraCoverage();
    }
}
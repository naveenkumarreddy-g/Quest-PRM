@isTest
public class SSGetOrderServiceTest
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
                    new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = true)
                    };
                        insert triggerSwitch;
                        
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
            insert acc;
            
            Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
            insert pricebook;
            
            
            Contact con = new Contact();
            con.FirstName = 'test';
            con.LastName = 'test';
            con.AccountId = acc.Id;
            insert con;
            
            Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
            OpportunityTriggerHandler.skipTriggerProcessing = true;
            insert oppSelected;
            
            SBQQ__Quote__c q = new SBQQ__Quote__c (
                SBQQ__PricebookId__c = pricebook.id,
                SBQQ__PriceBook__c = pricebook.id,
                SBQQ__Primary__c = true,
                SBQQ__Type__c = 'Quote',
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

            
        Order order = new Order(
                AccountId = acc.Id,
                Pricebook2Id = pricebook.id,
                Status = 'Open',
                EffectiveDate = Date.today(),
                SBQQ__Quote__c = q.Id,
                blng__BillingDayOfMonth__c = '10'
            );
            
            insert order;
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/api/v1/order/fulfilment/*';  
        req.addParameter('xRefId', '');
        req.addParameter('tims', '');
        req.addParameter('ORDER_Id', String.valueOf(order.Id));

        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        SSGetOrderService.getOrderDetails();
        //SSGetOrderService.setResponse(res,);
        Map<String, String> getRequestUriPathParams = SSGetOrderService.getRequestUriPathParams('fulfilment/test');
    }
}
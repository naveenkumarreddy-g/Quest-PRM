/**
* @author     Rajesh Mudunuri
* @date       June-11-2020
* @decription Class to perform multi contract renewals
**/

@isTest
public class SBTestDataFactory {
    
    public static Account createAccount(String name, String accType, String street, String city, Id state,
                                        String billCountry, String billState, String billPostalCode){
                                            Account ac = new Account();
                                            ac.Name = name;
                                            ac.Type = accType;
                                            ac.Street__c = street;
                                            ac.City__c = city;
                                            ac.State__c = state;
                                            ac.BillingCountry = billCountry;
                                            ac.BillingPostalCode = billPostalCode;
                                            ac.Zip_Postal_Code__c = billPostalCode;
                                            ac.BillingState = billState;
                                            return ac;
                                        }
    
    public Static Opportunity createOpportunity(Id accId, Date closeDate, String stageName, Double amount,
                                                String name){
                                                    Opportunity opp = new Opportunity();
                                                    opp.AccountId = accId;
                                                    opp.CloseDate = closeDate;
                                                    opp.StageName = stageName;
                                                    opp.Amount = amount;
                                                    opp.Name = name ;
                                                    return opp;
                                                }
    
    public static blng__BillingRule__c createBillingRule(){
        
        blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'test blng rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = true;
        insert billingRule;
        return billingRule;
    }
    public static blng__RevenueRecognitionRule__c createRevenueRecognitionRule() {
        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c();
        revenueRecognitionRule.Name = 'someName';
        revenueRecognitionRule.blng__CreateRevenueSchedule__c = 'No';
        insert revenueRecognitionRule;
        return revenueRecognitionRule;
    }
    
    public static blng__TaxRule__c createtaxRule() {
        blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;
        return taxRule;
    }
    
    public static product2 createProduct(String prodName,
                                         String prodType,
                                         String productCode,
                                         Double quantity,
                                         String subscriptionPricing,
                                         Double subscriptionTerm,
                                         String subscriptionType,
                                         String productGroup,
                                         String subscriptionCategory,
                                         Id DiscountScheduleId,
                                         String prodClass,
                                         Id phId
                                        ) {
                                            Product2 product = new Product2();
                                            product.Name = prodName;
                                            product.Product_Type__c = prodType;
                                            product.ProductCode = productCode ;
                                            product.SBQQ__DefaultQuantity__c = quantity;
                                            product.SBQQ__QuantityEditable__c = true;
                                            product.SBQQ__SubscriptionPricing__c = subscriptionPricing;
                                            product.SBQQ__SubscriptionTerm__c = subscriptionTerm;
                                            product.SBQQ__SubscriptionType__c = subscriptionType;
                                            product.blng__BillingRule__c = createBillingRule().Id;
                                            product.blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id;
                                            product.blng__TaxRule__c = createtaxRule().Id;
                                            product.Product_Group__c = productGroup;
                                            product.SBQQ__ChargeType__c = 'One-Time';
                                            product.SBQQ__DiscountSchedule__c = null;
                                            product.SBQQ__SubscriptionCategory__c = subscriptionCategory;
                                            product.SBQQ__DiscountSchedule__c = DiscountScheduleId;
                                            product.IsActive = true;
                                            product.Product_Class__c = 'A';
                                            product.Product_Hierarchy__c = phId;
                                            product.Description ='Test';
                                            return product;
                                        }
    
    public static Pricebook2 createPricebook(String name,String currencyCode){
        Pricebook2 pb = new Pricebook2();
        pb.Name = name;
        pb.Description = name;
        pb.IsActive = true;
        pb.CurrencyIsoCode = currencyCode;
        insert pb;
        return pb;
    }
    
    public static PricebookEntry createPricebookEntry(Double unitPrice,
                                                      Id productId,
                                                      Id priceBookId){
                                                          PricebookEntry pbe =new PricebookEntry();
                                                          pbe.unitprice=unitPrice;
                                                          pbe.Product2Id=productId;
                                                          pbe.Pricebook2Id = priceBookId;
                                                          pbe.IsActive= true;
                                                          return pbe;
                                                      }
    
    public static Contract createContract(Id opportunityId,
                                          Id accountId,
                                          Id quoteId,
                                          String status,
                                          Integer contractTerm,
                                          Date startDate,
                                          Date endDate,
                                          Id orderId,
                                          Id priceBookId) {
                                              Contract contract = new Contract();
                                              contract.SBQQ__Opportunity__c = opportunityId;
                                              contract.AccountId = accountId;
                                              contract.SBQQ__Quote__c = quoteId;
                                              contract.Status = status;
                                              contract.ContractTerm = contractTerm;
                                              contract.StartDate = startDate;
                                              //contract.EndDate = endDate;
                                              contract.SBQQ__Order__c = orderId;
                                              contract.Pricebook2Id = priceBookId;
                                              contract.SBQQ__AmendmentPricebookId__c = priceBookId;
                                              contract.SBQQ__RenewalPricebookId__c = priceBookId;
                                              
                                              return contract;
                                          }
    
    public static SBQQ__Subscription__c createSubscriptionFromOrderProduct(Id accountId,Id contractId,OrderItem orderproduct){
        
        return createSubscription(accountId,
                                  orderproduct.SBQQ__QuoteLine__c,
                                  orderproduct.Quantity,
                                  orderproduct.Product2Id,
                                  contractId,
                                  orderproduct.ServiceDate,
                                  orderproduct.EndDate,
                                  orderproduct.Id);
    }
    
    public static SBQQ__Subscription__c createSubscription(Id accountId,
                                                           Id quoteLineId,
                                                           Decimal quantity,
                                                           Id productId,
                                                           Id contractId,
                                                           Date startDate,
                                                           Date endDate,
                                                           Id orderItemId) {
                                                               List<SBQQ__Subscription__c> subList = new List<SBQQ__Subscription__c>();
                                                               SBQQ__Subscription__c sub = new SBQQ__Subscription__c();
                                                               sub.SBQQ__Account__c = accountId;
                                                               sub.SBQQ__QuoteLine__c = quoteLineId;
                                                               sub.SBQQ__Quantity__c = quantity;
                                                               sub.SBQQ__Product__c = productId;
                                                               sub.SBQQ__Contract__c = contractId;
                                                               sub.SBQQ__SubscriptionStartDate__c = startDate;
                                                               sub.SBQQ__SubscriptionEndDate__c = endDate;
                                                               sub.SBQQ__OrderProduct__c = orderItemId;
                                                               return sub;
                                                           }
    
    public static SBQQ__Quote__c createQuotes(Opportunity opp) {
        Product2 primaryProduct = SBTestDataFactory.createProduct('Primary Product 1',null,'TEST-SKU-1',
                                                                  100,'Fixed Price',12,'Renewable','TOAD FOR ORACLE',
                                                                  'TOAD FOR ORACLE',null,'A',null);   
        PriceBook2 pb = createPricebook('SB','USD');
        PricebookEntry pEntry = createPricebookEntry(100,primaryProduct.Id,pb.Id);
        SBQQ__Quote__c newQuote = new SBQQ__Quote__c (
            SBQQ__Opportunity2__c = opp.id,
            SBQQ__Account__c = opp.AccountId,
            SBQQ__PaymentTerms__c = 'Net 30',
            SBQQ__Primary__c = True,
            SBQQ__Status__c = 'Draft',
            SBQQ__StartDate__c = System.today(),
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__EndDate__c = date.today().addDays(180),
            CurrencyIsoCode = 'USD',
            Document_Type__c='Standard',
            Status_Siebel__c='draft',
            //SBQQ__Ordered__c = true,
            SBQQ__PricebookId__c = pb.Id,//Test.getStandardPricebookId(),
            SBQQ__ContractingMethod__c = 'By Subscription End Date',
            SBQQ__Type__c = 'Quote',
            Bill_To_Account__c=opp.AccountId,
            Ship_To_Account__c=opp.AccountId,
            Business_Unit__c = 'Quest',
            Active__c=true,
            OwnerId = Userinfo.getUserId()
            // SBQQ__PrimaryContact__c = accToContactId.get(opp[i].AccountId)
        );
        
        insert newQuote;        
        
        SBQQ__QuoteLine__c newQuoteLine = new SBQQ__QuoteLine__c (
            SBQQ__Quote__c = newQuote.Id,
            SBQQ__Product__c = primaryProduct.Id,
            SBQQ__Quantity__c =  1,
            SBQQ__OriginalPrice__c = 1000 ,
            SBQQ__StartDate__c = System.today(),
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Advance',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__ListPrice__c =1000,
            SBQQ__Discount__c =10.0,
            SBQQ__PricebookEntryId__c = pEntry.Id,
            SBQQ__EndDate__c=System.today()+30        
        );
        
        System.debug('newQuoteLines------'+newQuoteLine);
        insert newQuoteLine;
        return newQuote;
    }
    
    public static Contact createContact(Id accountId){
        Contact con = new Contact(
            FirstName = 'Test',
            LastName = 'contact',
            AccountId = accountId
        );
        insert con;
        return con;
    }
    
    public static SBQQ__ProductOption__c createProductOption(String productId){
        SBQQ__ProductOption__c p = new SBQQ__ProductOption__c();
        p.SBQQ__Type__c ='Related Product';
        p.SBQQ__ConfiguredSKU__c =productId;
        p.SBQQ__OptionalSKU__c = productId;
        p.SBQQ__Quantity__c = 1;
        P.SBQQ__Number__c =1;
        insert p;
        return p;
    }
    
  //Return product, and create pricebookentry for all active pricebook and selected currency isoCode
    public static Product2 createBaseBillingProduct(){
        String isoCode ='USD';
        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test', name__c = 'test');
        insert pg;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management'; //Filters solution area
        ph.Solution_Area__c = 'Database Management';  //Filters product family
        ph.Level2__c = 'Toad Oracle';           //Product Family, filters product interest
        ph.Level3__c = 'Toad for Oracle';       //Product Interest
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        ph.Assignment_Sales_Team__c = pg.Id;
        insert ph;
        
        Product2 product = new Product2(
            name= 'TOD PB',
            ProductCode = 'TOD-PB '+isoCode,
            family='License',
            SBQQ__SubscriptionType__c = 'Renewable',
            SBQQ__SubscriptionPricing__c = 'Fixed Price', 
            SBQQ__SubscriptionTerm__c = 12,
            CurrencyIsoCode = 'USD',//Use always usd
            IsActive = true,
            Start_Date__c = date.newInstance(1900, 1, 1),
            Start_of_Support__c   = date.newInstance(1900, 1, 1),
            End_Date__c = date.newInstance(2199, 1, 1),
            End_of_Support__c = date.newInstance(2199, 1, 1),
            Product_Business_Unit__c = 'Data Protection and Unified Endpoint Management',
            Product_Solution_Area__c = 'Data Protection',
            Product_Family__c = 'Rapid Recovery',
            Product_Interest__c = 'AppAssure',
            //SBQQ__ChargeType__c = 'Recurring',
            //SBQQ__BillingType__c = 'Arrears',
            //SBQQ__BillingFrequency__c = 'Monthly',
            Product_Hierarchy__c = ph.id,
            Tenant_Group__c = 'testgroup'
        );
        
        insert product;
        
        // Create Standard pricebook entry
        PricebookEntry standardPriceBookEntry = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = product.Id,
            UnitPrice = 100.00,
            IsActive = true,
            CurrencyIsoCode = isoCode
        );
        insert standardPriceBookEntry; 
        return product;
    }
    
     public static SBQQ__Quote__c createQuote(Id accountId, Id opportunityId, Id contactId){
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c =  Test.getStandardPricebookId(),
            SBQQ__Primary__c = true,
            SBQQ__Type__c = 'Quote',
            SBQQ__Account__c = accountId,
            SBQQ__Opportunity2__c= opportunityId,
            Bill_To_Account__c=accountId,
            Ship_To_Account__c=accountId,
            Business_Unit__c = 'Quest',
            Active__c=true,
            SBQQ__PaymentTerms__c = 'Net 30',
            Payment_Terms__c = 'Net 30',
            CurrencyIsoCode = 'USD',
            Effective_Through_End_Date__c = System.today().addDays(60),
            Q2C_Created__c = true,
            Quote_Source__c = 'Direct',
            Document_Type__c='Standard',
            Status_Siebel__c='draft',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = date.today().addDays(180),
            SBQQ__PrimaryContact__c = contactId,
            SBQQ__Status__c = '2 - Approved by Mgmt',
            //Bill_To_Contact__c = contactId,
            Ship_To_Contact__c = contactId,
            End_User_Account__c = accountId,
            End_User_Contact__c = contactId,
            SBQQ__SubscriptionTerm__c = 12
        );
        insert q;
        return q;
    }
    
    
    public static SBQQ__QuoteLine__c createQuoteLine(SBQQ__Quote__c q){
       // Create Standard pricebook entry
        Product2 prd = createBaseBillingProduct();
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(
            sbqq__quote__c = q.Id,
            SBQQ__Product__c = prd.Id,
            SBQQ__Quantity__c = 1,
            Delivery_Method2__c='Electronic',
            SBQQ__SubscriptionPricing__c = 'Fixed Price',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = date.today().addDays(180)
        );
        insert ql; 
        return ql;
    }
}
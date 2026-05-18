@IsTest
private class AssetServiceTest {

    @testSetup
    static void setupData() {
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
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false)
                };
                    insert triggerSwitch;
        OrderTriggerHandler.triggerEnabled = false;
        OrderItemTriggerHandler.triggerEnabled = false;
        Account acc = new Account(Name = 'Test Account');
        insert acc;

        Contact con = new Contact(
            FirstName='Test',
            LastName = 'Tester',
            AccountId = acc.Id
        );
        insert con;
        blng__BillingRule__c billingRule = new blng__BillingRule__c(
            Name = 'Test Billing Rule',
            blng__InitialBillingTrigger__c = 'Order Product Activation Date',
            blng__PartialPeriodTreatment__c = 'Separate',
            blng__GenerateInvoices__c = 'Yes',
            blng__Active__c = True
        );
        insert billingRule;
        
        blng__TaxRule__c taxRule = new blng__TaxRule__c	(
            Name = 'Test Tax Rule',
            blng__Active__c = True,
            blng__TaxableYesNo__c = 'No'
        );
        insert taxRule;
        
        blng__RevenueRecognitionRule__c revRecRule = new blng__RevenueRecognitionRule__c(
            Name = 'Test RevRec Rule',
            blng__Active__c = True,
            blng__CreateRevenueSchedule__c = 'No'
        );
        insert revRecRule;

        Opportunity opp = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            AccountId = acc.Id
        );
        insert opp;

        Id stdPbId = Test.getStandardPricebookId();

        Product2 pOnePerQl = new Product2(
            Name = 'Product One Per QL',
            IsActive = true,
            Asset_Creation__c = AssetService.ASSET_CREATION_ONEPER_QL,
            Product_Type__c = 'LICENSE',
            SBQQ__ChargeType__c = 'One-Time',
            blng__TaxRule__c = taxRule.Id,
            blng__RevenueRecognitionRule__c = revRecRule.Id,
            blng__BillingRule__c = billingRule.Id
        );

        Product2 pOnePerUnit = new Product2(
            Name = 'Product One Per Unit',
            IsActive = true,
            Asset_Creation__c = AssetService.ASSET_CREATION_ONEPER_UNIT,
            Product_Type__c = 'LICENSE',
            SBQQ__ChargeType__c = 'One-Time',
            blng__TaxRule__c = taxRule.Id,
            blng__RevenueRecognitionRule__c = revRecRule.Id,
            blng__BillingRule__c = billingRule.Id
        );

        Product2 pForwardMaint = new Product2(
            Name = 'Forward Maintenance Product',
            IsActive = true,
            Asset_Creation__c = AssetService.ASSET_CREATION_ONEPER_QL,
            Product_Type__c = 'LICENSE/PPM',
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Advance',
            blng__TaxRule__c = taxRule.Id,
            blng__RevenueRecognitionRule__c = revRecRule.Id,
            blng__BillingRule__c = billingRule.Id
        );

        insert new List<Product2>{ pOnePerQl, pOnePerUnit, pForwardMaint };

        List<PricebookEntry> pbes = new List<PricebookEntry>{
            new PricebookEntry(
                Pricebook2Id = stdPbId,
                Product2Id = pOnePerQl.Id,
                UnitPrice = 100,
                IsActive = true
            ),
            new PricebookEntry(
                Pricebook2Id = stdPbId,
                Product2Id = pOnePerUnit.Id,
                UnitPrice = 200,
                IsActive = true
            ),
            new PricebookEntry(
                Pricebook2Id = stdPbId,
                Product2Id = pForwardMaint.Id,
                UnitPrice = 300,
                IsActive = true
            )
        };
        insert pbes;

        SBQQ__Quote__c q = new SBQQ__Quote__c(
            SBQQ__Opportunity2__c = opp.Id,
            SBQQ__Type__c = 'Renewal',
            End_User_Account__c = acc.Id,
            End_User_Contact__c = con.Id,
            Bill_To_Account__c = acc.Id
        );
        insert q;

        Order ord = new Order(
            Name = 'Test Order',
            AccountId = acc.Id,
            OpportunityId = opp.Id,
            EffectiveDate = Date.today(),
            Status = 'Draft',
            Pricebook2Id = stdPbId,
            blng__BillingDayOfMonth__c = '1'
        );
        insert ord;

        Asset existingAsset1 = new Asset(
            Name = 'Existing Asset 1',
            AccountId = acc.Id,
            Status = 'Installed',
            Product2Id = pOnePerQl.Id
        );

        Asset existingAsset2 = new Asset(
            Name = 'Existing Asset 2',
            AccountId = acc.Id,
            Status = 'Installed',
            Product2Id = pForwardMaint.Id
        );
        insert new List<Asset>{ existingAsset1, existingAsset2 };

        SBQQ__QuoteLine__c qlParentCreate = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = q.Id,
            SBQQ__Product__c = pOnePerQl.Id,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__NetPrice__c = 100,
            SBQQ__ListPrice__c = 120,
            SBQQ__RegularPrice__c = 120,
            SBQQ__Quantity__c = 1,
            SBQQ__Number__c = 1,
            SBQQ__SegmentIndex__c = 1
        );

        SBQQ__QuoteLine__c qlChildCreate = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = q.Id,
            SBQQ__Product__c = pOnePerQl.Id,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__NetPrice__c = 100,
            SBQQ__ListPrice__c = 120,
            SBQQ__RegularPrice__c = 120,
            SBQQ__Quantity__c = 1,
            SBQQ__Number__c = 2,
            SBQQ__SegmentIndex__c = 1
        );

        SBQQ__QuoteLine__c qlUnitCreate = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = q.Id,
            SBQQ__Product__c = pOnePerUnit.Id,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__NetPrice__c = 200,
            SBQQ__ListPrice__c = 210,
            SBQQ__RegularPrice__c = 210,
            SBQQ__Quantity__c = 2,
            SBQQ__Number__c = 3,
            SBQQ__SegmentIndex__c = 1
        );

        SBQQ__QuoteLine__c qlRenewal = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = q.Id,
            SBQQ__Product__c = pOnePerQl.Id,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__NetPrice__c = 150,
            SBQQ__ListPrice__c = 160,
            SBQQ__RegularPrice__c = 160,
            SBQQ__Quantity__c = 1,
            SBQQ__Number__c = 4,
            SBQQ__SegmentIndex__c = 1,
            Asset__c = existingAsset1.Id,
            Quote_Line_Type__c = 'Term License'
        );

        SBQQ__QuoteLine__c qlForwardMaint = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = q.Id,
            SBQQ__Product__c = pForwardMaint.Id,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__NetPrice__c = 300,
            SBQQ__ListPrice__c = 320,
            SBQQ__RegularPrice__c = 320,
            SBQQ__Quantity__c = 1,
            SBQQ__Number__c = 5,
            SBQQ__SegmentIndex__c = 1,
            Asset__c = existingAsset2.Id,
            Quote_Line_Type__c = 'Forward Maintenance'
        );

        SBQQ__QuoteLine__c qlSegment2 = new SBQQ__QuoteLine__c(
            SBQQ__Quote__c = q.Id,
            SBQQ__Product__c = pOnePerQl.Id,
            SBQQ__StartDate__c = Date.today().addDays(5),
            SBQQ__NetPrice__c = 100,
            SBQQ__ListPrice__c = 120,
            SBQQ__RegularPrice__c = 120,
            SBQQ__Quantity__c = 1,
            SBQQ__Number__c = 6,
            SBQQ__SegmentIndex__c = 2
        );

        insert new List<SBQQ__QuoteLine__c>{
            qlParentCreate,
            qlChildCreate,
            qlUnitCreate,
            qlRenewal,
            qlForwardMaint,
            qlSegment2
        };

        Map<Id, PricebookEntry> pbeByProduct = new Map<Id, PricebookEntry>();
        for (PricebookEntry pbe : pbes) {
            pbeByProduct.put(pbe.Product2Id, pbe);
        }

        OrderItem oiParentCreate = new OrderItem(
            OrderId = ord.Id,
            PricebookEntryId = pbeByProduct.get(pOnePerQl.Id).Id,
            Quantity = 1,
            UnitPrice = 100,
            ServiceDate = Date.today(),
            EndDate = Date.today().addMonths(12),
            SBQQ__QuoteLine__c = qlParentCreate.Id,
            SBQQ__SegmentKey__c = 'SEG-A',
            SBQQ__ChargeType__c = 'One-Time'
        );

        OrderItem oiChildCreate = new OrderItem(
            OrderId = ord.Id,
            PricebookEntryId = pbeByProduct.get(pOnePerQl.Id).Id,
            Quantity = 1,
            UnitPrice = 100,
            ServiceDate = Date.today(),
            EndDate = Date.today().addMonths(12),
            SBQQ__QuoteLine__c = qlChildCreate.Id,
            SBQQ__SegmentKey__c = 'SEG-B',
            SBQQ__ChargeType__c = 'One-Time'
        );

        OrderItem oiUnitCreate = new OrderItem(
            OrderId = ord.Id,
            PricebookEntryId = pbeByProduct.get(pOnePerUnit.Id).Id,
            Quantity = 2,
            UnitPrice = 200,
            ServiceDate = Date.today(),
            EndDate = Date.today().addMonths(12),
            SBQQ__QuoteLine__c = qlUnitCreate.Id,
            SBQQ__ChargeType__c = 'One-Time'
        );

        OrderItem oiRenewal = new OrderItem(
            OrderId = ord.Id,
            PricebookEntryId = pbeByProduct.get(pOnePerQl.Id).Id,
            Quantity = 1,
            UnitPrice = 150,
            ServiceDate = Date.today(),
            EndDate = Date.today().addMonths(12),
            SBQQ__QuoteLine__c = qlRenewal.Id,
            SBQQ__ChargeType__c = 'One-Time'
        );

        OrderItem oiForwardMaint = new OrderItem(
            OrderId = ord.Id,
            PricebookEntryId = pbeByProduct.get(pForwardMaint.Id).Id,
            Quantity = 1,
            UnitPrice = 300,
            ServiceDate = Date.today(),
            EndDate = Date.today().addMonths(18),
            SBQQ__QuoteLine__c = qlForwardMaint.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Advance',
            SBQQ__BillingFrequency__c = 'Annual'
        );

        OrderItem oiSegment2 = new OrderItem(
            OrderId = ord.Id,
            PricebookEntryId = pbeByProduct.get(pOnePerQl.Id).Id,
            Quantity = 1,
            UnitPrice = 100,
            ServiceDate = Date.today().addDays(5),
            EndDate = Date.today().addMonths(18),
            SBQQ__QuoteLine__c = qlSegment2.Id,
            SBQQ__SegmentKey__c = 'SEG-A',
            SBQQ__ChargeType__c = 'One-Time'
        );

        insert new List<OrderItem>{
            oiParentCreate,
            oiChildCreate,
            oiUnitCreate,
            oiRenewal,
            oiForwardMaint,
            oiSegment2
        };

        oiChildCreate.SBQQ__RequiredBy__c = oiParentCreate.Id;
        update oiChildCreate;
    }

    @IsTest
    static void testAssetServiceCoverage() {
        Order ord = [
            SELECT Id
            FROM Order
            LIMIT 1
        ];

        OrderItem oi = [
            SELECT Id,
                   OrderId,
                   Order.AccountId,
                   OrderItemNumber,
                   Quantity,
                   EndDate,
                   ServiceDate,
                   Hardware_Serial_Number__c,
                   SBQQ__RequiredBy__c,
                   SBQQ__Asset__c,
                   SBQQ__SegmentKey__c,
                   SB_SegmentKey__c,
                   SBQQ__QuoteLine__c,
                   SBQQ__QuoteLine__r.Id,
                   SBQQ__QuoteLine__r.Asset__c,
                   SBQQ__QuoteLine__r.SBQQ__StartDate__c,
                   SBQQ__QuoteLine__r.SBQQ__NetPrice__c,
                   SBQQ__QuoteLine__r.SBQQ__ListPrice__c,
                   SBQQ__QuoteLine__r.SBQQ__RegularPrice__c,
                   SBQQ__QuoteLine__r.SBQQ__Number__c,
                   SBQQ__QuoteLine__r.SBQQ__OptionLevel__c,
                   SBQQ__QuoteLine__r.SBQQ__OptionType__c,
                   SBQQ__QuoteLine__r.SBQQ__PartnerDiscount__c,
                   SBQQ__QuoteLine__r.SBQQ__DistributorDiscount__c,
                   SBQQ__QuoteLine__r.SBQQ__Discount__c,
                   SBQQ__QuoteLine__r.SBQQ__AdditionalDiscountAmount__c,
                   SBQQ__QuoteLine__r.SBQQ__Bundled__c,
                   SBQQ__QuoteLine__r.SBQQ__Bundle__c,
                   SBQQ__QuoteLine__r.SBQQ__ProductOption__c,
                   SBQQ__QuoteLine__r.SBQQ__Quantity__c,
                   SBQQ__QuoteLine__r.SBQQ__EffectiveQuantity__c,
                   SBQQ__QuoteLine__r.SBQQ__SegmentIndex__c,
                   SBQQ__QuoteLine__r.Quote_Line_Type__c,
                   SBQQ__QuoteLine__r.SBQQ__RequiredBy__r.SBQQ__Product__c,
                   SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Account__c,
                   SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Contact__c,
                   SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c,
                   SBQQ__QuoteLine__r.SBQQ__Product__r.Id,
                   SBQQ__QuoteLine__r.SBQQ__Product__r.Asset_Creation__c,
                   SBQQ__QuoteLine__r.SBQQ__Product__r.Product_Type__c,
                   SBQQ__QuoteLine__r.SBQQ__Product__r.SBQQ__ChargeType__c
            FROM OrderItem
            WHERE OrderId = :ord.Id
            LIMIT 1
        ];

        Map<String, Object> assetProductMap = new Map<String, Object>{
            'QUANTITY' => 1,
            'ENDDATE' => Date.today().addMonths(12)
        };

        Test.startTest();
        Asset a1 = AssetService.createAsset(oi, assetProductMap);
        Asset a2 = AssetService.createAsset(oi, assetProductMap, 1);

        String existingAssetId = [
            SELECT Id
            FROM Asset
            WHERE Name = 'Existing Asset 1'
            LIMIT 1
        ].Id;

        Asset updatedAsset = AssetService.UpdateAsset(oi, existingAssetId, 'License');
        List<Asset> createdAssets = AssetService.createAssets(ord.Id);
        Test.stopTest();

        System.assert(createdAssets.size() > 0);
    }
}
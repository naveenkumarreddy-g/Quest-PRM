@IsTest
private class SBQuoteLineUpliftUpdateControllerTest {

    private static SBQQ__Quote__c makeQuote(String status, String typeVal) {
        return new SBQQ__Quote__c(
            SBQQ__Status__c = status,
            SBQQ__Type__c   = typeVal
        );
    }

    private static SBQQ__QuoteLine__c makeLine(
        Integer n,
        String quoteStatus,
        String quoteType,
        String segmentLabel,
        Decimal segmentIndex,
        Decimal uplift,
        Id requiredById,
        Decimal qty,
        String optionType,
        String renewedSub
    ) {
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.Id = 'a4iO9000005ZiEbIAK';
        ql.SBQQ__Quote__r = makeQuote(quoteStatus, quoteType);
        ql.SBQQ__SegmentLabel__c = segmentLabel;
        ql.SBQQ__SegmentIndex__c = segmentIndex;
        ql.SBQQ__Uplift__c = uplift;
        ql.SBQQ__RequiredBy__c = requiredById;
        ql.SBQQ__Quantity__c = qty;
        ql.SBQQ__OptionType__c = optionType;
        ql.SBQQ__RenewedSubscription__c = renewedSub;
        return ql;
    }

    @IsTest
    static void testGetCurrentSegmentsFromQuoteLines() {
        List<SBQQ__QuoteLine__c> lines = new List<SBQQ__QuoteLine__c>{
            makeLine(1, 'Draft', 'Quote',   'Year  1', 1, 5, null, 1, null, null),
            makeLine(2, 'Draft', 'Quote',   'Year  2', 2, 5, null, 1, null, null),
            makeLine(3, 'Draft', 'Quote',   'Year  3', 3, 5, null, 1, null, null),
            makeLine(4, 'Draft', 'Quote',   'Year  2', 2, 5, null, 1, null, null),
            makeLine(5, 'Draft', 'Renewal', 'Year  1', 1, 5, null, 1, null, null)
        };

        SBQuoteLineUpliftUpdateController.SBQuoteLineModel res =
            SBQuoteLineUpliftUpdateController.getCurrentSegmentsFromQuoteLines(lines);

        System.assertEquals(null, res.errorMessage, 'Draft quotes should not error.');
    }

    @IsTest
    static void testGetCurrentSegmentsFromQuoteLines2() {
        List<SBQQ__QuoteLine__c> lines = new List<SBQQ__QuoteLine__c>{
            makeLine(10, 'Approved', 'Quote', 'Year  2', 2, 5, null, 1, null, null)
        };

        SBQuoteLineUpliftUpdateController.SBQuoteLineModel res =
            SBQuoteLineUpliftUpdateController.getCurrentSegmentsFromQuoteLines(lines);

        System.assertEquals(
            'Uplifts can only be applied for Draft Quotes.',
            res.errorMessage
        );
    }

    @IsTest
    static void testUpdateSegmentDataForQuoteLines3() {
        Id requiredBy = 'a4iO9000005ZiEbIAK';

        SBQQ__QuoteLine__c lineGetsUpdated = makeLine(
            20, 'Draft', 'Quote', 'Year  2', 2, 5, requiredBy, 1, 'Component', null
        );
        SBQQ__QuoteLine__c lineNotUpdated = makeLine(
            21, 'Draft', 'Quote', 'Year  2', 1, 5, requiredBy, 1, 'Component', null
        );

        List<SBQQ__QuoteLine__c> lines = new List<SBQQ__QuoteLine__c>{ lineGetsUpdated, lineNotUpdated };

        SBQuoteLineUpliftUpdateController.SBQuoteLineDataModel seg = new SBQuoteLineUpliftUpdateController.SBQuoteLineDataModel();
        seg.segment = 'Year  2';
        seg.uplift = 10;
        seg.upliftClear = false;

        seg.discount = 15;
        seg.discountType = 'Amt';
        seg.discountClear = false;

        SBQuoteLineUpliftUpdateController.SBQuoteLineModel model = new SBQuoteLineUpliftUpdateController.SBQuoteLineModel();
        model.updateData = new List<SBQuoteLineUpliftUpdateController.SBQuoteLineDataModel>{ seg };

        Test.startTest();
        SBQuoteLineUpliftUpdateController.SBQuoteLineModel res =
            SBQuoteLineUpliftUpdateController.updateSegmentDataForQuoteLines(lines, model);
        Test.stopTest();
    }

    @IsTest
    static void testValidateBeforeUpdateTrue() {
        Id requiredBy = 'a4iO9000005ZiEbIAK';

        SBQQ__QuoteLine__c y1a = makeLine(
            30, 'Draft', 'Quote', 'Year  1', 1, 5, requiredBy, 1, 'Component', null
        );
        SBQQ__QuoteLine__c y1b = makeLine(
            31, 'Draft', 'Quote', 'Year  1', 1, 99, requiredBy, 1, 'Component', null
        );

        Boolean ok = SBQuoteLineUpliftUpdateController.validateBeforeUpdate(
            new List<SBQQ__QuoteLine__c>{ new SBQQ__QuoteLine__c(Id = y1a.Id, SBQQ__Uplift__c = 1) },
            new List<SBQQ__QuoteLine__c>{ y1a, y1b }
        );

        System.assertEquals(true, ok, 'Year 1 lines for Quote type should be skipped from pack uplift validation.');
    }

    @IsTest
    static void testValidateBeforeUpdateTrue2() {
        Id requiredBy = 'a4iO9000005ZiEbIAK';

        SBQQ__QuoteLine__c a = makeLine(
            40, 'Draft', 'Quote', 'Year  2', 2, 10, requiredBy, 1, 'Component', null
        );
        SBQQ__QuoteLine__c b = makeLine(
            41, 'Draft', 'Quote', 'Year  2', 2, 10, requiredBy, 1, 'Component', null
        );

        Boolean ok = SBQuoteLineUpliftUpdateController.validateBeforeUpdate(
            new List<SBQQ__QuoteLine__c>(),
            new List<SBQQ__QuoteLine__c>{ a, b }
        );

        System.assertEquals(true, ok, 'Same uplift across same pack key should pass validation.');
    }
}
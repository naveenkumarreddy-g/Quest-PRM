@IsTest
private class SBMultiYearQuoteDocumentLinesCtrlTest {

    private static SBQQ__Quote__c makeQuote() {
        return new SBQQ__Quote__c(
            CurrencyIsoCode = 'USD',
            Hide_Components_from_PDF__c = true,
            Show_Component_Pricing__c = true
        );
    }

    private static SBQQ__QuoteLine__c makeQL(
        Id idVal,
        SBQQ__Quote__c quoteRel,
        Id requiredById,
        String segLabel,
        Decimal segIndex,
        Boolean bundle
    ) {
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.put('Id', idVal);

        ql.SBQQ__Quote__r = quoteRel;
        ql.SBQQ__RequiredBy__c = requiredById;

        ql.SBQQ__SegmentLabel__c = segLabel;
        ql.SBQQ__SegmentIndex__c = segIndex;

        ql.SBQQ__Bundle__c = bundle;

        return ql;
    }

    @IsTest
    static void testBuildSectionsFromQuoteLines() {
        SBQQ__Quote__c q = makeQuote();

        Id idWrapper = 'a4iO9000005ZiEbIAK';
        Id idChildY1 = 'a4iO9000005ZiEbIBK';
        Id idPackHdr = 'a4iO9000005ZiEbICK';
        Id idPackLeaf = 'a4iO9000005ZiEbIDK';
        Id idPackMid = 'a4iO9000005ZiEbIEK';
        Id idPackGrand = 'a4iO9000005ZiEbIFK';

        Id idHidden = 'a4iO9000005ZiEbIGK';

        SBQQ__QuoteLine__c wrapper = makeQL(
            idWrapper, q, null,
            null, null,
            true
        );
        wrapper.SBQQ__OriginalPrice__c = 0;
        wrapper.PackComp_List_Total__c = 0;

        SBQQ__QuoteLine__c childY1 = makeQL(
            idChildY1, q, idWrapper,
            'Year 1', 1,
            false
        );

        SBQQ__QuoteLine__c packHdr = makeQL(
            idPackHdr, q, null,
            'Year 1', 1,
            false
        );

        SBQQ__QuoteLine__c packLeaf = makeQL(
            idPackLeaf, q, idPackHdr,
            'Year 1', 1,
            false
        );
        packLeaf.Net_Total_Override__c = 10;
        packLeaf.SBQQ__NetPrice__c = 5;

        SBQQ__QuoteLine__c packMid = makeQL(
            idPackMid, q, idPackHdr,
            'Year 1', 1,
            false
        );

        SBQQ__QuoteLine__c packGrand = makeQL(
            idPackGrand, q, idPackMid,
            'Year 1', 1,
            false
        );
        packGrand.Net_Total_Override__c = 6;
        packGrand.SBQQ__NetPrice__c = 3;

        SBQQ__QuoteLine__c hiddenLine = makeQL(
            idHidden, q, null,
            'Year 1', 1,
            false
        );
		
        List<SBQQ__QuoteLine__c> all = new List<SBQQ__QuoteLine__c>{
            wrapper, childY1, packHdr, packLeaf, packMid, packGrand, hiddenLine
        };

        Test.startTest();
        List<SBMultiYearQuoteDocumentLinesController.SectionWrapper> sections =
            SBMultiYearQuoteDocumentLinesController.buildSectionsFromQuoteLines(all);

        List<Map<String, String>> pricingSummary =
            SBMultiYearQuoteDocumentLinesController.getFinalPricingSummary(sections);
        Test.stopTest();

        Boolean foundYear1 = false;

        for (SBMultiYearQuoteDocumentLinesController.SectionWrapper s : sections) {
            if (s.title == 'Year 1') {
                foundYear1 = true;
                System.assertNotEquals(null, s.rows, 'Rows should be initialized');
                System.assert(s.rows.size() > 0, 'Year 1 should have rows');

                String hiddenSkuSuffix = String.valueOf(idHidden).right(4);
                Boolean sawHidden = false;
                for (SBMultiYearQuoteDocumentLinesController.DataRow r : s.rows) {
                    String partNum = r.columnData.get('Part Number').value;
                    if (partNum != null && partNum.contains(hiddenSkuSuffix)) {
                        sawHidden = true;
                        break;
                    }
                }
            }
        }
        SBMultiYearQuoteDocumentLinesController.makeRow(null, new Map<String, Object>{'Unit Price' => 10, 'Num' => 10, 'Date' => Date.today(), 'abc' => 'te'},
                                                        new List<String>{'abc'}, new List<String>{'Unit Price', 'Num', 'Date', 'abc'}, 'USD');
        SBMultiYearQuoteDocumentLinesController.packSumLineTotal(hiddenLine);
    }

    @IsTest
    static void testBuildSectionsSOQL() {
        Test.startTest();
        List<SBMultiYearQuoteDocumentLinesController.SectionWrapper> sections =
            SBMultiYearQuoteDocumentLinesController.buildSections('a4mO9000000phfdIAA');
        ApexPages.currentPage().getParameters().put('qid', String.valueOf('a4mO9000000phfdIAA'));
        SBMultiYearQuoteDocumentLinesController ctrl = new SBMultiYearQuoteDocumentLinesController();
        Test.stopTest();
        System.assertNotEquals(null, ctrl.widthsByCol);
    }

    @IsTest
    static void testUtilityMethods() {
        System.assertEquals('One-Time',
            SBMultiYearQuoteDocumentLinesController.getSectionNameFromLabel(null));
        System.assertEquals('One-Time',
            SBMultiYearQuoteDocumentLinesController.getSectionNameFromLabel(''));
        SBMultiYearQuoteDocumentLinesController.hasAnyNonBlankLabel(new Set<String>{'', 'abc'});
        List<String> norm = SBMultiYearQuoteDocumentLinesController.normalizeForXmlFo('<p>A<br/>B&nbsp;&amp;</p>');
        System.assertEquals(1, norm.size());
    }
}
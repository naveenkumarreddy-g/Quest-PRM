public without sharing class SBQuoteLineSegmentAllController {
    
    public static final String SBSegmentsModuleName = 'SB_Segments';
    public class QuoteSegmentStatus{
        @AuraEnabled
        public String quoteId{set; get;}
        @AuraEnabled
        public Boolean partiallySegmented{set; get;}
        @AuraEnabled
        public Boolean fullySegmented{set; get;}
        @AuraEnabled
        public Boolean notSegmented{set; get;}
        @AuraEnabled
        public Boolean notEligibleForSegments{set; get;}
        @AuraEnabled
        public Boolean performSegmentation{set; get;}
        @AuraEnabled
        public String segmentNotEligibleError{set; get;}
    }
    
    public static void calculateQuote(String quoteId, Boolean triggerCalcFlow) {
        if (String.isNotBlank(quoteId)) {
            List<SBQQ__Quote__c> cQuote = [SELECT Id, Recalculate__c, SBQQ__Ordered__c FROM SBQQ__Quote__c WHERE Id =: quoteId];
            if (triggerCalcFlow == cQuote[0].Recalculate__c) {
                cQuote[0].Recalculate__c=!triggerCalcFlow; 
            } else {
                cQuote[0].Recalculate__c=triggerCalcFlow;   
            }
            update cQuote[0];
        }
    }
    
    @AuraEnabled
    public static Boolean isQuoteCalculationDone(String quoteId) {
        Boolean cartPricingCalculated = false;
        String likeQuoteId = '%'+quoteId+'%';
        if(String.isBlank(quoteId)) {
            return false;
        }
        List<SBQQ__Quote__c> quotes = [SELECT Id, Recalculate__c, SBQQ__Ordered__c FROM SBQQ__Quote__c WHERE Id =: quoteId];
        if(quotes.size() == 0) {
            return false;
        }
        SBQQ__Quote__c quote = quotes.get(0);
        if (quote.SBQQ__Ordered__c) {
            return true;
        }
        List<SBQQ__RecordJob__c> jobsLocal = [SELECT SBQQ__JobId__c FROM SBQQ__RecordJob__c WHERE SBQQ__RecordId__c LIKE :likeQuoteId];
        if (!jobsLocal.isEmpty()) {
            String asyncJobId = jobsLocal.get(0).SBQQ__JobId__c;
            List<AsyncApexJob> asyncJobsLocal = [SELECT ExtendedStatus, Status FROM AsyncApexJob WHERE Id  = :asyncJobId];
            if (!asyncJobsLocal.isEmpty() && String.isNotBlank(asyncJobsLocal.get(0).Status)) {
                if(asyncJobsLocal.get(0).Status.equalsIgnoreCase('Completed')) {
                    cartPricingCalculated = true;
                } else if (asyncJobsLocal.get(0).Status.equalsIgnoreCase('Failed')) {
                    try {
                        calculateQuote(quoteId, !quote.Recalculate__c);
                    } catch(Exception e) {
                        System.debug('Exception to re-try quote calculation: '+e.getMessage());
                    }
                }
            }
            if (asyncJobsLocal.isEmpty()) {
                calculateQuote(quoteId, !quote.Recalculate__c);
            }
        } else {
            calculateQuote(quoteId, !quote.Recalculate__c);
        }
        return cartPricingCalculated;
    } 
    
    
    public static Map<String, String> getProductToMDQForQLs(List<SBQQ__QuoteLine__c> allLines){
        Set<String> productIds = new Set<String>();
        for (SBQQ__QuoteLine__c baseLine : allLines) {
            if(String.isNotBlank(baseLine.SBQQ__Product__c)){
                productIds.add(baseLine.SBQQ__Product__c);
            }
        }
        System.debug('productIds: '+productIds);
        Map<String, String> productToHasMDQ = loadProductMDQInfo(productIds);
        return productToHasMDQ;
    }
    public static Map<String, Decimal> getCountryNameToCustomUplift(){
        Map<String, Decimal> countryNameToCustomUplift = new Map<String, Decimal>();
        List<Renewal_Uplift_Matrix__c> upliftData = [SELECT Id, Country_Name__c, Uplift_Percentage__c FROM Renewal_Uplift_Matrix__c];
        for(Renewal_Uplift_Matrix__c dt: upliftData){
            countryNameToCustomUplift.put(dt.Country_Name__c, dt.Uplift_Percentage__c);
        }
        return countryNameToCustomUplift;
    }
    @AuraEnabled
    public static QuoteSegmentStatus quoteSegmentationStatus(String quoteId){
        QuoteSegmentStatus response = new QuoteSegmentStatus();
        List<SBQQ__QuoteLine__c> allQLs = [SELECT Id, SBQQ__SegmentKey__c, SBQQ__Product__c, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__Quote__r.Business_Unit__c, SBQQ__Quote__r.Is_USFED__c,
                                           SBQQ__RequiredBy__r.SBQQ__StartDate__c, SBQQ__RequiredBy__r.SBQQ__EndDate__c,SBQQ__Number__c, 
                                           SBQQ__Quote__r.SBQQ__StartDate__c, SBQQ__Quote__r.SBQQ__EndDate__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteId];
        Boolean anySegmented = false;
        Boolean pendingLinesForSegment = false;
        
        Map<String, String> productToHasMDQ = getProductToMDQForQLs(allQLs);
        System.debug('productToHasMDQ: '+productToHasMDQ);
        
        for (SBQQ__QuoteLine__c baseLine : allQLs) {
            if (baseLine.SBQQ__SegmentKey__c != null) {
                anySegmented = true;
            }else if(String.isNotBlank(baseLine.SBQQ__Product__c) && productToHasMDQ.containsKey(baseLine.SBQQ__Product__c)){
                // Build yearly segments between StartDate and EndDate
                Date startDate = baseLine.SBQQ__StartDate__c != null ? baseLine.SBQQ__StartDate__c : (baseLine.SBQQ__RequiredBy__r.SBQQ__StartDate__c != null ? baseLine.SBQQ__RequiredBy__r.SBQQ__StartDate__c : baseLine.SBQQ__Quote__r.SBQQ__StartDate__c);
                Date endDate = baseLine.SBQQ__EndDate__c != null ? baseLine.SBQQ__EndDate__c : (baseLine.SBQQ__RequiredBy__r.SBQQ__EndDate__c != null ? baseLine.SBQQ__RequiredBy__r.SBQQ__EndDate__c : baseLine.SBQQ__Quote__r.SBQQ__EndDate__c);
                List<DateRange> ranges = buildYearlyRanges(startDate, endDate);
                System.debug('ranges: '+ranges);
                if (!ranges.isEmpty()) {
                    pendingLinesForSegment = true;
                }
            }
        }
        response.quoteId = quoteId;
        response.partiallySegmented = anySegmented && pendingLinesForSegment;
        response.fullySegmented = anySegmented && !pendingLinesForSegment;
        response.notSegmented = !anySegmented && pendingLinesForSegment;
        response.notEligibleForSegments = !anySegmented && !pendingLinesForSegment;
        //response.segmentNotEligibleError = !allQLs.isEmpty() && !allQLs.get(0).SBQQ__Quote__r.Is_USFED__c && allQLs.get(0).SBQQ__Quote__r.Business_Unit__c == 'One Identity' ? 'Segmentation is not allowed on One Identity Quotes.' : null;
        return response;
    }
    @AuraEnabled
    public static void segmentOrDesegmentAll(QuoteSegmentStatus request){
        String quoteId = request.quoteId;
        Set<String> requiredFields = new Set<String>{
            'Id','SBQQ__Quote__c', 'SBQQ__Quote__r.SBQQ__StartDate__c', 'SBQQ__Quote__r.SBQQ__EndDate__c', 'SBQQ__RequiredBy__c', 'SBQQ__Quote__r.Business_Unit__c', 'SBQQ__Quote__r.SBQQ__BillingCountry__c',
            'SBQQ__SegmentKey__c','SBQQ__SegmentIndex__c','SBQQ__SegmentLabel__c', 'SBQQ__RenewedSubscription__c', 'SBQQ__RenewedSubscription__r.SBQQ__Contract__r.SBQQ__RenewalUpliftRate__c',
            'SBQQ__StartDate__c','SBQQ__EndDate__c', 'SBQQ__RequiredBy__r.SBQQ__StartDate__c', 'SBQQ__RequiredBy__r.SBQQ__EndDate__c'
        };
        String whereClause = 'SBQQ__Quote__c = :quoteId';
        SBDynamicSOQLBuild.BuildResult br = SBDynamicSOQLBuild.build('SBQQ__QuoteLine__c', requiredFields, whereClause, null, null, null);
        List<SObject> rows = Database.query(br.soql);
        List<SBQQ__QuoteLine__c> lines = (List<SBQQ__QuoteLine__c>) (Object) rows;
        Boolean isSegmented = false;
        if (request.performSegmentation) {
            massSegment(quoteId, lines, br.meta.createableFields);
            isSegmented = true;
        }else{
			massDesegment(lines);     
        }
        update new SBQQ__Quote__c(Id=quoteId, SB_Is_Segmented_Quote__c=isSegmented);
    }
    
    public static void massSegment(String quoteId, List<SBQQ__QuoteLine__c> allLines, List<String> qlFieldNames) {
        String businessUnit = !allLines.isEmpty() ? allLines.get(0).SBQQ__Quote__r.Business_Unit__c : '';
        String billingCountry = !allLines.isEmpty() ? allLines.get(0).SBQQ__Quote__r.SBQQ__BillingCountry__c : '';
        Decimal defaultUplift = SBQuoteTriggerHandler.getDefaultUpliftRateForLine(businessUnit, billingCountry, false);
        Decimal defaultUpliftRenewal = SBQuoteTriggerHandler.getDefaultUpliftRateForLine(businessUnit, billingCountry, true);
        List<SBQQ__QuoteLine__c> toUpdate = new List<SBQQ__QuoteLine__c>();
        List<SBQQ__QuoteLine__c> toInsert = new List<SBQQ__QuoteLine__c>();
        
        Map<String, String> productToHasMDQ = getProductToMDQForQLs(allLines);
        System.debug('productToHasMDQ: '+productToHasMDQ);
		String prevSegKey = '';
        Date quoteStartDate = !allLines.isEmpty() ? allLines.get(0).SBQQ__Quote__r.SBQQ__StartDate__c : null;
        List<SBQQ__QuoteLine__c> segmentableLines = new List<SBQQ__QuoteLine__c>();
        Map<String, List<DateRange>> quoteLineIdToDateRanges = new Map<String, List<DateRange>>();
        for (SBQQ__QuoteLine__c baseLine : allLines) {
            // Build yearly segments between StartDate and EndDate
            Date startDate = baseLine.SBQQ__StartDate__c != null ? baseLine.SBQQ__StartDate__c : (baseLine.SBQQ__RequiredBy__r.SBQQ__StartDate__c != null ? baseLine.SBQQ__RequiredBy__r.SBQQ__StartDate__c : baseLine.SBQQ__Quote__r.SBQQ__StartDate__c);
            Date endDate = baseLine.SBQQ__EndDate__c != null ? baseLine.SBQQ__EndDate__c : (baseLine.SBQQ__RequiredBy__r.SBQQ__EndDate__c != null ? baseLine.SBQQ__RequiredBy__r.SBQQ__EndDate__c : baseLine.SBQQ__Quote__r.SBQQ__EndDate__c);
            if(startDate != null && (quoteStartDate == null || quoteStartDate > startDate)){
                quoteStartDate = startDate;
            }
            if (String.isBlank(baseLine.SBQQ__Product__c) || !productToHasMDQ.containsKey(baseLine.SBQQ__Product__c) || String.isNotBlank(baseLine.SBQQ__SegmentKey__c)) {
                continue;
            }
            List<DateRange> ranges = buildYearlyRanges(startDate, endDate);
            System.debug('Mass Segment ranges: '+ranges + '-'+ ranges.size());
            if (ranges.isEmpty()) {
                // nothing to segment
                continue;
            }
            quoteLineIdToDateRanges.put(baseLine.Id, ranges);
            segmentableLines.add(baseLine);
        }
        for (SBQQ__QuoteLine__c baseLine : segmentableLines) {
            Boolean isRenewal = String.isNotBlank(baseLine.SBQQ__RenewedSubscription__c) ? true : false;
            Date startDate = baseLine.SBQQ__StartDate__c != null ? baseLine.SBQQ__StartDate__c : (baseLine.SBQQ__RequiredBy__r.SBQQ__StartDate__c != null ? baseLine.SBQQ__RequiredBy__r.SBQQ__StartDate__c : baseLine.SBQQ__Quote__r.SBQQ__StartDate__c);
            Date endDate = baseLine.SBQQ__EndDate__c != null ? baseLine.SBQQ__EndDate__c : (baseLine.SBQQ__RequiredBy__r.SBQQ__EndDate__c != null ? baseLine.SBQQ__RequiredBy__r.SBQQ__EndDate__c : baseLine.SBQQ__Quote__r.SBQQ__EndDate__c);
            
            Decimal localFirstSegmentUplift = String.isBlank(baseLine.SBQQ__RenewedSubscription__c) ? 0 : defaultUpliftRenewal;
            /*if(baseLine.SBQQ__RenewedSubscription__r.SBQQ__Contract__r.SBQQ__RenewalUpliftRate__c != null){
                localFirstSegmentUplift = baseLine.SBQQ__RenewedSubscription__r.SBQQ__Contract__r.SBQQ__RenewalUpliftRate__c;
            }*/

            String segKey = generateSegmentKey(baseLine);
            Integer maxCount = 0;
            if(prevSegKey == segKey){
                segKey += '1';
            }
            prevSegKey = segKey;
            
            List<DateRange> ranges = quoteLineIdToDateRanges.get(baseLine.Id);
                        
            // First segment's dates = ranges[0]
            Integer yearOffset = calculateYearOffset(quoteStartDate, ranges[0].startDate);

            // Turn the base line into segment #1
            baseLine.SBQQ__SegmentKey__c = segKey;
            baseLine.SBQQ__SegmentIndex__c = 1;
            baseLine.SBQQ__SegmentLabel__c = labelForIndex(yearOffset + 1);
			baseLine.SBQQ__Dimension__c = productToHasMDQ.get(baseLine.SBQQ__Product__c);
            baseLine.SBQQ__StartDate__c = ranges[0].startDate;
            baseLine.SBQQ__EndDate__c   = ranges[0].endDate;
            baseLine.SBQQ__Uplift__c = localFirstSegmentUplift;
            baseLine.SB_Initial_Uplift__c = localFirstSegmentUplift;
            baseLine.SBQQ__SubscriptionTerm__c = calcSubscriptionTermMonths(baseLine.SBQQ__StartDate__c, baseLine.SBQQ__EndDate__c);
            baseLine.Custom_Subscription_Term__c = baseLine.SBQQ__SubscriptionTerm__c;
            if(baseLine.SBQQ__AdditionalDiscountAmount__c != null){
                Decimal newDiscount = prorateAmount(startDate, endDate, baseLine.SBQQ__AdditionalDiscountAmount__c, baseLine.SBQQ__StartDate__c, baseLine.SBQQ__EndDate__c);
                if(newDiscount != null){
                    baseLine.SBQQ__AdditionalDiscountAmount__c = newDiscount;
                }
            }
            toUpdate.add(baseLine);
			System.debug(baseLine);
            
            Decimal additionalDiscountAmount = baseLine.SBQQ__AdditionalDiscountAmount__c;
            Date prevStartDate = baseLine.SBQQ__StartDate__c;
            Date prevEndDate = baseLine.SBQQ__EndDate__c;
            // Create remaining segments as clones
            for (Integer i = 2; i <= ranges.size(); i++) {
                DateRange r = ranges[i - 1];

                SBQQ__QuoteLine__c seg = new SBQQ__QuoteLine__c();
                for(String fieldName: qlFieldNames){
                    seg.put(fieldName, baseLine.get(fieldName));
                }
                seg.Id = null;
                seg.SBQQ__SegmentKey__c = segKey;
                seg.SBQQ__SegmentIndex__c = i;
                seg.SBQQ__SegmentLabel__c = labelForIndex(yearOffset + i);
                seg.SBQQ__StartDate__c = r.startDate;
                seg.SBQQ__EndDate__c = r.endDate;
                seg.SBQQ__Dimension__c = baseLine.SBQQ__Dimension__c;
                seg.SBQQ__Uplift__c = isRenewal ? 0 : defaultUplift;
                seg.SB_Initial_Uplift__c = isRenewal ? 0 : defaultUplift;
                //seg.SBQQ__RenewedSubscription__c = null;
                //seg.SBQQ__UpgradedSubscription__c = null;
                seg.SBQQ__PreviousSegmentPrice__c = null;
                seg.SBQQ__PreviousSegmentUplift__c = null;
                seg.SBQQ__SpecialPrice__c = null;
                seg.SBQQ__SpecialPriceDescription__c = null;
                seg.SBQQ__SpecialPriceType__c = null;
                seg.SBQQ__SubscriptionTerm__c = calcSubscriptionTermMonths(seg.SBQQ__StartDate__c, seg.SBQQ__EndDate__c);
            	seg.Custom_Subscription_Term__c = seg.SBQQ__SubscriptionTerm__c;
                if(additionalDiscountAmount != null){
                    Decimal newDiscount = prorateAmount(prevStartDate, prevEndDate, additionalDiscountAmount, seg.SBQQ__StartDate__c, seg.SBQQ__EndDate__c);
                    if(newDiscount != null){
                        seg.SBQQ__AdditionalDiscountAmount__c = seg.SBQQ__Uplift__c != null ? (newDiscount * ((100+seg.SBQQ__Uplift__c)/100)).setScale(2, RoundingMode.HALF_UP) : newDiscount;
                        additionalDiscountAmount = seg.SBQQ__AdditionalDiscountAmount__c;
                        prevStartDate = seg.SBQQ__StartDate__c;
                        prevEndDate = seg.SBQQ__EndDate__c;
                    }
                }
				System.debug(seg);
                toInsert.add(seg);
            }
        }

        List<SBQQ__QuoteLine__c> toUpsert = new List<SBQQ__QuoteLine__c>();
		
        if (!toInsert.isEmpty()) {
            toUpsert.addAll(toInsert);
        }
        if (!toUpdate.isEmpty()) {
            toUpsert.addAll(toUpdate);
        }
        if (!toUpsert.isEmpty()) {
            upsert toUpsert;
        }
        
        // Map: SegmentKey -> (SegmentIndex -> QuoteLine Id)
        Map<String, Map<String, Id>> segKeyToIndexToId = new Map<String, Map<String, Id>>();
        
        // First segments (updated base lines)
        for (SBQQ__QuoteLine__c ql : toUpdate) {
            if (String.isBlank(ql.SBQQ__SegmentKey__c) || ql.SBQQ__SegmentLabel__c == null) {
                continue;
            }
            if (!segKeyToIndexToId.containsKey(ql.SBQQ__SegmentKey__c)) {
                segKeyToIndexToId.put(ql.SBQQ__SegmentKey__c, new Map<String, Id>());
            }
            segKeyToIndexToId.get(ql.SBQQ__SegmentKey__c).put(ql.SBQQ__SegmentLabel__c, ql.Id);
        }
        
        // Cloned segments (inserted)
        for (SBQQ__QuoteLine__c ql : toInsert) {
            if (String.isBlank(ql.SBQQ__SegmentKey__c) || ql.SBQQ__SegmentLabel__c == null) {
                continue;
            }
            if (!segKeyToIndexToId.containsKey(ql.SBQQ__SegmentKey__c)) {
                segKeyToIndexToId.put(ql.SBQQ__SegmentKey__c, new Map<String, Id>());
            }
            segKeyToIndexToId.get(ql.SBQQ__SegmentKey__c).put(ql.SBQQ__SegmentLabel__c, ql.Id);
        }
        
        // Now fix RequiredBy segment-wise
        List<SBQQ__QuoteLine__c> requiredByFix = new List<SBQQ__QuoteLine__c>();
        
        // Work on both updated and inserted segment lines
        List<SBQQ__QuoteLine__c> allSegmentLines = [SELECT Id, SBQQ__RequiredBy__r.SBQQ__SegmentKey__c, SBQQ__SegmentLabel__c, SBQQ__SegmentKey__c, SBQQ__Number__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =:quoteId];
        
        for (SBQQ__QuoteLine__c segLine : allSegmentLines) {
            // Only care about lines that:
            //  - are segments themselves
            //  - have a RequiredBy parent
            if (segLine.SBQQ__SegmentLabel__c == null ||
                String.isBlank(segLine.SBQQ__SegmentKey__c) ||
                segLine.SBQQ__RequiredBy__c == null) {
                continue;
            }
        
            // We need the parent's SegmentKey, so we rely on it being populated by your segmentation logic
            // Either because parent was segmented in the same run, or already had segments.
            // segLine.SBQQ__RequiredBy__r must be available in your input list (allLines was queried with that relationship).
            String parentSegKey = segLine.SBQQ__RequiredBy__r != null
                ? segLine.SBQQ__RequiredBy__r.SBQQ__SegmentKey__c
                : null;
        
            if (String.isBlank(parentSegKey)) {
                continue;
            }
        
            String segIndex = segLine.SBQQ__SegmentLabel__c;
        
            if (!segKeyToIndexToId.containsKey(parentSegKey)) {
                continue;
            }
        
            Id parentSegmentId = segKeyToIndexToId.get(parentSegKey).get(segIndex);
            if (parentSegmentId == null) {
                continue;
            }
        
            // Only update if different
            if (segLine.SBQQ__RequiredBy__c != parentSegmentId) {
                segLine.SBQQ__RequiredBy__c = parentSegmentId;
            }
        }
        
        // Second update just for RequiredBy cleanup and line sort
        resequenceQuote(allSegmentLines);
    }
    
    public static void massDesegment(List<SBQQ__QuoteLine__c> allLines) {
        // Group by SegmentKey
        Map<String, List<SBQQ__QuoteLine__c>> byKey = new Map<String, List<SBQQ__QuoteLine__c>>();
        for (SBQQ__QuoteLine__c l : allLines) {
            if (l.SBQQ__SegmentKey__c == null) continue;
            if (!byKey.containsKey(l.SBQQ__SegmentKey__c)) {
                byKey.put(l.SBQQ__SegmentKey__c, new List<SBQQ__QuoteLine__c>());
            }
            byKey.get(l.SBQQ__SegmentKey__c).add(l);
        }

        if (byKey.isEmpty()) {
            return;
        }

        List<SBQQ__QuoteLine__c> toUpdate = new List<SBQQ__QuoteLine__c>();
        List<SBQQ__QuoteLine__c> toDelete = new List<SBQQ__QuoteLine__c>();

        for (String key : byKey.keySet()) {
            List<SBQQ__QuoteLine__c> segments = byKey.get(key);

            // Choose: lowest SegmentIndex; fallback to earliest StartDate
            segments.sort(new SegmentSort());
            SBQQ__QuoteLine__c firstSegLine = segments[0];

            Date minStart = firstSegLine.SBQQ__StartDate__c;
            Date maxEnd = firstSegLine.SBQQ__EndDate__c;

            for (SBQQ__QuoteLine__c s : segments) {
                if (s.SBQQ__StartDate__c != null && (minStart == null || s.SBQQ__StartDate__c < minStart)) {
                    minStart = s.SBQQ__StartDate__c;
                }
                if (s.SBQQ__EndDate__c != null && (maxEnd == null || s.SBQQ__EndDate__c > maxEnd)) {
                    maxEnd = s.SBQQ__EndDate__c;
                }
            }

            // Update firstSegLine: clear segment fields, combine dates
            firstSegLine.SBQQ__SegmentKey__c = null;
            firstSegLine.SBQQ__SegmentIndex__c = null;
            firstSegLine.SBQQ__SegmentLabel__c = null;
            firstSegLine.SBQQ__Dimension__c = null;
            if(firstSegLine.SBQQ__AdditionalDiscountAmount__c != null){
                Decimal newDisc = prorateAmount(firstSegLine.SBQQ__StartDate__c, firstSegLine.SBQQ__EndDate__c, firstSegLine.SBQQ__AdditionalDiscountAmount__c, minStart, maxEnd);
                if(newDisc != null){
                    firstSegLine.SBQQ__AdditionalDiscountAmount__c = newDisc;
                }
            }
            firstSegLine.SBQQ__StartDate__c = minStart;
            firstSegLine.SBQQ__EndDate__c = maxEnd;
            firstSegLine.SBQQ__SubscriptionTerm__c = calcSubscriptionTermMonths(firstSegLine.SBQQ__StartDate__c, firstSegLine.SBQQ__EndDate__c);
            firstSegLine.Custom_Subscription_Term__c = firstSegLine.SBQQ__SubscriptionTerm__c;
            
            toUpdate.add(firstSegLine);

            // Delete the rest
            for (Integer i = 1; i < segments.size(); i++) {
                toDelete.add(segments[i]);
            }
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
        if (!toDelete.isEmpty()) {
            delete toDelete;
        }
    }
    
    // Splits into "yearly" segments: [start..(start+1yr-1day)], then next, ending at endDate.
    public static List<DateRange> buildYearlyRanges(Date startDate, Date endDate) {
        List<DateRange> ranges = new List<DateRange>();
        if (startDate == null || endDate == null || startDate >= endDate) return ranges;

        Date cursor = startDate;
        Integer segNum = 1;

        while (cursor < endDate) {
            Date nextYearSameDay = cursor.addYears(1);
            Date segEnd = nextYearSameDay.addDays(-1);

            if (segEnd >= endDate) {
                segEnd = endDate;
            }

            ranges.add(new DateRange(cursor, segEnd));

            // Next segment starts the day after segEnd
            cursor = segEnd.addDays(1);
            segNum++;

            // Safety guard
            if (segNum > 20) break;
        }
        return ranges;
    }
    
    // returns number of full "year segments" (using the same logic as buildYearlyRanges) lie between quoteStart and firstSegmentStart?
    public static Integer calculateYearOffset(Date quoteStart, Date firstSegmentStart) {
        if (quoteStart == null || firstSegmentStart == null) {
            return 0;
        }
        // If the line starts on or before the quote start, treat as Year 1
        if (firstSegmentStart <= quoteStart) {
            return 0;
        }
    
        Integer offset = 0;
        Date cursor = quoteStart;
        Integer safety = 0;
    
        while (cursor < firstSegmentStart && safety < 50) {
            Date nextYearSameDay = cursor.addYears(1);
            Date segEnd = nextYearSameDay.addDays(-1);
    
            // If this year segment overlaps or reaches the first segment start, stop
            if (segEnd > firstSegmentStart) {
                break;
            }
    
            cursor = segEnd.addDays(1);
            offset++;
            safety++;
        }
    
        return offset; // 0 for Year 1, 1 for Year 2, etc. (before adding +1)
    }
    
    public static String labelForIndex(Integer idx) {
        return 'Year  ' + String.valueOf(idx);
    }

    public static String generateSegmentKey(SBQQ__QuoteLine__c l) {
        // Unix epoch start
        DateTime epoch = DateTime.newInstanceGMT(1970, 1, 1, 0, 0, 0);
        // Current time
        DateTime nowDt = System.now();
        // Milliseconds since epoch
        Long millis = (nowDt.getTime() - epoch.getTime());
        return String.valueOf(millis);
    }

    /**
     * Build a lookup of ProductId -> MDQ Yearly Dimension eligibility.
     *
     */
    public static Map<String, String> loadProductMDQInfo(Set<String> productIds) {
        Map<String, String> out = new Map<String, String>();
        if (productIds == null || productIds.isEmpty()) return out;
		Set<String> customDimensionProducts = new Set<String>();
        // We assume the dimensions we have are Year:
        for (SBQQ__Dimension__c ar : [
            SELECT Id, SBQQ__Product__c, SBQQ__Type__c FROM SBQQ__Dimension__c WHERE SBQQ__Product__c IN :productIds AND (SBQQ__Type__c = 'Year' OR SBQQ__Type__c = 'Custom') ORDER BY LastModifiedDate DESC
        ]) {
            if(!customDimensionProducts.contains(ar.SBQQ__Product__c)){
                out.put(ar.SBQQ__Product__c, ar.Id);
            }
            if(ar.SBQQ__Type__c == 'Custom'){
                customDimensionProducts.add(ar.SBQQ__Product__c);
            }
        }

        return out;
    }

    
    public class SegmentSort implements Comparator<SBQQ__QuoteLine__c> {
        public Integer compare(SBQQ__QuoteLine__c x, SBQQ__QuoteLine__c y) {

            // Primary: SegmentIndex (nulls last)
            Integer xi = (x.SBQQ__SegmentIndex__c == null) ? 999999 : Integer.valueOf(x.SBQQ__SegmentIndex__c);
            Integer yi = (y.SBQQ__SegmentIndex__c == null) ? 999999 : Integer.valueOf(y.SBQQ__SegmentIndex__c);
            if (xi != yi) return xi < yi ? -1 : 1;

            // Secondary: StartDate
            if (x.SBQQ__StartDate__c == y.SBQQ__StartDate__c) return 0;
            if (x.SBQQ__StartDate__c == null) return 1;
            if (y.SBQQ__StartDate__c == null) return -1;
            return x.SBQQ__StartDate__c < y.SBQQ__StartDate__c ? -1 : 1;
        }
    }
    
    /**
     * Calculates subscription term in months (decimal) from start/end dates.
     * Example: 2026-01-15 to 2026-02-14 ~= 1.0 month (depending on day fraction)
     */
    public static Decimal calcSubscriptionTermMonths(Date startDate, Date endDate) {
        if (startDate == null || endDate == null) return null;
        if (endDate < startDate) return 0;

        //First compute whole months difference ignoring days
        Integer wholeMonths = (endDate.year() - startDate.year()) * 12
                            + (endDate.month() - startDate.month());

        //Anchor date: startDate shifted by wholeMonths
        Date anchor = startDate.addMonths(wholeMonths).addDays(-1);

        //If anchor is after endDate, step back one month
        if (anchor > endDate) {
            wholeMonths--;
            anchor = startDate.addMonths(wholeMonths);
        }

        //Now compute fractional month from anchor: endDate
        //Use the number of days in the anchor month as the denominator.
        Integer daysInAnchorMonth = daysInMonth(anchor);

        Integer extraDays = anchor.daysBetween(endDate);
        Decimal fractional = (daysInAnchorMonth > 0) ? (Decimal.valueOf(extraDays) / Decimal.valueOf(daysInAnchorMonth)) : 0;
        Decimal term = Decimal.valueOf(wholeMonths) + fractional;
        return term.setScale(2, RoundingMode.HALF_UP);
    }
    
    public static Integer daysInMonth(Date d) {
        Date firstOfThisMonth = Date.newInstance(d.year(), d.month(), 1);
        Date firstOfNextMonth = firstOfThisMonth.addMonths(1);
        Date lastOfThisMonth = firstOfNextMonth.addDays(-1);
        return lastOfThisMonth.day();
    }

    public class DateRange {
        public Date startDate;
        public Date endDate;
        public DateRange(Date s, Date e) {startDate = s; endDate = e;}
    }


    public static void resequenceQuote(List<SBQQ__QuoteLine__c> lines) {

        if(lines.isEmpty()) return;

        Map<Id, SBQQ__QuoteLine__c> lineById = new Map<Id, SBQQ__QuoteLine__c>();
        Map<Id, List<SBQQ__QuoteLine__c>> childrenMap = new Map<Id, List<SBQQ__QuoteLine__c>>();
        List<SBQQ__QuoteLine__c> rootParents = new List<SBQQ__QuoteLine__c>();

        for(SBQQ__QuoteLine__c l : lines){
            lineById.put(l.Id, l);
        }

        for(SBQQ__QuoteLine__c l : lines){

            if(l.SBQQ__RequiredBy__c == null){
                rootParents.add(l);
            }
            else{
                if(!childrenMap.containsKey(l.SBQQ__RequiredBy__c))
                    childrenMap.put(l.SBQQ__RequiredBy__c, new List<SBQQ__QuoteLine__c>());

                childrenMap.get(l.SBQQ__RequiredBy__c).add(l);
            }
        }

        Map<Id, Integer> parentMinYear = new Map<Id, Integer>();

        for(SBQQ__QuoteLine__c parent : rootParents){
            Integer minYear = getMinYear(parent, childrenMap);
            parentMinYear.put(parent.Id, minYear);
        }

        rootParents.sort(new ParentComparator(parentMinYear));

        Integer counter = 1;
        List<SBQQ__QuoteLine__c> updates = new List<SBQQ__QuoteLine__c>();

        for(SBQQ__QuoteLine__c parent : rootParents){
            counter = assignNumbers(parent, counter, childrenMap, updates);
        }
		
        update updates;
    }

    public static Integer assignNumbers(
        SBQQ__QuoteLine__c line,
        Integer counter,
        Map<Id, List<SBQQ__QuoteLine__c>> childrenMap,
        List<SBQQ__QuoteLine__c> updates
    ){

        line.SBQQ__Number__c = counter;
        updates.add(line);
        counter++;

        if(childrenMap.containsKey(line.Id)){

            List<SBQQ__QuoteLine__c> kids = childrenMap.get(line.Id);

            kids.sort(new SegmentComparator());

            for(SBQQ__QuoteLine__c child : kids){
                counter = assignNumbers(child, counter, childrenMap, updates);
            }
        }

        return counter;
    }

    public static Integer getMinYear(
        SBQQ__QuoteLine__c line,
        Map<Id, List<SBQQ__QuoteLine__c>> childrenMap
    ){

        Integer minYear = extractYear(line.SBQQ__SegmentLabel__c);

        if(childrenMap.containsKey(line.Id)){
            for(SBQQ__QuoteLine__c child : childrenMap.get(line.Id)){
                Integer childYear = getMinYear(child, childrenMap);
                if(childYear < minYear)
                    minYear = childYear;
            }
        }
        return minYear;
    }

    private static Integer extractYear(String label){
        if(String.isBlank(label))
            return 999;

        String num = label.replaceAll('[^0-9]', '');
        return Integer.valueOf(num);
    }

    public class ParentComparator implements Comparator<SBQQ__QuoteLine__c>{
        Map<Id,Integer> yearMap;
        public ParentComparator(Map<Id,Integer> m){ yearMap = m; }

        public Integer compare(SBQQ__QuoteLine__c a, SBQQ__QuoteLine__c b){
            Integer y1 = yearMap.get(a.Id);
            Integer y2 = yearMap.get(b.Id);
            if(y1 == y2) return 0;
            if(y1 < y2) return -1;
            return 1;
        }
    }

    public class SegmentComparator implements Comparator<SBQQ__QuoteLine__c>{
        public Integer compare(SBQQ__QuoteLine__c a, SBQQ__QuoteLine__c b){
            Integer y1 = extractYear(a.SBQQ__SegmentLabel__c);
            Integer y2 = extractYear(b.SBQQ__SegmentLabel__c);
            if(y1 == y2) return 0;
            if(y1 < y2) return -1;
            return 1;
        }
    }

    public static Decimal prorateAmount(
        Date originalStart,
        Date originalEnd,
        Decimal originalAmount,
        Date newStart,
        Date newEnd
    ) {

        if (originalStart == null || originalEnd == null || newStart == null || newEnd == null) {return null;}
        if (originalEnd < originalStart) {return null;}
        if (newEnd < newStart) {return null;}
        if (originalAmount == null || originalAmount == 0) {return null;}
        Integer originalDays = originalStart.daysBetween(originalEnd) + 1;
        Integer newDays = newStart.daysBetween(newEnd) + 1;
        Decimal proratedAmount = (originalAmount * newDays) / originalDays;
        return newDays == originalDays ? originalAmount : proratedAmount.setScale(2, RoundingMode.HALF_UP);
    }
    
    public static void fixAmendSegmentDatesForQLBeforeInsert(List<SBQQ__QuoteLine__c> newLines) {
        Set<Id> amendedSubIds = new Set<Id>();

        for (SBQQ__QuoteLine__c ql : newLines) {
            if (ql.SBQQ__UpgradedSubscription__c != null && ql.SBQQ__SegmentIndex__c != null) {
                amendedSubIds.add(ql.SBQQ__UpgradedSubscription__c);
            }
        }

        if (amendedSubIds.isEmpty()) { return; }

        Map<Id, SBQQ__Subscription__c> subMap = new Map<Id, SBQQ__Subscription__c>([
            SELECT Id,
                   SBQQ__SegmentStartDate__c,
                   SBQQ__SegmentEndDate__c,
                   SBQQ__StartDate__c,
                   SBQQ__EndDate__c,
                   SBQQ__SegmentIndex__c, SBQQ__QuoteLine__r.Special_Price__c 
            FROM SBQQ__Subscription__c
            WHERE Id IN :amendedSubIds AND SBQQ__SegmentStartDate__c != null AND SBQQ__SegmentEndDate__c != null
        ]);

        for (SBQQ__QuoteLine__c ql : newLines) {
            if (ql.SBQQ__UpgradedSubscription__c == null || ql.SBQQ__SegmentIndex__c == null) {continue;}

            SBQQ__Subscription__c sub = subMap.get(ql.SBQQ__UpgradedSubscription__c);
            if (sub == null) {continue;}
            if(ql.Special_Price__c != sub.SBQQ__QuoteLine__r.Special_Price__c){ql.Special_Price__c = sub.SBQQ__QuoteLine__r.Special_Price__c;}

            Date subSegStart = sub.SBQQ__SegmentStartDate__c;
            Date subSegEnd = sub.SBQQ__SegmentEndDate__c;

            if (subSegStart == null || subSegEnd == null) {continue;}

            Boolean quoteLineDatesMissing = ql.SBQQ__StartDate__c == null || ql.SBQQ__EndDate__c == null;

            Boolean quoteLineDatesInverted = ql.SBQQ__StartDate__c != null && ql.SBQQ__EndDate__c != null && ql.SBQQ__StartDate__c > ql.SBQQ__EndDate__c;

            Boolean quoteLineDatesMismatch = ql.SBQQ__StartDate__c != subSegStart || ql.SBQQ__EndDate__c != subSegEnd;

            if (quoteLineDatesMissing || quoteLineDatesInverted || quoteLineDatesMismatch) {
                ql.SBQQ__StartDate__c = subSegStart;
                ql.SBQQ__EndDate__c   = subSegEnd;
            }
        }
    }

}
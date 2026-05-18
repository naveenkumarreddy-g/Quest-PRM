public class SBQuoteLineUpliftUpdateController {

    public class SBQuoteLineModel{
        @AuraEnabled
        public List<String> segmentLabels{set; get;}
        @AuraEnabled
        public Boolean isRenewalQuote{set; get;}
        @AuraEnabled
        public String errorMessage{set; get;}
        @AuraEnabled
        public List<SBQuoteLineDataModel> updateData{set; get;}
    }

    public class SBQuoteLineDataModel{
        @AuraEnabled
        public String segment{set; get;}
        @AuraEnabled
        public Decimal uplift{set; get;}
        @AuraEnabled
        public Decimal discount{set; get;}
        @AuraEnabled
        public String discountType{set; get;}
        @AuraEnabled
        public Boolean upliftClear{set; get;}
        @AuraEnabled
        public Boolean discountClear{set; get;}
    }
    
    @AuraEnabled
    public static SBQuoteLineModel getCurrentSegments(String quoteId){
        return getCurrentSegmentsFromQuoteLines(SBQuoteSelector.getQuoteLines(quoteId));
    }

    public static SBQuoteLineModel getCurrentSegmentsFromQuoteLines(List<SBQQ__QuoteLine__c> currentQuoteLines){
        SBQuoteLineModel response = new SBQuoteLineModel();
        Set<String> allSegments = new Set<String>();
        for(SBQQ__QuoteLine__c qtLine: currentQuoteLines){
            if(qtLine.SBQQ__Quote__r.SBQQ__Status__c!='Draft'){
                response.errorMessage = 'Uplifts can only be applied for Draft Quotes.';
                return response;
            }
            if(String.isNotBlank(qtLine.SBQQ__SegmentLabel__c)){
                allSegments.add(qtLine.SBQQ__SegmentLabel__c);
            }
            if(String.isNotBlank(qtline.SBQQ__RenewedSubscription__c)){
                response.isRenewalQuote = true;
            }
        }
        List<String> segmentLabels = new List<String>(allSegments);
        segmentLabels.sort();
        response.segmentLabels = segmentLabels;
        return response;
    }
    
    @AuraEnabled
    public static SBQuoteLineModel updateSegmentData(Id quoteId, SBQuoteLineModel lineModel){
        return updateSegmentDataForQuoteLines(SBQuoteSelector.getQuoteLines(quoteId), lineModel);
    }
    public static SBQuoteLineModel updateSegmentDataForQuoteLines(List<SBQQ__QuoteLine__c> currentQuoteLines, SBQuoteLineModel lineModel){
        Map<String,Decimal> segmentToUplift = new Map<String,Decimal>();
        SBQuoteLineModel resultQuoteLineModel = new SBQuoteLineModel();
        Map<Id, SBQQ__QuoteLine__c> qtLinesToUpdate = new Map<Id, SBQQ__QuoteLine__c>();
        List<SBQuoteLineDataModel> segmentUpdateData = lineModel.updateData != null ? lineModel.updateData : new List<SBQuoteLineDataModel>();
        try{
            for(SBQuoteLineDataModel segData : segmentUpdateData) {
                if (segData.segment != null) {
                    for(SBQQ__QuoteLine__c qtline : currentQuoteLines){
                        SBQQ__QuoteLine__c qtLineToUpdate = qtLinesToUpdate.containsKey(qtline.Id) ? qtLinesToUpdate.get(qtline.Id) : new SBQQ__QuoteLine__c(Id = qtline.Id);
                        if((qtline.SBQQ__SegmentLabel__c != null && qtline.SBQQ__SegmentLabel__c == segData.segment) || segData.segment == 'All Lines'){
                            if(segData.upliftClear == true){
                                qtLineToUpdate.SBQQ__Uplift__c = null;
                            }else if(segData.uplift != null && ((qtline.SBQQ__SegmentIndex__c != null && qtline.SBQQ__SegmentIndex__c > 1) || String.isNotBlank(qtline.SBQQ__RenewedSubscription__c))){
                                qtLineToUpdate.SBQQ__Uplift__c = segData.uplift;
                            }
                            if(segData.discountClear == true){
                                qtLineToUpdate.SBQQ__Discount__c = null;
                                qtLineToUpdate.SBQQ__AdditionalDiscountAmount__c = null;
                            }else if(segData.discount != null){
                                if(segData.discountType != null && segData.discountType == 'Amt'){
                                    qtLineToUpdate.SBQQ__Discount__c = null;
                                    qtLineToUpdate.SBQQ__AdditionalDiscountAmount__c = segData.discount;
                                }else{
                                    qtLineToUpdate.SBQQ__Discount__c = segData.discount;
                                    qtLineToUpdate.SBQQ__AdditionalDiscountAmount__c = null;
                                }
                            }
                            qtLinesToUpdate.put(qtline.Id, qtLineToUpdate);
                        }
                    }
                }
            }    
            Boolean validationStatus = validatebeforeUpdate(qtLinesToUpdate.values(),currentQuoteLines);
            if(validationStatus && !qtLinesToUpdate.isEmpty()){
                update qtLinesToUpdate.values();
            }else{
                resultQuoteLineModel.errorMessage = 'Uplifts for pack products should be same across segments.';
                return resultQuoteLineModel;
            }
            return resultQuoteLineModel;
        }Catch(Exception ex){
            resultQuoteLineModel.errorMessage = ex.getMessage();
            return resultQuoteLineModel;
        }
    }
    public static Boolean validateBeforeUpdate(List<SBQQ__QuoteLine__c> qtLinesToUpdate,List<SBQQ__QuoteLine__c> allQuoteLines){
        Boolean upliftErrorforPack = true;
        Map<String, Decimal> requiredByToUpliftMap = new Map<String, Decimal>();
        
        Map<Id, Decimal> updatedUpliftMap = new Map<Id, Decimal>();
        for (SBQQ__QuoteLine__c upd : qtLinesToUpdate) {
            updatedUpliftMap.put(upd.Id, upd.SBQQ__Uplift__c);
        }
        
        for(SBQQ__QuoteLine__c line:allQuoteLines){
                String raw = line.SBQQ__SegmentLabel__c;
                Integer yearNum = raw!=null ? Integer.valueOf(raw.replaceAll('[^0-9]', '')) : 0;
                if ( ((line.Quote_Line_Type__c!=null && (SBQuoteHelper.SAAS_SOFTWARE_LINE_TYPE.contains(line.Quote_Line_Type__c) || SBQuoteHelper.LICENSE_SUB_LINE_TYPE.contains(line.Quote_Line_Type__c))) ||
                 (line.SBQQ__OptionType__c!=null && line.SBQQ__OptionType__c=='Component') )  && line.SBQQ__Quantity__c > 0 && line.SBQQ__RequiredBy__c != null) {
                    
                    if(line.SBQQ__Quote__r.SBQQ__Type__c=='Quote' && yearNum==1){
                        continue;
                    }
                   if (line.SBQQ__Uplift__c == null) continue;
                   
                    Decimal upliftToUse = updatedUpliftMap.containsKey(line.Id)
                        ? updatedUpliftMap.get(line.Id)
                        : line.SBQQ__Uplift__c;
                   String uniqueKey = line.SBQQ__SegmentLabel__c + line.SBQQ__RequiredBy__c;
                   if(!requiredByToUpliftMap.containskey(uniqueKey)){
                       requiredByToUpliftMap.put(uniqueKey,upliftToUse);
                   }else{
                       Decimal ref = requiredByToUpliftMap.get(uniqueKey);
                       if (upliftToUse != ref) {
                           upliftErrorforPack=false;
                       }
                   }
               }
        }
        return upliftErrorforPack;
    }
}
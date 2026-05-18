public class SBQuoteTriggerHandler {
    public static void updateSBQQOptionTypeBeforeOrderingForFedGov(List<SBQQ__Quote__c> quoteList) {
        Set<String> quoteIds = new Set<String>();
        for(SBQQ__Quote__c quote: quoteList){
            if((quote.Is_USFED__c == true || quote.SB_Split_Into_Year_Wise_Orders__c == true) && quote.SB_Is_Segmented_Quote__c == true){
                quoteIds.add(quote.Id);
            }
        }
        if(!quoteIds.isEmpty()){
            List<SBQQ__QuoteLine__c> qls = [SELECT Id, SBQQ__OptionType__c, SB_OptionType__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN :quoteIds AND SBQQ__OptionType__c != null AND SBQQ__SegmentIndex__c != null];
            for(SBQQ__QuoteLine__c ql: qls){
                ql.SB_OptionType__c = ql.SBQQ__OptionType__c;
                ql.SBQQ__OptionType__c = 'Related Product';
            }
            SBQQ.TriggerControl.disable();
            update qls;
            SBQQ.TriggerControl.enable();
        }
    }
    public static void updateSBQQOptionTypeAfterOrderItemCreationForFedGov(List<OrderItem> ois) {
        Set<String> quoteLineIds = new Set<String>();
        for(OrderItem oi: ois){
            quoteLineIds.add(oi.SBQQ__QuoteLine__c);
        }
        List<SBQQ__QuoteLine__c> qls = [SELECT Id, SBQQ__OptionType__c, SB_OptionType__c FROM SBQQ__QuoteLine__c WHERE Id IN :quoteLineIds AND SB_OptionType__c != null];
        for(SBQQ__QuoteLine__c ql: qls){
            ql.SBQQ__OptionType__c = ql.SB_OptionType__c;
        }
        SBQQ.TriggerControl.disable();
        update qls;
        SBQQ.TriggerControl.enable();
    }
	public static void setRenewalTermAndUplifts(List<SBQQ__Quote__c> quoteList, Map<Id, SBQQ__Quote__c> oldQuotes) {
        for(SBQQ__Quote__c quote: quoteList){
            if(quote.SBQQ__StartDate__c != null && quote.SBQQ__EndDate__c != null){
                quote.SBQQ__RenewalTerm__c = quote.Business_Unit__c == SBConstants.BusinessUnit_Quest ? 12 : subscriptionTermMonths(quote.SBQQ__StartDate__c, quote.SBQQ__EndDate__c);
            }
            Decimal defaultUplift = getDefaultUpliftRateForLine(quote.Business_Unit__c, quote.SBQQ__BillingCountry__c, true);
            quote.SBQQ__RenewalUpliftRate__c = defaultUplift;
        }
    }
    
    public static Decimal getDefaultUpliftRateForLine(String businessUnit, String billingCountry, Boolean isRenewal){
        Decimal defaultUplift = 9;
        String businessUnitLocal = String.isNotBlank(businessUnit) ? businessUnit : '';
        String mainString = isRenewal ? 'RENEWAL_UPLIFT_RATE' : 'SB_DefaultUpliftForSegments';
        String moduleName = isRenewal ? SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE : 'SB_Segments';
        try{
            String upliftFromMetadata = SBSettingsHelper.fetchSBConstantValue(moduleName, mainString+'_'+businessUnitLocal.replaceAll(' ', ''));
            if(String.isBlank(upliftFromMetadata)){upliftFromMetadata = SBSettingsHelper.fetchSBConstantValue(moduleName, mainString);}
            if(String.isNotBlank(upliftFromMetadata)){defaultUplift = Decimal.valueOf(upliftFromMetadata);}
        }catch(Exception e){}
        Map<String, Decimal> countryNameToCustomUplift = SBQuoteLineSegmentAllController.getCountryNameToCustomUplift();
        if(defaultUplift > 0 && String.isNotBlank(billingCountry) && countryNameToCustomUplift.containsKey(billingCountry)){
            defaultUplift = countryNameToCustomUplift.get(billingCountry);
        }
        return defaultUplift;
    }
    
    public static void checkAndSetSegmentedMultiYearBooleanBasedOnOriginal(List<SBQQ__Quote__c> quoteList) {
        Set<String> amendQuoteIds = new Set<String>();
        for(SBQQ__Quote__c qt: quoteList){
            if(String.isNotBlank(qt.SBQQ__Type__c) && qt.SBQQ__Type__c == SBConstants.QUOTE_TYPE_AMENDMENT && !qt.SB_Is_Segmented_Quote__c){
                amendQuoteIds.add(qt.Id);
            }
        }
        if(!amendQuoteIds.isEmpty()){
            List<SBQQ__Quote__c> allQuotes = [SELECT Id, SB_Is_Segmented_Quote__c, SBQQ__Opportunity2__r.SBQQ__AmendedContract__r.SBQQ__Quote__r.SB_Is_Segmented_Quote__c FROM SBQQ__Quote__c WHERE Id IN :amendQuoteIds];
            List<SBQQ__Quote__c> toUpdate = new List<SBQQ__Quote__c>();
            for(SBQQ__Quote__c qt: allQuotes){
                if(!qt.SB_Is_Segmented_Quote__c && qt.SBQQ__Opportunity2__r.SBQQ__AmendedContract__r.SBQQ__Quote__r.SB_Is_Segmented_Quote__c == true){
                    toUpdate.add(new SBQQ__Quote__c(Id = qt.Id, SB_Is_Segmented_Quote__c = true));
                }
            }
            if(!toUpdate.isEmpty()){
                SBQQ.TriggerControl.disable();
                update toUpdate;
                SBQQ.TriggerControl.enable();
            }
        }
    }
    
    //Returns term in months (e.g., 12.6) using CPQ "Monthly + Daily" style: termMonths = wholeMonths + (partialDaysInclusive / (365/12))
    public static Decimal subscriptionTermMonths(Date startDate, Date endDate) {
        if (startDate == null || endDate == null) return null;
        if (endDate < startDate) return null;

        //Whole months
        Integer wholeMonths =
            (endDate.year() - startDate.year()) * 12
            + (endDate.month() - startDate.month())
            + (endDate.day() >= startDate.day() ? 0 : -1);

        //Anchor date after adding whole months
        Date anchor = startDate.addMonths(wholeMonths);

        //Partial days (inclusive of end date)
        Integer partialDaysInclusive = anchor.daysBetween(endDate) + 1; // anchor is end inclusive

        //Convert days to "month fraction" using 365/12
        Decimal avgDaysPerMonth = Decimal.valueOf(365) / Decimal.valueOf(12);
        Decimal fractionalMonths = Decimal.valueOf(partialDaysInclusive) / avgDaysPerMonth;

        Decimal termMonths = Decimal.valueOf(wholeMonths) + fractionalMonths;
        return termMonths.setScale(2);
    }
}
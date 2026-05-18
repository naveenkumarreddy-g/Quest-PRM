/**
* To validate the quotelines.
*/ 
public class SBQuoteValidator {
    
    private static final String MAINTENANCE_LINE_TYPE = 'Maintenance';
    private static final String RENEWAL_MAINT_LINE_TYPE = 'Renewal Maintenance';
    private static final String PERPETUAL_LFM = 'Perpetual License/Fwd Maint.';
    private static final String PERPETUAL_LM = 'Perpetual License/Maint.';
    private static final String ONE_YR_PREM_MAINTENANCE = '1st Yr Maintenance';
    private static final String BILLING_RULE_DO_NOT_INVOICE = 'Do Not Invoice';
    private static final string QUOTE_LINE_TYPE_PPM = 'Forward Maintenance';
    private static final string QUOTE_LINE_TYPE_BACK_MAINT = 'Back Maintenance';
    private static final string QUOTE_LINE_TYPE_REINST = 'Reinstatement';
    private static final String CC_PAYMENT_TERM = 'Due on receipt';
    
    // Standalone premium support exceptions
    private static final String PREMIUM_CON = 'PS-CON';
    private static final String PREMIUM_PRM = 'PRM-PS';
    
    
    private static final List<String> PackSku= new List<String>{ '-PK', '-SK', '-TK', '-CK', '-KS'};
        private static final List<String> SAAS_OR_SUB_LINES = new List<String>{'SAAS', 'LICENSE SUB'};
            
            public static Set<String> validateQuoteLines(String quoteId) {
                Set<String> errors = new Set<String>();
                errors.add(MAINTENANCE_LINE_TYPE);
                errors.add(RENEWAL_MAINT_LINE_TYPE);
                errors.add(PERPETUAL_LFM);
                errors.add(PERPETUAL_LM);
                errors.clear();
                Boolean hasWave1SAASSku = false;
                SET<string> ActIds= new set<string>();
                List<Account> AcctList= new List<Account>();
                String enableQuoteValidation = SBSettingsHelper.fetchSBConstant('QUOTE_VALIDATION').get('ENABLE_QUOTE_VALIDATION');
                if (String.isNotBlank(enableQuoteValidation) && Boolean.valueOf(enableQuoteValidation)) {
                    System.debug(LoggingLevel.INFO,'\nSBQuoteValidator.validateQuoteLines quoteId ' + quoteId);
                    SBQQ__Quote__c quote = [SELECT Id, SBQQ__Account__c, Bill_To_Account__c,End_User_Account__c,Ship_To_Account__c,SBQQ__Partner__c,SBQQ__Distributor__c,MSP__c,MSP_License_Type__c,SBQQ__Type__c, PartialPackRenewal__c,End_User_Contact__c,Order_Fulfillment_Type__c,Bill_To_Contact__c,Auto_Payment__c,SBQQ__PaymentTerms__c FROM SBQQ__Quote__c WHERE Id =:quoteId ];
                    if (null != quote && String.isNotBlank(quote.SBQQ__Type__c))  {	
                        if(quote.SBQQ__Account__c!=null)
                            ActIds.add(quote.SBQQ__Account__c);
                        if(quote.Bill_To_Account__c!=null)
                            ActIds.add(quote.Bill_To_Account__c);
                        if(quote.End_User_Account__c!=null)
                            ActIds.add(quote.End_User_Account__c);
                        if(quote.Ship_To_Account__c!=null)
                            ActIds.add(quote.Ship_To_Account__c);
                        if(quote.SBQQ__Partner__c!=null)
                            ActIds.add(quote.SBQQ__Partner__c);
                        if(quote.SBQQ__Distributor__c!=null)
                            ActIds.add(quote.SBQQ__Distributor__c);
                        
                    }
                    if(ActIds.size()>0){
                        for( Account ActRec : [SELECT Id, Name, MDM_ID__c from Account where id IN: ActIds]){
                            if( String.isBlank(ActRec.MDM_ID__c))
                                errors.add('Account: ' + ActRec.Name + ' does not have MDM ID. Please contact EDQ to have the Account Updated before Quote can be booked');
                        }
                    }
                    if (null != quote && String.isNotBlank(quote.SBQQ__Type__c) && !quote.PartialPackRenewal__c) {
                        String requiredById;
                        Map<String, List<SBQQ__QuoteLine__c>> qlBundleMap = new Map<String, List<SBQQ__QuoteLine__c>>();
                        Map<String, List<SBQQ__QuoteLine__c>> qlPackMap = new Map<String, List<SBQQ__QuoteLine__c>>();
                        Map<String, SBQQ__QuoteLine__c> HeaderMap = new Map<String, SBQQ__QuoteLine__c>();
                        List<SBQQ__QuoteLine__c> newLines = [SELECT Id, Name, Asset__c, SBQQ__RequiredBy__c,Quote_Line_Type__c,SBQQ__Number__c,Product_Type2__c,Product_Support_SKU__c,SBQQ__Quantity__c,SBQQ__StartDate__c,SBQQ__EndDate__c,
                                                             SBQQ__ProductCode__c,SBQQ__NetTotal__c,SBQQ__Product__r.blng__BillingRule__c,SBQQ__Product__r.blng__BillingRule__r.Name,SBQQ__Quote__r.SBQQ__Type__c,
                                                             SBQQ__ProductOption__r.SBQQ__Type__c,SBQQ__ProductOption__c, Renewal_Base_Price__c,SBQQ__SegmentKey__c,SBQQ__SubscriptionPricing__c,SBQQ__SegmentIndex__c,
                                                             SBQQ__Quote__r.Order_Fulfillment_Type__c, SBQQ__Product__r.Product_Solution_Area__c,SBQQ__Quote__r.SBQQ__EndDate__c,SBQQ__EffectiveQuantity__c,SBQQ__Bundle__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteId ORDER BY SBQQ__Number__c ASC];
                        
                        if(quote.MSP__c && (quote.MSP_License_Type__c == null || quote.MSP_License_Type__c=='')){	errors.add('MSP LicenseType is required on MSP Quotes '); 	}
                        //Kestrel Validations
                        if(quote.Order_Fulfillment_Type__c != null && quote.End_User_Contact__c == null && quote.Order_Fulfillment_Type__c == GlobalConstant.ORDER_TYPE_SAAS){
                            errors.add('End User Contact is required for SAAS Quotes '); 
                        }
                        
                        Boolean havediffDates = haveSameStartAndEndDate(newLines);
                        if(havediffDates){
                           errors.add('The QuoteLine Should have the Same End date to Proceed'); 
                        }
                        
                        if(quote.Bill_To_Contact__c == null && quote.Order_Fulfillment_Type__c != null && (quote.Order_Fulfillment_Type__c == GlobalConstant.ORDER_TYPE_SAAS ||  quote.Order_Fulfillment_Type__c == GlobalConstant.ORDER_TYPE_SHO ||
                                                                                                           quote.Order_Fulfillment_Type__c == GlobalConstant.ORDER_TYPE_HYBRID || quote.Order_Fulfillment_Type__c == GlobalConstant.ORDER_TYPE_SUB)){
                                                                                                               errors.add('Bill to contact is mandatory for Subscription, SAAS, SHO, or Hybrid Order Fulfilment Type Quotes');
                                                                                                           }
                        
                        Set<String> uniqueSAASSubSKUs = new Set<String>();
                        Boolean allUniqueSKUs = true;
                        Boolean hasSegmentation = false;
                        Integer subPriceLnCount = 0;
                        Integer segLnCount = 0;
                        Set<String> productIds = new Set<String>();
                        for (SBQQ__QuoteLine__c line : newLines) {
                            if (String.isBlank(line.SBQQ__RequiredBy__c)) {
                                qlBundleMap.put(line.Id, new List<SBQQ__QuoteLine__c>());
                                if(line.Product_Type2__c != null && SAAS_OR_SUB_LINES.contains(line.Product_Type2__c) && line.SBQQ__Quantity__c > 0 && 
                                   !line.SBQQ__ProductCode__c.contains('-SUB') && (
                                       String.isBlank(line.SBQQ__Product__r.Product_Solution_Area__c) || !line.SBQQ__Product__r.Product_Solution_Area__c.equalsIgnoreCase('OneLogin')
                                   )){
                                       if(!uniqueSAASSubSKUs.contains(line.SBQQ__ProductCode__c + line.SBQQ__SegmentIndex__c)){
                                           uniqueSAASSubSKUs.add(line.SBQQ__ProductCode__c + line.SBQQ__SegmentIndex__c);
                                       }else{
                                           allUniqueSKUs = false;
                                       }
                                   }
                            }
                            if ((String.isBlank(line.SBQQ__RequiredBy__c) && Packsku(Line.SBQQ__ProductCode__c)) || (!String.isBlank(line.SBQQ__RequiredBy__c) && Packsku(Line.SBQQ__ProductCode__c))){
                                qlPackMap.put(line.Id, new List<SBQQ__QuoteLine__c>());
                                HeaderMap.put(line.Id, Line);
                            }
                            if (null != qlBundleMap.get(line.SBQQ__RequiredBy__c)) {
                                qlBundleMap.get(line.SBQQ__RequiredBy__c).add(line);
                            }
                            if(line.SBQQ__EffectiveQuantity__c > 0 && !String.isBlank(line.SBQQ__SubscriptionPricing__c)){
                               productIds.add(line.SBQQ__Product__c); 
                            }
                        }
                        
                        Set<String> prodWSegEnabled = new Set<String>(); 
                        if(productIds.size() > 0){
                            for(SBQQ__Dimension__c d:[SELECT SBQQ__Product__c FROM SBQQ__Dimension__c WHERE SBQQ__Product__c IN: productIds]){
                               prodWSegEnabled.add(d.SBQQ__Product__c); 
                            } 
                        }
                        
                        for (SBQQ__QuoteLine__c line : newLines) {                            
                            if (null != qlPackMap.get(line.SBQQ__RequiredBy__c) && !(Line.SBQQ__ProductCode__c.lastIndexOf('-KS')>0 )){
                                qlPackMap.get(line.SBQQ__RequiredBy__c).add(line);
                            }
                            if(prodWSegEnabled.contains(line.SBQQ__Product__c) && line.SBQQ__EffectiveQuantity__c > 0 && !String.isBlank(line.SBQQ__SubscriptionPricing__c)){
                                subPriceLnCount = subPriceLnCount + 1;
                            }
                            if(prodWSegEnabled.contains(line.SBQQ__Product__c) && line.SBQQ__EffectiveQuantity__c > 0 && !String.isBlank(line.SBQQ__SegmentKey__c)){
                                segLnCount = segLnCount + 1;
                            }
                         }
                        
                        if(!allUniqueSKUs){
                           errors.add('Cannot have duplicate products on a single Quote. Plese merge them into one before continuing.');
                        }
                        if(segLnCount > 0 && (segLnCount <> subPriceLnCount)){
                            errors.add('Some of the Renewable products within the quote are not completely Segmented/Desegmented');
                        }
                        
                        System.debug(LoggingLevel.INFO,'\nSBQuoteValidator.validateQuoteLines qlBundleMap ' + qlBundleMap);
                        
                        for (SBQQ__QuoteLine__c line : newLines) {
                            String lnName = 'Line # ' + line.SBQQ__Number__c; 
                            System.debug('lnName ::'+lnName);
                            if (String.isNotBlank(line.Name)) {
                                lnName += ' (Line Name: ' + line.Name + ')';
                            }
                            
                            String qlType = line.Quote_Line_Type__c;
                            if (String.isBlank(qlType)) {//1
                                errors.add('Missing Quote Line Type on ' + lnName + ', contact SFDC dev team.');
                            }
                            
                            if (String.isBlank(line.Product_Type2__c)) { //6
                                System.debug(LoggingLevel.INFO,'validation #6 ' + lnName + ' line.Product_Type2__c ' + line.Product_Type2__c);
                                errors.add('Product missing Product Type definition on ' + lnName + ', contact Product & Pricing Support.');
                            }
                            
                            if (null != quote.SBQQ__Type__c) {
                                if (quote.SBQQ__Type__c == 'Quote') {
                                    System.debug(LoggingLevel.INFO,'\nSBQuoteValidator.validateQuoteLines quote.SBQQ__Type__c ' + quote.SBQQ__Type__c);
                                    if (String.isNotBlank(qlType) && quote.Order_Fulfillment_Type__c == GlobalConstant.ORDER_TYPE_LICENSE && (qlType == PERPETUAL_LM || qlType == PERPETUAL_LFM)) {
                                        if (String.isBlank(line.Product_Support_SKU__c)) {//5
                                            errors.add('For the Perpetual license [' + lnName + '], the product record missing Support SKU. Please contact Product & Pricing Support.');
                                        }
                                        
                                    }
                                    
                                    //BKFX-543 -- Skip validation for ONE_YR_PREM_MAINTENANCE SKU's
                                    if (String.isNotBlank(qlType) && qlType != ONE_YR_PREM_MAINTENANCE && String.isBlank(line.SBQQ__RequiredBy__c) && isPackSupport(line.SBQQ__ProductCode__c)) {//7
                                        System.debug(LoggingLevel.INFO,'validation #7 ' + lnName + ' requiredby ' + line.SBQQ__RequiredBy__c + ' qlType ' + line.Quote_Line_Type__c + ' line.SBQQ__ProductCode__c ' + line.SBQQ__ProductCode__c);
                                        errors.add('For License quote, cannot add a support SKU directly without a license SKU(-PB/PK/CK). ' + lnName);
                                    }
                                    
                                } else if (quote.SBQQ__Type__c == 'Renewal') {
                                    System.debug(LoggingLevel.INFO,'\nSBQuoteValidator.validateQuoteLines quote.SBQQ__Type__c ' + quote.SBQQ__Type__c);
                                    
                                    //renewal maintenance lines must have an asset populate
                                    if (line.Quote_Line_Type__c==RENEWAL_MAINT_LINE_TYPE && line.Asset__c==null) {
                                        errors.add('The renewal line ['+lnName+'] must have a renewal asset referenced.');
                                    }
                                    
                                    
                                    if ((String.isNotBlank(qlType) && (qlType == PERPETUAL_LM || qlType == PERPETUAL_LFM)) && line.SBQQ__NetTotal__c > 0 && null != qlBundleMap.get(line.Id) && qlBundleMap.get(line.Id).size() > 0) {//2
                                        System.debug(LoggingLevel.INFO, 'validation #2 ' + lnName + ' requiredby ' + line.SBQQ__RequiredBy__c + ' qlType ' + qlType + ' line.SBQQ__NetTotal__c ' + line.SBQQ__NetTotal__c);
                                        for(SBQQ__QuoteLine__c qlBundleLine : qlBundleMap.get(line.Id)) {
                                            System.debug(LoggingLevel.INFO,'validation #2 qlBundleLine.Name ' + qlBundleLine.Name + ' requiredby ' + qlBundleLine.SBQQ__RequiredBy__c + ' qlType ' + qlBundleLine.Quote_Line_Type__c);
                                            if (String.isNotBlank(qlBundleLine.Quote_Line_Type__c) && (qlBundleLine.Quote_Line_Type__c == RENEWAL_MAINT_LINE_TYPE)) {
                                                errors.add('For Renewal quote, please do not adjust quantity on the perpetual line. ' + lnName);
                                            }
                                        }
                                    }
                                    
                                    if(String.isNotBlank(qlType) && !isPremium(Line.SBQQ__ProductCode__c) && qlType == RENEWAL_MAINT_LINE_TYPE && Line.Renewal_Base_Price__c==null)
                                        errors.add('Quote Line ' + Line.Name + ' - ' + Line.SBQQ__ProductCode__c + ' has a blank renewal base price, please correct it or contract sales support for assistance before proceeding.');
                                }
                            }
                        }
                        //RFA 154,155,156- Pack validations
                        if(String.isNotBlank(quote.SBQQ__Type__c) && qlPackMap.size()>0){
                            PackValidations(qlPackMap, HeaderMap, quote.SBQQ__Type__c, errors) ;
                        }
                        System.debug(LoggingLevel.INFO,'\nSBQuoteValidator.validateQuoteLines errors ' + errors);
                        if (!errors.isEmpty()) {
                            Integer count = 1;
                            for (String error : errors) {
                                //errorMsg += count + '.&nbsp;' + error + '.\r\n';
                                count++;
                            }
                        }
                    }
                }
                System.debug('errors ::'+errors);
                return errors;
            }
    
    
    public static Boolean isPremium(String code) {
        
        if (code.containsIgnoreCase(PREMIUM_CON))
            return true;
        
        if (code.containsIgnoreCase(PREMIUM_PRM)) 
            return true;
        
        return false;
    }
    
    public static Boolean isPackSupport(String code) {
        if (String.isNotBlank(code) && (code.lastIndexOf('-KS') >= 0 || code.lastIndexOf('-PS') >= 0)) {
            return true;
        }
        return false;
    }
    public static Boolean Packsku(String ProdCode){
        if (String.isNotBlank(ProdCode) && (ProdCode.lastIndexOf('-KS') >= 0 || ProdCode.lastIndexOf('-PK') >= 0 || ProdCode.lastIndexOf('-SK') >= 0 || ProdCode.lastIndexOf('-CK') >= 0 || ProdCode.lastIndexOf('-TK') >= 0)) 
            return true;
        else 
            return false;
    }
    
    public static Set<String> PackValidations(Map<String, List<SBQQ__QuoteLine__c>> PackMap, Map<String, SBQQ__QuoteLine__c> HeaderMap, string QType,Set<String> Valerror){
        List<SBQQ__QuoteLine__c> RenLines= new List<SBQQ__QuoteLine__c>();
        if(null != PackMap.keySet() ){           
            for (string QLId: PackMap.keySet()){
                if(!(PackMap.get(QLId).size()>0) && HeaderMap.get(QLId)!=null){   
                    Valerror.add( 'Quote Line ' + HeaderMap.get(QLId).Name + ' - ' + HeaderMap.get(QLId).SBQQ__ProductCode__c+ ' must have child component selected')  ;
                }
                if(HeaderMap.get(QLId)!=null && HeaderMap.get(QLId).SBQQ__NetTotal__c > 0){
                    Valerror.add( 'Quote Line ' + HeaderMap.get(QLId).Name + ' - ' + HeaderMap.get(QLId).SBQQ__ProductCode__c+ ' is pack header sku and cannot have a price.')  ;  
                }
                if(PackMap.get(QLId).size()>0 && HeaderMap.get(QLId)!=null && HeaderMap.get(QLId).Quote_Line_Type__c == RENEWAL_MAINT_LINE_TYPE ){
                    RenLines.addAll(PackMap.get(QLId));
                    RenLines.add(HeaderMap.get(QLId));
                }
            }
            if(RenLines.size()>0){
                for (SBQQ__QuoteLine__c Qlines : RenLines){
                    if(Qlines.Quote_Line_Type__c == RENEWAL_MAINT_LINE_TYPE && Qlines.Renewal_Base_Price__c==null)
                        Valerror.add( 'Quote Line ' + Qlines.Name + ' - ' + Qlines.SBQQ__ProductCode__c + ' has a blank renewal base price, please correct it or contract sales support for assistance before proceeding.')  ; 
                }
            }
        }
        return Valerror;
    }
    
    
    public static Boolean haveSameStartAndEndDate(List<SBQQ__QuoteLine__c> quoteLnLst){
        Boolean haveDiffDates = false;
        Set<Date> startDate = new Set<Date>();
        Set<Date> endDate = new Set<Date>();
        String quoteType = '';
        String orderFulfilmentType = '';
        List<Date> qlEndDates = new List<Date>();
        for(SBQQ__QuoteLine__c ql: quoteLnLst){
            quoteType = ql.SBQQ__Quote__r.SBQQ__Type__c; 
            orderFulfilmentType = ql.SBQQ__Quote__r.Order_Fulfillment_Type__c;
            if((String.isBlank(ql.SBQQ__Product__r.Product_Solution_Area__c) || !ql.SBQQ__Product__r.Product_Solution_Area__c.equalsIgnoreCase('OneLogin')) && (ql.Quote_Line_Type__c == GlobalConstant.QUOTE_LINE_TYPE_SAAS || ql.Quote_Line_Type__c == GlobalConstant.QUOTE_LINE_TYPE_LICENSE_SUB)){
                startDate.add(ql.SBQQ__StartDate__c);
                endDate.add(ql.SBQQ__Enddate__c);
            }
            qlEndDates.add(ql.SBQQ__Enddate__c);
            
        }
        /** Have to Check the requirements for this rule
      /* if(!String.isBlank(quoteType) && quoteType != 'Renewal'){
            if(endDate.size() >1 || startDate.size() > 1){
                haveDiffDates = true;
            } 
        } else if(quoteType == 'Renewal'){
            if(endDate.size() >1){
                haveDiffDates = true;
            } 
        }*/
        
        if(qlEndDates.size() > 0){
          qlEndDates.sort(); 
          Date maxDate = qlEndDates[qlEndDates.size() - 1];
          if(quoteLnLst[0].SBQQ__Quote__r.SBQQ__EndDate__c <> maxDate){
            haveDiffDates = true;
          }  
        }
        return haveDiffDates;
    }
}
public class SBPricingCalculatorController {
	@AuraEnabled
    public static Map<String, String> getPrices(String sourcePBId, String targetPBId, String productId, Date targetDate){
        Map<String, String> response = new Map<String, String>();
        if(String.isNotBlank(targetPBId) && String.isNotBlank(sourcePBId) && String.isNotBlank(productId)){
            List<PricebookEntry> sourcePbs = [SELECT Id, UnitPrice, Pricebook2.Currency__c, Pricebook2.Currency_Formula__c FROM PricebookEntry WHERE Pricebook2Id = :sourcePBId AND Product2Id = :productId AND IsActive = true];
            System.debug('SBPricingCalculatorController: getPrices: sourcePBId:'+sourcePBId);
            System.debug('SBPricingCalculatorController: getPrices: productId:'+productId);
            System.debug('SBPricingCalculatorController: getPrices: sourcePbs:'+sourcePbs.size());
            if(sourcePbs.size() > 0){
                PricebookEntry pbEntry = sourcePbs.get(0);
                Pricebook_Entry_Stage__c pbEntryStage = SBPAPriceBookEntrySelector.getPriceBookEntryStaging(sourcePBId, productId, SSUtil.getYYYYMMDDFromdate(targetDate));
                if(pbEntryStage != null && pbEntryStage.price__c != null){
                    pbEntry.UnitPrice = pbEntryStage.price__c;
                }
                response.put('source', String.valueOf(pbEntry.UnitPrice.setScale(2, RoundingMode.HALF_UP)));
                if(String.isNotBlank(pbEntry.Pricebook2.Currency_Formula__c)){
                    response.put('sourceCurrency', pbEntry.Pricebook2.Currency_Formula__c);
                }else{
                    response.put('sourceCurrency', pbEntry.Pricebook2.Currency__c);
                }
            }
            
            String targetDateString = SSUtil.getYYYYMMDDFromdate(targetDate);
            System.debug('SBPricingCalculatorController: getPrices: targetDateString:'+targetDateString);
            System.debug('SBPricingCalculatorController: getPrices: sourcePBId:'+sourcePBId);
            System.debug('SBPricingCalculatorController: getPrices: targetPBId:'+targetPBId);
            System.debug('SBPricingCalculatorController: getPrices: productId:'+productId);
            SBPAPricingService.SBPAPricingServiceGetPriceModel resp = SBPAPricingService.getPriceInfo(sourcePBId, targetPBId, productId, targetDateString);
            response.put('calculationTrace', resp.pricingStackTrace);
            response.put('target', String.valueOf(resp.price.setScale(2, RoundingMode.HALF_UP)));
            if(resp.sourcePrice != null){
                response.put('source', String.valueOf(resp.sourcePrice.setScale(2, RoundingMode.HALF_UP)));
            }
            if(String.isNotBlank(resp.sourceCurrency)){
                response.put('sourceCurrency', resp.sourceCurrency);
            }
            if(String.isNotBlank(resp.targetCurrency)){
                response.put('targetCurrency', resp.targetCurrency);
            }
            
            List<PricebookEntry> targetPbs = [SELECT Id, Pricebook2.Currency__c, Pricebook2.Currency_Formula__c FROM PricebookEntry WHERE Pricebook2Id = :targetPBId AND Product2Id = :productId AND IsActive = true];
            System.debug('SBPricingCalculatorController: getPrices: targetPBId:'+targetPBId);
            System.debug('SBPricingCalculatorController: getPrices: targetPbs:'+targetPbs.size());
            
            if(targetPbs.size() > 0 && (!response.containsKey('targetCurrency') || String.isBlank(response.get('targetCurrency')))){
                PricebookEntry pbEntry = targetPbs.get(0);
                if(String.isNotBlank(pbEntry.Pricebook2.Currency_Formula__c)){
                    response.put('targetCurrency', pbEntry.Pricebook2.Currency_Formula__c);
                }else{
                    response.put('targetCurrency', pbEntry.Pricebook2.Currency__c);
                }
            }
        }
        return response;
    }
    @AuraEnabled
    public static Map<String, String> getSourcePrice(String sourcePBId, String productId, Date targetDate){
        Map<String, String> response = new Map<String, String>();
        if(String.isNotBlank(productId)){
            List<PricebookEntry> sourcePbs = [SELECT Id, UnitPrice, Pricebook2.Currency__c, Pricebook2.Currency_Formula__c FROM PricebookEntry WHERE Pricebook2Id = :sourcePBId AND Product2Id = :productId AND IsActive = true];
            if(sourcePbs.size() > 0){
                PricebookEntry pbEntry = sourcePbs.get(0);
                if(targetDate != null){
                    try{
                        Pricebook_Entry_Stage__c pbEntryStage = SBPAPriceBookEntrySelector.getPriceBookEntryStaging(sourcePBId, productId, SSUtil.getYYYYMMDDFromdate(targetDate));
                        if(pbEntryStage != null && pbEntryStage.price__c != null){
                            pbEntry.UnitPrice = pbEntryStage.price__c;
                        }
                    }catch(Exception e){}
                }
                response.put('source', String.valueOf(pbEntry.UnitPrice.setScale(2, RoundingMode.HALF_UP)));
                if(String.isNotBlank(pbEntry.Pricebook2.Currency_Formula__c)){
                    response.put('sourceCurrency', pbEntry.Pricebook2.Currency_Formula__c);
                }else{
                    response.put('sourceCurrency', pbEntry.Pricebook2.Currency__c);
                }
            }
        }
        return response;
    }
}
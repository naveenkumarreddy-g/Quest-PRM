global class SBSyncPriceBatchMissingPBECreator implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {   
 
    public static Map<String, String> CONSTANT_MAP = SBSettingsHelper.fetchSBConstant(SBConstants.PRICE_APP_SYNC_CMD_MODULE);
    
    global String priceJobId = '';
    global List<String> productIds = new List<String>();
    global List<String> pricebookIds = new List<String>();
    global Map<String, String> pbTocurrency = new Map<String, String>();

    global SBSyncPriceBatchMissingPBECreator(List<String> productIds, List<String> pricebookIds, String priceJobId){
        this.productIds = productIds;
        this.pricebookIds = pricebookIds;
        this.priceJobId = priceJobId;
    }
    
	global Database.QueryLocator start(Database.BatchableContext bc) {
        List<Pricebook2> pbs = [SELECT Id, Currency__c, Currency_Formula__c, CurrencyIsoCode FROM Pricebook2 WHERE Id IN :pricebookIds];
        for(Pricebook2 pb: pbs){
            if(String.isNotBlank(pb.Currency__c)){
                pbTocurrency.put(pb.Id, pb.Currency__c);
            }else if(String.isNotBlank(pb.Currency_Formula__c)){
                pbTocurrency.put(pb.Id, pb.Currency_Formula__c);
            }else{
                pbTocurrency.put(pb.Id, pb.CurrencyIsoCode);
            }
        }
        String pbeQueryString = 'SELECT Id FROM Product2';
        if(productIds.size() > 0){
			pbeQueryString += ' WHERE Id IN :productIds';           
        }
        return Database.getQueryLocator(pbeQueryString); 
    }
    
    global void execute(Database.BatchableContext bc, List<Product2> products) {
        List<String> productIds = new List<String>();
        for(Product2 prod: products){
            productIds.add(prod.Id);
        }
        List<PricebookEntry> pbes = [SELECT Id, Product2Id, Pricebook2Id, IsActive FROM PricebookEntry WHERE Product2Id IN :productIds 
                                     AND Pricebook2Id IN :pricebookIds ORDER BY LastModifiedDate DESC];
        Map<String, PricebookEntry> prodPBExistence = new Map<String, PricebookEntry>();
        for(PricebookEntry pbe: pbes){
            if(pbe.IsActive || !prodPBExistence.containsKey(pbe.Product2Id+'::'+pbe.Pricebook2Id)){
                prodPBExistence.put(pbe.Product2Id+'::'+pbe.Pricebook2Id, pbe);
            }
        }
        List<PricebookEntry> toInsertPBEs = new List<PricebookEntry>();
        Map<String, PricebookEntry> toUpdatePBEs = new Map<String, PricebookEntry>();
        for(String prodId: productIds){
            for(String pbId: pricebookIds){
                if(!prodPBExistence.containsKey(prodId+'::'+pbId)){
                    PricebookEntry pbe = new PricebookEntry();
                    pbe.Product2Id = prodId;
                    pbe.Pricebook2Id = pbId;
                    pbe.UnitPrice = 0;
                    pbe.IsActive = true;
                    if(pbTocurrency.containsKey(pbId)){
                        pbe.CurrencyIsoCode = pbTocurrency.get(pbId);
                    }
                    toInsertPBEs.add(pbe);
                }else {
                    try{
                        Boolean isActive = prodPBExistence.get(prodId+'::'+pbId).IsActive;
                        if(!isActive){
                            PricebookEntry pbe = new PricebookEntry();
                            pbe.Id = prodPBExistence.get(prodId+'::'+pbId).Id;
                            pbe.IsActive = true;
                            toUpdatePBEs.put(pbe.Id, pbe);
                        }
                    }catch(Exception e){}
                }               
            }
        }
        if(toInsertPBEs.size() > 0){
            insert toInsertPBEs;
        }
        if(toUpdatePBEs.values().size() > 0){
            update toUpdatePBEs.values();
        }
    }
    
    
    global void finish(Database.BatchableContext bc) {
        Integer SB_MAX_PRICEBOOKENT_PER_BATCH = 10;
        if(CONSTANT_MAP.containsKey('PRICING_APP_MAX_PRICEBOOKENT_PER_BATCH')){
            try{
                SB_MAX_PRICEBOOKENT_PER_BATCH = Integer.valueOf(CONSTANT_MAP.get('PRICING_APP_MAX_PRICEBOOKENT_PER_BATCH'));
            }catch(Exception e){
                
            }
        }
        List<Price_Job_Batch__c> priceJobBatchList = [SELECT Id, Status__c, Apex_Batch_Id__c, Pricebook_Ids__c, Product_Ids__c, Job_Id__c FROM Price_Job_Batch__c WHERE Job_Id__c = :priceJobId];
        if (null != priceJobBatchList && priceJobBatchList.size() > 0) {
            for (Price_Job_Batch__c pjb : priceJobBatchList) {
                SBSyncPriceBatch batch = new SBSyncPriceBatch(priceJobId, pjb.Id); 
                Database.executeBatch(batch, SB_MAX_PRICEBOOKENT_PER_BATCH);
            }
        }
    }
    
}
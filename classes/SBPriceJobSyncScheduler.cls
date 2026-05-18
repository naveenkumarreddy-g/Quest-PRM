global class SBPriceJobSyncScheduler implements Schedulable {
    
    public static Map<String, String> CONSTANT_MAP = SBSettingsHelper.fetchSBConstant(SBConstants.PRICE_APP_SYNC_CMD_MODULE);
    
    global void execute(SchedulableContext SC) {
        syncPriceEntryStageToPricebookEntry();
    }

    public void syncPriceEntryStageToPricebookEntry(){
        Date todayDate = Date.today();
        String INPROGRESS = 'IN PROGRESS';
        String STAGED = 'STAGED';
        List<Price_Job__c> priceJobs = 
            [SELECT Id, Name, Effective_Start_Date__c , Effective_End_Date__c,
                Source_Price_Book__c,Status__c, Price_Book_Status__c, Ready_For_Published__c 
                FROM Price_Job__c 
                WHERE (Status__c = :INPROGRESS OR Status__c = :STAGED) 
                AND Effective_Start_Date__c <=: todayDate
                ORDER BY CreatedDate ASC];
        if(!priceJobs.isEmpty()){

            List<String> priceJobIds = new List<String>();
            for(Price_Job__c pj: priceJobs){
                priceJobIds.add(pj.Id);
            }

            SBPriceJobSyncBatch sbPriceJobSyncBatchObj = new SBPriceJobSyncBatch(priceJobIds);
            
            Integer SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH = 50;
            if(CONSTANT_MAP.containsKey('PRICING_APP_MAX_PUBLISH_PBENT_PER_BATCH')){
                try{
                    SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH = Integer.valueOf(CONSTANT_MAP.get('PRICING_APP_MAX_PUBLISH_PBENT_PER_BATCH'));
                }catch(Exception e){
                    
                }
            }
            
            ID batchId = Database.executeBatch(sbPriceJobSyncBatchObj, SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH);
            SBException.Log(null, 'Price Job Sync Batch', 'Price Job Sync Batch',
                batchId, 'Price Job Sync',
                String.join(priceJobIds,','));
            /*
            List<Pricebook_Entry_Stage__c> priceEntryStageList = 
                [SELECT Id, Price_Book__c, Effective_Start_Date__c, Effective_End_Date__c, 
                Action__c, Status__c, price__c, Product__c, Pricebook_Entry__c, Price_Job__c 
                FROM Pricebook_Entry_Stage__c
                WHERE Price_Job__c IN: priceJobIds];
            
            List<PricebookEntry> existingPEList = 
                [SELECT id,Product2Id,Pricebook2Id 
                FROM PricebookEntry 
                WHERE 
                Product2Id IN (SELECT Product__c FROM Pricebook_Entry_Stage__c WHERE Price_Job__c IN: priceJobIds) AND 
                Pricebook2Id IN (SELECT Price_Book__c FROM Pricebook_Entry_Stage__c WHERE Price_Job__c IN: priceJobIds) ];
            
            Map<String,String> proPricebookIdPEIdMap = new Map<String,String>();
            for(PricebookEntry existingPE : existingPEList){
                proPricebookIdPEIdMap.put(existingPE.Product2Id +','+ existingPE.Pricebook2Id , existingPE.Id);
            }

            List<PricebookEntry> pEObjList = new List<PricebookEntry>();
            for(Pricebook_Entry_Stage__c pEStage : priceEntryStageList ){
                pEStage.Status__c = 'Published';
                PricebookEntry pEObj = new PricebookEntry();
                pEObj.Pricebook2Id = pEStage.Price_Book__c;
                pEObj.Product2Id = pEStage.Product__c;
                pEObj.UnitPrice = pEStage.price__c;
                
                String productPricebookIdStr = pEStage.Product__c +','+ pEStage.Price_Book__c;
                String pricebookEntryId = pEStage.Pricebook_Entry__c; 
                if(String.isNotBlank(pricebookEntryId) || proPricebookIdPEIdMap.containsKey(productPricebookIdStr)){
                    pEObj.Id = String.isNotBlank(pricebookEntryId) ? pricebookEntryId : proPricebookIdPEIdMap.get(productPricebookIdStr);
                }else{
                    pEObj.Effective_From__c = pEStage.Effective_Start_Date__c;
                    pEObj.Effective_To__c = Date.newInstance(2099, 1, 1);
                }
                pEObjList.add(pEObj);
            }
            if(!pEObjList.isEmpty()){
                upsert pEObjList;
                for(Integer i=0;i<priceEntryStageList.size();i++){
                    PricebookEntry pEObj = pEObjList[i];
                    Pricebook_Entry_Stage__c pEStage = priceEntryStageList[i];
                    pEStage.Pricebook_Entry__c = pEObj.Id; 
                }
            }

            for(Price_Job__c pj: priceJobs){
                pj.Status__c = 'PUBLISHED';
            }
            update priceJobs;
            if(!priceEntryStageList.isEmpty()){
                update priceEntryStageList;
            }
            */
        }
    }
}
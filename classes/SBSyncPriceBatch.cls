global class SBSyncPriceBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {   
 
    public static Map<String, String> CONSTANT_MAP = SBSettingsHelper.fetchSBConstant(SBConstants.PRICE_APP_SYNC_CMD_MODULE);
    
    global static String PJB_STATUS_NOTSTARTED = 'NOT STARTED';
    global static String PJB_STATUS_INPROGRESS = 'IN PROGRESS';
    global static String PJB_STATUS_COMPLETED = 'COMPLETED';
    global static String PJB_STATUS_ERROR = 'ERROR';
    
    global static String PJ_STATUS_NOTSTARTED = 'NOT STARTED';
    global static String PJ_STATUS_INPROGRESS = 'IN PROGRESS';
    global static String PJ_STATUS_STAGED = 'STAGED';
    global static String PJ_STATUS_ERROR = 'ERROR';
    global static String PJ_STATUS_PUBLISHED = 'PUBLISHED';
    
    global static String PJBL_STATUS_ERROR = 'ERROR';
    global static String PJBL_STATUS_COMPLETED = 'COMPLETED';
    
    global String jobId = '';
    global String pjbId = '';
    //To restrict creation of Source PBE in staging if already created in this batch
    global Set<String> prodSPBEntryPBEStaging = new Set<String>();

    global SBSyncPriceBatch(String jobId, String pjbId){
        this.jobId = jobId;
        this.pjbId = pjbId;
    }
    
    global Database.QueryLocator start(Database.BatchableContext bc) {
        Price_Job__c pj = [SELECT Id, Status__c, Source_Price_Book__c, Effective_Start_Date__c, Effective_End_Date__c FROM Price_Job__c WHERE Id = :jobId LIMIT 1];
        String sourcePricebookId = pj.Source_Price_Book__c;
        
        //gathering all target pricebookentries and products to make aggregate queries instead of single queries for each one
        //Target Pricebook Entries
        String prodIds = '';
        Price_Job_Batch__c pjb = [SELECT Id, Status__c, Apex_Batch_Id__c, Pricebook_Ids__c, Product_Ids__c, Job_Id__c, No_of_Records_Completed__c, No_of_Records_Errored__c FROM Price_Job_Batch__c WHERE Id = :pjbId LIMIT 1];
        if(String.isNotBlank(pjb.Product_Ids__c)){
            prodIds = pjb.Product_Ids__c;
        }
        List<String> localProdIds = prodIds.split(',');
        List<String> productIds = new List<String>();
        System.debug('getBatchesOfJob: productIds: '+productIds);
        for(String pdId: localProdIds){
            if(String.isNotBlank(pdId)){
                productIds.add(pdId);
            }
        }
        System.debug('getBatchesOfJob: productIds: '+(productIds.size() > 0));
        String pbIds = '';
        if(String.isNotBlank(pjb.Pricebook_Ids__c)){
            pbIds = pjb.Pricebook_Ids__c;
        }
        List<String> localPbIds = pbIds.split(',');
        List<String> pricebookIds = new List<String>();
        for(String pdId: localPbIds){
            if(String.isNotBlank(pdId)){
                pricebookIds.add(pdId);
            }
        }
        System.debug('getBatchesOfJob: pricebookIds: '+pricebookIds);
        
        String pbeQueryString = 'SELECT Id, Product2Id, Pricebook2Id , CurrencyIsoCode FROM PricebookEntry';
        String whereQuery = '';
        whereQuery += 'Pricebook2Id != :sourcePricebookId AND IsActive = true';
        //whereQuery += 'IsActive = true';
        if(productIds.size() > 0){
            if(String.isNotBlank(whereQuery)){
                whereQuery += ' AND ';
            }
            whereQuery += 'Product2Id IN :productIds';
        }
        if(pricebookIds.size() > 0){
            if(String.isNotBlank(whereQuery)){
                whereQuery += ' AND ';
            }
            whereQuery += 'Pricebook2Id IN :pricebookIds';
        }
        if(pj.Effective_Start_Date__c != null && pj.Effective_End_Date__c != null){
            if(String.isNotBlank(whereQuery)){
                whereQuery += ' AND ';
            }
            Date startDate = pj.Effective_Start_Date__c;
            Date endDate = pj.Effective_End_Date__c;
            whereQuery += ' (((Effective_From__c = null OR Effective_From__c <= :startDate) AND (Effective_To__c >= :startDate OR Effective_To__c = null)) ';
            whereQuery += ' OR ((Effective_From__c = null OR Effective_From__c <= :endDate) AND (Effective_To__c >= :endDate OR Effective_To__c = null))) ';
        }else if(pj.Effective_Start_Date__c != null){
            if(String.isNotBlank(whereQuery)){
                whereQuery += ' AND ';
            }
            Date startDate = pj.Effective_Start_Date__c;
            whereQuery += ' ((Effective_From__c = null OR Effective_From__c <= :startDate) AND (Effective_To__c >= :startDate OR Effective_To__c = null)) ';
        }else if(pj.Effective_End_Date__c != null){
            if(String.isNotBlank(whereQuery)){
                whereQuery += ' AND ';
            }
            Date endDate = pj.Effective_End_Date__c;
            whereQuery += ' ((Effective_From__c = null OR Effective_From__c <= :endDate) AND (Effective_To__c >= :endDate OR Effective_To__c = null)) ';
        }
        System.debug('getBatchesOfJob: whereQuery: '+whereQuery);
        
        return Database.getQueryLocator(pbeQueryString+' WHERE '+whereQuery); 
    }
    
    global void execute(Database.BatchableContext bc, List<PricebookEntry> pricebookEntries) {
        continueWithPricebookEntryUpdates(jobId, pjbId, pricebookEntries, prodSPBEntryPBEStaging);
    }
    
    
    global void finish(Database.BatchableContext bc) {
        Price_Job_Batch__c pjb = [SELECT Id, Status__c, Apex_Batch_Id__c, Pricebook_Ids__c, Product_Ids__c, Job_Id__c, No_of_Records_Completed__c, No_of_Records_Errored__c FROM Price_Job_Batch__c WHERE Id = :pjbId LIMIT 1];
        if(pjb.No_of_Records_Errored__c > 0){
            updatePriceJobBatch(pjbId, SBSyncPriceBatch.PJB_STATUS_ERROR);
        }else{
            updatePriceJobBatch(pjbId, SBSyncPriceBatch.PJB_STATUS_COMPLETED);
        }
        List<Price_Job_Batch__c> pjbs = [SELECT Id, Status__c FROM Price_Job_Batch__c WHERE Job_Id__c = :jobId];
        Boolean shouldUpdatePj = true;
        for(Price_Job_Batch__c pjbLocal: pjbs){
            if(pjbLocal.Status__c != SBSyncPriceBatch.PJB_STATUS_ERROR && pjbLocal.Status__c != SBSyncPriceBatch.PJB_STATUS_COMPLETED){
                shouldUpdatePj = false;
            }
        }
        if(shouldUpdatePj){
            Price_Job__c pj = [SELECT Id, Status__c, Source_Price_Book__c, Effective_Start_Date__c, Effective_End_Date__c FROM Price_Job__c WHERE Id = :jobId LIMIT 1];
            pj.Status__c = PJ_STATUS_STAGED;
            update pj;
        }
    }
    
    
    global static void updatePriceJobBatch(String jobBatchId, String status) {
        Price_Job_Batch__c priceJobBatch = [SELECT Id, Status__c FROM Price_Job_Batch__c WHERE Id = :jobBatchId LIMIT 1];
        priceJobBatch.Status__c = status;
        update priceJobBatch;
    }
    
    global static void insertNewPriceJobBatchLog(String status, String jobBatchId, String pbeId, String errorMessage){
        Price_Job_Batch_Log__c pjbl = new Price_Job_Batch_Log__c(
            Price_Job_Batch__c = jobBatchId,
            Record_Id__c = pbeId,
            Status__c = status,
            Error_Info__c = errorMessage
        );
        insert pjbl;
    }
        
    global static void continueWithPricebookEntryUpdates(String jobId, String pjbId, List<PricebookEntry> targetPBEntries, Set<String> prodSPBEntryPBEStaging){
        Price_Job__c pj = [SELECT Id, Status__c, Source_Price_Book__c, Effective_Start_Date__c, Effective_End_Date__c FROM Price_Job__c WHERE Id = :jobId LIMIT 1];
        String sourcePricebookId = pj.Source_Price_Book__c;
        
        Price_Job_Batch__c pjb = [SELECT Id, Status__c, Apex_Batch_Id__c, Pricebook_Ids__c, Product_Ids__c, Job_Id__c, No_of_Records_Completed__c, No_of_Records_Errored__c  FROM Price_Job_Batch__c WHERE Id = :pjbId LIMIT 1];
        
        Integer completedPBE = 0;
        Integer erroredPBE = 0;
        
        Set<String> finalProdIds = new Set<String>();
        Set<String> finalPbeIds = new Set<String>();
        for (PricebookEntry pbEntry : targetPBEntries) {
            if(String.isNotBlank(pbEntry.Product2Id)){
                finalProdIds.add(pbEntry.Product2Id);
                finalPbeIds.add(pbEntry.Id);
            }
        }
        System.debug('continueWithPricebookEntryUpdates: finalPbeIds: '+finalPbeIds);
        System.debug('continueWithPricebookEntryUpdates: finalProdIds: '+finalProdIds);
        Map<String, String> prodToSpb = new Map<String, String>();
        Map<String, String> prodToPublishedSpb = new Map<String, String>();
        Map<String, Double> prodToPrice = new Map<String, Double>();
        
        Set<String> prodsHavingSourcePBEStaging = new Set<String>();
        Set<Pricebook_Entry_Stage__c> prodsSourcePBEStagingTobeUpdated = new Set<Pricebook_Entry_Stage__c>();
        if(finalProdIds.size() > 0){
            // Source Products to Pricebook Entries
            List<PricebookEntry> sourcePricebookEntries = [SELECT Id, Product2Id, UnitPrice FROM PricebookEntry WHERE Pricebook2Id =: sourcePricebookId AND Product2Id IN :finalProdIds AND IsActive = true];
            for(PricebookEntry pbe: sourcePricebookEntries){
                prodToSpb.put(pbe.Product2Id, pbe.Id);
                prodToPublishedSpb.put(pbe.Product2Id, pbe.Id);
                prodToPrice.put(pbe.Product2Id, pbe.UnitPrice);
            }
            System.debug('continueWithPricebookEntryUpdates: prodToSpb: '+prodToSpb);
            System.debug('continueWithPricebookEntryUpdates: prodToPublishedSpb: '+prodToPublishedSpb);
            System.debug('continueWithPricebookEntryUpdates: prodToPrice: '+prodToPrice);
            //Override the PBE prod ones with staging ones if any exists
            Date priceJobEffectiveStartDate = pj.Effective_Start_Date__c;
            List<Pricebook_Entry_Stage__c> pbeStages = SBPAPriceBookEntrySelector.getExistingPriceBookEntryStaging(sourcePricebookId, finalProdIds, priceJobEffectiveStartDate, 'ASC');
            for(Pricebook_Entry_Stage__c pbes: pbeStages){
                prodToSpb.put(pbes.Product__c, pbes.Id);
                prodToPrice.put(pbes.Product__c, pbes.price__c);
                if(pj.Id == pbes.Price_Job__c){
                    prodsHavingSourcePBEStaging.add(pbes.Product__c);
                }else if(pbes.Price_Job__c == null && pbes.Effective_Start_Date__c == pj.Effective_Start_Date__c){
                    prodsSourcePBEStagingTobeUpdated.add(pbes);
                    prodsHavingSourcePBEStaging.add(pbes.Product__c);
                }
            }
            System.debug('continueWithPricebookEntryUpdates: prodsHavingSourcePBEStaging: '+prodsHavingSourcePBEStaging);
        }
        
        //Check if the selected products have respective price book entires under source pricebook, if not mark them as errored
        Map<String, SBPriceBatchAPI.SBPriceBatchAPIResponse> pbIdToPrice = new Map<String, SBPriceBatchAPI.SBPriceBatchAPIResponse>();
        String dateFormatted = SSUtil.getYYYYMMDDFromdate(Date.today());
        if(pj.Effective_Start_Date__c != null){
            dateFormatted = SSUtil.getYYYYMMDDFromdate(pj.Effective_Start_Date__c);
        }
        Set<String> successPbes = new Set<String>();
        Map<String, String> erroredPbes = new Map<String, String>();
        for (PricebookEntry pbEntry : targetPBEntries) {
            try{
                if(prodToSpb.containsKey(pbEntry.Product2Id)){
                    String targetPricebookId = pbEntry.Pricebook2Id;
                    String responseBody = SSUtil.makeHttpRequest('', 'GET', 'priceBatch?sourcePriceBookId='+sourcePricebookId+'&targetPriceBookId='+targetPricebookId+'&productId='+pbEntry.Product2Id+'&startDate='+dateFormatted);
                    System.debug('API Request:'+'priceBatch?sourcePriceBookId='+sourcePricebookId+'&targetPriceBookId='+targetPricebookId+'&productId='+pbEntry.Product2Id+'&startDate='+dateFormatted);
                    System.debug('API Response:'+responseBody);                
                    SBPriceBatchAPI.SBPriceBatchAPIResponse resp = (SBPriceBatchAPI.SBPriceBatchAPIResponse)JSON.deserialize(responseBody, SBPriceBatchAPI.SBPriceBatchAPIResponse.class);
                    pbIdToPrice.put(pbEntry.Id, resp);
                    successPbes.add(pbEntry.Id);
                }else{
                    erroredPBE = erroredPBE+1;
                    erroredPbes.put(pbEntry.Id, 'No Source Price Book Found');
                }
            }catch(Exception e){
                System.debug('Exception'+e);
                erroredPBE = erroredPBE+1;
                erroredPbes.put(pbEntry.Id, e.getStackTraceString());
            }
        }
        
        System.debug('continueWithPricebookEntryUpdates: erroredPBE: '+erroredPBE);
        
        //Update null pbes staging with this job Id
        List<Pricebook_Entry_Stage__c> toUpdateExistingPBESwithJobId = new List<Pricebook_Entry_Stage__c>();
        if(prodsSourcePBEStagingTobeUpdated.size() > 0){
            for(Pricebook_Entry_Stage__c pbesExisting: prodsSourcePBEStagingTobeUpdated){
                Pricebook_Entry_Stage__c pbes = new Pricebook_Entry_Stage__c(
                    Id = pbesExisting.Id,
                    Price_Job__c = pj.Id,
                    Action__c = 'Create',
                    Status__c = 'Staged'
                );
                if(prodToPublishedSpb.containsKey(pbesExisting.Product__c)){
                    pbes.Pricebook_Entry__c = prodToPublishedSpb.get(pbesExisting.Product__c);
                }
                toUpdateExistingPBESwithJobId.add(pbes);
            }
        }
        if(toUpdateExistingPBESwithJobId.size() > 0){
            update toUpdateExistingPBESwithJobId;
        }
        System.debug('continueWithPricebookEntryUpdates: toUpdateExistingPBESwithJobId: '+toUpdateExistingPBESwithJobId);
       
        //Create Source PBE Staging if doesn't exist
        List<Pricebook_Entry_Stage__c> toInsertPbesSourceStaging = new List<Pricebook_Entry_Stage__c>();
        if(finalProdIds.size() > 0){
            for(String prodId: finalProdIds){
                String prodSPB = prodId+sourcePricebookId;
                if(prodToPrice.containsKey(prodId) &&
                  !prodsHavingSourcePBEStaging.contains(prodId) && 
                  !prodSPBEntryPBEStaging.contains(prodSPB)){
                      Pricebook_Entry_Stage__c pbeStage = new Pricebook_Entry_Stage__c();
                      
                      if(prodToPublishedSpb.containsKey(prodId)){
                        pbeStage.Pricebook_Entry__c = prodToPublishedSpb.get(prodId);
                      }
                      pbeStage.Product__c = prodId;
                      pbeStage.Price_Book__c = sourcePricebookId;
                      pbeStage.Effective_End_Date__c = pj.Effective_End_Date__c;
                      pbeStage.Effective_Start_Date__c = pj.Effective_Start_Date__c;
                      pbeStage.Action__c = 'Create';
                      pbeStage.Status__c = 'Staged';
                      pbeStage.Price_Job__c = pj.Id;
                      pbeStage.price__c = prodToPrice.get(prodId);
                      if(prodToSpb.containsKey(prodId) && (
                        !prodToPublishedSpb.containsKey(prodId) || prodToPublishedSpb.get(prodId) != prodToSpb.get(prodId)
                      )){
                        pbeStage.Pricebook_Entry_Staging__c = prodToSpb.get(prodId);                          
                      }
                      toInsertPbesSourceStaging.add(pbeStage);
                      prodSPBEntryPBEStaging.add(prodSPB);
                }
            }
        }
        System.debug('continueWithPricebookEntryUpdates: prodSPBEntryPBEStaging: '+prodSPBEntryPBEStaging);
        if(toInsertPbesSourceStaging.size() > 0){
            insert toInsertPbesSourceStaging;
        }
        
        
        // right now it's causing Mixed DML issues for callouts, so moved it here instead of start
        // you can use salesforce object update APIs to update status but for now it's ok.
        SBSyncPriceBatch.updatePriceJobBatch(pjb.Id, SBSyncPriceBatch.PJB_STATUS_INPROGRESS);
        
        for(String erroredPbeId : erroredPbes.keySet()){
            SBSyncPriceBatch.insertNewPriceJobBatchLog(SBSyncPriceBatch.PJBL_STATUS_ERROR, pjb.Id, erroredPbeId, 
                                                          erroredPbes.get(erroredPbeId));
        }
        
        System.debug('continueWithPricebookEntryUpdates: erroredPbes: '+erroredPbes);
        // Get all existing pbestage entries for pricebook entries, to delete any if needed later
        Map<String, List<Pricebook_Entry_Stage__c>> pbeTopbeStage = new Map<String, List<Pricebook_Entry_Stage__c>>();
        if(successPbes.size() > 0){
            List<Pricebook_Entry_Stage__c> pbeStages = [SELECT Id, Pricebook_Entry__c, Effective_Start_Date__c, Effective_End_Date__c FROM Pricebook_Entry_Stage__c WHERE Status__c = 'Staged' AND 
                                                        Pricebook_Entry__c IN :successPbes AND Price_Job__c =: pj.Id 
                                                        ORDER BY Effective_Start_Date__c ASC];
            for(Pricebook_Entry_Stage__c pbes: pbeStages){
                List<Pricebook_Entry_Stage__c> pbeStagesLocal = new List<Pricebook_Entry_Stage__c>();
                if(pbeTopbeStage.containsKey(pbes.Pricebook_Entry__c)){
                    pbeStagesLocal = pbeTopbeStage.get(pbes.Pricebook_Entry__c);
                }
                pbeStagesLocal.add(pbes);
                pbeTopbeStage.put(pbes.Pricebook_Entry__c, pbeStagesLocal);
            }
        }
        
        
        List<Pricebook_Entry_Stage__c> pbeStageList = new List<Pricebook_Entry_Stage__c>();
        List<String> pbeIdStrings = new List<String>();
        for (PricebookEntry pbEntry : targetPBEntries) {
            try{
                if(prodToSpb.containsKey(pbEntry.Product2Id)){
                    if(successPbes.contains(pbEntry.Id)){
                        System.debug('continueWithPricebookEntryUpdates: pbEntry: '+pbEntry.Id);
                        SBPriceBatchAPI.SBPriceBatchAPIResponse resp = pbIdToPrice.get(pbEntry.Id);
                        System.debug('continueWithPricebookEntryUpdates: price api response: '+resp);
                        if(String.isNotBlank(pbEntry.Product2Id)){
                            Pricebook_Entry_Stage__c pbeStage = new Pricebook_Entry_Stage__c();
                            pbeStage.Pricebook_Entry__c = pbEntry.Id;
                            pbeStage.Product__c = pbEntry.Product2Id;
                            pbeStage.Price_Book__c = pbEntry.Pricebook2Id;
                            pbeStage.Effective_End_Date__c = pj.Effective_End_Date__c;
                            pbeStage.Effective_Start_Date__c = pj.Effective_Start_Date__c;
                            pbeStage.Action__c = 'Create';
                            pbeStage.Status__c = 'Staged';
                            pbeStage.Price_Job__c = pj.Id;
                            pbeStage.price__c = resp.price;
                            pbeStage.Price_Calculation_Trace__c = resp.pricingStackTrace;
                            try{
                                String pbId = pbEntry.Id;
                                // Check and delete all future dated staged entries
                                List<Pricebook_Entry_Stage__c> pbeStages = new List<Pricebook_Entry_Stage__c>();
                                if(pbeTopbeStage.containsKey(pbId)){
                                    pbeStages = pbeTopbeStage.get(pbId);
                                }
                                List<Pricebook_Entry_Stage__c> toDelete = new List<Pricebook_Entry_Stage__c>();
                                for(Pricebook_Entry_Stage__c pbeStageExist: pbeStages){
                                    if((pbeStageExist.Effective_End_Date__c == null ||
                                        pbeStageExist.Effective_End_Date__c >= pj.Effective_Start_Date__c)){
                                            if(pbeStageExist.Effective_Start_Date__c < pj.Effective_Start_Date__c){
                                                pbeStageExist.Effective_End_Date__c = pj.Effective_Start_Date__c.addDays(-1);
                                                update pbeStageExist;
                                            }else{
                                                toDelete.add(pbeStageExist);
                                            }
                                        }
                                }
                                if(toDelete.size() > 0){
                                    delete toDelete;
                                }
                                pbeIdStrings.add(pbEntry.Id);
                                pbeStageList.add(pbeStage);
                            }catch(Exception e){
                                insertNewPriceJobBatchLog(SBSyncPriceBatch.PJBL_STATUS_ERROR, pjb.Id, pbEntry.Id, e.getStackTraceString());
                                erroredPBE = erroredPBE+1;
                            }   
                        }else{
                            completedPBE = completedPBE+1;
                        }
                    }
                }else{
                    erroredPBE = erroredPBE+1;
                    SBSyncPriceBatch.insertNewPriceJobBatchLog(SBSyncPriceBatch.PJBL_STATUS_ERROR, pjb.Id, pbEntry.Id, 'No Source Price Book Found');
                }    
            }catch(Exception e){
                erroredPBE = erroredPBE+1;
                SBSyncPriceBatch.insertNewPriceJobBatchLog(SBSyncPriceBatch.PJBL_STATUS_ERROR, pjb.Id, pbEntry.Id, e.getStackTraceString());
            }
        }
        if (!pbeStageList.isEmpty()) {
            List<Database.SaveResult> results = DataBase.insert(pbeStageList, false);
            for(Integer i=0; i<results.size(); i++){
                Database.SaveResult result = results.get(i);
                if(result.isSuccess()){
                    SBSyncPriceBatch.insertNewPriceJobBatchLog(SBSyncPriceBatch.PJBL_STATUS_COMPLETED, pjb.Id, pbeIdStrings.get(i), '');
                    completedPBE = completedPBE+1;
                }else{
                    String errorString = '';
                    for (Database.Error error : result.getErrors()) {
                        if(String.isNotBlank(errorString)){
                            errorString += ':::';
                        }
                        errorString += error.getMessage();
                    }
                    erroredPBE = erroredPBE+1;
                    SBSyncPriceBatch.insertNewPriceJobBatchLog(SBSyncPriceBatch.PJBL_STATUS_ERROR, pjb.Id, pbeIdStrings.get(i), errorString);
                }
            }
        }
        
        pjb.No_of_Records_Completed__c = (pjb.No_of_Records_Completed__c == null ? 0 : pjb.No_of_Records_Completed__c) + completedPBE;
        pjb.No_of_Records_Errored__c = (pjb.No_of_Records_Errored__c == null ? 0 : pjb.No_of_Records_Errored__c) + erroredPBE;
        update pjb;
    }
    
    
    
}
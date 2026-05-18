public class SBPriceJobsGridController {
    
    public static String PRICE_JOB_STATUS_QUEUED_FOR_PUBLISH = 'IN PROGRESS';
    
    class PriceJobWrapper{
        public String id {set; get;}
        public String name {set; get;}
        public String effectiveStartDate {set; get;}
        public String effectiveStartDateYYYYMMDD {set; get;}
        public String effectiveEndDate {set; get;}
        public String sourcePricebookName {set; get;}
        public String submittedByName {set; get;}
        public String createdDate {set; get;}
        public String status {set; get;}
        public String priceBookStatus {set; get;}
    }
    
    class PriceJobBatchWrapper{
        public String id {set; get;}
        public Integer batchNumber {set; get;}
        public String jobId {set; get;}
        public Date startDate {set; get;}
        public Date endDate {set; get;}
        public String status {set; get;}
        public Integer errors {set; get;}
        public Integer recordsToBeProcessed {set; get;}
        public Integer recordsProcessed {set; get;}
    }
    
	@auraEnabled
    public static String getCurrentJobs(Date lastCreatedDate){
        List<Price_Job__c> priceJobs = [SELECT Id, Name, Effective_Start_Date__c , Effective_End_Date__c,
                                        Source_Price_Book__c, Source_Price_Book__r.Name, Submitted_By__r.Full_Name__c,
                                        CreatedDate, Status__c, Price_Book_Status__c FROM Price_Job__c ORDER BY CreatedDate DESC LIMIT 100];
        List<PriceJobWrapper> priceJobModels = new List<PriceJobWrapper>();
        for(Price_Job__c pj: priceJobs){
            PriceJobWrapper pjw = new PriceJobWrapper();
            pjw.id = pj.Id;
            pjw.name = pj.Name;
            pjw.effectiveStartDate = pj.Effective_Start_Date__c != null ? formattedDate(pj.Effective_Start_Date__c) : '';
            pjw.effectiveStartDateYYYYMMDD = pj.Effective_Start_Date__c != null ? formattedDateYYYYMMDD(pj.Effective_Start_Date__c) : '';
            pjw.effectiveEndDate = pj.Effective_End_Date__c != null ? formattedDate(pj.Effective_End_Date__c) : '';
            pjw.sourcePricebookName = pj.Source_Price_Book__r.Name;
            pjw.submittedByName = pj.Submitted_By__r.Full_Name__c;
            pjw.createdDate = pj.CreatedDate != null ? pj.CreatedDate.format() : '';
            pjw.status = pj.Status__c;
            pjw.priceBookStatus = pj.Price_Book_Status__c;
            priceJobModels.add(pjw);
        }
        return JSON.serialize(priceJobModels);
    }
    
	@auraEnabled
    public static String getJobById(String jobId){
        Price_Job__c pj = [SELECT Id, Name, Effective_Start_Date__c , Effective_End_Date__c,
                                        Source_Price_Book__c, Source_Price_Book__r.Name, Submitted_By__r.Full_Name__c,
                                        CreatedDate, Status__c, Price_Book_Status__c FROM Price_Job__c WHERE Id = :jobId];
        PriceJobWrapper pjw = new PriceJobWrapper();
        if(pj != null){
            pjw.id = pj.Id;
            pjw.name = pj.Name;
            pjw.effectiveStartDate = pj.Effective_Start_Date__c != null ? formattedDate(pj.Effective_Start_Date__c) : '';
            pjw.effectiveStartDateYYYYMMDD = pj.Effective_Start_Date__c != null ? formattedDateYYYYMMDD(pj.Effective_Start_Date__c) : '';
            pjw.effectiveEndDate = pj.Effective_End_Date__c != null ? formattedDate(pj.Effective_End_Date__c) : '';
            pjw.sourcePricebookName = pj.Source_Price_Book__r.Name;
            pjw.submittedByName = pj.Submitted_By__r.Full_Name__c;
            pjw.createdDate = pj.CreatedDate != null ? pj.CreatedDate.format() : '';
            pjw.status = pj.Status__c;
            pjw.priceBookStatus = pj.Price_Book_Status__c;
        }
        return JSON.serialize(pjw);
    }
    
    public static String formattedDate(Date dateValue){
        if(dateValue != null){
            try{
                return dateValue.month()+'/'+dateValue.day()+'/'+dateValue.year();
            }catch(Exception e){}
        }
        return '';
    }
    
    public static String formattedDateYYYYMMDD(Date dateValue){
        if(dateValue != null){
            try{
                return 
                    dateValue.year()+'-'+
                    (dateValue.month() < 10 ? '0'+String.valueOf(dateValue.month()) : String.valueOf(dateValue.month()))+'-'+
                    (dateValue.day() < 10 ? '0'+String.valueOf(dateValue.day()) : String.valueOf(dateValue.day()));
            }catch(Exception e){}
        }
        return '';
    }
    
	@auraEnabled
    public static String getBatchesOfJob(String jobId){
        System.debug('getBatchesOfJob: jobId: '+jobId);
        List<PriceJobBatchWrapper> pjbws = new List<PriceJobBatchWrapper>();
        
        Price_Job__c pj = [SELECT Id, Status__c, Source_Price_Book__c, Effective_Start_Date__c, Effective_End_Date__c FROM Price_Job__c WHERE Id = :jobId LIMIT 1];
        String sourcePricebookId = pj.Source_Price_Book__c;
        
        List<Price_Job_Batch__c> priceJobBatches = [SELECT Id, Pricebook_Ids__c, Product_Ids__c, Job_Id__c, 
                                                    Job_Id__r.Effective_Start_Date__c, Status__c, No_of_Records_Completed__c,
                                                    No_of_Records_Errored__c  
                                                    FROM Price_Job_Batch__c WHERE Job_Id__c = :jobId];
        System.debug('getBatchesOfJob: priceJobBatches: '+priceJobBatches);
        for(Price_Job_Batch__c pjb: priceJobBatches){
            PriceJobBatchWrapper pjbw = new PriceJobBatchWrapper();
            pjbw.id = pjb.Id;
            pjbw.jobId = pjb.Job_Id__c;
            pjbw.startDate = pjb.Job_Id__r.Effective_Start_Date__c;
            pjbw.status = pjb.Status__c;
            String prodIds = '';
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
            String pbeQueryString = 'SELECT COUNT(Id) myCount FROM PricebookEntry';
            String whereQuery = '';
            whereQuery += 'Pricebook2Id != :sourcePricebookId';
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
            if(String.isNotBlank(whereQuery)){
                List<AggregateResult> resp = Database.query(pbeQueryString+' WHERE '+whereQuery);
                System.debug('getCurrentJobs: '+resp);
                if(resp.size() > 0){
                    pjbw.recordsToBeProcessed = Integer.valueOf(resp.get(0).get('myCount'));
                }else{
                    pjbw.recordsToBeProcessed = 0;
                }
            }else{
                pjbw.recordsToBeProcessed = 0;
            }
            try{
                pjbw.recordsProcessed = Integer.valueOf(pjb.No_of_Records_Completed__c);
            }catch(Exception e){
                pjbw.recordsProcessed = 0;
            }
            try{
                pjbw.errors = Integer.valueOf(pjb.No_of_Records_Errored__c);
            }catch(Exception e){
                pjbw.errors = 0;
            }
            pjbw.batchNumber = pjbws.size() + 1;
            System.debug('pjbw: '+pjbw);
            pjbws.add(pjbw);
        }
        return JSON.serialize(pjbws);
    }

    @auraEnabled
    public static String publishPriceJob(String jobId, Boolean readyForPublish, Boolean isRepublish){
        Map<String,Object> res = new Map<String, Object>();
        List<Price_Job__c> priceJobs = 
            [SELECT Id, Name, Effective_Start_Date__c , Effective_End_Date__c,
                Source_Price_Book__c, Source_Price_Book__r.Name, Submitted_By__r.Full_Name__c,
                CreatedDate, Status__c, Price_Book_Status__c, Ready_For_Published__c 
                FROM Price_Job__c 
                WHERE Id =: jobId
                ORDER BY CreatedDate DESC LIMIT 1];
        List<PriceJobWrapper> priceJobModels = new List<PriceJobWrapper>();
        List<String> priceJobIdsToPublishRightNow = new List<String>();
        for(Price_Job__c pj: priceJobs){
            pj.Ready_For_Published__c = readyForPublish; 
            pj.Status__c = readyForPublish ? PRICE_JOB_STATUS_QUEUED_FOR_PUBLISH : 'STAGED';
            if(pj.Effective_Start_Date__c <= Date.today()){
                priceJobIdsToPublishRightNow.add(pj.Id);
            }
        }
        update priceJobs;
        if(priceJobIdsToPublishRightNow.size() > 0){
            Map<String, String> CONSTANT_MAP = SBSettingsHelper.fetchSBConstant(SBConstants.PRICE_APP_SYNC_CMD_MODULE);
            SBPriceJobSyncBatch sbPriceJobSyncBatchObj = new SBPriceJobSyncBatch(priceJobIdsToPublishRightNow);
            
            Integer SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH = 50;
            if(CONSTANT_MAP.containsKey('PRICING_APP_MAX_PUBLISH_PBENT_PER_BATCH')){
                try{
                    SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH = Integer.valueOf(CONSTANT_MAP.get('PRICING_APP_MAX_PUBLISH_PBENT_PER_BATCH'));
                }catch(Exception e){
                    
                }
            }
            if(isRepublish){
                SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH = 1;
            }
            
            ID batchId = Database.executeBatch(sbPriceJobSyncBatchObj, SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH);
            System.debug('Immediately Publishing for: '+priceJobIdsToPublishRightNow);
        }
        res.put('status', true);
        res.put('jobId', jobId);
        return JSON.serialize(res);
    }

    @AuraEnabled
    public static List<Pricebook_Entry_Stage__c > queryPricebookEntriesStage(String priceJobId) {
        return [
            SELECT Id, Product__c, Product__r.ProductCode,  Price_Book__c, 
                Price_Book__r.Name, price__c, Price_Calculation_Trace__c, Status__c, Error_Message__c  
                FROM Pricebook_Entry_Stage__c 
                WHERE Price_Job__c =:priceJobId
                ORDER BY Product__r.ProductCode
        ];
    }
}
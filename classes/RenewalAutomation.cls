public class RenewalAutomation {
    
    
    public static final String BATCH_TYPE_RENEWAL = 'Renewal';
    public static final String BATCH_TYPE_FORECAST = 'Forecast';    
    
    public static final String CONTRACT_RECORD_TYPE = 'Contract';
    public static final Boolean THRESHOLD_CHECK_DISABLED = false;      
    
    public static final String COUNT_FIELDS = 'COUNT(Id) cnt';
    public static final String RENEWAL_FIELDS = 'Id, SBQQ__RenewalQuoted__c, SBQQ__RenewalForecast__c, Renewal_Automation_Enabled__c';
    
    public List<Contract> contracts = new List<Contract>();
    public List<Contract> updateContracts = new List<Contract>();
    
    public List<Renewal_Batch_Queue__c> batchQueue = new List<Renewal_Batch_Queue__c>();
    
    public Renewal_Automation__mdt config;
    public Date yesterdayDate = (Date.today()).addDays(-1);
    
    
    public Map<String,Id> batchClassMap {
        get { 
            if (batchClassMap == null) {
                Map<String,Id> batchMap = new Map<String,Id>();
                
                List<ApexClass> classes = [SELECT Id, Name FROM ApexClass WHERE Name IN ('RenewalAutomationBatch', 'RenewalForecastBatch', 'RenewalAutomationQueueBatch', 'RenewalForecastQueueBatch') LIMIT 4];
                if (classes.size() > 0) {
                    for (ApexClass c :classes) {
                        BatchMap.put(c.Name, c.Id);
                    }
                }
                
                batchClassMap = batchMap;
            }
            
            return batchClassMap; 
        }
        set { batchClassMap = value; }
    }
    
    public Id recordTypeId {
        get {
            Map<String, RecordType> rt = Utils.getRecordTypes('Contract');
            if (rt.containsKey(CONTRACT_RECORD_TYPE)) {
                recordTypeId = rt.get(CONTRACT_RECORD_TYPE).Id;
            }
            
            return recordTypeId;
        }
        set {recordTypeId = value;}
    }
    
    /**
* Constructor
*/
    
    public RenewalAutomation() {
        // load the config
        this.getConfig();
    }
    
    /**
* Load the interval config
*/
    
    private Renewal_Automation__mdt getConfig() {
        
        List<Renewal_Automation__mdt> conf = [SELECT Admin_Email__c, Days__c, Threshold__c, Threshold_Enabled__c, Enabled__c, Enabled_From_Date__c, Forecast_Enabled__c, Exclude_Solution_Area__c, Exclude_Issues__c FROM Renewal_Automation__mdt LIMIT 1];
        if (conf.size() == 1)
            this.config = conf[0];
        
        return this.config;
    }
    
    private String getExcludeFromSolutionAreaCondition() {
        String cond = null;
        
        if (this.config.Exclude_Solution_Area__c != null) {
            String excludeStr = this.config.Exclude_Solution_Area__c.replace(' ','');
            String[] saExcludes = excludeStr.split(',');
            cond = ' AND Has_Solution_Area__c excludes (';
            for(String ex :saExcludes)
                cond+='\''+ex+'\'';
            cond += ')';
        }
        
        return cond;
    }
    
    private String getExcludeFromIssues() {
        String cond = null;
        
        if (this.config.Exclude_Issues__c != null) {
            String excludeStr = this.config.Exclude_Issues__c.replace(' ','');
            String[] saExcludes = excludeStr.split(',');
            cond = ' AND Issues__c excludes (';
            for(String ex :saExcludes)
                cond+='\''+ex+'\'';
            cond += ')';
        }
        
        return cond;
    }
    
    
    /**
* Count the number of line in a contract by combining the number of subscriptions and unique root id with an asset prefix
*/
    private Integer getContractLineCount(List<SBQQ__Subscription__c> subs) {
        
        Set<String> assetSet = new Set<String>();
        
        for (SBQQ__Subscription__c sub :subs){
            String root = String.valueOf(sub.SBQQ__RootId__c);
            if (root!=null && root.startsWith('02i')) {
                assetSet.add(root);
            }
        } 
        
        return subs.size() + assetSet.size();
    } 
    
    /**
* Check all of the contract against thresholds and other validation
*/
    public void prepare(List<Contract> sc, Id jobId, String type, boolean thresholdCheckDisabled) {
        
        if (sc.size() == 0) return;
        
        this.contracts = (List<Contract>) sc;
        
        System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.prepare :: contracts = ' + this.contracts);
        
        // get subs (this does not work in batch query selector)
        Map<Id, Contract> subMap = new Map<Id, Contract>([SELECT Id, (SELECT Id, SBQQ__RootId__c FROM SBQQ__Subscriptions__r)  FROM Contract WHERE Id = :this.contracts]);
        System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.prepare :: subMap = ' + subMap);
        
        //Create Queue Record
        List<Renewal_Batch_Queue__c> jobQueue = new List<Renewal_Batch_Queue__c>();
        
        for (Contract con: this.contracts) { 
            
            System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.prepare :: con = ' + con);
            Renewal_Batch_Queue__c item = new Renewal_Batch_Queue__c();
            item.Contract__c = con.Id;
            item.Job__c = jobId;
            item.Status__c = 'Pending';
            
            if (subMap.containsKey(con.Id) && subMap.get(con.Id).SBQQ__Subscriptions__r != null) {
                
                List<SBQQ__Subscription__c> subs = subMap.get(con.Id).SBQQ__Subscriptions__r;
                System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.prepate :: subs = ' + subs);
                
                item.Subscription_Count__c = subs.size();
                item.Line_Count__c = this.getContractLineCount(subs);
                
                // check if threshold is enabled, auto fail it unless the threshold is turned off
                if (this.getConfig().Threshold_Enabled__c == true && thresholdCheckDisabled != true) {
                    
                    if (item.Line_Count__c > this.getConfig().Threshold__c) {
                        item.Status__c = 'Failed';
                        item.Exception__c = 'Line count threshold exceeded';
                        item.Exception_Type__c = 'Threshold Exceeded';
                        item.Completed__c = DateTime.now();
                    }
                    
                }
            }
            
            jobQueue.add(item);
        }
        
        if (jobQueue.size() > 0) {
            insert jobQueue;
        }
        
    }
    
    /**
* Process the forecasting or renewal generation
* This is expecting 1 contract/Queue Item at a time
*/
    
    public void process(List<Renewal_Batch_Queue__c> sc) {
        if (sc.size() == 0) return;
        
        // Disable the contract trigger
        ContractTriggerHandler.enabled = false;
        
        System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.process :: start');
        
        this.batchQueue = sc.clone();
        Renewal_Batch_Queue__c queueItem = (Renewal_Batch_Queue__c)this.batchQueue[0];
        
        // update contracts and job
        // link the job and contract together
        // then try the renewal
        
        Contract contractUpdate = new Contract(
            Id = queueItem.Contract__c,
            Last_Queue_Item__c = queueItem.Id 
        );
        
        System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.process :: contractUpdate = ' + contractUpdate);
        
        Try {
            
            update contractUpdate;    
        } catch (DMLException ex) {
            this.queueItemFinished(queueItem, true, ex);
            return;
        }
        
        
        Renewal_Batch_Queue__c batchQueueUpdate = new Renewal_Batch_Queue__c(
            Id = queueItem.Id,
            Status__c = 'Queued',
            Started__c = DateTime.now()
        );
        System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.process :: batchQueueUpdate = ' + batchQueueUpdate);
        
        update batchQueueUpdate;
        
        // Try renewing now
        Try {
            if (queueItem.Job_Type__c == RenewalAutomation.BATCH_TYPE_RENEWAL) {
                contractUpdate.SBQQ__RenewalQuoted__c  = true;
                contractUpdate.Renewal_Forecast_Run__c = true;
            } else if (queueItem.Job_Type__c == RenewalAutomation.BATCH_TYPE_FORECAST) {
                contractUpdate.SBQQ__RenewalForecast__c  = true;
                /*if(contractUpdate.SBQQ__Order__r.Business_Unit__c!=null && contractUpdate.SBQQ__Order__r.Business_Unit__c=='OneIdentity'){
                    contractUpdate.SBQQ__RenewalQuoted__c  = true;
                }*/
            }
            update contractUpdate;  
            
            this.queueItemFinished(queueItem, false, null);
            
        } catch(Exception ex){
            // renew failed
            this.queueItemFinished(queueItem, true, ex);
        }
    }
    
    /**
* Called when a queue item has completed to update the queues status and report any errors.
*/
    private void queueItemFinished(Renewal_Batch_Queue__c queueItem, Boolean fail, Exception ex) {
        /*
System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.queueItemFinished :: Fail = ' + fail);

String exMsg = (ex != null ? ex.getMessage() : '');
System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.queueItemFinished :: exMsg = ' + exMsg);
Integer maxSize = 225;
if(exMsg.length() > maxSize ) {
exMsg = exMsg.substring(0, maxSize);
}
System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.queueItemFinished :: exMsg (trunc) = ' + exMsg);

Renewal_Batch_Queue__c batchQueueUpdate = new Renewal_Batch_Queue__c(
Id = queueItem.Id,
Status__c = (fail == true ? 'Failed' : 'Success'),
Exception__c = exMsg,
Exception_Full__c = (ex != null ? ex.getMessage() : ''),
Exception_Type__c = (ex != null ? 'System' : ''),
Completed__c = DateTime.now()
);

update batchQueueUpdate;
*/
    }
    
    
    /*
* Queue and Batch Query Helpers
*/
    
    /**
* Get Custom conditions
*/
    public String getCustomConditions() {
        
        string cond = '';
        // add configured conditions
        if (this.config.Enabled_From_Date__c != null) 
            cond += ' AND EndDate >= ' + String.valueOf(this.config.Enabled_From_Date__c).replace(' 00:00:00', '') + ' ';
        
        String exCond = this.getExcludeFromSolutionAreaCondition();
        if (exCond!=null)
            cond += exCond;
        
        String exIssues = this.getExcludeFromIssues();
        if (exIssues!=null)
            cond += exIssues;
        
        return cond;
    }
    
    public static String getDateYYYYMMDD(DateTime d){
        String month = d.month() < 10 ? '0' + String.valueOf(d.month()) : String.valueOf(d.month());
        String day = d.day()   < 10 ? '0' + String.valueOf(d.day()) : String.valueOf(d.day());
        return d.year() + '-' + month + '-' + day;
    }
    
    /**
* Build the forecast query string
*/
    public String buildForecastAutomationQuery(String feilds){
        Decimal d= (this.config.Days__c != null? this.config.Days__c : 150);
        DateTime oiCheckDate = (DateTime.now()).addDays(-1);
        //We are enabling Renewal forecasting only for One Identity
        String query = 'SELECT ' + feilds + ' FROM Contract WHERE Renewal_Forecast_Run__c=false AND SBQQ__RenewalQuoted__c = false AND SBQQ__RenewalForecast__c = false AND RecordTypeId=\''+this.recordTypeId+'\' AND SBQQ__RenewalOpportunity__c = NULL ' +
            ' AND SBQQ__Order__r.Business_Unit__c=\'OneIdentity\' AND (CreatedDate <= '+oiCheckDate.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'')+' OR SBQQ__Opportunity__r.CloseDate <= '+getDateYYYYMMDD(oiCheckDate)+') '+
            ' AND CreatedDate >= 2026-03-15T00:00:00Z AND Id NOT IN (SELECT Contract__c FROM Renewal_Batch_Queue__c) ';
        
        // add configured conditions
        query += this.getCustomConditions();
        
        return query;
    }
    
    /**
* Get all the contractIds that are eligible for the renewal forecast
*/
    public static Set<id> getEligibleContractIds(){
        Set<id> contractsIds = new Set<id>();
        List<Contract> contractsWithOpps = [
            SELECT Id, Name, CreatedDate, SBQQ__Opportunity__c
            FROM Contract
            WHERE SBQQ__Opportunity__c IN (
                SELECT OpportunityId
                FROM OpportunityHistory
                WHERE CloseDate != NULL
                AND CloseDate <= TODAY AND StageName = '08 - Closed-Won'
            ) AND SBQQ__RenewalForecast__c = false
        ];
        
        List<Contract> contractswithoutOpp = [
                SELECT Id, Name, CreatedDate, SBQQ__Opportunity__c
                FROM Contract
                WHERE SBQQ__Opportunity__c = NULL AND Renewal_Forecast_Run__c=false AND SBQQ__RenewalQuoted__c = false AND SBQQ__RenewalForecast__c = false 
                      AND RecordType.DeveloperName='Contract' AND CreatedDate <= :DateTime.now().addDays(-1) AND SBQQ__RenewalOpportunity__c=null AND EndDate >  :Date.today() LIMIT 1000
            ];
        if(contractsWithOpps.size()>0){
            for (Contract c : contractsWithOpps) {
                contractsIds.add(c.Id);
            }
        }
        if(contractswithoutOpp.size()>0){
            for (Contract c : contractswithoutOpp) {
                contractsIds.add(c.Id);
            }
        }
        
        return contractsIds;
    }
    
    /**
* The query to select the initial collection of contract that meets the baseline criteria for forecast automation
* this collection is added to the queue batch with a type of forecast
*/
    public String getForecastAutomationQuery() {
        
        String fields = 'Id, Renewal_Forecast_Run__c, SBQQ__RenewalQuoted__c, SBQQ__RenewalForecast__c, Renewal_Automation_Enabled__c';
        String q = this.buildForecastAutomationQuery(fields);
        return q;
    }
    
    /**
* Build a count version of the forecast query
*/
    public String getForecastCountQuery(){
        String fields = 'COUNT(Id) cnt';
        String q = this.buildForecastAutomationQuery(fields);
        
        return q;
    }
    
    /**
* Return the number of contract ready forecast
*/
    public Integer getContractForecastReadyCount() {
        AggregateResult[] results = Database.query(this.getForecastCountQuery());
        if (results.size() == 1) {
            return (Integer)results[0].get('cnt');
        }
        
        return 0;
    }
    
    /**
* Build the renewal query string
*/
    public String buildRenewalAutomationQuery(String fields) {
        Decimal d= (this.config.Days__c != null? this.config.Days__c : 150);
        
        String query = 'SELECT ' + fields + ' FROM Contract WHERE Renewal_Automation_Enabled__c=true AND SBQQ__RenewalQuoted__c=false AND Days_Remaining__c <= '+d+' AND Days_Remaining__c > 0 AND RecordTypeId = \''+this.recordTypeId+'\' ' +
            ' AND Id NOT IN (SELECT Contract__c FROM Renewal_Batch_Queue__c WHERE Job_Type__c = \'' + BATCH_TYPE_RENEWAL + '\') ';
        // add configured conditions
        query += this.getCustomConditions();
        
        return query;
    }
    
    /**
* The query to select the initial collection of contract that meet baseline criterial for renewal automation
* This collection is added to the queue batch and will be furthar filtered down before contract make it to the queue
*/
    
    public String getRenewalAutomationQuery() {
        return this.buildRenewalAutomationQuery(RENEWAL_FIELDS);
    }
    
    /**
* Build a count query for the automation 
*/
    public String getRenewalQueueQuery() {
        return this.buildRenewalAutomationQuery(COUNT_FIELDS);
    }
    
    /**
* Return the number of contracts ready for renewal automation. This is an estimate 
*/
    public Integer queryContractsReadyCount() {
        
        AggregateResult[] results = Database.query(this.getRenewalQueueQuery());
        if (results.size() == 1) {
            return (Integer)results[0].get('cnt');
        }
        
        return 0;
    }
    
    
    
    /**
* Build the renewal queue query string
*/
    public String buildQueueQuery (String fields, String type) {
        return 'SELECT ' + fields + ' FROM Renewal_Batch_Queue__c WHERE Status__c = \'Pending\' ' + (type != null? ' AND Job_Type__c = \'' + type + '\'' : '');
    }
    
    /**
* Get the number of pending queue items
*/
    public Integer queueQueuePendingCount(String type) {
        AggregateResult[] results = Database.query(this.getQueueCountQuery(type));
        if (results.size() == 1) {
            return (Integer)results[0].get('cnt');
        }
        
        return 0;
    }
    
    
    public String getQueuePendingQuery(String type) {
        String fields = 'Id, Status__c, Job__c, Job_Type__c, Exception__c, Started__c, Contract__c, Completed__c ';
        String q = this.buildQueueQuery(fields, type);
        
        return q;
    }
    
    public String getQueueCountQuery(String type) {
        String fields = 'COUNT(Id) cnt';
        String q = this.buildQueueQuery(fields, type);
        return q;
    }
    
    
    private boolean isBatchRunning(String classId) {
        List<AsyncApexJob> jobs = [SELECT Id, ApexClassId, CompletedDate, ExtendedStatus, JobItemsProcessed, JobType, MethodName, NumberOfErrors, Status, TotalJobItems 
                                   FROM AsyncApexJob 
                                   WHERE ApexClassId=:classId
                                   AND Status IN ('Holding', 'Queued', 'Preparing', 'Processing')
                                   LIMIT 1];
        System.debug('RenewalAutomation.isRunning (' + classId + ') = jobs = ' + jobs);
        if (jobs.size() >= 1) {
            return true;
        }
        
        return false;
    }
    
    /*
* Queue Helpers
*/
    
    public boolean isForecastBatchRunning() {
        return isBatchRunning(this.batchClassMap.get('RenewalForecastBatch'));
    }   
    
    public boolean isQueueBatchRunning() {
        return isBatchRunning(this.batchClassMap.get('RenewalAutomationQueueBatch'));
    }   
    
    public boolean isForecastQueueBatchRunning() {
        return isBatchRunning(this.batchClassMap.get('RenewalForecastQueueBatch'));
    }   
    
    
    /**
* Looks for open batch jobs and closes them, this is called after the queue batch is run.
*/
    public void closeJobs() {
        
        List<Renewal_Batch_Job__c> jobs = [SELECT Id FROM Renewal_Batch_Job__c WHERE Status__c='Running' AND Progress__c = 100];
        if (jobs.size() > 0) {
            for(Renewal_Batch_Job__c job: jobs) {
                job.Status__c = 'Completed';
                job.Completed__c = DateTime.now();
            }
        }
        
        update jobs;
    } 
    
    
    public void startQueueBatch() {
        System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.startQueueBatch');
        if (isQueueBatchRunning() == false) {
            System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.startQueueBatch :: Starting');
            RenewalAutomation.createQueueBatch();
        }
        
    }
    /**
* Start the forecast queue batch with auto restart turned on
*/
    public void startForecastQueueBatch() {
        System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.startForecastQueueBatch');
        if (isForecastQueueBatchRunning() == false) {
            System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.startForecastQueueBatch :: Starting');
            RenewalAutomation.createForecastQueueBatch();
        }
    }
    
    /*
* Batch Creation Helpers
*/
    
    /**
* Run Forecast Batch
*/
    public static void createForecastBatch() {
        RenewalAutomation renewal = new RenewalAutomation();
        
        if (renewal.getConfig().Forecast_Enabled__c == true) {
            // Check that there are contract ready to renew
            if (renewal.getContractForecastReadyCount() > 0) {
                // this batch runs more frequently, dont run when another is running.
                if (renewal.isForecastBatchRunning() == false) {
                    // get the query
                    String query = renewal.getForecastAutomationQuery();
                    Set<id> eligibleContractIds = getEligibleContractIds();
                    System.debug('query = ' + query);
                    System.debug('eligibleContractIds = ' + eligibleContractIds.size()+' '+eligibleContractIds);
                       
                    RenewalForecastBatch batchable = new RenewalForecastBatch(query, RenewalAutomation.THRESHOLD_CHECK_DISABLED,eligibleContractIds);
                    database.executebatch(batchable, 200);
                } else {
                    System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.createForecastBatch :: Batch already running');
                }
            } else {
                System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.createForecastBatch :: No Contracts found');
                // attempt to run the queue batch
                renewal.startForecastQueueBatch();
            }
        }
    }
    
    /**
* Run the renewal automation batch process
*/
    
    public static void createBatch() {
        
        RenewalAutomation renewal = new RenewalAutomation();
        
        if (renewal.getConfig().Enabled__c == true) {
            // Check that there are contract ready to renew
            if (renewal.queryContractsReadyCount() > 0) {
                // get the query
                String query = renewal.getRenewalAutomationQuery();
                
                System.debug('query = ' + query);
                RenewalAutomationBatch batchable = new RenewalAutomationBatch(query, RenewalAutomation.THRESHOLD_CHECK_DISABLED);
                database.executebatch(batchable, 200);
                
            } else {
                System.debug(LoggingLevel.DEBUG, 'RenewalAutomation.createBatch :: No Contract found');
                // attempt to run the queue batch
                renewal.startQueueBatch();
            }
        }
    }
    
    /**
* Create Single Batch By Contract
*/
    public static void createSingleBatch(Id contractId) {
        RenewalAutomation.createSingleBatch(contractId, false);
    }
    
    /**
* Create Single Batch By Contract
*/
    public static void createSingleBatch(Id contractId, Boolean bypassFilter) {
        Set<Id> contractIds = new Set<Id>();
        contractIds.add(contractId);
        RenewalAutomation.createBatchForContracts(contractIds, bypassFilter);
    }
    
    /**
* Create Batch for multiple contract
*/
    public static void createBatchForContracts(Set<Id> contractIds, boolean bypassFilter) {
        
        // get the query
        String query = 'SELECT ' + RenewalAutomation.RENEWAL_FIELDS + ' FROM Contract WHERE ';
        
        if (!bypassFilter) {
            RenewalAutomation renewal = new RenewalAutomation();
            query = renewal.getRenewalAutomationQuery() + ' AND ';
        }
        
        List<String> inFilter = new List<String>();
        for (Id i :contractIds) 
            inFilter.add('\''+ String.valueOf(i) +'\'');
        
        query += 'Id IN ('+ (String.join(inFilter, ',')) +')';
        System.debug('query = ' + query);
        RenewalAutomationBatch batchable = new RenewalAutomationBatch(query, RenewalAutomation.THRESHOLD_CHECK_DISABLED);
        database.executebatch(batchable, 200);
        
    }
    
    
    /**
* This is the batch to process the queue
* only one of these can be run at a time - do not run multiple of these.
*/
    public static void createQueueBatch() {
        
        RenewalAutomation renewal = new RenewalAutomation();
        if (renewal.getConfig().Enabled__c == true) {
            
            // get the query
            String query = renewal.getQueuePendingQuery(BATCH_TYPE_RENEWAL);
            RenewalAutomationQueueBatch batchable = new RenewalAutomationQueueBatch(query);
            database.executebatch(batchable, 1);
        }
        
    }
    
    /**
* This is the batch to process the forecast queue
* only one of these can be run at a time - do not run multiple of these.
* this will turn on auto restart so this is not to be used for one-off runs
*/
    public static void createForecastQueueBatch() {
        
        RenewalAutomation renewal = new RenewalAutomation();
        if (renewal.getConfig().Forecast_Enabled__c == true) {
            // get the query
            String query = renewal.getQueuePendingQuery(BATCH_TYPE_FORECAST);
            RenewalForecastQueueBatch batchable = new RenewalForecastQueueBatch(query, true);
            database.executebatch(batchable, 1);
        }
        
    }
    
}
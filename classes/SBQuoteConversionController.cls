public without sharing class SBQuoteConversionController {
    
    public static String JOB_STATUS_COMPLETED  = 'COMPLETED';
    public static String JOB_STATUS_IN_PROGRESS  = 'IN PROGRESS';
    public static String JOB_STATUS_ERROR  = 'ERROR';
    public static String JOB_STATUS_NOT_STARTED  = 'NOT STARTED';

    public static String Step_1  = 'Step 1: Channel to Direct Quote Conversion';
    public static String Step_2  = 'Step 2: Converted Quote Pricing Updates';
    public static String Step_3  = 'Step 3: Auto Renewal Order Creation';
    public static String Step_4  = 'Step 4: Auto Renewal Order Updates (Oracle Order Type)';

    @AuraEnabled
    public static String initiateDirectQuoteJob(String contractStartDate, String contractEndDate,
        String createdDate){ 

        createdDate = Date.today().addDays(1).year()+ '-'+  Date.today().addDays(1).month() + '-'+ Date.today().addDays(1).day(); 
        
        System.debug('SBQuoteConversionController:initiateDirectQuoteJob:contractStartDate: '+contractStartDate);
        System.debug('SBQuoteConversionController:initiateDirectQuoteJob:contractEndDate: '+contractEndDate);
        System.debug('SBQuoteConversionController:initiateDirectQuoteJob:createdDate: '+createdDate);

        Date renewalContractStartDate;
        Date renewalContractEndDate;
        Date orderCreatedDate;

        if(contractStartDate.split('/').size() > 1){
            List<String> contractStartDateList = contractStartDate.split('/');
            System.debug('SBQuoteConversionController:initiateDirectQuoteJob:contractStartDateList: '+contractStartDateList);
            renewalContractStartDate = Date.newinstance(Integer.valueOf(contractStartDateList[2]),
                Integer.valueOf(contractStartDateList[0]), Integer.valueOf(contractStartDateList[1]));
        }else{
            List<String> contractStartDateList = contractStartDate.split('-');
            System.debug('SBQuoteConversionController:initiateDirectQuoteJob:contractStartDateList: '+contractStartDateList);
            renewalContractStartDate = Date.newinstance(Integer.valueOf(contractStartDateList[0]),
                Integer.valueOf(contractStartDateList[1]), Integer.valueOf(contractStartDateList[2]));
        }
        System.debug('SBQuoteConversionController:initiateDirectQuoteJob:renewalContractStartDate: '+renewalContractStartDate);

        if(contractEndDate.split('/').size() > 1){
            List<String> contractEndDateList = contractEndDate.split('/');
            renewalContractEndDate = Date.newinstance(Integer.valueOf(contractEndDateList[2]),
                Integer.valueOf(contractEndDateList[0]), Integer.valueOf(contractEndDateList[1]));
        }else{
            List<String> contractEndDateList = contractEndDate.split('-');
            renewalContractEndDate = Date.newinstance(Integer.valueOf(contractEndDateList[0]),
                Integer.valueOf(contractEndDateList[1]), Integer.valueOf(contractEndDateList[2]));
        }
        System.debug('SBQuoteConversionController:initiateDirectQuoteJob:renewalContractEndDate: '+renewalContractEndDate);

        if(createdDate.split('/').size() > 1){
            List<String> createdDateList = createdDate.split('/');
            orderCreatedDate = date.newinstance(Integer.valueOf(createdDateList[2]),
            Integer.valueOf(createdDateList[0]), Integer.valueOf(createdDateList[1]));
        }else{
            List<String> createdDateList = createdDate.split('-');
            orderCreatedDate = date.newinstance(Integer.valueOf(createdDateList[0]),
                Integer.valueOf(createdDateList[1]), Integer.valueOf(createdDateList[2]));
        }
        System.debug('SBQuoteConversionController:initiateDirectQuoteJob:orderCreatedDate: '+orderCreatedDate);

        Integer maxRecordsProccssed = 5;
        List<SB_Auto_Renewal__mdt> SBAutoRenewalList = 
            [
                SELECT Id,
                Value__c 
                FROM SB_Auto_Renewal__mdt
                WHERE DeveloperName=: 'MAX_RECORDS_PROCESSED'
            ];
        if(!SBAutoRenewalList.isEmpty()){
            maxRecordsProccssed = Integer.valueOf(SBAutoRenewalList[0].Value__c);
        }

        SBQuoteConversionQueueableJob SBQuoteConversionQueueableJobObj = new SBQuoteConversionQueueableJob();
        SBQuoteConversionQueueableJobObj.executedQuoteIds = new List<String>();
        SBQuoteConversionQueueableJobObj.renewalContractStartDate = renewalContractStartDate;
        SBQuoteConversionQueueableJobObj.renewalContractEndDate = renewalContractEndDate;
        SBQuoteConversionQueueableJobObj.createdDate = orderCreatedDate;
        SBQuoteConversionQueueableJobObj.ActionType = SBQuoteConversionQueueableJob.ACTION_STEP_1;
        SBQuoteConversionQueueableJobObj.limitCount = 1;
        SBQuoteConversionQueueableJobObj.maxRecordsProcess = maxRecordsProccssed;

        ID jobID = System.enqueueJob(SBQuoteConversionQueueableJobObj);
        System.debug('SBQuoteConversionController:initiateDirectQuoteJob:jobID : '+jobID);

        SB_Quote_Conversion_Job__c newJob = new SB_Quote_Conversion_Job__c();
        newJob.Name = 'Auto Renewal Job-'+String.valueOf(Datetime.now());
        newJob.Status__c = JOB_STATUS_NOT_STARTED;
        insert newJob;
        Map<String,Object> res = new Map<String,Object>();
        res.put('status', true);
        res.put('jobID', jobID);
        return JSON.serializePretty(res);
    }

    @AuraEnabled
    public static String getRunningJobStatus(){ 
        Map<String,Object> res = new Map<String,Object>();
        List<SB_Quote_Conversion_Job__c> runningJob = 
            [
                SELECT  
                    Id,
                    Status__c
                FROM SB_Quote_Conversion_Job__c
                WHERE (Status__c !=: JOB_STATUS_COMPLETED AND Status__c !=: JOB_STATUS_ERROR)
                AND (CreatedDate = LAST_N_DAYS:1 OR CreatedDate = TODAY)
            ];
        if(!runningJob.isEmpty()){
            res.put('hasJob', true);
        }else{
            res.put('hasJob', false);
        }
        res.put('status', true);
        return JSON.serializePretty(res);
    }

}
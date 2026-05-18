global without sharing  class SBQuoteConversionScheduler implements Schedulable {
    global List<String> executedQuoteIds = new List<String>{};
    global String ActionType;
    global Date renewalContractStartDate;
    global Date renewalContractEndDate;
    global Date createdDate;
    global Integer limitCount = 5;
    global Integer maxRecordsProcess = 5000;

    //global List<String> USER_LIST = new List<String> {'Quest Integration', 'Vikram Datla', 'Maharshi Kuchana', 'Rishu Garg'};
    //global List<String> USER_LIST = new List<String> {'Vikram Datla', 'Maharshi Kuchana', 'Rishu Garg'};
    global List<String> USER_LIST = new List<String>();

    public void execute(SchedulableContext ctx) {
        USER_LIST.add(UserInfo.getName());
        if(ActionType == SBQuoteConversionQueueableJob.ACTION_STEP_2){

            String query = 'SELECT ID FROM SBQQ__Quote__c WHERE SBQQ__Type__c =\'Renewal\''+
                                '  AND SBQQ__Opportunity2__r.StageName NOT IN (\'07 - Won & Submitted\', \'08 - Closed-Won\', \'Closed Lost\')'+
                                '  AND SBQQ__Primary__c = true'+
                                '  AND SBQQ__Status__c in (\'Draft\',  \'1- Waiting Mgmt Approval\',  \'2 - Approved by Mgmt\', \'3 - Sent to Customer\', \'1 - Waiting Mgmt Approval\')'+
                                '  AND (SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate <=: renewalContractEndDate  and SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate >=: renewalContractStartDate)'+
                                '  AND SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.Non_Automatic_Renewal__c = true and SBQQ__NetAmount__c > 0'+
                                '  AND (CREATEDDATE >=: createdDate OR CREATEDDATE= TODAY OR CREATEDDATE= YESTERDAY)'+
                                '  AND createdby.name IN: USER_LIST '+
                                '  order by CREATEDDATE asc';

            SBQuoteConversionBatch SBQuoteConversionBatchObj = new SBQuoteConversionBatch(query, ActionType, 
                renewalContractStartDate, renewalContractEndDate, createdDate, limitCount, maxRecordsProcess);
            Id batchInstanceId = Database.executeBatch(SBQuoteConversionBatchObj, 1);
            System.abortJob(ctx.getTriggerId()); 
            
        }else if(ActionType == SBQuoteConversionQueueableJob.ACTION_STEP_3){
            SBQuoteConversionQueueableJob SBQuoteConversionQueueableJobObj = new SBQuoteConversionQueueableJob();
            SBQuoteConversionQueueableJobObj.executedQuoteIds = new List<String>();
            SBQuoteConversionQueueableJobObj.renewalContractStartDate = renewalContractStartDate;
            SBQuoteConversionQueueableJobObj.renewalContractEndDate = renewalContractEndDate;
            SBQuoteConversionQueueableJobObj.createdDate = createdDate;
            SBQuoteConversionQueueableJobObj.ActionType = SBQuoteConversionQueueableJob.ACTION_STEP_3;
            SBQuoteConversionQueueableJobObj.limitCount = limitCount;
            SBQuoteConversionQueueableJobObj.maxRecordsProcess = maxRecordsProcess;
            System.enqueueJob(SBQuoteConversionQueueableJobObj);
            System.abortJob(ctx.getTriggerId()); 
        }
    }
}
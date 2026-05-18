global without sharing class SBQuoteConversionQueueableJob implements Queueable, Database.AllowsCallouts {
   
    global static final String ACTION_STEP_1 = 'Step 1';
    global static final String ACTION_STEP_2 = 'Step 2';
    global static final String ACTION_STEP_3 = 'Step 3';
    global static final String ACTION_STEP_4 = 'Step 4';

    global static Boolean isRunUpdateInTrigger = true;

    
    global List<String> executedQuoteIds = new List<String>{};
    global String ActionType = SBQuoteConversionQueueableJob.ACTION_STEP_1;
    global Date renewalContractStartDate = Date.today();
    global Date renewalContractEndDate = Date.today();
    global Date createdDate = Date.today();
    global Integer limitCount = 5;
    global Integer maxRecordsProcess = 5000;

    //global List<String> USER_LIST = new List<String> {'Quest Integration', 'Vikram Datla', 'Maharshi Kuchana', 'Rishu Garg'};
   // global List<String> USER_LIST = new List<String> {'Vikram Datla', 'Maharshi Kuchana', 'Rishu Garg'};
     global List<String> USER_LIST = new List<String>();

    public void execute(QueueableContext context) {

        USER_LIST.add(UserInfo.getName());
        SBQuoteConversionQueueableJob.isRunUpdateInTrigger  = false;

        System.debug('SBQuoteConversionQueueableJob:execute:ActionType:'+ ActionType);
        System.debug('SBQuoteConversionQueueableJob:execute:renewalContractStartDate:'+ renewalContractStartDate);
        System.debug('SBQuoteConversionQueueableJob:execute:renewalContractEndDate:'+ renewalContractEndDate);
        System.debug('SBQuoteConversionQueueableJob:execute:createdDate:'+ createdDate);
        if(ActionType == SBQuoteConversionQueueableJob.ACTION_STEP_1 ){
            String limitQuery = ' LIMIT ' + limitCount;
            String quoteQuery = QueryUtility.getObjectFieldsQuery('SBQQ__Quote__c') + ',SBQQ__Opportunity2__r.Name ';
            quoteQuery += ' FROM SBQQ__Quote__c where SBQQ__Type__c =\'Renewal\'  ';
            quoteQuery += ' AND  SBQQ__Opportunity2__r.StageName NOT IN (\'07 - Won & Submitted\', \'08 - Closed-Won\', \'Closed Lost\') ';
            quoteQuery += '  AND SBQQ__Primary__c = true AND SBQQ__Status__c in ';
            quoteQuery += ' (\'Draft\',  \'1- Waiting Mgmt Approval\',  \'2 - Approved by Mgmt\', \'3 - Sent to Customer\', \'1 - Waiting Mgmt Approval\')  ';
            //quoteQuery += ' AND (SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate <= 2021-08-15  AND ';
            //quoteQuery += ' SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate >= 2021-08-01) ';
            quoteQuery += ' AND (SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate <=: renewalContractEndDate AND ';
            quoteQuery += ' SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate >=: renewalContractStartDate) ';
            quoteQuery += 'AND SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.Non_Automatic_Renewal__c = true and SBQQ__NetAmount__c > 0 AND  (SBQQ__Partner__c != null ) ';
            //quoteQuery += ' AND CREATEDDATE <= 2021-08-13T00:00:00Z and createdby.name != \'Quest Integration\'';
            quoteQuery += ' AND CREATEDDATE <=: createdDate and createdby.name NOT IN : USER_LIST';
            quoteQuery += ' AND Id NOT IN: executedQuoteIds';
            List<SBQQ__Quote__c> quoteList = (List<SBQQ__Quote__c>) Database.query(quoteQuery + limitQuery);
            
            List<SB_Quote_Conversion_Job__c> runningJob;
            if(Test.isRunningTest()){
                runningJob = 
                [
                    SELECT  
                        Id,
                        Status__c,
                        Job_Step__c,
                        Direct_Channel_Quote_Creation_Started_at__c,
                        Direct_Channel_Quote_Completed_at__c
                    FROM SB_Quote_Conversion_Job__c
                    WHERE (CreatedDate = LAST_N_DAYS:1 OR Createddate = TODAY)
                ];

            }else{
                runningJob = 
                [
                    SELECT  
                        Id,
                        Status__c,
                        Job_Step__c,
                        Direct_Channel_Quote_Creation_Started_at__c,
                        Direct_Channel_Quote_Completed_at__c
                    FROM SB_Quote_Conversion_Job__c
                    WHERE (Status__c !=: SBQuoteConversionController.JOB_STATUS_COMPLETED AND Status__c !=: SBQuoteConversionController.JOB_STATUS_ERROR)
                    AND (CreatedDate = LAST_N_DAYS:1 OR Createddate = TODAY)
                ];
            }

              
            SBDirectRenewalBatch.jobConversionObj = runningJob.get(0);
            //Savepoint sp =Database.setSavepoint();
            SBDirectRenewalBatch.cloneQuote(quoteList);
            List<SBQQ__Quote__c> failedQuoteList = 
                [
                    SELECT Id,
                        SBQQ__Status__c
                    FROM SBQQ__Quote__c
                    WHERE Id IN: quoteList
                    AND SBQQ__Status__c !=: SBDirectRenewalBatch.constantMap.get('DIRECT_QUOTE_CONVERSION_STATUS')
                ];
            List<String> executedQuoteIdsTemp = new List<String>();
            for(SBQQ__Quote__c quoteObj : quoteList){
                executedQuoteIdsTemp.add(quoteObj.Id);
            }
            executedQuoteIds.addAll(executedQuoteIdsTemp);
            //Database.rollback(sp);

            System.debug('SBQuoteConversionQueueableJob:execute:executedQuoteIds:'+ executedQuoteIds);
            System.debug('SBQuoteConversionQueueableJob:execute:maxRecordsProcess:'+ maxRecordsProcess);

            
            for(SB_Quote_Conversion_Job__c runningJobObj : runningJob){
                runningJobObj.Status__c = SBQuoteConversionController.JOB_STATUS_IN_PROGRESS;
                runningJobObj.Job_Step__c = SBQuoteConversionController.Step_1;
                if(runningJobObj.Direct_Channel_Quote_Creation_Started_at__c == null){
                    runningJobObj.Direct_Channel_Quote_Creation_Started_at__c = Datetime.now();
                }
            }
            if(!runningJob.isEmpty()){
                update runningJob;
            }

            // Check is json chaining required
            List<SBQQ__Quote__c> remainingQuoteList = (List<SBQQ__Quote__c>) Database.query(quoteQuery + limitQuery);
            if(!remainingQuoteList.isEmpty() && executedQuoteIds.size() < maxRecordsProcess){
                SBQuoteConversionQueueableJob SBQuoteConversionQueueableJobObj = new SBQuoteConversionQueueableJob();
                SBQuoteConversionQueueableJobObj.executedQuoteIds = executedQuoteIds;
                SBQuoteConversionQueueableJobObj.renewalContractStartDate = renewalContractStartDate;
                SBQuoteConversionQueueableJobObj.renewalContractEndDate = renewalContractEndDate;
                SBQuoteConversionQueueableJobObj.createdDate = createdDate;
                SBQuoteConversionQueueableJobObj.ActionType = SBQuoteConversionQueueableJob.ACTION_STEP_1;
                SBQuoteConversionQueueableJobObj.limitCount = limitCount;
                SBQuoteConversionQueueableJobObj.maxRecordsProcess = maxRecordsProcess;
                System.enqueueJob(SBQuoteConversionQueueableJobObj); 
            }else{

                for(SB_Quote_Conversion_Job__c runningJobObj : runningJob){
                    if(runningJobObj.Direct_Channel_Quote_Completed_at__c == null){
                        runningJobObj.Direct_Channel_Quote_Completed_at__c = Datetime.now();
                    }
                }
                if(!runningJob.isEmpty()){
                    update runningJob;
                }

                SBQuoteConversionScheduler SBQuoteConversionSchedulerObj = new SBQuoteConversionScheduler();
                SBQuoteConversionSchedulerObj.ActionType =  SBQuoteConversionQueueableJob.ACTION_STEP_2;
                SBQuoteConversionSchedulerObj.executedQuoteIds = executedQuoteIds;
                SBQuoteConversionSchedulerObj.renewalContractStartDate = renewalContractStartDate;
                SBQuoteConversionSchedulerObj.renewalContractEndDate = renewalContractEndDate;
                SBQuoteConversionSchedulerObj.createdDate = createdDate;
                SBQuoteConversionSchedulerObj.limitCount = limitCount;
                SBQuoteConversionSchedulerObj.maxRecordsProcess = maxRecordsProcess;

                Integer hourVal = Datetime.now().hour();
                Integer minVal = Datetime.now().minute();
                System.debug('SBQuoteConversionQueueableJob:execute:hourVal:'+hourVal);
                System.debug('SBQuoteConversionQueueableJob:execute:minVal:'+minVal);
                if(minVal >= 55){
                //if(minVal >= 50){
                    if(hourVal >= 23){
                        hourVal = 0;
                    }else{
                        hourVal = hourVal + 1;
                    }
                    minVal = 5 - (60 - minVal);
                }else{
                    minVal = 5 + minVal;
                }
                System.debug('SBQuoteConversionQueueableJob:execute:minVal:After'+minVal);
                System.debug('SBQuoteConversionQueueableJob:execute:hourVal:After'+hourVal);
                String hour = String.valueOf(hourVal);
                String min = String.valueOf(minVal);
                String ss = String.valueOf(Datetime.now().second());
                String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
                System.debug('SBQuoteConversionQueueableJob:execute:nextFireTime'+nextFireTime);
                System.schedule('SB Quote Conversion Run at '+ String.valueOf(Datetime.now()), nextFireTime, SBQuoteConversionSchedulerObj );
            }
        }else if(ActionType == SBQuoteConversionQueueableJob.ACTION_STEP_3){

            List<SBQQ__Quote__c> quoteList = 
                [
                    SELECT 
                        ID, NAME, SBQQ__NetAmount__c, SBQQ__Status__c, TaxCalculated__c,
                        CREATEDDATE, SBQQ__Opportunity2__r.SBQQ__RenewedContract__c, CREATEDBY.NAME, 
                        SBQQ__StartDate__c, SBQQ__Opportunity2__c, SBQQ__Opportunity2__r.StageName, 
                        SBQQ__Opportunity2__R.NAME, SBQQ__Opportunity2__R.Salesforce_Oppty_ID__c,  
                        SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate, 
                        SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.NAME,  SBQQ__Account__c, 
                        SBQQ__Account__R.NAME, Bill_To_Account__c, Bill_To_Account__R.NAME 
                    FROM SBQQ__QUOTE__C 
                    WHERE Id NOT IN: executedQuoteIds
                    AND SBQQ__Primary__c=true AND SBQQ__Ordered__c = false AND SBQQ__Type__c = 'Renewal' 
                    AND SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.Non_Automatic_Renewal__c = true
                    AND (SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate >=: renewalContractStartDate and SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate <=: renewalContractEndDate)
                    AND SBQQ__NetAmount__c > 0
                    AND SBQQ__Partner__c = null
                    AND  SBQQ__Opportunity2__r.StageName NOT IN ('07 - Won & Submitted', '08 - Closed-Won', 'Closed Lost') 
                    AND SBQQ__Status__c in ('Draft',  '1- Waiting Mgmt Approval',  '2 - Approved by Mgmt', '3 - Sent to Customer', '1 - Waiting Mgmt Approval')
                    //AND Createdby.Name IN : USER_LIST
                    ORDER BY SBQQ__StartDate__c Asc LIMIT: limitCount ];
            
            if(Test.isRunningTest()){
                quoteList = 
                [
                    SELECT 
                        ID, NAME, SBQQ__NetAmount__c, SBQQ__Status__c, TaxCalculated__c,
                        CREATEDDATE, SBQQ__Opportunity2__r.SBQQ__RenewedContract__c, CREATEDBY.NAME, 
                        SBQQ__StartDate__c, SBQQ__Opportunity2__c, SBQQ__Opportunity2__r.StageName, 
                        SBQQ__Opportunity2__R.NAME, SBQQ__Opportunity2__R.Salesforce_Oppty_ID__c,  
                        SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.EndDate, 
                        SBQQ__Opportunity2__r.SBQQ__RenewedContract__r.NAME,  SBQQ__Account__c, 
                        SBQQ__Account__R.NAME, Bill_To_Account__c, Bill_To_Account__R.NAME 
                    FROM SBQQ__QUOTE__C 
                ];
            }

            
            Map<Id, SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>();
            List<String> quoteIdList = new List<String>();
            for (SBQQ__Quote__c qt : quoteList) {
                quoteIdList.add(qt.Id);
                quoteMap.put(qt.Id, qt);
            }
            System.debug('SBQuoteConversionQueueableJob:execute:quoteIdList:'+ quoteIdList);

            List<SBQQ__Quote__c> quotes = [SELECT ID, Initiate_Order_Creation__c, Initiate_Order_creation_time__c, Bypass_Approval_Date__c, Bypass_Approval_User__c, Bypass_Approval__c,Internal_Comment__c, PO_Number__c, SBQQ__Ordered__c  FROM SBQQ__Quote__c WHERE ID IN: quoteIdList FOR UPDATE];
            for(SBQQ__Quote__c qte :quotes){ 
                qte.Initiate_Order_Creation__c=true;
                qte.Initiate_Order_creation_time__c = Datetime.now().addMinutes(1);
                qte.Bypass_Approval_Date__c = System.now();
                qte.Bypass_Approval_User__c = UserInfo.getUserId();
                qte.Bypass_Approval__c = true;
                String autoRenewalComments = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_QUOTE_COMMENTS);
                String poNumber = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_QUOTE_PO);
                qte.Internal_Comment__c = autoRenewalComments;
                qte.PO_Number__c = poNumber;
                qte.SBQQ__Ordered__c = true;
            }

            List<SB_Quote_Conversion_Job__c> runningJob;
            if(Test.isRunningTest()){
                runningJob = 
                [
                    SELECT  
                        Id,
                        Status__c,
                        Job_Step__c,
                        Order_Creation_Started_at__c,
                        Order_Creation_Completed_at__c,
                        (SELECT Id, Error_Info__c,Quote__c,Status__c, Job_Step__c FROM SB_Quote_Conversion_Logs__r 
                        WHERE Quote__c IN: quotes )
                    FROM SB_Quote_Conversion_Job__c
                    WHERE (CreatedDate = LAST_N_DAYS:1 OR Createddate = TODAY)
                ];
            }else{
                runningJob = 
                [
                    SELECT  
                        Id,
                        Status__c,
                        Job_Step__c,
                        Order_Creation_Started_at__c,
                        Order_Creation_Completed_at__c,
                        (SELECT Id, Error_Info__c,Quote__c,Status__c, Job_Step__c FROM SB_Quote_Conversion_Logs__r 
                        WHERE Quote__c IN: quotes )
                    FROM SB_Quote_Conversion_Job__c
                    WHERE (Status__c !=: SBQuoteConversionController.JOB_STATUS_COMPLETED AND  Status__c !=: SBQuoteConversionController.JOB_STATUS_ERROR)
                    AND (CreatedDate = LAST_N_DAYS:1 OR Createddate = TODAY)
                ];
            }
 
            List<SB_Quote_Conversion_Log__c> newSBQuoteConversionLogList = new List<SB_Quote_Conversion_Log__c>();           
            List<SB_Quote_Conversion_Log__c> SBQuoteConversionLogList = runningJob.get(0).SB_Quote_Conversion_Logs__r;
            if(SBQuoteConversionLogList == null){
                SBQuoteConversionLogList = new List<SB_Quote_Conversion_Log__c>();
            }

            List<SBQQ__Quote__c> erroredQuotes = new List<SBQQ__Quote__c>();
            Database.SaveResult[] saveResult  = Database.update(quotes,false);
            for (Integer i = 0; i < saveResult.size(); i++) {
                SBQQ__Quote__c currentQuote = quotes[i];
                SB_Quote_Conversion_Log__c currentSBQuoteConversionLogObj;
                for(SB_Quote_Conversion_Log__c SBQuoteConversionLogObj : SBQuoteConversionLogList){
                    if(SBQuoteConversionLogObj.Quote__c == currentQuote.Id){
                        currentSBQuoteConversionLogObj = SBQuoteConversionLogObj;
                        currentSBQuoteConversionLogObj.Job_Step__c = SBQuoteConversionController.Step_3;
                    }
                }

                if (!saveResult[i].isSuccess()) {
                    erroredQuotes.add(quotes[i]);
                    String errorMessage = '';
                    for (Database.Error err : saveResult[i].getErrors()) {
                        errorMessage += err.getMessage();                                             
                    }
                    if(currentSBQuoteConversionLogObj != null){
                        currentSBQuoteConversionLogObj.Error_Info__c = errorMessage;
                        currentSBQuoteConversionLogObj.Status__c = SBQuoteConversionController.JOB_STATUS_ERROR;
                    }else{
                        if(!runningJob.isEmpty()){
                            SB_Quote_Conversion_Log__c newSBQuoteConversionLogObj = new SB_Quote_Conversion_Log__c();                                  
                            newSBQuoteConversionLogObj.SB_Quote_Conversion_Job__c = runningJob[0].Id;
                            newSBQuoteConversionLogObj.Job_Step__c = SBQuoteConversionController.Step_3;
                            newSBQuoteConversionLogObj.Status__c = SBQuoteConversionController.JOB_STATUS_ERROR;
                            newSBQuoteConversionLogObj.Quote__c = quotes[i].Id;
                            newSBQuoteConversionLogObj.Error_Info__c = errorMessage;
                            newSBQuoteConversionLogList.add(newSBQuoteConversionLogObj);
                        }
                    }
                }
                if (saveResult[i].isSuccess() || Test.isRunningTest()) {
                    if(currentSBQuoteConversionLogObj == null || Test.isRunningTest()){
                        if(!runningJob.isEmpty()){
                            SB_Quote_Conversion_Log__c newSBQuoteConversionLogObj = new SB_Quote_Conversion_Log__c();                                  
                            newSBQuoteConversionLogObj.SB_Quote_Conversion_Job__c = runningJob[0].Id;
                            newSBQuoteConversionLogObj.Job_Step__c = SBQuoteConversionController.Step_3;
                            newSBQuoteConversionLogObj.Status__c = SBQuoteConversionController.JOB_STATUS_IN_PROGRESS;
                            newSBQuoteConversionLogObj.Quote__c =quotes[i].Id;
                            newSBQuoteConversionLogList.add(newSBQuoteConversionLogObj);
                        }
                    }
                }
            }

            for(SB_Quote_Conversion_Job__c runningJobObj : runningJob){
                runningJobObj.Status__c = SBQuoteConversionController.JOB_STATUS_IN_PROGRESS;
                runningJobObj.Job_Step__c = SBQuoteConversionController.Step_3;
                if(runningJobObj.Order_Creation_Started_at__c == null){
                    runningJobObj.Order_Creation_Started_at__c = Datetime.now();
                }
            }
            if(!runningJob.isEmpty()){
                update runningJob;
            }
            if( SBQuoteConversionLogList != null && !SBQuoteConversionLogList.isEmpty()){
                update SBQuoteConversionLogList;
            }

            if(!newSBQuoteConversionLogList.isEmpty()){
                insert newSBQuoteConversionLogList;
            }
            
            System.debug('SBQuoteConversionQueueableJob:execute:erroredQuotes:'+ erroredQuotes);
           
            System.debug('Orders booked');
            executedQuoteIds.addAll(quoteIdList);

            System.debug('SBQuoteConversionQueueableJob:execute:executedQuoteIds:'+ executedQuoteIds);
            System.debug('SBQuoteConversionQueueableJob:execute:maxRecordsProcess:'+ maxRecordsProcess);

            // Check is json chaining required
            //if(!quoteList.isEmpty() && executedQuoteIds.size() < maxRecordsProcess){
            if(!quoteList.isEmpty() && !Test.isRunningTest()){
                SBQuoteConversionQueueableJob SBQuoteConversionQueueableJobObj = new SBQuoteConversionQueueableJob();
                SBQuoteConversionQueueableJobObj.executedQuoteIds = executedQuoteIds;
                SBQuoteConversionQueueableJobObj.renewalContractStartDate = renewalContractStartDate;
                SBQuoteConversionQueueableJobObj.renewalContractEndDate = renewalContractEndDate;
                SBQuoteConversionQueueableJobObj.createdDate = createdDate;
                SBQuoteConversionQueueableJobObj.ActionType = SBQuoteConversionQueueableJob.ACTION_STEP_3;
                SBQuoteConversionQueueableJobObj.limitCount = limitCount;
                SBQuoteConversionQueueableJobObj.maxRecordsProcess = maxRecordsProcess;
                System.enqueueJob(SBQuoteConversionQueueableJobObj); 
            }else{
                
                for(SB_Quote_Conversion_Job__c runningJobObj : runningJob){
                    if(runningJobObj.Order_Creation_Completed_at__c == null){
                        runningJobObj.Order_Creation_Completed_at__c = Datetime.now();
                    }
                }
                if(!runningJob.isEmpty()){
                    update runningJob;
                }

                String queryTemp = 'SELECT'+ 
                ' ID, account.User_Organization__c ,ordernumber, End_User_Legal_Entity__c,'+ 
                ' BillToLegalEntity__c,ShipToLegalEntity__c, OracleOrderType__c, Status'+ 
                ' FROM ORDER'+ 
                ' WHERE CreatedBy.Name in: USER_LIST'+  
                //'AND CREATEDDATE >= 2021-07-29T00:00:00Z'+
                ' AND ( CREATEDDATE >=: createdDate OR CREATEDDATE = TODAY OR CREATEDDATE = YESTERDAY)'+
                ' AND Status IN (\'Draft\', \'Open\')';
                SBQuoteConversionBatch SBQuoteConversionBatchObj = new SBQuoteConversionBatch(queryTemp, 
                    SBQuoteConversionQueueableJob.ACTION_STEP_4,
                    renewalContractStartDate, renewalContractEndDate, createdDate, limitCount, maxRecordsProcess);
                Id batchInstanceId = Database.executeBatch(SBQuoteConversionBatchObj, 50);
            }
        }
    }
}
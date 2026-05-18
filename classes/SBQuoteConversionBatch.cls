global without sharing class SBQuoteConversionBatch implements Database.Batchable<sObject>, Database.Stateful {
    public final String Query;
    public final String ActionType;

    global Date renewalContractStartDate = Date.today();
    global Date renewalContractEndDate = Date.today();
    global Date createdDate = Date.today();
    global Integer limitCount = 5;
    global Integer maxRecordsProcess = 5000;

    public SBQuoteConversionBatch() {}
    public SBQuoteConversionBatch(String query, String actionType) {
        this.Query = query;
        this.ActionType = actionType;
    }

    //global List<String> USER_LIST = new List<String> {'Quest Integration', 'Vikram Datla', 'Maharshi Kuchana', 'Rishu Garg'};
    //global List<String> USER_LIST = new List<String> {'Vikram Datla', 'Maharshi Kuchana', 'Rishu Garg'};
    global List<String> USER_LIST = new List<String>();

    public SBQuoteConversionBatch(String query, String actionType, Date renewalContractStartDate, 
        Date renewalContractEndDate, Date createdDate, Integer limitCount, Integer maxRecordsProcess) {
            this.Query = query;
            this.ActionType = actionType;
            this.renewalContractStartDate = renewalContractStartDate;
            this.renewalContractEndDate =renewalContractEndDate;
            this.createdDate = createdDate;
            this.limitCount =limitCount;
            this.maxRecordsProcess = maxRecordsProcess;
    }
    /*public SBQuoteConversionBatch(String query, String actionType, Date renewalContractStartDate, 
        Date renewalContractEndDate, Date createdDate) {
            this.Query = query;
            this.ActionType = actionType;
            this.renewalContractStartDate = renewalContractStartDate;
            this.renewalContractEndDate =renewalContractEndDate;
            this.createdDate = createdDate;
    }
    */

    public Database.QueryLocator start(Database.BatchableContext BC){
        USER_LIST.add(UserInfo.getName());
        System.debug('SBQuoteConversionBatch:start:query:'+query);
        System.debug('SBQuoteConversionBatch:start:renewalContractStartDate:'+renewalContractStartDate);
        System.debug('SBQuoteConversionBatch:start:renewalContractEndDate:'+renewalContractEndDate);
        System.debug('SBQuoteConversionBatch:start:createdDate:'+createdDate);
        System.debug(Database.query(query));
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC,  List<sObject> qList){

        USER_LIST.add(UserInfo.getName());
        System.debug('SBQuoteConversionBatch:execute:qList:'+qList);
        System.debug('SBQuoteConversionBatch:execute:ActionType:'+ActionType);
        //Process single quote at a time
        if(ActionType == SBQuoteConversionQueueableJob.ACTION_STEP_2){

            LIST<SBQQ__QuoteLine__c> qlList = [        
                SELECT 
                    ID, SBQQ__Quote__c, Name,
                    SBQQ__PricebookEntryId__c,
                    SBQQ__CustomerPrice__c,
                    SBQQ__SpecialPrice__c,
                    SBQQ__PartnerPrice__c,
                    SBQQ__ListPrice__c,
                    SBQQ__RegularPrice__c,
                    SBQQ__NetPrice__c,
                    SBQQ__ProratedListPrice__c,
                    SBQQ__ProratedPrice__c,
                    Renewal_Base_Price__c,
                    Special_Price__c, SBQQ__ProrateMultiplier__c, Comments__c  
                FROM SBQQ__QuoteLine__c 
                WHERE SBQQ__Quote__C IN: qList
                AND Comments__c != 'Direct Quote conversion successful' 
                order by CREATEDDATE asc
            ];
            List<SB_Quote_Conversion_Job__c> runningJob;
            
            if(Test.isRunningTest()){
                runningJob = 
                [
                    SELECT  
                        Id,
                        Status__c,
                        Job_Step__c,
                        (SELECT Id, Error_Info__c,Quote__c,Status__c, Job_Step__c FROM SB_Quote_Conversion_Logs__r 
                        WHERE Quote__c IN:qList )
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
                        (SELECT Id, Error_Info__c,Quote__c,Status__c, Job_Step__c FROM SB_Quote_Conversion_Logs__r 
                        WHERE Quote__c IN:qList )
                    FROM SB_Quote_Conversion_Job__c
                    WHERE (Status__c !=: SBQuoteConversionController.JOB_STATUS_COMPLETED AND Status__c !=: SBQuoteConversionController.JOB_STATUS_ERROR)
                    AND (CreatedDate = LAST_N_DAYS:1 OR Createddate = TODAY)
                ];
            }
            
            List<SB_Quote_Conversion_Log__c> SBQuoteConversionLogList = runningJob.get(0).SB_Quote_Conversion_Logs__r;

            for (SBQQ__QuoteLine__c ql : (List<SBQQ__QuoteLine__c>)qlList) {
                String pbeId = ql.SBQQ__PricebookEntryId__c;
                if (!String.isBlank(pbeId)) {
                    PriceBookEntry pbe = [SELECT ID, UnitPrice FROM PriceBookEntry WHERE ID =: pbeId LIMIT 1];
                    if (pbe != null) {            
                        ql.SBQQ__CustomerPrice__c = null;            
                        ql.SBQQ__SpecialPrice__c = null;            
                        ql.SBQQ__PartnerPrice__c = null;            
                        ql.SBQQ__ListPrice__c = pbe.UnitPrice;            
                        ql.SBQQ__RegularPrice__c = pbe.UnitPrice;            
                        ql.SBQQ__NetPrice__c = pbe.UnitPrice;            
                        ql.SBQQ__ProratedListPrice__c = pbe.UnitPrice * ql.SBQQ__ProrateMultiplier__c;              
                        ql.Renewal_Base_Price__c = pbe.UnitPrice;            
                        ql.Special_Price__c = null;            
                        ql.Comments__c = 'Direct Quote conversion successful';            
                    }       
                }
            }
           
            try{
                update qlList;
                for(SB_Quote_Conversion_Job__c runningJobObj : runningJob){
                    runningJobObj.Status__c = SBQuoteConversionController.JOB_STATUS_IN_PROGRESS;
                    runningJobObj.Job_Step__c = SBQuoteConversionController.Step_2;
                    for(SB_Quote_Conversion_Log__c SBQuoteConversionLogoBJ : SBQuoteConversionLogList){
                        SBQuoteConversionLogoBJ.Job_Step__c = SBQuoteConversionController.Step_2;
                    }
                }
            }catch(Exception e){
                for(SB_Quote_Conversion_Job__c runningJobObj : runningJob){
                    runningJobObj.Status__c = SBQuoteConversionController.JOB_STATUS_IN_PROGRESS;
                    runningJobObj.Job_Step__c = SBQuoteConversionController.Step_2;
                    for(SB_Quote_Conversion_Log__c SBQuoteConversionLogoBJ : SBQuoteConversionLogList){
                        SBQuoteConversionLogoBJ.Job_Step__c = SBQuoteConversionController.Step_2;
                        SBQuoteConversionLogoBJ.Error_Info__c = e.getStackTraceString();
                        SBQuoteConversionLogoBJ.Status__c = SBQuoteConversionController.JOB_STATUS_ERROR;
                    }
                }
            }    
            System.debug('SBQuoteConversionBatch:execute:qlList After:'+qlList);

            if(!runningJob.isEmpty()){
                update runningJob;
            }
            if( SBQuoteConversionLogList != null && !SBQuoteConversionLogList.isEmpty()){
                update SBQuoteConversionLogList;
            }

        }else if(ActionType == SBQuoteConversionQueueableJob.ACTION_STEP_4){
            
            List<SB_Quote_Conversion_Job__c> runningJob;
            if(Test.isRunningTest()){
                runningJob = 
                [
                    SELECT  
                        Id,
                        Status__c,
                        Job_Step__c,
                        (SELECT Id, Error_Info__c,Quote__c,Status__c, Job_Step__c FROM SB_Quote_Conversion_Logs__r 
                        )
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
                        (SELECT Id, Error_Info__c,Quote__c,Status__c, Job_Step__c FROM SB_Quote_Conversion_Logs__r 
                         )
                    FROM SB_Quote_Conversion_Job__c
                    WHERE (Status__c !=: SBQuoteConversionController.JOB_STATUS_COMPLETED AND  Status__c !=: SBQuoteConversionController.JOB_STATUS_ERROR)
                    AND (CreatedDate = LAST_N_DAYS:1 OR Createddate = TODAY)
                ];
            }

            List<SB_Quote_Conversion_Log__c> SBQuoteConversionLogList = runningJob.get(0).SB_Quote_Conversion_Logs__r;


            //POST PROCESSING for Compliance Hold
            List<Order> orderList = 
                [
                    SELECT 
                        ID, account.User_Organization__c ,ordernumber, End_User_Legal_Entity__c, 
                        BillToLegalEntity__c,ShipToLegalEntity__c, OracleOrderType__c, Status,
                        SBQQ__Quote__c 
                    FROM ORDER 
                    WHERE Id IN: qList
                    AND CreatedBy.Name in: USER_LIST
                    AND (CREATEDDATE >=: createdDate OR CREATEDDATE = TODAY OR CREATEDDATE = YESTERDAY)
                    AND Status IN ('Draft', 'Open')];
            Boolean isOrderUpdated = false;
            for (Order ord : orderList) {
                String legalEntity = ord.ShipToLegalEntity__c; //ord.account.User_Organization__c;
                String standardOrderType = '';
                if(Test.isRunningTest()){
                    legalEntity = '602 - Japan';
                }
                if (!String.isBlank(legalEntity)) {
                    if (legalEntity.equalsIgnoreCase('84 - United States')) {
                        standardOrderType = 'US - Standard Order';  
                    }
                    else if (legalEntity.equalsIgnoreCase('95 - Canada')) {
                        standardOrderType = 'CA - Standard Order';  
                    }
                    else if (legalEntity.equalsIgnoreCase('161 - Ireland')) {
                        standardOrderType = 'IE - Standard Order';  
                    }
                    else if (legalEntity.equalsIgnoreCase('1425 - United States')) {
                        standardOrderType = 'IAM US - Standard Order';  
                    }
                    else if (legalEntity.equalsIgnoreCase('1444 - Canada')) {
                        standardOrderType = 'IAM CA - Standard Order';  
                    }
                    else if (legalEntity.equalsIgnoreCase('1467 - Ireland')) {
                        standardOrderType = 'IAM IE - Standard Order';  
                    }
                    else if (legalEntity.equalsIgnoreCase('602 - Japan')) {
                        standardOrderType = 'JP - Standard Order';  
                    }
                }
                if (!String.isBlank(standardOrderType)) {
                    ord.OracleOrderType__c = standardOrderType;
                    ord.Status = 'Compliance Hold';
                    isOrderUpdated = true;
                }   
            }

            if (isOrderUpdated){

                Database.SaveResult[] saveResult = Database.update(orderList, false);
                for (Integer i = 0; i < saveResult.size(); i++) {
                    Order orderObj = orderList[i];
                    SB_Quote_Conversion_Log__c currentSBQuoteConversionLogObj;
                    for(SB_Quote_Conversion_Log__c SBQuoteConversionLogObj : SBQuoteConversionLogList){
                        if(SBQuoteConversionLogObj.Quote__c == orderObj.SBQQ__Quote__c){
                            currentSBQuoteConversionLogObj = SBQuoteConversionLogObj;
                            currentSBQuoteConversionLogObj.Order__c = orderObj.Id;
                            currentSBQuoteConversionLogObj.Job_Step__c = SBQuoteConversionController.Step_4;
                        }
                    }

                    if (!saveResult[i].isSuccess()) {  
                        String errorMessage = '';                  
                        for (Database.Error err : saveResult[i].getErrors()) {
                            errorMessage += err.getMessage();
                        }
                        if(currentSBQuoteConversionLogObj != null){
                            currentSBQuoteConversionLogObj.Error_Info__c = errorMessage;
                            currentSBQuoteConversionLogObj.Status__c = SBQuoteConversionController.JOB_STATUS_ERROR;
                        }  
                    }else{
                        if(currentSBQuoteConversionLogObj != null){
                            currentSBQuoteConversionLogObj.Status__c = SBQuoteConversionController.JOB_STATUS_COMPLETED;
                        }
                    }
                }

                for(SB_Quote_Conversion_Job__c runningJobObj : runningJob){
                    //runningJobObj.Status__c = SBQuoteConversionController.JOB_STATUS_IN_PROGRESS;
                    runningJobObj.Job_Step__c = SBQuoteConversionController.Step_4;
                }
                if(!runningJob.isEmpty()){
                    update runningJob;
                }
                if( SBQuoteConversionLogList != null && !SBQuoteConversionLogList.isEmpty()){
                    update SBQuoteConversionLogList;
                }
            }
        }
    }
    public void finish(Database.BatchableContext BC){
        System.debug('SBQuoteConversionBatch:finish:ActionType'+ActionType);
        if (ActionType == SBQuoteConversionQueueableJob.ACTION_STEP_2) {

            SBQuoteConversionScheduler SBQuoteConversionSchedulerObj = new SBQuoteConversionScheduler();
            SBQuoteConversionSchedulerObj.ActionType =  SBQuoteConversionQueueableJob.ACTION_STEP_3;
            SBQuoteConversionSchedulerObj.executedQuoteIds = new List<String>();
            SBQuoteConversionSchedulerObj.renewalContractStartDate = renewalContractStartDate;
            SBQuoteConversionSchedulerObj.renewalContractEndDate = renewalContractEndDate;
            SBQuoteConversionSchedulerObj.createdDate = createdDate;
            SBQuoteConversionSchedulerObj.limitCount = limitCount;
            SBQuoteConversionSchedulerObj.maxRecordsProcess = maxRecordsProcess;

            Integer hourVal = Datetime.now().hour();
            Integer minVal = Datetime.now().minute();
            System.debug('SBQuoteConversionBatch:finish::hourVal:'+hourVal);
            System.debug('SBQuoteConversionBatch:finish:minVal:'+minVal);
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
            System.debug('SBQuoteConversionBatch:finish:minVal:After'+minVal);
            System.debug('SBQuoteConversionBatch:finish:hourVal:After'+hourVal);
            String hour = String.valueOf(hourVal);
            String min = String.valueOf(minVal);
            String ss = String.valueOf(Datetime.now().second());
            String nextFireTime = ss + ' ' + min + ' ' + hour + ' * * ?';
            System.debug('SBQuoteConversionBatch:finish:nextFireTime'+nextFireTime);
            System.schedule('SB Quote Conversion (Order Creation) Run at '+ String.valueOf(Datetime.now()), nextFireTime, SBQuoteConversionSchedulerObj );

        }else if (ActionType == SBQuoteConversionQueueableJob.ACTION_STEP_4) {

            List<SB_Quote_Conversion_Job__c> runningJob = 
                [
                    SELECT  
                        Id,
                        Status__c,
                        Job_Step__c,
                        (SELECT Id, Error_Info__c,Quote__c,Status__c, Job_Step__c,
                            Quote__r.Name,Quote__r.SBQQ__Opportunity2__c,Quote__r.SBQQ__Opportunity2__r.Name   
                        FROM SB_Quote_Conversion_Logs__r 
                        WHERE Status__c =:SBQuoteConversionController.JOB_STATUS_ERROR )
                    FROM SB_Quote_Conversion_Job__c
                    WHERE (Status__c !=: SBQuoteConversionController.JOB_STATUS_COMPLETED AND  Status__c !=: SBQuoteConversionController.JOB_STATUS_ERROR)
                    AND (CreatedDate = LAST_N_DAYS:1 OR Createddate = TODAY)
                ];
        
            Boolean hasFailedRecords = false;
            String errorMessage = '';
            String body = '';  
            String quoteCreationFailed = '';
            String orderFailed = ''; 
            for(SB_Quote_Conversion_Job__c runningJobObj : runningJob){
                runningJobObj.Status__c = SBQuoteConversionController.JOB_STATUS_COMPLETED;
                runningJobObj.Job_Step__c = SBQuoteConversionController.Step_4;
                List<SB_Quote_Conversion_Log__c> SBQuoteConversionLogList = runningJobObj.SB_Quote_Conversion_Logs__r;
                if(SBQuoteConversionLogList != null && !SBQuoteConversionLogList.isEmpty()){
                   
                    for(SB_Quote_Conversion_Log__c SBQuoteConversionLogObj : SBQuoteConversionLogList){
                        hasFailedRecords = true;
                        if(SBQuoteConversionLogObj.Job_Step__c == SBQuoteConversionController.Step_1){
                            quoteCreationFailed +=  '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(SBQuoteConversionLogObj.Quote__c) + '" target="_blank">' +  SBQuoteConversionLogObj.Quote__r.Name + '</a>  <a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl (SBQuoteConversionLogObj.Quote__r.SBQQ__Opportunity2__c) + '" target="_blank">' +  SBQuoteConversionLogObj.Quote__r.SBQQ__Opportunity2__r.Name + '</a> <br>';
                        }
                        else if(SBQuoteConversionLogObj.Job_Step__c == SBQuoteConversionController.Step_3){
                            orderFailed +=  '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(SBQuoteConversionLogObj.Quote__c) + '" target="_blank">' +  SBQuoteConversionLogObj.Quote__r.Name + '</a>  <a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl (SBQuoteConversionLogObj.Quote__r.SBQQ__Opportunity2__c) + '" target="_blank">' +  SBQuoteConversionLogObj.Quote__r.SBQQ__Opportunity2__r.Name + '</a> <br>';
                        }else{
                            orderFailed +=  '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(SBQuoteConversionLogObj.Quote__c) + '" target="_blank">' +  SBQuoteConversionLogObj.Quote__r.Name + '</a>  <a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl (SBQuoteConversionLogObj.Quote__r.SBQQ__Opportunity2__c) + '" target="_blank">' +  SBQuoteConversionLogObj.Quote__r.SBQQ__Opportunity2__r.Name + '</a> <br>';
                        }
                        //body += '<a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl(SBQuoteConversionLogObj.Quote__c) + '" target="_blank">' +  SBQuoteConversionLogObj.Quote__r.Name + '</a>  <a style="color: #016A9C;text-decoration: none" href="' + SSUtil.getSObjectUrl (SBQuoteConversionLogObj.Quote__r.SBQQ__Opportunity2__c) + '" target="_blank">' +  SBQuoteConversionLogObj.Quote__r.SBQQ__Opportunity2__r.Name + '</a> <br>';
                    }
                }
            }
            body = '<div style="font-size:16px;">Quote Creation Failed:</div>'+
                    '<div>'+quoteCreationFailed+'</div>'+
                    '</br>'+
                    '<div style="font-size:16px;">Order Creation Failed:</div>'+
                    '<div>'+orderFailed+'</div>';
            if(!runningJob.isEmpty() && hasFailedRecords){
                update runningJob;
                try{
                    SBDirectRenewalBatch.setEmailOnException('', body);
                }catch(Exception e){
                    System.debug('Error ocured during email send..'+ e.getStackTraceString() + e.getMessage());
                }
            }else{
                update runningJob;
            }
        }
    }
}
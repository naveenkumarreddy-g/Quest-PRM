global class SBRenewalNotification implements Schedulable {
    
    global static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('RENEWAL_NOTIFICATIONS');
    
    global void execute(SchedulableContext ctx) {
        sendNotificationEmails();
    }
    
    global void sendNotificationEmails(){

        String datesForNotifications = mapConstants.get('AUTO_RENEWAL_NOTI_DATES');
        String reCheckDaysString = mapConstants.get('AUTO_RENEWAL_NOTI_MIN_RECHECK_DAYS');

        Integer reCheckDays = 0;
        if(String.isNotBlank(reCheckDaysString)){
            try{
                reCheckDays = Integer.valueOf(reCheckDaysString.trim());
            }catch(Exception e){
                
            }
        }
        List<String> datesList = new List<String>();
        if(String.isNotBlank(datesForNotifications)){
            datesList = datesForNotifications.split(',');
        }
        Set<Integer> finalDatesList = new Set<Integer>();
        for(String dateNum : datesList){
            try{
                Integer dateconverted = Integer.valueOf(dateNum);
                finalDatesList.add(dateconverted);
            }catch(Exception e){
                
            }
        }
        
        List<String> sendEmailToEndUserForAccount = new List<String>();

        String exceptionAccountIds = SBSettingsHelper.fetchSBConstant('AUTO_RENEWAL_NOTIFICATIONS').get('AUTO_RENEWAL_NOTI_EXCEPTION_LIST');

        if(String.isNotBlank(exceptionAccountIds)){
            sendEmailToEndUserForAccount = exceptionAccountIds.split(',');
        }
        Integer lastJobRunDaysFromToday = 0;
        DateTime lastJobRundate = SBJobLogHelper.getLastJobRunDate(SBJobLogHelper.JOB_TYPE_RENEWAL_NOTIFICATION);
        if(lastJobRundate != null){
            try{
                lastJobRunDaysFromToday = Math.abs((Date.today()).daysBetween((lastJobRundate).date()));
            }catch(Exception e){}
        }
        
        if(lastJobRunDaysFromToday > reCheckDays || 
          (lastJobRunDaysFromToday == 0 && reCheckDays > 0)){
            lastJobRunDaysFromToday = reCheckDays;
        }
        Date minLastRunDate = (Date.today()).addDays(0 - lastJobRunDaysFromToday);
        
        for(Integer daysPriorToEnd: finalDatesList){
            Date endDateTo = (Date.today()).addDays(daysPriorToEnd);
            Date endDateFrom = endDateTo.addDays(0 - lastJobRunDaysFromToday);
            System.debug('SBRenewalNotification: EnddateTo: '+endDateTo);
            System.debug('SBRenewalNotification: EnddateFrom: '+endDateFrom);
            SBRenewalNotificationBatch bt = new SBRenewalNotificationBatch(endDateFrom, endDateTo, minLastRunDate, 
                                      daysPriorToEnd, sendEmailToEndUserForAccount);
            ID batchId = Database.executeBatch(bt, 50);
        }
    }
}
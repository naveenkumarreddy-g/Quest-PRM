public class RecordJobHandler {
   
    public static boolean runOnce = true;
    public static boolean runOnce() {
        if (runOnce) {
            runOnce = false;
            return true;
        } else {
            return runOnce;
        }
    }

    public class RecordKey {
        public string Type;
        public string Id;
    }

    // 'RenewContract', 'CreateContract'
    public static Set<String> JOB_TYPES = new Set<String>{'RenewContract'};

    /**
     * Handle Changes to the to the record job status
     */
    public static void captureChanges(Map<Id, SBQQ__RecordJob__c> newJobs, Map<Id, SBQQ__RecordJob__c> oldJobs) {

        Map<Id, SBQQ__RecordJob__c> filtered = RecordJobHandler.filterJobsByType(RecordJobHandler.JOB_TYPES, newJobs);

        Map<Id, Contract> contractUpdates = new Map<Id, Contract>();

        if (filtered.size() > 0 ) {
            
            System.debug(LoggingLevel.DEBUG, 'RecordJobHandler.captureChanges :: filtered = ' + filtered);
           
            // process filtered
            for (Id jId :filtered.keySet()) {
                SBQQ__RecordJob__c job = filtered.get(jId);
                RecordKey rkey = RecordJobHandler.splitKey(job.SBQQ__RecordId__c);

                System.debug(LoggingLevel.DEBUG, 'RecordJobHandler.captureChanges :: ' + job.SBQQ__RecordId__c+' = ' + job.SBQQ__JobStatus__c);

                if (Trigger.IsUpdate && oldJobs.containsKey(jId)) {
                    SBQQ__RecordJob__c oldJob = oldJobs.get(jId);

                    if (RecordJobHandler.statusIsChanged(job, oldJob)) {
                        
                        if (rkey.Type == 'RenewContract') {
                            String renewStatus = (job.SBQQ__JobStatus__c==null || job.SBQQ__JobStatus__c=='null'? 'Pending' : job.SBQQ__JobStatus__c);
                            String err = '';
                            if (renewStatus=='Failed')
                                err = (job.SBQQ__JobDetails__c!=null) ? job.SBQQ__JobDetails__c : '';

                            contractUpdates.put(rkey.Id, new Contract(Id=rkey.Id, Renewal_Creation_Status__c=renewStatus, Renewal_Creation_Error__c=err));
                        }

                    }
                } else if(Trigger.isInsert) {
                    contractUpdates.put(rkey.Id, new Contract(Id=rkey.Id, Renewal_Creation_Status__c='Pending'));
                }
            }

            try {
                update contractUpdates.values();
            } catch (DMLException ex) {
                System.debug(LoggingLevel.DEBUG, 'Failed to update contract renewal status ex: '+ ex.getMessage());
                // insert custom error log
            }
        }
    }


    /**
     * Filter by change job type
     * return only the jobs types
     */
    public static Map<Id, SBQQ__RecordJob__c> filterJobsByType(Set<String> types, Map<Id, SBQQ__RecordJob__c> jobs) {

        Map<Id, SBQQ__RecordJob__c> filtered = new Map<Id, SBQQ__RecordJob__c>();

        for (Id jId :jobs.keySet()) {
            SBQQ__RecordJob__c job = jobs.get(jId);
            RecordKey rkey = RecordJobHandler.splitKey(job.SBQQ__RecordId__c);

            if (rkey.Id != null && types.contains(rkey.Type)) {
                filtered.put(jId, job);
            }
        }

        return filtered;
    }

    /**
     * Job Status changed
     */
    public static Boolean statusIsChanged(SBQQ__RecordJob__c job, SBQQ__RecordJob__c oldJob) {
        return (job.SBQQ__JobStatus__c != oldJob.SBQQ__JobStatus__c) ? true : false;
    }

    /**
     * Split Record Key
     */
    public static RecordKey splitKey(String recordId) {

        String[] jobKey = recordId.split('::');
        RecordKey rkey = new RecordKey();
        rkey.Id = jobKey[0];
        rkey.Type = jobKey[1];
        return rkey;
    }
}
global without sharing class SBDirectRenewalSchedule implements Schedulable {

    global void execute(SchedulableContext sc) {
        Id jobID = System.enqueueJob(new SBDirectRenewalBatch());
        System.debug('SBDirectRenewalSchedule:execute:jobID ' + jobID);
    }
}
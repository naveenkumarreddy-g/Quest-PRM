/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 04-06-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-31-2022   Michael Allen - Diabsolut   Initial Version
**/
public with sharing class QSI_MilestoneUpdateHoursFieldsBatchSch implements Schedulable {
    public void execute (SchedulableContext ctx) {
        Integer batchSize = System.Test.isRunningTest() ? 1 : 2000;
        Id updateMilestoneHoursFieldsBatchId = Database.executeBatch(new QSI_MilestoneUpdateHoursFieldsBatch(null),batchSize);      
    }
}
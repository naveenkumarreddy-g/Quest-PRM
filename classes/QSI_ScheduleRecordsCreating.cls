/**
 * @description       : 
 * @author            : Yurii Pinchuk
 * @group             : 
 * @last modified on  : 12-07-2021
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   02-16-2021   Yurii Pinchuk   Initial Version
 * 1.1   12-07-2021   Michael Allen   Added null as the passed parameter in the 
 *                                    batch class constructor
**/
public with sharing class QSI_ScheduleRecordsCreating  implements Schedulable {
    public void execute(SchedulableContext ctx) {
        Database.executeBatch(new QSI_PrestageBatch(null));
    }
}
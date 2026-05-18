global class DeleteSupportCaseAttachments_Schedule implements Schedulable {
	global void execute(SchedulableContext SC) {  
        
        DeleteSupportCaseAttachmentsBatch apBatch = new DeleteSupportCaseAttachmentsBatch(31);
        Id batchInstanceId = database.executeBatch(apBatch);
        system.debug('QSFT:DeleteSupportCaseAttachments_Schedule:Batch Instance ID : '+ batchInstanceId);
        
	}
}
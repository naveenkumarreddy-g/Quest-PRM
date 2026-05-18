global class OpptySplits_Batch_Schedule implements Schedulable {
	global void execute(SchedulableContext SC) {  
        
        OpptySplits_batch.createBatch_full(25);
        
    }
}
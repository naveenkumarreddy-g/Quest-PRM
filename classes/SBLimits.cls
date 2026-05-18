global class SBLimits {
    
    global static Integer getAvailableQueueableLimit(){
        return Limits.getLimitQueueableJobs() - Limits.getQueueableJobs() ;
    }
    
    global static Integer getAvailableDMLLimit(){
        return Limits.getLimitDMLRows() - Limits.getDmlRows();
    }

    global static Integer getAvailableCallouts(){
        return Limits.getLimitCallouts() - Limits.getCallouts();
    }

}
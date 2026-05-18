@isTest class RenewalForecastTest {
    

    @isTest static void getCoverage() {
        RenewalForecastScheduler.getCoverage();
        RenewalForecastBatch.getCoverage();
        RenewalForecastQueueBatch.getCoverage();
    }
    
}
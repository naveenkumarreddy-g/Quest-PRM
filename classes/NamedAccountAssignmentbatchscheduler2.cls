global class NamedAccountAssignmentbatchscheduler2 implements schedulable{

    global void execute(schedulablecontext scxt){
        
        integer batch = 25;
        integer minutes = 140; //2 hours plus a little extra
        
        //Get custom settings
        try {
            NamedAccountBatchJob__c setting = [select batch_size__c, query_minutes__c from namedAccountBatchJob__c limit 1];
            if (setting != null)
            {
                batch = setting.batch_size__c.intValue();
                minutes = setting.query_minutes__c.intValue();
            }
        } catch (exception ex) { }
        
        system.debug('batch = ' + batch + ', minutes = ' + minutes);
        
        //This can't run nightly since the deleted objectTerritory2Association records only hang round for 12 hours
        //The default will be to run it every 2 hours (plus a few extra minutes just in case)
        NamedAccountAssignmentBatch.createBatch_byPreviousMinutes(batch, minutes);   
    } 

}
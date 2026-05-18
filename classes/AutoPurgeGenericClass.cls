global class AutoPurgeGenericClass implements Schedulable {
	global void execute(SchedulableContext SC) {  
         Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
        List<AutoPurgeBatchSettings__mdt> mdts = (List<AutoPurgeBatchSettings__mdt>) new CustomMetadataDAO().getCustomMetadataRecords('select id,Object_Name__c,Number_Of_Days__c,Do_Auto_Purge__c from AutoPurgeBatchSettings__mdt where  Do_Auto_Purge__c=true');
            
//        for(AutoPurgeBatchSettings__mdt aps : [select id,Object_Name__c,Number_Of_Days__c,Do_Auto_Purge__c from AutoPurgeBatchSettings__mdt where  Do_Auto_Purge__c=true])
		if(mdts != null && mdts.size()>0)
        for(AutoPurgeBatchSettings__mdt aps : mdts)        
        {
            system.debug('QSFT:AutoPurgeGenericClass:CustomSettings Values: '+ aps);	
        	if(aps != null && aps.Do_Auto_Purge__c && gd.containsKey(aps.Object_Name__c)){            
            	AutoPurgeGenericBatchable apBatch = new AutoPurgeGenericBatchable(aps.Object_Name__c,aps.Number_Of_Days__c);
				Id batchInstanceId =	database.executeBatch(apBatch);
                system.debug('QSFT:AutoPurgeGenericClass:Batch Instance ID : '+ batchInstanceId);
        	}
    	}
	}
}
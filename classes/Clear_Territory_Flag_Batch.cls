global class Clear_Territory_Flag_Batch implements Database.Batchable<sObject> {
      global String sql;
      global Database.QueryLocator start(Database.BatchableContext BC) {
        
     sql='select id,Territory_Update_Flag__c from opportunity where Territory_Update_Flag__c=true and LastModifieddate=today';
       return Database.getQueryLocator(sql);    
      }
     global void execute(Database.BatchableContext BC, List<SObject> objs) {
        
        system.debug('What is the 1');
        
        List<Opportunity> Opptys=new List<Opportunity>();
        
        for(Opportunity o:(List<Opportunity>)objs){
            
            o.Territory_Update_Flag__c=false;
             Opptys.add(o);
            
        }
        
         if(Opptys.size()>0){
            system.debug('What is the size'+Opptys);
            OpportunityTriggerHandler.skipTriggerProcessing = true; 
                  update Opptys;
             OpportunityTriggerHandler.skipTriggerProcessing = false;
            }   
     }
     
     global void finish(Database.BatchableContext BC) {
        
       }
}
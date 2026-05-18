@istest(Seealldata = False)
Private Class TransferSRCResponseTriggersTest{
    
    static testmethod void singlebatch(){
   
    list<Sales_Rep_Configuration__c> srclst = [select id,name from Sales_Rep_Configuration__c  limit 1];
    list<User_Mapping_Product__c> umplst = [select id ,name from User_Mapping_Product__c limit 1];
        delete umplst;
        delete srclst;
    }
    
    static testmethod void triggerswitchtest(){
    list<Trigger_Switch__c> tslst=[select id,name from Trigger_Switch__c where (name='TransferSRCResponseTrigger' 
                            or name='TransferSRCResponseNamedAccountTrigger'
                            or name='TransferSRCResponseProductTrigger') ];
    list<Trigger_Switch__c> tsupdate = new list<Trigger_Switch__c>();                        
    for(Trigger_Switch__c ts:tslst){
    ts.Trigger_Function__c = false;
    tsupdate.add(ts);
    }
   update tsupdate;
    list<Sales_Rep_Configuration__c> srclst = [select id,name from Sales_Rep_Configuration__c  limit 1];
    list<User_Mapping_Product__c> umplst = [select id ,name from User_Mapping_Product__c limit 1];
        delete umplst;
        delete srclst;
    }
    
    static testmethod void multiplebatch(){
   
    list<Sales_Rep_Configuration__c> srclst = [select id,name from Sales_Rep_Configuration__c where Sales_Rep_Name__r.isActive=true limit 5];
    list<User_Mapping_Product__c> umplst = [select id ,name from User_Mapping_Product__c where user__c!=null  limit 5];
        try{
        delete umplst;
        
        }
        catch(exception e){
            Boolean expectedExceptionThrown =  e.getMessage().contains('Batch size of the Data load must') ? true : false;
           // System.AssertEquals(expectedExceptionThrown, true);
            
        }
        
        try{
        delete srclst;
        
        }
        catch(exception e){
            Boolean expectedExceptionThrown =  e.getMessage().contains('Batch Size must be set to  1') ? true : false;
            //System.AssertEquals(expectedExceptionThrown, true);
            
        }
        
    }
}
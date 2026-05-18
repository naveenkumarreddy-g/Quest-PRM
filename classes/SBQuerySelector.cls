public inherited sharing class SBQuerySelector {
    
    public static List<Contract> getAllContractFieldsByIds(List<String> ids){
        Set<String> fieldNames = getAllContractFields();
        List<String> fieldNamesList = new List<String>(fieldNames);
        String fieldNamesStr = String.join(fieldNamesList, ',');
        return Database.query(
                    'SELECT ' +
                     fieldNamesStr + 
                    ' FROM Contract'+
                    ' WHERE Id IN: ids'
                );
    }

    public static List<SBQQ__Subscription__c> getAllContractSubsFieldsByIds(List<String> contractIds){
        Set<String> fieldNames = getAllSubscriptionFields();
        List<String> fieldNamesList = new List<String>(fieldNames);
        String fieldNamesStr = String.join(fieldNamesList, ',');
        return Database.query(
                                'SELECT '+
                                    fieldNamesStr +   
                                ' FROM SBQQ__Subscription__c'+
                                ' WHERE SBQQ__Contract__c IN: contractIds AND SBQQ__TerminatedDate__c = NULL'+
                                ' ORDER BY SBQQ__EndDate__c DESC'
                            );
    }

    public static Set<String> getAllContractFields(){
        Map<String, Schema.SObjectField> fieldMap = 
            Contract.sObjectType.getDescribe().fields.getMap();
        return fieldMap.keySet();
    }

    public static Set<String> getAllSubscriptionFields(){
        Map<String, Schema.SObjectField> fieldMap = 
            SBQQ__Subscription__c.sObjectType.getDescribe().fields.getMap();
        return fieldMap.keySet();
    }
}
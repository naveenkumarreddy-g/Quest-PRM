global class SBSettingsHelper {
    
    public static Map<String, List<SB_Constant__mdt>> sbConstantMap = new Map<String, List<SB_Constant__mdt>>();
    
    static {
        for (SB_Constant__mdt mdt : [SELECT Id,DeveloperName, MasterLabel, Module_Name__c ,Value__c FROM SB_Constant__mdt]){
            String moduleName = mdt.Module_Name__c;
            if (null == sbConstantMap.get(moduleName)) {
                sbConstantMap.put(moduleName, new List<SB_Constant__mdt>());
            }
            sbConstantMap.get(moduleName).add(mdt);
        }
    }
    
    global static Map<String,String> fetchSBConstant(String moduleName){
        Map<String,String> mapModuleConstants = new Map<String,String>();
        
        if(String.isNotBlank(moduleName)) {
            if (!sbConstantMap.isEmpty() && null != sbConstantMap.get(moduleName)) {
                for (SB_Constant__mdt mdt : sbConstantMap.get(moduleName)) {
                    mapModuleConstants.put(mdt.MasterLabel, mdt.Value__c);
                }
            }
        }
        return mapModuleConstants;
    }
    
    global static String fetchSBConstantValue(String moduleName , String labelName) {
        Map<String,String> mapModuleConstants = new Map<String,String>();
        String mktpContantsValue = '';
        if(String.isNotBlank(moduleName) && String.isNotBlank(labelName)) {
            mapModuleConstants = fetchSBConstant(moduleName);
            if (mapModuleConstants != null && mapModuleConstants.containsKey(labelName)) {
                mktpContantsValue = mapModuleConstants.get(labelName);
            }
        }
        return mktpContantsValue;
    }
    
    global static Map<String, String> fetchSBDefaultTrialAccountValue(String businessUnit) {
        businessUnit = businessUnit.replaceAll('Management', 'Mgt');
        Map<String, String> finalData = new Map<String, String>();
        List<SB_Default_Trial_Account__mdt> mdt = [SELECT Id, Label, DeveloperName,  Account_Name__c, Street__c, City__c, State__c, 
                                                  Country__c, ZipCode__c FROM SB_Default_Trial_Account__mdt WHERE Label = :businessUnit];
        if(mdt.size() <= 0){
                mdt = [SELECT Id, Label, DeveloperName,  Account_Name__c, Street__c, City__c, State__c, 
                                                  Country__c, ZipCode__c FROM SB_Default_Trial_Account__mdt WHERE Label = 'Default'];
        }
        if(mdt.size() > 0){
            SB_Default_Trial_Account__mdt localMdt = mdt.get(0);
            finalData.put('name', localMdt.Account_Name__c);
            finalData.put('street', localMdt.Street__c);
            finalData.put('city', localMdt.City__c);
            finalData.put('state', localMdt.State__c);
            finalData.put('country', localMdt.Country__c);
            finalData.put('zipCode', localMdt.ZipCode__c);
            return finalData;
        }
        return null;
    }
    
}
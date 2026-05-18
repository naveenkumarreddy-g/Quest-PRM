public class SBSubscriptionHandler {
	public static void updateRenewalUpliftRateFromContract(List<Contract> contracts, Map<Id, Contract> oldContracts){
        Set<String> contractIds = new Set<String>();
        for(contract ct: contracts){
            if(oldContracts != null && oldContracts.containsKey(ct.Id) && oldContracts.get(ct.Id).SBQQ__RenewalUpliftRate__c != ct.SBQQ__RenewalUpliftRate__c){
                contractIds.add(ct.Id);
            }
        }
        List<SBQQ__Subscription__c> subs = [SELECT Id, Renewal_Base_Price__c, SBQQ__RenewalPrice__c, SBQQ__RenewalUpliftRate__c, SBQQ__Contract__r.SBQQ__RenewalUpliftRate__c FROM SBQQ__Subscription__c WHERE SBQQ__Contract__c IN :contractIds];
        for(SBQQ__Subscription__c sub: subs){
            sub.SBQQ__RenewalUpliftRate__c = sub.SBQQ__Contract__r.SBQQ__RenewalUpliftRate__c;
        }
        SBQQ.TriggerControl.disable();
        update subs;
        SBQQ.TriggerControl.enable();
    }
    public static void updateRenewalUpliftRateFromContract(List<SBQQ__Subscription__c> subs){
        Set<String> contractIds = new Set<String>();
        for(SBQQ__Subscription__c sub: subs){
            if(String.isNotBlank(sub.SBQQ__contract__c)){contractIds.add(sub.SBQQ__contract__c);}
        }
        Map<Id, Contract> contracts = new Map<Id, Contract>([SELECT Id, SBQQ__RenewalUpliftRate__c FROM Contract WHERE Id IN :contractIds AND SBQQ__RenewalUpliftRate__c != null]);
        for(SBQQ__Subscription__c sub: subs){
            if(sub.SBQQ__RenewalUpliftRate__c == null && String.isNotBlank(sub.SBQQ__contract__c) && contracts.containsKey(sub.SBQQ__contract__c)){
                sub.SBQQ__RenewalUpliftRate__c = contracts.get(sub.SBQQ__contract__c).SBQQ__RenewalUpliftRate__c;
            }
        }
    }
}
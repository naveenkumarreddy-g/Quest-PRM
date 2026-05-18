/**
* Created by hmudunuri on 8/28/20.
*/

public without sharing class SBContractRenewAsyncCtrl implements Queueable, Database.AllowsCallouts{
    
    public String masterContractId;
    public List<Contract> contractsToBeRenewed;
    public String asycQueueId;
    public SBContractRenewAsyncCtrl(String masterContractId, List<Contract> contractsToBeRenewed,String asycQueueId) {
        this.masterContractId = masterContractId;
        this.contractsToBeRenewed = contractsToBeRenewed;
        this.asycQueueId = asycQueueId;
    }
    
    public void execute(QueueableContext context) {
        System.debug('SBContractRenewAsyncCtrl: execute: masterContractId' + masterContractId);
        System.debug('SBContractRenewAsyncCtrl: execute: contractsToBeRenewed' + contractsToBeRenewed);
        System.debug('SBContractRenewAsyncCtrl: execute: asycQueueId' + asycQueueId);
        QuoteModel[] quotes;
        if(!Test.isRunningTest()){
            quotes = SBContractRenewService.callRenewQuoteAPI(quotes, masterContractId, contractsToBeRenewed);
        }
        RenewalAsycQueue__c asycQueue = new RenewalAsycQueue__c();
        asycQueue.Id = asycQueueId;
        if(!Test.isRunningTest()){
            asycQueue.RenewQuoteId__c = quotes[0].record.Id;
        }
        asycQueue.RenewJobStatus__c = 'Completed';
        update asycQueue;
    }
}
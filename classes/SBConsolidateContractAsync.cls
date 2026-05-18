/**
 * Created by hmudunuri on 12/8/20.
 */

public without sharing class SBConsolidateContractAsync implements Queueable,Database.AllowsCallouts {

    public String quoteId {get;set;}
    public String startDate {get;set;}
    public List<String> contractIds {get;set;}
    public String endDate {get;set;}

    public SBConsolidateContractAsync(String newQuoteId, List<String> oldContractIds, String effectiveDate, String effectiveEndDate){
        this.quoteId = newQuoteId;
        this.contractIds = oldContractIds;
        this.startDate = effectiveDate;
        this.endDate = effectiveEndDate;

    }
    public void execute(QueueableContext context) {
        AmendContracts(quoteId, contractIds, startDate,endDate);
    }

    public static void AmendContracts(String quoteId, List<String> contractIds, String startDate, String endDate){
        Boolean hasFailure = false;
        String[] jobIds = new List<String>();
        System.debug('SBConsolidateContractCtrl:queueContractsToTerminate:quoteId ' + quoteId);
        System.debug('SBConsolidateContractCtrl:queueContractsToTerminate:contractIds ' + contractIds);
        System.debug('SBConsolidateContractCtrl:queueContractsToTerminate:startDate ' + startDate);
        for (String contractId : contractIds) {
            Http http = new Http();
            HttpRequest request;
            HTTPResponse response = new HTTPResponse();
            SBContractAmendModel.SBContractAmendResponse responseData = new SBContractAmendModel.SBContractAmendResponse();
            request = SBConsolidateContractCtrl.getHttpRequest(contractId, quoteId, startDate);
            response = http.send(request);
            if (response.getStatusCode() == 200) {
                //RestContext.response.responseBody.toString()
                responseData = (SBContractAmendModel.SBContractAmendResponse) JSON.deserialize(
                        response.getBody(),
                        SBContractAmendModel.SBContractAmendResponse.class
                );
                System.debug('SBConsolidateContractCtrl:queueContractsToTerminate:responseData' + responseData);
                if (responseData != null) {
                    System.debug('SBConsolidateContractCtrl:queueContractsToTerminate:amendQuoteId' + responseData.amendQuoteId);
                } else {
                    hasFailure = true;
                }
            } else {
                hasFailure = true;
            }
            System.debug('SBConsolidateContractCtrl:queueContractsToTerminate:jobIds ' + jobIds);
        }
        System.debug('SBConsolidateContractCtrl:queueContractsToTerminate:hasFailure ' + hasFailure);
        if (!hasFailure) {
            SBConsolidateContractCtrl.buildExtensionQuote(quoteId, startDate, endDate);   
        }
    }
}
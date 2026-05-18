/**
* @author     Rajesh Mudunuri
* @date       April-29-2020
* @description Class to call multi contract renewal API
**/

public without sharing class SBContractRenewService {

    public static final String RENEW_API = 'SBQQ.ContractManipulationAPI.ContractRenewer';
    
        public QuoteModel[] createRenewQuote(String masterContractId, String context) {
            String quotesJSON = SBQQ.ServiceRouter.load(RENEW_API, masterContractId, context); 
            system.debug('SBContractRenewService:createRenewQuote:quotesJSON' + quotesJSON);
            return (QuoteModel[]) JSON.deserialize(quotesJSON, List<QuoteModel>.class);
        }
    
        public class RenewalContext{
            public Id masterContractId;
            public Contract[] renewedContracts;
        }
    
        public static QuoteModel[] callRenewQuoteAPI(QuoteModel[] quotes,String masterContractId,List<Contract> contractsToBeMovedToRoot){
            SBContractRenewService.RenewalContext renewalContext = new SBContractRenewService.RenewalContext();
            //renewalContext.masterContractId = masterContractId;
            renewalContext.renewedContracts = SBContractRenewSelector.queryContractsForRenewal(contractsToBeMovedToRoot);
            String renewalContextJson = JSON.serialize(renewalContext);
            System.debug('SBContractRenewService:callRenewQuoteAPI:renewalContextJson' + renewalContextJson);
            SBContractRenewService renewer = new SBContractRenewService();
            quotes = renewer.createRenewQuote(null, renewalContextJson);
            return quotes;
        }
    }
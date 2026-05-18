/**
 * Created by hmudunuri on 12/3/20.
 */

global without sharing class SBContractAmendModel {

    //Inner class to generate request data for the service
    global  class SBContractAmendRequest{
        global String contractId {get;set;}
        global String quoteId {get;set;}
        global String startDate {get;set;}
    }

    //Inner class to generate response data for the service
    global  class SBContractAmendResponse{ 
        global String amendQuoteId {get;set;}
    }
}
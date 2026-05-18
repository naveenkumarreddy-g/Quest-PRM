/**
 * Created by hmudunuri on 7/14/20.
 */

({
    doInit: function (cmp, event, helper) {
        var quoteId = cmp.get("v.recordId");
        helper.uncheckPrimaryQuotes(cmp,quoteId);
    },
    onsimpleRecordAttrChange: function(cmp, event, helper) {
        //var quoteId = cmp.get("v.recordId");
        //var oppId = cmp.get("v.quoteRecord.SBQQ__Opportunity2__c");
        //if(quoteId && oppId){

        //}
    }
});
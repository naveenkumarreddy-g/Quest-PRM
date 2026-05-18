/**
 * Created by hmudunuri on 7/1/20.
 */

({
    doInit: function (cmp, event, helper) {

    },
    onsimpleRecordAttrChange: function(cmp, event, helper) {
        var currentCurrency = cmp.get("v.oppRecord.CurrencyIsoCode");
        cmp.set("v.originalCurrency",currentCurrency);
        console.log('currentCurrency'+currentCurrency);
        helper.getOpportunityWrapper(cmp,currentCurrency);
        debugger;
    },
    onCancel : function(cmp, event, helper) {
        // Close the action panel
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },
    onContinue : function(cmp, event, helper) {
        var quoteId = cmp.find("quoteSelectId").get("v.value");
        var selectedCurrency = cmp.get("v.originalCurrency");
            //cmp.find("currencySelectId").get("v.value");
        var linePriceBookWrapper = cmp.get("v.linePriceBookWrapper");
      // var linePriceBookWrapper = cmp.find("v.linePriceBookWrapper").get("v.value");
        helper.updateOpportunity(cmp,quoteId,linePriceBookWrapper,selectedCurrency,linePriceBookWrapper.invalidLines);
    },
    onTopModalCancel : function(cmp, event, helper) {
        // Close the action panel
        cmp.set("v.showInvalidLines",false);
    },
    onSubmit:function(cmp, event, helper) {
        var selectedCurrency = cmp.get("v.oppRecord.CurrencyIsoCode");
        cmp.set("v.newCurrency",selectedCurrency);
        console.log('selectedCurrency'+selectedCurrency);
        var priceBookId = cmp.get("v.oppRecord.Pricebook2Id");
        var quoteId = cmp.find("quoteSelectId").get("v.value");
        console.log('onSubmit:Pricebook: '+ priceBookId + ': QuoteId: ' + quoteId);
        helper.validateQuoteLines(cmp,quoteId,selectedCurrency);
        //helper.updateOpportunity(cmp,selectedCurrency);
    }
});
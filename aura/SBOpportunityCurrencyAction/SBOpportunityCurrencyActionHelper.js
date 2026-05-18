/**
 * Created by hmudunuri on 7/1/20.
 */

({ //opportunityWrapper
    getOpportunityWrapper : function(cmp,currentCurrency) {
        var action = cmp.get("c.getOpportunityWrapper");
        action.setParams({
            opportunityId : cmp.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resp = response.getReturnValue();
                debugger;
                var opts = [];
                resp.currencyTypes.forEach(item => {
                    opts.push(
                        {value: item.IsoCode, label: item.IsoCode}
                    );
                });
                var quoteOpts = [];

                resp.quotes.forEach(item => {
                    quoteOpts.push(
                        {value: item.Id, label: item.Name}
                    );
                });

                cmp.set("v.options", opts);
                cmp.set("v.quoteOptions", quoteOpts);

                // needed to set the default after the initial picklist data load
                // need set timeout for the rendering to complete and re-render
                window.setTimeout(
                    $A.getCallback(function () {
                        if(cmp.find("currencySelectId") !== null && cmp.find("currencySelectId") !== undefined){
                            // Now set our preferred default value
                            cmp.find("currencySelectId").set("v.value", currentCurrency);
                        }
                    }));

                if(resp.quotes !== null && resp.quotes !== undefined && resp.quotes.length >0){
                    var firstQuoteId = resp.quotes[0].id;
                    window.setTimeout(
                        $A.getCallback(function () {
                            // Now set our preferred default value
                            if(cmp.find("quoteSelectId") !== null && cmp.find("quoteSelectId") !== undefined){
                                cmp.find("quoteSelectId").set("v.value", resp.quotes[0].Id);
                            }
                        }));
                }else if(resp.quotes !== null && resp.quotes !== undefined && resp.quotes.length ===0){
                    cmp.set("v.showSubmit",false);
                    this.showToast(cmp,'Error','Error','No Quote to Clone. Please Create Quote first!');
                }

            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },

    validateQuoteLines : function(cmp,quoteId,selectedCurrency) {
        cmp.set("v.showSpinner",true);
        var action = cmp.get("c.getQuoteLinePriceBookWrapper");
        action.setParams({
            quoteId : quoteId,
            oppId : cmp.get("v.recordId"),
            currencyIsoCode : selectedCurrency
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                cmp.set("v.invalidQuoteLines",resp.invalidLines);
                cmp.set("v.linePriceBookWrapper",resp.priceBookId);

                if(resp !== null && resp !== undefined && resp.invalidLines.length >0){
                    cmp.set("v.showInvalidLines",true);
                    console.log("CurrencyAction: Pricebook: " + resp.priceBookId);
                }
                else if(resp.priceBookId && resp.priceBookId !== null && resp.priceBookId !== undefined){
                    this.updateOpportunity(cmp,quoteId,resp.priceBookId,selectedCurrency,resp.invalidLines);
                }
                else{
                    this.showToast(cmp,'Error','Error','PriceBook not found. Please switch to a different currency');
                }
            }
            else if (state === "ERROR") {
                cmp.set("v.showSpinner",false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    cloneQuote : function(cmp,quoteId,priceBookId,currencyIsoCode,invalidQuoteLines) {
        cmp.set("v.showSpinner",true);
        var originalCurrency = cmp.get("v.originalCurrency");
        var newCurrency = cmp.get("v.newCurrency");
        var currencySwitch = false;
        if(originalCurrency !== newCurrency){
            currencySwitch = true;
        }
        var action = cmp.get("c.cloneQuoteWithLines");
        action.setParams({
            quoteId : quoteId,
            priceBookId :priceBookId,
            currencyIsoCode : currencyIsoCode,
            invalidQuoteLines : invalidQuoteLines,
            currencySwitched : currencySwitch 
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                //this.markCloneQuotePrimary(cmp,resp);
                var oppId = cmp.get("v.recordId");
                this.uncheckPrimaryQuotes(cmp,resp,oppId);
            }
            else if (state === "ERROR") {
                cmp.set("v.showSpinner",false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    uncheckPrimaryQuotes : function(cmp,quoteId,oppId) {
        cmp.set("v.showSpinner",true);
        var action = cmp.get("c.unCheckExistingPrimaryQuotes");
        action.setParams({
            quoteId : quoteId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                //cmp.set("v.oppId",resp);
                this.cleanUpOLI(cmp,quoteId,resp);
            }
            else if (state === "ERROR") {
                cmp.set("v.showSpinner",false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    cleanUpOLI : function(cmp,quoteId,oppId) {
        cmp.set("v.showSpinner",true);
        var action = cmp.get("c.deleteOLI");
        action.setParams({
            opportunityId : oppId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                this.updateOpportunityFields(cmp,quoteId,oppId);
            }
            else if (state === "ERROR") {
                cmp.set("v.showSpinner",false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    updateOpportunityFields : function(cmp,quoteId,oppId) {
        cmp.set("v.showSpinner",true);
        var action = cmp.get("c.updateOpportunityFromQuote");
        action.setParams({
            quoteId : quoteId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                this.updatePrimaryQuote(cmp,quoteId,oppId);
            }
            else if (state === "ERROR") {
                cmp.set("v.showSpinner",false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    updatePrimaryQuote : function(cmp,quoteId,oppId) {
        cmp.set("v.showSpinner",true);
        var action = cmp.get("c.markQuoteAsPrimary");
        action.setParams({
            quoteId : quoteId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                $A.get("e.force:closeQuickAction").fire();
                $A.get('e.force:refreshView').fire();
                this.showToast(cmp,'Success','Success','Opportunity currency has been updated successfully');
            }
            else if (state === "ERROR") {
                cmp.set("v.showSpinner",false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    /*markCloneQuotePrimary : function(cmp,quoteId) {
        cmp.set("v.showSpinner",true);
        var action = cmp.get("c.updateQuoteAsPrimary");
        action.setParams({
            quoteId : quoteId,
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                $A.get("e.force:closeQuickAction").fire();
                $A.get('e.force:refreshView').fire();
                this.showToast(cmp,'Success','Success','Opportunity currency has been updated successfully');
            }
            else if (state === "ERROR") {
                cmp.set("v.showSpinner",false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    }, */
    updateOpportunity : function(cmp,quoteId,priceBookId,currencyIsoCode,invalidQuoteLines) {
        console.log("UpdateopptyCall:priceBookId: " + priceBookId );
        cmp.set("v.showSpinner",true);
        var opptyId = cmp.get("v.recordId");
        var action = cmp.get("c.updateOpportunityCurrencyCode");
        action.setParams({currencyCode : currencyIsoCode,
            opportunityId : opptyId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                cmp.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                this.cloneQuote(cmp,quoteId,priceBookId,currencyIsoCode,invalidQuoteLines);
            }
            else if (state === "ERROR") {
                cmp.set("v.showSpinner",false);
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                        this.showToast(cmp,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    showToast : function(component,title,type,msg) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "type":type,
            "message": msg
        });
        toastEvent.fire();
    }
});
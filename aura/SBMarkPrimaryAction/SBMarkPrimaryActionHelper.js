/**
 * Created by hmudunuri on 7/14/20.
 */

({
    uncheckPrimaryQuotes : function(cmp,quoteId) {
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
                cmp.set("v.oppId",resp);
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
                this.showToast(cmp,'Success','Success','Quote is marked primary successfully');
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
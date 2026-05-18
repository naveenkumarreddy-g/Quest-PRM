({
    fetchQuote : function(component, callback) {
        component.set("v.showSpinner",true);
        var action = component.get("c.createRenewalQuote");
        action.setParams({
            contractId : component.get("v.recordId")
        });
        console.log('entered fetch quote');
        var _self = this;
        action.setCallback(this, function(response) {
            component.set("v.showSpinner",false);
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log("From server: " + response.getReturnValue());
                var quote = response.getReturnValue();
                console.log('>> quote'+quote);
                component.set("v.quoteId", quote);
                if(quote != null){
                    _self.updateQuoteFields(component, callback, quote);
                }
            }
            else if (state === "ERROR") {
                component.set("v.showSpinner",false);
                var errors = response.getError();
                console.log("Error message: " + errors);
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                        this.showToast(component,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    
    addBackwardMaintenanceLines : function(component, callback, quoteId) {
        component.set("v.showSpinner",true);
        var action = component.get("c.addBackwardMaintenanceLines");
        action.setParams({
            quoteId : quoteId
        });
        console.log('adding backward maintenance lines');
        action.setCallback(this, function(response) {
            component.set("v.showSpinner",false);
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log("From server: " + response.getReturnValue());
                var quote = response.getReturnValue();
                console.log('>> quote'+quote);
                //csethi- For primary
                if(quote != null){
                    console.log("UpdatingPrimaryFlags for : " + response.getReturnValue());
                    this.UpdatePrimaryFlags(component,callback,quote);
                }
               /* if (state === "SUCCESS") {
                console.log("From server: ReturnedFromPrimaryUpdate " + response.getReturnValue());
                var quote = response.getReturnValue();
                console.log('>> quote'+quote);
                if(quote != null){
                    this.navigateToQLE(component,quote);
                }
            }
            else if (state === "ERROR") {
                component.set("v.showSpinner",false);
                var errors = response.getError();
                console.log("Error message: " + errors);
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                        this.showToast(component,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }*/
            }
            else if (state === "ERROR") {
                component.set("v.showSpinner",false);
                var errors = response.getError();
                console.log("Error message: " + errors);
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                        this.showToast(component,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    updateQuoteFields : function(component, callback, quoteId) {
        var _self = this;
        component.set("v.showSpinner",true);
        var action = component.get("c.updateQuoteFields");
        action.setParams({
            quoteId : quoteId
        });
        console.log('updateQuoteFields');
        action.setCallback(this, function(response) {
            component.set("v.showSpinner",false);
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log("From server: " + response.getReturnValue());
                var quote = response.getReturnValue();
                console.log('>> quote'+quote);
				
                if(quote != null){
                    component.set("v.showSpinner",true);
                    setTimeout(function(){
                        component.set("v.showSpinner",false);
                        _self.addBackwardMaintenanceLines(component, callback, quote);
                    }, 60000);
                }
            }
            else if (state === "ERROR") {
                component.set("v.showSpinner",false);
                var errors = response.getError();
                console.log("Error message: " + errors);
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                        this.showToast(component,'Error','Error',errors[0].message);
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
            "mode":"sticky",
            "message": msg
        });
        toastEvent.fire();
    },
    
    navigateToQLE :function(component,quote){
        component.set("v.showSpinner",false);
        setTimeout(function(){             	
            var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
            dismissActionPanel.fire();
        }, 1000);
        
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": quote,
            "slideDevName": "detail"
        });
        navEvt.fire();
        
    },
    UpdatePrimaryFlags : function(component, callback, quoteId) {
        var _self = this;
        component.set("v.showSpinner",true);
        var action = component.get("c.UpdatePrimaryFlags");
        action.setParams({
            quoteId : quoteId
        });
        
        console.log('UpdatePrimaryFlags');
        action.setCallback(this, function(response) {
            component.set("v.showSpinner",true);
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log("From server: ReturnedFromPrimaryUpdate " + response.getReturnValue());
                var quote = response.getReturnValue();
                console.log('>> Primaryquote'+quote);
                if(quote != null)
                    this.navigateToQLE(component,quote);
    }
            else {
                component.set("v.showSpinner",false);
                var errors = response.getError();
                console.log("Error message: " + errors);
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                        this.showToast(component,'Error','Error',errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    }
    
    
});
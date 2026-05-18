({
	goBack : function(component, event, helper) {
        helper.navigateToQLE(component, component.get('v.quoteId'));
	},
    navigateToQLE :function(component,quoteId){
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": '/apex/sbqq__sb?scontrolCaching=1&id='+quoteId +'#quote/le?qId='+quoteId 
        });
        urlEvent.fire();
    },
    onPaymentMethodSelected : function(component, event, helper) {
        var selectedId = component.get('v.selectedId');
        var action = component.get('c.updateQuoteWithPaymentMethod');
        this.showSpinner(component, event, helper);
        action.setParams({'quoteId' : component.get('v.quoteId'),
                          'selectedPaymentMethod' : selectedId ? selectedId : ''});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                helper.goBack(component, event, helper);
            }else{
                alert("Unable to update payment method");
            }  
            this.hideSpinner(component, event, helper);  
        });
        $A.enqueueAction(action);
	},
    getAllCCPaymentMethodsOnFile: function(component, event, helper) {
        component.set("v.status", false);
        component.set("v.selectedId", "");
        var action = component.get('c.getAllCCPaymentMethodsAvailable');
        this.showSpinner(component, event, helper);
        action.setParams({'quoteId' : component.get('v.quoteId')});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = JSON.parse(response.getReturnValue());
                //console.log(resultData);
                component.set("v.status", resultData.status);
                component.set("v.errorMessage", resultData.errorMessage);
                if(resultData.data){
                    for(var i=0; i<resultData.data.length; i++){
                        if(resultData.data[i].isDefault){
                            component.set("v.selectedId", resultData.data[i].id);
                        }
                    }                    
                }
                component.set("v.paymentMethods", resultData.data);
            }else{
                component.set("v.status", false);
                component.set("v.errorMessage", 'Error getting data');
                component.set("v.paymentMethods", []);
            }  
            this.hideSpinner(component, event, helper);  
        });
        $A.enqueueAction(action);
    },
    showSpinner : function(component) {
        component.set("v.IsSpinner", true);
    },
    hideSpinner : function(component) {
        component.set("v.IsSpinner", false);
    }
})
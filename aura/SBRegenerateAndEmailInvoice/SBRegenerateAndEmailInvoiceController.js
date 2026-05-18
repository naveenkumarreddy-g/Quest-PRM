({
    doInit : function(component, event, helper) {
        component.set("v.showSpinner",true);
        var objectId = component.get("v.recordId");
        var action = component.get("c.getBillToEmail");
        action.setParams({ "objectId" : objectId });
        
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.showSpinner",false);
                var resp = response.getReturnValue();
                component.set("v.billToEmail", resp);
            } else {
                component.set("v.showSpinner",false);
                const toastOptions = {};
                var messageType = 'Error';
                var message = 'Error occurred, please try again after sometime!';
                toastOptions.message = message;
                toastOptions.title = messageType;
                toastOptions.variant = messageType;
                toastOptions.type = messageType;
                helper.showToast(toastOptions);
            }
        });
        $A.enqueueAction(action);
    },
    
    handleConfirmDialogYes : function(component, event, helper) {
        component.set("v.showSpinner",true);
        var objectId = component.get("v.recordId");
        var action = component.get("c.regenerateAndEmailInvoice");
        action.setParams({ "objectId" : objectId });
        
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resp = response.getReturnValue();
                if(resp == 'SUCCESS'){
                    component.set("v.showSpinner",false);
                    const toastOptions = {};
                    var messageType = 'Success';
                    var message = 'Email with an invoice sent successfully!';
                    toastOptions.message = message;
                    toastOptions.title = messageType;
                    toastOptions.variant = messageType;
                    toastOptions.type = messageType;
                    helper.showToast(toastOptions);
                }else{
                    component.set("v.showSpinner",false);
                    const toastOptions = {};
                    var messageType = 'Error';
                    var message = resp;
                    toastOptions.message = message;
                    toastOptions.title = messageType;
                    toastOptions.variant = messageType;
                    toastOptions.type = messageType;
                    helper.showToast(toastOptions);
                }
            } else {
                component.set("v.showSpinner",false);
                const toastOptions = {};
                var messageType = 'Error';
                var message = 'Error occurred, please try again after sometime!';
                toastOptions.message = message;
                toastOptions.title = messageType;
                toastOptions.variant = messageType;
                toastOptions.type = messageType;
                helper.showToast(toastOptions);
            }
        });
        $A.enqueueAction(action);
    },
    
    handleConfirmDialogNo : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    },
})
({
    doInit : function(component, event, helper) {
    },
    
    handleConfirmDialogYes : function(component, event, helper) {
        component.set("v.showSpinner",true);
        var objectId = component.get("v.recordId");
        var action = component.get("c.sendOutUpdateEventForOrder");
        action.setParams({ "objectId" : objectId });
        
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resp = response.getReturnValue();
                if(resp == 'SUCCESS'){
                    component.set("v.showSpinner",false);
                    const toastOptions = {};
                    var messageType = 'Success';
                    var message = 'Update event published successfully!';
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
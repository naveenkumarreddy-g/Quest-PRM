({
    init : function(component, event, helper) {
        component.set("v.showSpinner",true);
        var orderId = component.get("v.recordId");
        console.log('SBSwitchToAutoPay.init - OrderId ', orderId);
        var action = component.get("c.switchToAutoPay");
        action.setParams({ "orderId" : orderId });
        action.setCallback(this, function (response) {
            component.set("v.showSpinner", false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var jsonStr = response.getReturnValue();
                let jsonObj = JSON.parse(jsonStr);
                if (jsonObj.status) {

                    if(!jsonObj.HasAccess){
                        component.set("v.HasNoAccess",true);
                        return;
                    }
                    const toastOptions = {};
                    var messageType = 'Success';
                    toastOptions.message = jsonObj.msg;
                    toastOptions.mode = 'sticky';
                    toastOptions.title = messageType;
                    toastOptions.variant = messageType;
                    toastOptions.type = messageType;

                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams(toastOptions);
                    toastEvent.fire();

                    $A.get("e.force:closeQuickAction").fire();
                }else{
                    var messageType = 'Error';
                    var returnMessages = jsonObj.msg;
                    toastOptions.message = message;
                    toastOptions.mode = 'sticky';
                    toastOptions.title = messageType;
                    toastOptions.variant = messageType;
                    toastOptions.type = messageType;
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams(toastOptions);
                    toastEvent.fire();
                }
            } 
        });
        $A.enqueueAction(action);
    }
})
/**
 * Created by hmudunuri on 6/23/20.
 */

({
    getAccessInfo: function (cmp) {
        var action = cmp.get("c.getMultiContractRenewalAccess");
        action.setParams({});
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
            var hasAccess = response.getReturnValue();

            if(hasAccess === true){
                cmp.set("v.showContractTree",true)
            }else{
                var msg = 'Multi-Contract Renewal feature is not supported. Please reach out to IT Support';
                this.showErrorToast(cmp,event,helper,msg);
                // Close the action panel
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
            }
            } else if (state === "ERROR") {
                // Error handling here
            }
            // error handling when state is "INCOMPLETE" or "ERROR"
        });
        $A.enqueueAction(action);
    },

    showErrorToast : function(cmp, event, helper,msg) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Error Message',
            message: msg,
            messageTemplate: 'Mode is pester ,duration is 5sec and Message is overridden',
            duration:'5000',
            key: 'info_alt',
            type: 'error',
            mode: 'dismissible'
        });
        toastEvent.fire();
    }
});
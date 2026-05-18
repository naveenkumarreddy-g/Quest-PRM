({
    init : function (component,event,helper) {
        // Find the component whose aura:id is "flowId"
        var flow = component.find("flowId");
        // In that component, start your flow. Reference the flow's Unique Name.
        flow.startFlow("Account_New_Location");
        helper.getEnclosingTabId(component, event, helper);
    },
    
    handleStatusChange : function (component, event,helper) {
        if(event.getParam("status") === "FINISHED") {
            helper.closeFocusedTab(component, event,helper);
            var outputVariables = event.getParam("outputVariables");
            var outputVar;
            
            if (outputVariables == null) return;
            
            for(var i = 0; i < outputVariables.length; i++) {
                outputVar = outputVariables[i];
                if(outputVar.name === "locationAccountId") {
                    var urlEvent = $A.get("e.force:navigateToSObject");
                    urlEvent.setParams({
                        "recordId": outputVar.value,
                        "isredirect": "true"
                    });
                    urlEvent.fire();
                }
            }
        }
    }
})
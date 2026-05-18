({
    closeFocusedTab : function(component, event, helper) {
        var workspaceAPI = component.find("workspace");
        var fId=component.get("v.curentTabId");
        workspaceAPI.getFocusedTabInfo().then(function(response) {
            var focusedTabId = fId;
            workspaceAPI.closeTab({tabId: focusedTabId});
        })
        .catch(function(error) {
            console.log(error);
        });
    },
   
    getEnclosingTabId : function(component, event, helper) {
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getEnclosingTabId().then(function(tabId) {
            //console.log('Ram'+tabId);
            component.set("v.curentTabId",tabId);
       })
        .catch(function(error) {
            console.log(error);
        });
    }
})
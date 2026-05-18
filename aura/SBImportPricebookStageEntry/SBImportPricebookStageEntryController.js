({
    doInit: function(component, event, helper) {
        debugger;
        helper.showModal(component, event, helper);
        var action1 = component.get("c.getAllListId");
        action1.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var allListId = response.getReturnValue();
                component.set('v.allListId', allListId);
            }
        });
        $A.enqueueAction(action1);
    },
    hideModal : function (component, event, helper) {
        helper.hideModal(component, event, helper);
    },
    handleAfterFileImport:function (component, event, helper) {
        var table= event.getParam("table");
        helper.showTable(component, event, helper, table);
        debugger;
    },
    showUploadFile:function (component, event, helper) {
        component.set('v.isShowFileUpload', true);
        component.set('v.isShowTable', false);
    },
    handleSavePricebookStageEntry: function (component, event, helper) {
        helper.handleSavePricebookStageEntry(component, event, helper);
    },
    handleDownloadFile:function (component, event, helper) {
        helper.downloadSampleFile(component, event, helper);
    },
    onContinueAnywayClicked: function (component, event, helper){
        helper.createEntries(component, event, helper);
    }
})
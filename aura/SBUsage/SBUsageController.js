({
    doInit : function(component, event, helper) {
        component.set("v.showSpinner" , true);
        helper.doInit(component, event);
        var showdialog = component.get("v.showDialog");
        if(showdialog == undefined || showdialog == "true"){
            helper.showHideModal(component, event);
        }
    },
    
    cancelDialog : function(component, event, helper) {
        helper.showHideModal(component, event, undefined);
        var userSummaryId = component.get("v.recordId");
        if(userSummaryId != undefined ) {
            var navEvt = $A.get("e.force:navigateToSObject");
            navEvt.setParams({
                "recordId": userSummaryId
            });
            navEvt.fire();
        }
        else{
            window.history.back();
        }
    },
    
    showSpinner: function(component, event, helper) {
        var spinner = component.find('spinner');
        if (spinner) {
            var evt = spinner.get("e.toggle");
            evt.setParams({ isVisible : true });
            evt.fire();  
        }
    },
    
    hideSpinner: function(component,event,helper){
        var spinner = component.find('spinner');
        if (spinner) {
            var evt = spinner.get("e.toggle");
            evt.setParams({ isVisible : false });
            evt.fire();
        }
    },
    
    toggleDialog : function(component, event, helper) {
        helper.showHideModal(component, event);
    },
    
    handleSubmit: function(component, event, helper) {
        event.preventDefault();
        component.set("v.showSpinner" , true);
        component.find('blngUsageForm').submit(event.getParam('fields'));
    },
    
    handleSuccess : function(component,event,helper) {
        component.set("v.showSpinner" , false);
        var params = event.getParams();
        if (params) {
            var recordId = params.response.id;
            console.log('SBUsageController.handleSuccess recordId ' , recordId);
            if(recordId) {
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": recordId
                });
                navEvt.fire();
            }
        } else {
            window.history.back();
        }
    },
    
    handleError : function(component,event,helper) {
        component.set("v.showSpinner" , false);
    }
    
})
/**
 * Created by hmudunuri on 8/4/20.
 */

({
    init: function (cmp, event, helper) {
        //helper.fetchLostRevenueDetails(cmp);
        helper.validateQuoteLines(cmp);
    },
    triggerApproval: function (cmp, event, helper) {
        cmp.set("v.showRenewalDialog", false);
        helper.callApprovalScreenFlow(cmp);
    },
    mandateReason: function (cmp, event, helper) {
        //$A.util.addClass(component.find("spinner"), "slds-hide");
        cmp.set("v.showRenewalDialog", false);
        cmp.set("v.showRecordEdit", true);
    },
    handleCancel: function (cmp, event, helper) {
        cmp.set("v.showRecordEdit", false);
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },
    handleSuccess: function (cmp, event, helper) {
        cmp.set("v.showRecordEdit", false);
        helper.callApprovalScreenFlow(cmp);
    },
    handleLoad : function(cmp, event, helper){ 
        var spinner = cmp.find("mySpinner");
        $A.util.toggleClass(spinner, "slds-hide");
    },
    
    handleFlowStatusChange : function (component, event) {
        console.log('flow status change, status is : ' + event.getParam("status"));
        if(event.getParam("status") === "FINISHED") {
            $A.get("e.force:closeQuickAction").fire();
        }
    } 
});
({
    showToast : function(component,title,type,msg) {
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "type":type,
            "message": msg
        });
        toastEvent.fire();
    },
    createNewQuote : function (component, event, helper) {
        helper.showSpinner(component, event, helper);
        var selectedEntitlements = component.get("v.selectedEntitlements");
        var compEvent = component.getEvent("evalConversionNetNewQuoteEvent");
        compEvent.setParams({"selectedEntitlements":selectedEntitlements});
        compEvent.fire();
    },
    showSpinner : function(component) {
        component.set("v.IsSpinner", true);
    },
    hideSpinner : function(component) {
        component.set("v.IsSpinner", false);
    }
});
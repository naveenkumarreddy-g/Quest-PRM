({
    doInit : function(component, event) {
        var _this = this;
        setTimeout(function(){
            var parentRecordInfo = component.find("URLComponent").getParentRecordInfo();
            if (parentRecordInfo) {
                _this.getUsageInfo(component,event, parentRecordInfo.refContextId);
            }
        }, 100);
    },
    
    getUsageInfo : function (component, event, usageSummaryId) {
        console.log(usageSummaryId, ' SBUsageHelper.getUsageInfo usageSummaryId %o ', usageSummaryId);
        var action = component.get("c.getUsageInfo");
        action.setParams({ "usageSummaryId" : usageSummaryId });
        
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var rtnVal = response.getReturnValue();
                console.log(usageSummaryId, ' SBUsageHelper.doInit rtnVal %o ', rtnVal);
                component.find("blng__Account__c").set("v.value", rtnVal.blng__Account__c);
                component.find("blng__UsageSummary__c").set("v.value", rtnVal.blng__UsageSummary__c);
                component.find("blng__Order__c").set("v.value", rtnVal.blng__Order__c);
                component.find("blng__OrderProduct__c").set("v.value", rtnVal.blng__OrderProduct__c);
                component.find("blng__UnitOfMeasure__c").set("v.value", rtnVal.blng__UnitOfMeasure__c);
                component.find("blng__MatchingId__c").set("v.value", rtnVal.blng__MatchingId__c);
                component.find("blng__StartDateTime__c").set("v.value", rtnVal.blng__StartDateTime__c);
                component.find("blng__EndDateTime__c").set("v.value", rtnVal.blng__EndDateTime__c);
            } 
            component.set("v.showSpinner" , false);
            
        });
        $A.enqueueAction(action);
    },
    
    showSpinner : function (component, event) {
        var spinner = component.find('sldsspinner');
        var evt = spinner.get("e.toggle");
        evt.setParams({ isVisible : true });
        evt.fire();    
    },
    
    hideSpinner : function (component, event, helper) {
        var spinner = component.find('sldsspinner');
        var evt = spinner.get("e.toggle");
        evt.setParams({ isVisible : false });
        evt.fire();    
    },
    
    showHideModal : function(component,event) {
        var modal = component.find("editDialog");
        $A.util.toggleClass(modal, 'slds-fade-in-open');
        var overlay = component.find("overlay");
        $A.util.toggleClass(overlay, 'slds-backdrop--open');
        var showdialog = component.get("v.showDialog");
        if(showdialog != undefined && showdialog == "true"){
            component.set("v.showDialog","false");
        }
    },
    
    showMessage: function(component, event,_message,_type) {
        var resultsToast = $A.get("e.force:showToast");
        resultsToast.setParams({
            "type":_type,
            "message": _message
        });            		
        resultsToast.fire();
    }
})
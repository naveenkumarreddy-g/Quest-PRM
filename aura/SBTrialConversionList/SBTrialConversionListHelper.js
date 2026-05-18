({
    checkForEvals :function(component, callback){
        debugger;
        var wrapObj = component.get("v.btnWrapper");
        var action = component.get("c.getTrailEntitlements");
        action.setParams({ btnWrp : wrapObj });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var evals = response.getReturnValue();
                if(evals !== null && evals !== undefined && evals.length >0){
                    component.set("v.evals", evals);
                    component.set("v.opportunity", wrapObj.opportunity);
                    this.showEvalsForConversion(component);
                    //component.set('v.NoEval', false);
                }else{
                    if(typeof wrapObj.searchTerm != "undefined" && wrapObj.searchTerm != ''){
                        component.set("v.evals", []);
          	            var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
                        if (dismissActionPanel) {
                            dismissActionPanel.fire();
                        }
                    }else{
                        component.set("v.evals", []);
                        component.set("v.opportunity", wrapObj.opportunity);
                        this.showEvalsForConversion(component);
                        //component.set('v.NoEval', false);
                    }
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
            }
        });
        $A.enqueueAction(action);
    },
    showEvalsForConversion :function(component, callback) {
        component.set('v.showEvalConversion', true);
    },
    takeAction: function (component, event) {
        let action = component.get("v.action");
        var actionType = component.get("v.actionType");
        var opId = component.get("v.recordId");
        var svAction = component.get("c.removeOLI");
        svAction.setParams({
            oppId: opId
        });
        switch (action) {
            case "next":
                svAction.setCallback(this, function (response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        if (actionType == "New") {
                            this.fetchQTCount(component);
                        }
                    }
                    else if (state === "ERROR") {
                        var errors = response.getError();
                        this.handleErrors(errors);
                    }
                });
                $A.enqueueAction(svAction);
                break;
            case "cancel":
                component.set('v.showQuoteSwitch', false);
                break;
            default:
                break;
        }
        component.set("v.action", "");
    },
    errorChecking : function(component) {
        let wrapObj = component.get("v.btnWrapper");
        let actionType = component.get("v.actionType");
        let warningType = "";
        let result = {};
        result.message = "";
        if (result.warningType === "Error"){
            return result;
        }
        // all following are Warnings
        result.warningType = "Warning";
        return result;
    },
    navigateToNext : function(component) {
        let actionType = component.get("v.actionType");
        let checkResult = this.errorChecking(component);
        if (checkResult.message != ""){
            this.navigateToQuoteSwitch(component, checkResult);
        }
        else{
            this.navigateToQLE(component);
        }
    },
    fetchWrapperDetails : function(component,helper) {
        var opId = component.get("v.recordId");
        var action = component.get("c.getButtonGroupWrapper");
        action.setParams({
            oppId : opId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.btnWrapper",response.getReturnValue());
                var wrapObj = component.get("v.btnWrapper");
                var type = "New";
                component.set("v.actionType", type);
                helper.checkForEvals(component);
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
            }
        });
        $A.enqueueAction(action);
    },
    //Use this function to navigate to QLE after quote creation
    navigateToQLE :function(component){
        var dismissActionPanel = $A.get("e.force:closeQuickAction"); 
        if (dismissActionPanel) {
            dismissActionPanel.fire();
        }
        var selectProducts = '';
        var selectedProductsArray = component.get("v.savedProduct");
        if(selectedProductsArray !== null){
            selectProducts = selectedProductsArray.id;
        }

        var selectEntitlements = '';
        var selectedEntitlementsArray = component.get("v.selectedEntitlements");
        if(selectedEntitlementsArray !== null && selectedEntitlementsArray.length>0){
            selectEntitlements = selectedEntitlementsArray.join();
        }
        var baseUrl= decodeURIComponent(window.location.hostname);
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url":  ' https://'+baseUrl+'/apex/SBTrialQuoteDispatcher?id='+component.get("v.recordId")+'&selectedEntitlements='+selectEntitlements+'&selectProducts='+selectProducts
        });
        urlEvent.fire();
    },
    handleErrors : function(errors) {
        // Configure error toast
        var toastParams = {
            title: "Error",
            message: "Unknown error", // Default error message
            type: "error"
        };
        // Pass the error message if any
        if (errors && Array.isArray(errors) && errors.length > 0) {
            toastParams.message = errors[0].message;
        }
        // Fire error toast
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams(toastParams);
        toastEvent.fire();
    },
    showToast : function(component,title,type,msg) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "type":type,
            "message": msg
        });
        toastEvent.fire();
    },
    //Use this function to navigate to Quote Switch message box
    navigateToQuoteSwitch :function(component, checkResult){
        let title = checkResult.warningType;
        let body = checkResult.message;
        let cmpQuoteSwitch = component.find('quoteSwitchCompId');
        cmpQuoteSwitch.set('v.title', title);
        cmpQuoteSwitch.set('v.body', body);
        cmpQuoteSwitch.set('v.warningType', checkResult.warningType);
        cmpQuoteSwitch.set('v.parent', component);
        component.set('v.showQuoteSwitch', true);
    },

    getProductList: function(component, event, helper){
        var action = component.get("c.getSelectedProductList");
        var selectEntitlements = '';
        var selectedEntitlementsArray = component.get("v.selectedEntitlements");
        if(selectedEntitlementsArray !== null && selectedEntitlementsArray.length>0){
            selectEntitlements = selectedEntitlementsArray.join();
        }
        let reqObj = {
            entitlementIds : selectEntitlements,
        }
        action.setParams({ req : JSON.stringify(reqObj)});
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var action = component.get('c.handleEvalConversionDestroyEvent');
                $A.enqueueAction(action);
                var ccProductOptionList = response.getReturnValue();
                if(ccProductOptionList.length > 1){
                    component.set('v.isOpen', true);
                    component.set("v.productsList", ccProductOptionList);
                }else{
                    helper.navigateToNext(component);
                }
            }
        });
        $A.enqueueAction(action);
    },
})
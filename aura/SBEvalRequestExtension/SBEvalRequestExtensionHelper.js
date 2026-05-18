({
    showSpinner : function(component) {
        component.set("v.IsSpinner", true);
    },
    hideSpinner : function(component) {
        component.set("v.IsSpinner", false);
    },
    getEvalProducts : function(component, event, helper) {
        debugger;
        var action = component.get("c.getEvalRequestProductList");
        var evalReqId = component.get("v.evalRequestId");
        let reqObj = {
            evalReqId : evalReqId
        }
        action.setParams({ req : JSON.stringify(reqObj)});
        helper.showSpinner(component, event, helper);
        action.setCallback(this, function(response) {
            var state = response.getState();
            debugger;
            helper.hideSpinner(component, event, helper);
            if (state === "SUCCESS") {
                let resJson = response.getReturnValue();
                if(resJson.Status){
                    if(resJson.products.length){
                        component.set('v.hasData', true);
                    }
                    component.set('v.productsData', resJson.products);
                }else{
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "type": 'error',
                        "message": resJson.msg
                    });
                    toastEvent.fire(); 
                }  
                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    handleSaveEvalReqExtension : function(component, event, helper) {
        debugger;
        var action = component.get("c.saveEvalReqExt");
        var evalReqId = component.get("v.evalRequestId");
        var evalReqExtObj =component.get('v.evalReqExt');
        var extnTerm = evalReqExtObj.Extn_Term__c;
        var selectedProducts =  component.get('v.selectedProductsData');
        var isCustomTerm = component.get('v.isCustomTerm');
        if(isCustomTerm){
            extnTerm = component.get("v.customTerm");
        }

        let reqObj = {
            evalReqId : evalReqId,
            extnTerm : extnTerm,
            extnReason : evalReqExtObj.Extn_Reason__c,
            products  : JSON.stringify(selectedProducts)
        }
        action.setParams({ req : JSON.stringify(reqObj)});
        helper.showSpinner(component, event, helper);
        action.setCallback(this, function(response) {
            var state = response.getState();
            debugger;
            helper.hideSpinner(component, event, helper);
            if (state === "SUCCESS") {
                let resJson = JSON.parse(response.getReturnValue());
                if(resJson.Status){
                    $A.get("e.force:closeQuickAction").fire() 
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "type": 'success',
                        "message": "Extension Request for Eval Request has been submitted successfully."
                    });
                    toastEvent.fire(); 
                
                    var isVFPage  = component.get('v.isVFPage');
                    if(isVFPage){
                        var navEvt = $A.get("e.force:navigateToSObject");
                        navEvt.setParams({
                                "isredirect": true,
                                "recordId": evalReqId
                        });
                        navEvt.fire();
                    }else{
                        $A.get('e.force:refreshView').fire();
                    }
                }else{
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "type": 'error',
                        "message": resJson.msg
                    });
                    toastEvent.fire(); 
                }  
                
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + 
                                    errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    }
})
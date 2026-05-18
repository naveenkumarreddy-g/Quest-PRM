({
    doInit :  function(component, event, helper) {    
        
        component.set('v.columns', [
            {label: 'Product Name', fieldName: 'name', type: 'text'},
            {label: 'SKU', fieldName: 'productSKU', type: 'text'},
            {label: 'Quantity', fieldName: 'quantity', type: 'text'},
            {label: 'Contact', fieldName: 'contactUrl', type: 'url', typeAttributes: { 
                label: {
                    fieldName: 'contactName'
                },target: '_blank'}},
            {label: 'Account', fieldName: 'accountUrl', type: 'url', typeAttributes: { 
                label: {
                    fieldName: 'accountName'
                },target: '_blank'}},
            {label: 'Start Date', fieldName: 'startDate', type: 'date'},
            {label: 'End Date', fieldName: 'endDate', type: 'date'},
            {label: 'Serial Number', fieldName: 'serialNumber', type: 'text'},
            {label: 'Tenant Id', fieldName: 'tenantId', type: 'text'}
        ]);
        component.set('v.responseColumns', [
            {label: 'SKU', fieldName: 'sku', type: 'text'},
            {label: 'Subscription', fieldName: 'subscriptionUrl', type: 'url', typeAttributes: { 
                label: {
                    fieldName: 'subscriptionName'
                },target: '_blank'}},
            {label: 'Entitlement', fieldName: 'entitlementUrl', type: 'url', typeAttributes: { 
                label: {
                    fieldName: 'entitlementName'
                }, target: '_blank'}},
            {label: 'Eval Request', fieldName: 'evalRequestUrl', type: 'url', typeAttributes: { 
                label: {
                    fieldName: 'evalRequestName'
                }, target: '_blank'}}
        ]);
        
        let evalReqId = component.get('v.recordId');
        if(typeof evalReqId == 'undefined'){
            var pageRef = component.get("v.pageReference");      
            var state = pageRef.state; // state holds any query params	               
            var base64Context = state.inContextOfRef;	      	      
            if (base64Context.startsWith("1\.")) {	        
                base64Context = base64Context.substring(2);	     	   
            }	    
            var addressableContext = JSON.parse(window.atob(base64Context));		 
            evalReqId = addressableContext.attributes.recordId;
            component.set('v.isVFPage',true);
        }
        component.set('v.evalRequestId',evalReqId);
        component.set("v.isOpen", true);
        helper.showSpinner(component);
        var action = component.get("c.getOffboardedProductsOfEvalRequest");
        action.setParams({
            "evalRequestId": evalReqId
        })
        action.setCallback(this, function(response){
            helper.hideSpinner(component);
            var state = response.getState();
            if (state === "SUCCESS") {
                var products = response.getReturnValue();
                component.set("v.offboardedProducts", JSON.parse(products));
            }
        });
        $A.enqueueAction(action);
    },

    handleSaveEvalReqExtension : function(component, event, helper) {
        var selectedProducts = component.get("v.selectedProducts");
        if(selectedProducts && selectedProducts.length > 0){
            helper.showSpinner(component);
            var action = component.get("c.createTrialSubscForOffBoarded");
            action.setParams({
                "selectedProducts": JSON.stringify(selectedProducts)
            });
            action.setCallback(this, function(response){
                helper.hideSpinner(component);
                var state = response.getState();
                if (state === "SUCCESS") {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "type": 'success',
                        "message": "Trial subscriptions created successfully."
                    });
                    toastEvent.fire(); 
                    var respString = JSON.parse(response.getReturnValue());
                    component.set("v.responseData", respString);
                    var evalReqId = '';
                    if(respString && respString.length > 0){
                        evalReqId = respString[0].evalRequestId;
                    }
                    var navEvt = $A.get("e.force:navigateToURL");
                    navEvt.setParams({
                        "url": "/"+evalReqId,
                        "isredirect": true
                    });
                    navEvt.fire();
                }else{
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "type": 'error',
                        "message": "Unable to create trial subscriptions."
                    });
                    toastEvent.fire(); 
				}
            });
            $A.enqueueAction(action);
        }else{
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error!",
                "type": 'error',
                "message": "Please select atleast one product."
            });
            toastEvent.fire(); 
		}
    },
    closeModal: function(component, event, helper) {        
        var isVFPage  = component.get('v.isVFPage');
        var evalReqId = component.get("v.evalRequestId");
        if(isVFPage){
            var navEvt = $A.get("e.force:navigateToSObject");
            navEvt.setParams({
                    "isredirect": true,
                    "recordId": evalReqId
            });
            navEvt.fire();
        }else{
            $A.get("e.force:closeQuickAction").fire();
        } 
    },
    openModal: function(component, event, helper) { 
        component.set("v.isOpen", true);
    },
    updateSelectedText: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        component.set("v.selectedProducts", selectedRows);
    }
})
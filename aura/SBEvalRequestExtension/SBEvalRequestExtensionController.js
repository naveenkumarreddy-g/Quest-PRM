({
    doInit :  function(component, event, helper) {
        debugger;
        let evalReqExt = component.get("v.evalReqExt");
            var evalReq = {
                'sobjectType':'Eval_Extn_Request__c',
                'Extn_Reason__c': '',
                'Extn_Term__c': ''
            }
        component.set("v.evalReqExt",evalReq);
       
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

        helper.getEvalProducts(component, event, helper);

        component.set('v.productColumns', [  
            {label: 'Product Code', fieldName: 'sku', type: "text"},
            {label: 'Quantity', fieldName: 'quantity', type: "number", editable: true}
        ]);
    },

    handleSaveEvalReqExtension : function(component, event, helper) {
        helper.handleSaveEvalReqExtension(component, event, helper);
    },
    closeModal: function(component, event, helper) {
        debugger;
        //component.set("v.isOpen", false);
        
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
        //$A.get("e.force:closeQuickAction").fire() 
    },
    handleSaveLicenceQunatityUpdate: function(component, event, helper) { 
        var draftValues = event.getParam('draftValues');
        var productData = component.get('v.productsData');
        var calculatedProductList = [];
        let isQunatityDecreased = false;
        for(let i=0;i<draftValues.length;i++){
            for(let j=0;j<productData.length;j++){
                if(draftValues[i].sku == productData[j].sku){

                    let newQuantitly = draftValues[i].quantity - productData[j].quantity;
                    if(newQuantitly < 1){
                        isQunatityDecreased = true;
                        break;
                    }
                    calculatedProductList.push(
                        {
                            sku : draftValues[i].sku,
                            quantity : newQuantitly
                        }
                    );
                }
            }
        }
        if(isQunatityDecreased){
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error!",
                "type": 'error',
                "message": 'Quantity cannot be decreased'
            });
            toastEvent.fire();
            return;
        }
        component.set('v.selectedProductsData', calculatedProductList);
        helper.handleSaveEvalReqExtension(component, event, helper);
        debugger;
    },
    handleTabSelect : function(component, event, helper) { 
        var tabId = component.get('v.tabId');
        switch (tabId) {
            case 'Term' :
                component.set('v.showSaveButton', true);
                break;
            case 'Quantitiy' :
                component.set('v.showSaveButton', false);
                break;
        }
    },
    evalTermChange: function(component, event, helper) { 
        debugger;
        var isCustomSelected = event.getParam("value") == 'Custom' ? true : false;
        if(isCustomSelected){
            component.set('v.isCustomTerm', true);
        }else{
            component.set('v.isCustomTerm', false);
        }
    }
})
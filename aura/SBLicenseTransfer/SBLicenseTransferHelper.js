({
    getAssetColumn : function(component, event, helper) {

        component.set('v.assetColumns', [
            
            /*{label: 'Account', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'name'
                    },
                    target: '_self'
                },
            },
            */
            {label: 'Account', fieldName: 'accountName', type: "text"},
            {label: 'Asset Number', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetNumber'
                    },
                    target: '_blank'
                },
            },
            {label: 'Product code', fieldName: 'productCode', type: "text"},
            {label: 'Product Description', fieldName: 'productDesc', type: "text"},
            {label: 'Status', fieldName: 'status', type: "text"},
            {label: 'Maintenance End Date', fieldName: 'mainEndDateObj', type: "text"},
            {label: 'Quantity', fieldName: 'quatity', type: "text"}
        ]);

        component.set('v.subscriptionColumns', [
            
            /*{label: 'Account', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'name'
                    },
                    target: '_self'
                },
            },
            */
            {label: 'Account', fieldName: 'accountName', type: "text"},
            {label: 'Subscription Name', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetNumber'
                    },
                    target: '_blank'
                },
            },
            {label: 'Product code', fieldName: 'productCode', type: "text"},
            {label: 'Product Description', fieldName: 'productDesc', type: "text"},
            {label: 'Start Date', fieldName: 'startDate', type: "text"},
            {label: 'End Date', fieldName: 'endDate', type: "text"},
            {label: 'Quantity', fieldName: 'quatity', type: "text"}
        ]);

        component.set('v.contractColumns', [
            
            /*{label: 'Account', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'name'
                    },
                    target: '_self'
                },
            },
            */
            {label: 'Account', fieldName: 'accountName', type: "text"},
            {label: 'Contract Number', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetNumber'
                    },
                    target: '_blank'
                },
            },
            {label: 'Start Date', fieldName: 'startDate', type: "text"},
            {label: 'End Date', fieldName: 'endDate', type: "text"},
            {label: 'Created Date', fieldName: 'createdDate', type: "text"},
            
        ]);

        component.set('v.entitilmentsColumns', [
            
            /*{label: 'Account', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'name'
                    },
                    target: '_self'
                },
            },
            */
            {label: 'Account', fieldName: 'accountName', type: "text"},
            {label: 'Entitlement Name', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetNumber'
                    },
                    target: '_blank'
                },
            },
            {label: 'Product code', fieldName: 'productCode', type: "text"},
            {label: 'Product Description', fieldName: 'productDesc', type: "text"},
            {label: 'Start Date', fieldName: 'startDate', type: "text"},
            {label: 'End Date', fieldName: 'endDate', type: "text"},
            {label: 'Quantity', fieldName: 'quatity', type: "text"}
        ]);
    },

    hasComponentAccess:function(component, event, helper) {
        var action = component.get("c.hasComponentAccess");
       
        var reqWrp = {};
        reqWrp['componentName'] = 'ASSET_TRANSFER';
       
        action.setParams({'reqDataStr' : JSON.stringify(reqWrp)});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                if(resultData != ''){
                    resultData = JSON.parse(resultData);

                    if(resultData.status){
                        if(resultData.hasAccess){
                            component.set('v.hasComponentAccess',true);
                        }else{
                            component.set('v.hasComponentAccess',false); 
                            component.set('v.noComponentAccessMsg',true); 
                        }
                    }else{}
                }
            }else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                    if (errors[0] && errors[0].message) {}
                }else {}
            } 
            this.hideSpinner(component, event, helper);  
            //component.set("v.assetsLoading", false); 
        });
        $A.enqueueAction(action);
    },
    
    getAssetRecords : function(component, event, helper) {
        debugger;
        
        var action = component.get("c.getAssetList");
        var startDateVal = component.find('start-date').get('v.value');
        var endDateVal = component.find('end-date').get('v.value');
        var accountHierarchy = component.find('account-hierarchy').get("v.checked");
        var sourceAccObj = component.get('v.sourceAssetObj');
        var searchAssetNameText = component.get('v.searchAssetNameText');
        var searchSubscriptionNoText = component.get('v.searchSubscriptionNoText');
        var searchProductCodeText = component.get('v.searchProductCodeText');
        var productFamilyObj = component.get('v.productFamilyObj');
        var searchProductGroupText = component.get('v.searchProductGroupText');
        
        var selectedTab = component.get('v.selectedTab');
        
        if(typeof startDateVal == "undefined"){
            startDateVal = '';
        }
        if(typeof endDateVal == "undefined"){
            endDateVal = '';
        }
        if(typeof accountHierarchy == "undefined"){
            accountHierarchy = false;
        }

        // VALIDATION
        if(!sourceAccObj.AccountId.length && 
            ( 
                (typeof searchAssetNameText == "undefined" || searchAssetNameText == '') &&
                (typeof searchSubscriptionNoText == "undefined" || searchSubscriptionNoText == '') &&
                (typeof searchProductCodeText == "undefined" || searchProductCodeText == '') &&
                (typeof searchProductGroupText == "undefined" || searchProductGroupText == '') &&
                !productFamilyObj.Family.length
            )
        ){
            component.set("v.assetsData", []);
            component.set("v.subscriptionData", []);
            component.set("v.contractData", []);
            component.set("v.entitlementData", []);
            component.set('v.hasData',false);
            return;
        }

        this.showSpinner(component, event, helper);
        var reqWrp = {};
        reqWrp['startDate'] = startDateVal;
        reqWrp['endDate'] = endDateVal;
        reqWrp['isIncludeAccHierarchy'] = accountHierarchy;
        if(sourceAccObj.AccountId.length){
            reqWrp['accountId'] = sourceAccObj.AccountId[0].length > 10 ? sourceAccObj.AccountId[0] : sourceAccObj.AccountId;
        }else{
            reqWrp['accountId'] = '';
        }
        reqWrp['selectedTab'] = selectedTab;
        reqWrp['searchAssetNameText'] = searchAssetNameText;
        reqWrp['searchSubscriptionNoText'] = searchSubscriptionNoText;
        reqWrp['searchProductCodeText'] = searchProductCodeText;
        reqWrp['searchProductGroupText'] = searchProductGroupText;
        if(productFamilyObj.Family.length){
            reqWrp['productFamily'] = productFamilyObj.Family;
        }else{
            reqWrp['productFamily'] = '';
        }
        reqWrp['operation'] = 'Licence Transer';

        action.setParams({'reqDataStr' : JSON.stringify(reqWrp)});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                if(resultData != ''){
                    resultData = JSON.parse(resultData);

                    if(resultData.status && typeof resultData.assetList != "undefined" && resultData.assetList.length){
                        component.set('v.hasData',true);

                        if(selectedTab == 'Asset'){
                            component.set("v.assetsData", []);
                            component.set("v.assetsData", resultData.assetList);
                        }
                        else if(selectedTab == 'Subscription'){
                            component.set("v.subscriptionData", resultData.assetList);
                        }else if(selectedTab == 'Contract'){
                            component.set("v.contractData", resultData.assetList);
                        }else if(selectedTab == 'Entitlement'){
                            component.set("v.entitlementData", resultData.assetList);
                        }
                        
                    }else{
                        component.set('v.hasData',false);

                        if(selectedTab == 'Asset'){
                            component.set("v.assetsData", []);
                        }
                        else if(selectedTab == 'Subscription'){
                            component.set("v.subscriptionData", []);
                        }else if(selectedTab == 'Contract'){
                            component.set("v.contractData", []);
                        }else if(selectedTab == 'Entitlement'){
                            component.set("v.entitlementData", []);
                        }
                    }
                }
            }else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "type": 'error',
                            "message": errors[0].message
                        });
                        toastEvent.fire(); 
                    }
                }else {
                }
            } 
            this.hideSpinner(component, event, helper);  
            //component.set("v.assetsLoading", false); 
        });
        $A.enqueueAction(action);
    },

    transferAssetList : function(component, event, helper, assestIds) {
        debugger;
        
        var action = component.get("c.tranferAssetList");
    
        var sourceAccObj = component.get('v.sourceAssetObj');
        var destinationAccObj = component.get('v.targetAssetObj');
        var selectedTab = component.get('v.selectedTab');

        // Validation
        /*
        if(!sourceAccObj.AccountId.length){
            var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error!",
                    "type": 'error',
                    "message": "Please select source account."
                });
                toastEvent.fire(); 
            return;
        }
        */
        if(!destinationAccObj.AccountId.length){
            var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error!",
                    "type": 'error',
                    "message": "Please select destination account."
                });
                toastEvent.fire(); 
            return;
        }
        if(!assestIds.length){
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error!",
                "type": 'error',
                "message": "Please select atleast one Asset."
            });
            toastEvent.fire(); 
            return;
        }

        this.showSpinner(component, event, helper);
        var reqWrp = {};
        if(sourceAccObj.AccountId.length){
            reqWrp['sourceAccId'] = sourceAccObj.AccountId[0].length > 10 ? sourceAccObj.AccountId[0] : sourceAccObj.AccountId;
        }else{
            reqWrp['sourceAccId'] = '';
        }
        //reqWrp['sourceAccId'] = sourceAccObj.AccountId[0].length > 10 ? sourceAccObj.AccountId[0] : sourceAccObj.AccountId;;
        reqWrp['destinationAccId'] = destinationAccObj.AccountId[0].length > 10 ? destinationAccObj.AccountId[0] : destinationAccObj.AccountId;;
        reqWrp['assestIdsStr'] = assestIds.join(',');
        reqWrp['selectedTab'] = selectedTab;

        action.setParams({'reqDataStr' : JSON.stringify(reqWrp)});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                if(resultData != ''){
                    resultData = JSON.parse(resultData);
                    var hasRenewalQuote = resultData.hasRenewalQuote;
                    if(resultData.status){
                        
                        var msg = 'Asset(s) have been transfered successfully.';
                        if(selectedTab == 'Subscription'){
                            msg = 'Subscription(s) have been transfered successfully.';  
                        }else if(selectedTab == 'Contract'){
                            msg = 'Contract(s) have been transfered successfully.';  
                        }else if(selectedTab == 'Entitlement'){
                            msg = 'Entitlement(s) have been transfered successfully.';  
                        }

                        if(resultData.isAsyncProcess){
                            msg = 'Licence transfer process is initiated for selected assets.';
                            if(selectedTab == 'Subscription'){
                                msg = 'Licence transfer process is initiated for selected subscriptions.';  
                            }else if(selectedTab == 'Contract'){
                                msg = 'Licence transfer process is initiated for selected contracts.';  
                            }else if(selectedTab == 'Entitlement'){
                                msg = 'Licence transfer process is initiated for selected entitlements.';  
                            }
                            msg += ' You will be notified via email.';
                        }

                        if(hasRenewalQuote){
                            msg += ' It has a renewal quote, please transfer it manually. ';
                        }

                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Success!",
                            "type": 'success',
                            "message": msg
                        });
                        toastEvent.fire(); 
                        this.getAssetRecords(component, event, helper);
                    }else{
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "type": 'error',
                            "message": resultData.error
                        });
                        toastEvent.fire(); 
                        
                    }
                }
            }else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "type": 'error',
                            "message": errors[0].message
                        });
                        toastEvent.fire(); 
                    }
                }else {
                }
            }  
            this.hideSpinner(component, event, helper);  
        });
        $A.enqueueAction(action);
    },
    showSpinner : function(component) {
        component.set("v.IsSpinner", true);
    },
    hideSpinner : function(component) {
        component.set("v.IsSpinner", false);
    }
})
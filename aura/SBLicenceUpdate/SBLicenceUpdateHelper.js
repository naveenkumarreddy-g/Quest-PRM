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
            {label: 'Entitilement Name', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetNumber'
                    },
                    target: '_blank'
                },
            },
            {label: 'Asset Number', fieldName: 'assetRecordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetName'
                    },
                    target: '_blank'
                },
            },
            {label: 'Subscription', fieldName: 'subscriptionRecordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'subscriptionNumber'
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

        component.set('v.entitilmentsColumnsForUpdate', [
            
            /*{label: 'Account', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'name'
                    },
                    target: '_self'
                },
            },
            */
            {label: 'Entitilement Name', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetNumber'
                    },
                    target: '_blank'
                },
            },
            {label: 'Start Date', fieldName: 'startDateObj', type: "date-local", editable: true},
            {label: 'End Date', fieldName: 'endDateObj', type: "date-local", editable: true},
            {label: 'Account Name', fieldName: 'accountName', type: "text"},
            {label: 'TIMS License Number', fieldName: 'timsLicenceNo', type: "text", editable: true},
            {label: 'Quantitiy', fieldName: 'quantitiyNo', type: "number", editable: true},
            {label: 'Oracle Order #', fieldName: 'oracleOrderNo', type: "text", editable: true},
            {label: 'Siebel Order Number', fieldName: 'siebelOrderNumber', type: "text", editable: true},
            {label: 'Siebel  Row Id', fieldName: 'siebelRowId', type: "text", editable: true},
        ]);

        component.set('v.assetColumnsForUpdate', [
            
            /*{label: 'Account', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'name'
                    },
                    target: '_self'
                },
            },
            */
            {label: 'Asset Name', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetNumber'
                    },
                    target: '_blank'
                },
            },
            {label: 'Account Name', fieldName: 'accountName', type: "text"},
            {label: 'Quantitiy', fieldName: 'quantitiyNo', type: "number", editable: true},
            {label: 'Maintenance End Date', fieldName: 'maintainceEndDate', type: "date-local", editable: true},
            {label: 'Status', fieldName: 'status', type: "text", editable: true},
            {label: 'Oracle Order #', fieldName: 'oracleOrderNo', type: "text", editable: true},
            {label: 'Siebel Order Number', fieldName: 'siebelOrderNumber', type: "text", editable: true},
            {label: 'Siebel  Row Id', fieldName: 'siebelRowId', type: "text", editable: true},
        ]);

        component.set('v.subscriptionColumnsForUpdate', [
            
            /*{label: 'Account', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'name'
                    },
                    target: '_self'
                },
            },
            */
            {label: 'Subscription Name', fieldName: 'recordUrl', type: 'url', 
                typeAttributes: { 
                    label: {
                        fieldName: 'assetNumber'
                    },
                    target: '_blank'
                },
            },
            {label: 'Start Date', fieldName: 'startDateObj', type: "date-local", editable: true},
            {label: 'End Date', fieldName: 'endDateObj', type: "date-local", editable: true},
            {label: 'Account Name', fieldName: 'accountName', type: "text"},
            {label: 'Quantitiy', fieldName: 'quantitiyNo', type: "number", editable: true}
        ]);

    },
    hasComponentAccess:function(component, event, helper) {
        var action = component.get("c.hasComponentAccess");
       
        var reqWrp = {};
        reqWrp['componentName'] = 'ASSET_UPDATE';
       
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
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "type": 'error',
                            "message": errors[0].message
                        });
                        toastEvent.fire(); 
                    }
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
       /*
        if(!sourceAccObj.AccountId.length){
            component.set("v.assetsData", []);
            component.set("v.subscriptionData", []);
            component.set("v.contractData", []);
            component.set("v.entitlementData", []);
            component.set('v.hasData',false);
            return;
        }
        */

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
        reqWrp['operation'] = 'Licence Update';

        action.setParams({'reqDataStr' : JSON.stringify(reqWrp)});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                if(resultData != ''){
                    resultData = JSON.parse(resultData);
                    component.set("v.assetsData", []);
                    component.set("v.subscriptionData", []);
                    component.set("v.entitlementData", []);
                    if(resultData.status && typeof resultData.assetList != "undefined" && resultData.assetList.length){
                        component.set('v.hasData',true);

                        if(selectedTab == 'Asset'){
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
        });
        $A.enqueueAction(action);
    },

    updateLicence : function(component, event, helper, entitlementRecords) {
        debugger;
        var action = component.get("c.updateLicence");
        var sourceAccObj = component.get('v.sourceAssetObj');
        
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

        this.showSpinner(component, event, helper);
        var reqWrp = {};
        //reqWrp['sourceAccId'] = sourceAccObj.AccountId[0].length > 10 ? sourceAccObj.AccountId[0] : sourceAccObj.AccountId;;
        
        /*
        let entitltlementRecordsArr = [];
        for(let i=0; i< entitlementRecords.length;i++){
            let entitleRec = entitlementRecords[i];
            entitleRec.
            entitltlementRecordsArr.push
        }
        
        T
        */
        
        reqWrp['entitlementRecordsStr'] = JSON.stringify(entitlementRecords);

        action.setParams({'reqDataStr' : JSON.stringify(reqWrp)});
        action.setCallback(this, function(response) {
            var state = response.getState();
            var batchSize =  component.get('v.batchSize')
            var recordProcessed=  component.get('v.recordsProcessed');
            component.set('v.recordsProcessed', recordProcessed + batchSize);
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                if(resultData != ''){
                    resultData = JSON.parse(resultData);
                    //$A.get('e.force:refreshView').fire();
                    if(resultData.status){
                        
                        /*
                        var entitlementRecords = helper.getRecordsForUpdate(component, event, helper);
                        if(entitlementRecords != null && entitlementRecords.length != 0){
                            this.updateLicence(component, event, helper, entitlementRecords);
                            return;
                        }
                        */
                        var recordProcessed = component.get('v.recordsProcessed');
                        var recordList = component.get('v.updatableRecordList');
                        if(recordProcessed >=  recordList.length){
                            component.set('v.recordsUpdated', 0);
                            this.hideModal(component, event, helper);
                            component.set('v.resetDatatable', false);
                            var msg = 'Licence(s) have been Updated successfully.';
                            var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                "title": "Success!",
                                "type": 'success',
                                "message": msg
                            });
                            toastEvent.fire(); 
                            this.getAssetRecords(component, event, helper);
                            component.set('v.resetDatatable', true);
                        }
                    }else{

                        var recordIds = [];
                        for(let i=0;i<entitlementRecords.length;i++){
                            recordIds.push(entitlementRecords[i].id);
                        }

                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "mode": "sticky",
                            "title": "Error!",
                            "type": 'error',
                            "message":resultData.error + ' \n Licence Ids : '+recordIds.join(',')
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
                            "mode": "sticky",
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
    },
    hideModal : function (component, event, helper) {
        component.set('v.resetDatatable', false);
        var selectedTab = component.get('v.selectedTab');
        if(selectedTab == 'Asset'){
            component.set('v.isAssetOpen', false);
        }else if(selectedTab == 'Subscription'){
            component.set('v.isSubscriptionOpen', false);
        }else if(selectedTab == 'Entitlement'){
            component.set('v.isEntitlementOpen', false);
        }  
        component.set('v.resetDatatable', true);
    },
    showModal : function (component, event, helper) {
        var selectedTab = component.get('v.selectedTab');
        if(selectedTab == 'Asset'){
            component.set('v.isAssetOpen', true);
        }else if(selectedTab == 'Subscription'){
            component.set('v.isSubscriptionOpen', true);
        }else if(selectedTab == 'Entitlement'){
            component.set('v.isEntitlementOpen', true);
        }  
    },
    getRecordsForUpdate: function (component, event, helper) {
        var maxUpdateNo =  component.get('v.batchSize');
        var recordList = component.get('v.updatableRecordList');
        var recordUpdated = component.get('v.recordsUpdated');
        var currentRecordList = [];
        if( recordList.length == recordUpdated){
            return null;
        }else{
            if( (recordList.length - recordUpdated) < maxUpdateNo){
                currentRecordList = recordList.slice(recordUpdated, recordUpdated + (recordList.length - recordUpdated));
                component.set('v.recordsUpdated', recordUpdated + (recordList.length - recordUpdated));
            }else{
                currentRecordList = recordList.slice(recordUpdated, recordUpdated + maxUpdateNo);
                component.set('v.recordsUpdated', recordUpdated + maxUpdateNo)
            }
        }
        return currentRecordList;
    }
})
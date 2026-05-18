({
    doInit: function(component, event, helper) {
        debugger;
        helper.getAssetColumn(component, event, helper);
        helper.hasComponentAccess(component, event, helper);
        //helper.getAssetRecords(component, event, helper);
    },
    updateSelectedRow: function(component, event, helper) {
       debugger;
       var selectedRows = event.getParam('selectedRows');
       component.set('v.selectedAssets', selectedRows);
    },
    handleStartDate : function(component, event, helper) {
        //debugger;
        //var startDateVal = component.find('start-date').get('v.value');
         //cmp.set('v.selectedRowsCount', selectedRows.length);
        helper.getAssetRecords(component, event, helper);
    },
    handleEndDate : function(component, event, helper) {
        //debugger;
        //var startDateVal = component.find('start-date').get('v.value');
         //cmp.set('v.selectedRowsCount', selectedRows.length);
        helper.getAssetRecords(component, event, helper);
    },
    handleUpdateLicence :  function(component, event, helper) {
        debugger;
        var selectedAssets = component.get('v.selectedAssets');
        if(selectedAssets != null){
            helper.showModal(component, event, helper);
            var selectedTab = component.get('v.selectedTab');
            if(selectedTab == 'Asset'){
                component.set('v.assetDataForUpdate', selectedAssets);
            }else if(selectedTab == 'Subscription'){
                component.set('v.subscriptionDataForUpdate', selectedAssets);
            }else if(selectedTab == 'Entitlement'){
                component.set('v.entitlementDataForUpdate', selectedAssets);
            }  
        }
        //helper.updateLicence(component, event, helper, assetIds);
    },
    handleAllAssets :  function(component, event, helper) {
        debugger;
        var assetIds = [];
        var selectedAssets = component.get('v.assetsData');
        if(selectedAssets != null){
            for(var i= 0; i < selectedAssets.length; i++){
                assetIds.push(selectedAssets[i].id);
            }
        }
        helper.updateAssetList(component, event, helper, assetIds);

    },
    handleSourceAccount :  function(component, event, helper) {
        debugger;
        helper.getAssetRecords(component, event, helper);
    },
    handleDestinationAccount :  function(component, event, helper) {
        debugger;
    },
    handleAccountHierarchy : function(component, event, helper) {
        debugger;
        helper.getAssetRecords(component, event, helper);
    },

    // Tabs Code
    handleAssetTab : function(component, event, helper) {
        debugger;
        component.set('v.selectedTab', 'Asset');
        helper.getAssetRecords(component, event, helper);
    },
    handleSubscriptionTab : function(component, event, helper) {
        debugger;
        component.set('v.selectedTab', 'Subscription');
        helper.getAssetRecords(component, event, helper);
    },
    handleContractTab : function(component, event, helper) {
        debugger;
        component.set('v.selectedTab', 'Contract');
        helper.getAssetRecords(component, event, helper);
    },
    handleEntitlementTab : function(component, event, helper) {
        debugger;
        component.set('v.selectedTab', 'Entitlement');
        helper.getAssetRecords(component, event, helper);
    },
    handleUpdateLicenceModalAction : function(component, event, helper) {
    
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
    handleSaveLicenceUpdate : function (component, event, helper) {
        debugger;
        var draftValues = event.getParam('draftValues');
        component.set('v.recordsUpdated', 0);
        component.set('v.updatableRecordList', draftValues);
        component.set('v.recordsProcessed', 0);
        var batchSize =  component.get('v.batchSize');
        var modules = Math.ceil(draftValues.length/batchSize);
        for(let i=0;i<modules;i++){
            var entitlementRecords = helper.getRecordsForUpdate(component, event, helper);
            helper.updateLicence(component, event, helper, entitlementRecords);
        }
    },
    
    handleSearchAssetNameTextKeyUp: function (component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        if (isEnterKey) {
            helper.getAssetRecords(component, event, helper);
        }
    },
    handleSearchSubscriptionNoTextKeyUp: function (component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        if (isEnterKey) {
            helper.getAssetRecords(component, event, helper);
        }
    },
    handleSearchProductCodeTextKeyUp: function (component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        if (isEnterKey) {
            helper.getAssetRecords(component, event, helper);
        }
    },
    handleProductFamily: function (component, event, helper) {
        helper.getAssetRecords(component, event, helper);
    },
    handleSearchProductGroupTextKeyUp: function (component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        if (isEnterKey) {
            helper.getAssetRecords(component, event, helper);
        }
    },
    handleApplyFilter: function (component, event, helper) {
        helper.getAssetRecords(component, event, helper);
    }

})
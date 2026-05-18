({
    doInit: function(component, event, helper) {
        debugger;
        helper.getAssetColumn(component, event, helper);
        helper.hasComponentAccess(component, event, helper);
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
    handleSelectedAssets :  function(component, event, helper) {
        debugger;
        var assetIds = [];
        var selectedAssets = component.get('v.selectedAssets');
        if(selectedAssets != null){
            for(var i= 0; i < selectedAssets.length; i++){
                assetIds.push(selectedAssets[i].id);
            }
        }
        helper.transferAssetList(component, event, helper, assetIds);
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
        helper.transferAssetList(component, event, helper, assetIds);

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
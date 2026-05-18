({
	doInit : function(component, event, helper) {
        var productId = component.get("v.productId");
        var quoteId = component.get("v.quoteId");
        var quoteLineId = component.get("v.quoteLineId");
        
        helper.getAllProductFamilies(component, event, helper);
        helper.prefillDefaultValues(component, event, helper);
        
        component.set('v.columns', [
            {label: 'Account', fieldName: 'accountName', type: 'text'},
            {label: 'Asset Number', fieldName: 'assetNumber', type: 'text'},
            {label: 'Product Code', fieldName: 'productCode', type: 'text'},
            {label: 'Created Date', fieldName: 'createdDate', type: 'date'},
            {label: 'Quantity', fieldName: 'quantity', type: 'text'}
        ]);
        
    },
    onSearchTextChange: function (component, event, helper) {
        var queryTerm = cmp.find('searchText').get('v.value');
        component.set("v.searchText", queryTerm);
    },
    handleSearchTextKeyUp: function (component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        if (isEnterKey) {
            component.set("v.lastChildAccsQueried", "");
            helper.getAssetsList(component, event, helper);
        }
    },
    onAccountSelectionChange: function (component, event, helper) {
        component.set("v.lastChildAccsQueried", "");
        helper.getAssetsList(component, event, helper);
    },
    handleProductFamilyChange: function (component, event, helper) {
        component.set("v.lastChildAccsQueried", "");
        helper.getAssetsList(component, event, helper);
    },
    cancelButtonClicked : function(component, event, helper) {
        helper.goBack(component, event, helper);
    },
    searchButtonClicked : function(component, event, helper) {
        component.set("v.lastChildAccsQueried", "");
        helper.getAssetsList(component, event, helper);
    },
    loadMoreAssetsData : function(component, event, helper) {
        helper.getMoreAssetsList(component, event, helper);
    },
    onIncludeChanged : function(component, event, helper) {
        var includeFromAccHeirarchy = component.find("includeFromAccountHierarchy").get("v.checked");
        component.set("v.includeFromAccountHierarchy", includeFromAccHeirarchy);
        component.set("v.lastChildAccsQueried", "");
        helper.getAssetsList(component, event, helper);
    },
    onConfirmClicked : function(component, event, helper) {
        helper.subsumeSelectedAssets(component, event, helper);
    },
    updateSelectedText: function (cmp, event) {
        var selectedRows = event.getParam('selectedRows');
        cmp.set('v.selectedList', selectedRows);
        cmp.set('v.selectedRowsCount', selectedRows.length);
    }
})
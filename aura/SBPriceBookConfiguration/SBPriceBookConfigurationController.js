({
	doInit : function(component, event, helper) {
		helper.getInitData(component, event);
        //helper.getAllProductFamilies(component, event);
        //helper.getAllProductGroups(component, event);
        
        var todayDate = helper.getTodayDate();
 
        component.set("v.syncDataExistingPBESEffectiveStartDate", todayDate);
        component.set("v.syncDataEffectiveStartDate", todayDate);
        component.set('v.productColumns', [
            {label: 'Name', fieldName: 'Name', type: 'text'},
            {label: 'SKU', fieldName: 'ProductCode', type: 'text'},
            {label: 'Product Family', fieldName: 'Product_Family__c', type: 'text'},
            {label: 'Product Group', fieldName: 'Product_Group__c', type: 'text'}
        ]);
        component.set('v.pricebookColumns', [
            {label: 'Name', fieldName: 'Name', type: 'text'},
            {label: 'Currency', fieldName: 'Currency__c', type: 'text'},
            {label: 'Is Default?', fieldName: 'Default__c', type: 'boolean'}
        ]);
        component.set('v.existingPBESColumns', [
            {label: 'Pricebook Name', fieldName: 'PricebookName', type: 'text'},
            {label: 'Product', fieldName: 'ProductCode', type: 'text'},
            {label: 'Price', fieldName: 'Price', type: 'text'}
        ]);
	},
    handleUpdateItems: function(component, event, helper){
        component.set('v.isSpin', true);
        if(event.getParam('action') == 'save'){
            helper.savePriceBookData(component, event);
        } else if(event.getParam('action') == 'remove'){
            helper.removePriceBookData(component, event);
        } else if(event.getParam('action') == 'populate'){
            helper.getAutoCompleteData(component, event);
        }
    },
    handleSynPriceBook: function(component, event, helper){
        helper.handleSyncPriceBook(component, event, helper);
    },
    handleSyncPriceBookModal : function(component, event, helper){
        component.set("v.selectedPBMappingId", event.target.getAttribute("data-pb-id"));
        helper.continueToSyncPricebook(component, event, helper);
    },
    continueToExistingEntriesJobCreation: function(component, event, helper){
        component.set("v.selectedPBMappingId", event.target.getAttribute("data-pb-id"));
        component.set('v.isSyncExistingPBESModalOpen', true);
        helper.checkIfExistingStagingEntriesExists(component, event, helper);
    },
    closeModal: function(component, event, helper) {
        component.set("v.selectedPricebooks", []);
        component.set("v.selectedProducts", []);
        component.set("v.allSelectedPricebooks", []);
        component.set("v.allSelectedProducts", []);
        component.set('v.isSyncPriceBookModalOpen', false);
    },
    closeExistingPBESModal: function(component, event, helper) {
        component.set("v.isSyncExistingPBESModalOpen", false);
        component.set("v.existingPBESEntriesModalLoading", false);
        component.set("v.existingPBESEntries", []);
        component.set("v.selectedExistingPBESEntries", []);
    },
    closePriceBookQuestionModal: function(component, event, helper){
        component.set('v.isSyncPriceBookQuestionModalOpen', false);
        component.set("v.questionModalLoading", false);
    },
    onRefreshTypeChange: function(component, event, helper) {
        var syncDataRefreshType = component.find("syncDataRefreshType").get("v.checked");
        component.set("v.syncDataRefreshType", syncDataRefreshType ? "INCREMENTAL" : "FULL");
        helper.clearProducts(component, event);
        helper.clearPriceBooks(component, event);
        if(syncDataRefreshType){
            helper.loadMorePreSelectedProducts(component, event);
            helper.loadMoreProducts(component, event);
            helper.loadMorePricebooks(component, event);
        }
    },
    onEffectiveStartDateChange: function (component, event, helper) {
        helper.loadMorePreSelectedProducts(component, event);
    },
    handleProductFamilyChange: function (component, event, helper) {
        component.set("v.productGroup", "");
        helper.getAllProductGroups(component, event);
        helper.clearProducts(component, event);
        helper.loadMoreProducts(component, event);
    },
    handleProductGroupChange: function (component, event, helper) {
       helper.clearProducts(component, event);
       helper.loadMoreProducts(component, event);
    },
    handleProdSearchTextKeyUp: function (component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        if (isEnterKey) {
            helper.clearProducts(component, event);
        	helper.loadMoreProducts(component, event);
        }
    },
    handlePriceBookSearchTextKeyUp: function (component, event, helper) {
        var isEnterKey = event.keyCode === 13;
        if (isEnterKey) {
        	helper.clearPriceBooks(component, event);
        	helper.loadMorePricebooks(component, event);
        }
    },
    loadMoreProducts: function (component, event, helper) {
        helper.loadMoreProducts(component, event);
    },
    loadMorePricebooks: function (component, event, helper) {
        helper.loadMorePricebooks(component, event);
    },
    updateSelectedProducts: function (component, event, helper) {
        var newRows = event.getParam('selectedRows');
        var allSelectedProducts = component.get("v.allSelectedProducts");
        var products = component.get("v.products");
        var productIds = component.get("v.productIds");
        if(allSelectedProducts &&  allSelectedProducts.length > 0){
			var i = allSelectedProducts.length;
            while (i--) {
                var prodId = allSelectedProducts[i].Id;
                if (prodId && productIds.indexOf(prodId) >= 0) { 
                    allSelectedProducts.splice(i, 1);
                } 
            }
        }
    	allSelectedProducts = newRows.concat(allSelectedProducts);
        var allSelectedProductIds = [];
        for(var i=0; i<allSelectedProducts.length; i++){
            allSelectedProductIds.push(allSelectedProducts[i].Id);
        }
    	component.set('v.allSelectedProducts', allSelectedProducts);
        component.set('v.selectedProducts', allSelectedProductIds);
    },
    updateAllSelectedProducts: function (component, event, helper) {
        var newRows = event.getParam('selectedRows');
        var allSelectedProductIds = [];
        for(var i=0; i<newRows.length; i++){
            allSelectedProductIds.push(newRows[i].Id);
        }
    	component.set('v.allSelectedProducts', newRows);
        component.set('v.selectedProducts', allSelectedProductIds);
    },
    updateSelectedPricebooks: function (component, event, helper) {
        var newRows = event.getParam('selectedRows');
        var newRowIds = [];
        for(var i=0; i<newRows.length; i++){
            newRowIds.push(newRows[i].Id);
        }
        component.set('v.allSelectedPricebooks', newRows);
        component.set('v.selectedPricebooks', newRowIds);
    },
    updateSelectedExistingPBEs: function (component, event, helper) {
        var newRows = event.getParam('selectedRows');
        var newRowIds = [];
        for(var i=0; i<newRows.length; i++){
            newRowIds.push(newRows[i].Id);
        }
        component.set('v.allSelectedExistingPBESEntries', newRows);
        component.set('v.selectedExistingPBESEntries', newRowIds);
    },
    onExistingPBEsEffectiveStartDateChange: function (component, event, helper) {
        helper.checkIfExistingStagingEntriesExists(component, event, helper);
    },
    handleExistingPBESSynPriceBook: function (component, event, helper) {
        helper.handleExistingPBESSynPriceBook(component, event, helper);
    }
})
({
    getTodayDate: function(){
      	var d = new Date(),
            month = '' + (d.getMonth() + 1),
            day = '' + d.getDate(),
            year = d.getFullYear();
    
        if (month.length < 2) 
            month = '0' + month;
        if (day.length < 2) 
            day = '0' + day;
        
        var todayDate = [year, month, day].join('-');  
        return todayDate;
    },
	getInitData : function(component, event) {
		let _this = this;
        _this.invokeAction(component, event, _this, 'getInitData', {})
	},
    getAllProductFamilies : function(component, event){
        var action = component.get("c.getProductFamilies");
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var productFamilies = response.getReturnValue();
                component.set("v.productFamilies", JSON.parse(productFamilies));
            }
        });
        $A.enqueueAction(action);
    },
    getAllProductGroups : function(component, event){
        var _this = this;
        var action = component.get("c.getProductGroups");
        action.setParams({
            "productFamily": component.get("v.productFamily")
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var productGroups = response.getReturnValue();
                component.set("v.productGroups", JSON.parse(productGroups));
            }
            _this.hideModalLoader(component, event);
        });
        $A.enqueueAction(action);
    },
    getAutoCompleteData: function(component, event) {
		let _this = this;
        let reqData = {
            'selectedItems': event.getParam('selectedItems'),
            'searchText': event.getParam('searchText'),
            'type': event.getParam('type')
        }
        _this.invokeAction(component, event, _this, 'getAutoCompleteData', {'requestData': JSON.stringify(reqData)});
	},
    removePriceBookData: function(component, event) {
		let _this = this;
        let reqData = {
            'selectedItems': event.getParam('selectedItems'),
            'parentId' : event.getParam('parentId'),
            'type': event.getParam('type')
        }
        _this.invokeAction(component, event, _this, 'removePriceBookMapping', {'requestData': JSON.stringify(reqData)});
	},
    savePriceBookData: function(component, event) {
		let _this = this;
        let reqData = {
            'selectedItems': event.getParam('selectedItems'),
            'parentId' : event.getParam('parentId'),
            'type': event.getParam('type')
        }
        _this.invokeAction(component, event, _this, 'savePriceBookMapping', {'requestData': JSON.stringify(reqData)});
	},
    invokeAction : function(component, event, helper, methodName, parameters){
        let action = component.get('c.' + methodName);
        action.setParams(parameters);
        action.setCallback(this, function(res){
            var state = res.getState(); // get the response state
            if(state == 'SUCCESS') {
                let response = res.getReturnValue(), priceBookList = component.get('v.priceBookList');
                if(response.isSuccess && response.type == 'init'){
                    priceBookList = response.entries;
                    for(let i = 0; i < priceBookList.length;i++){
                        priceBookList[i]['action'] = response.type;
                        let uniqueEntries = helper.removeDuplicates(priceBookList[i], priceBookList[i].sourcePopulateEntries);
                        priceBookList[i].sourcePopulateEntries = uniqueEntries;
                        priceBookList[i].targetPopulateEntries = uniqueEntries;
                        priceBookList[i]['sourceFilterEntries'] = uniqueEntries;
                        priceBookList[i]['targetFilterEntries'] = uniqueEntries;
                    }
                } else if(response.isSuccess && response.type == 'autocomplete'){
                    for(let i = 0; i < priceBookList.length;i++){
                        if(priceBookList[i].priceBookMappingId == event.getParam('parentId')){
                            priceBookList[i]['action'] = response.type;
                            let newEntries = helper.removeDuplicates(priceBookList[i], response.entries);
                            if(event.getParam('type') == 'source'){
                                priceBookList[i]['sourcePopulateEntries'] = newEntries;
                            } else if(event.getParam('type') == 'target'){
                                priceBookList[i]['targetPopulateEntries'] = newEntries;
                            }
                        }
                    }
                } else if(response.isSuccess && (response.type == 'save' || response.type == 'remove')){
                    for(let i = 0; i < priceBookList.length;i++){
                        if(priceBookList[i].priceBookMappingId == event.getParam('parentId')){
                            priceBookList[i]['action'] = response.type;
                            if(event.getParam('type') == 'source'){
                                priceBookList[i]['sourceEntries'] = response.entries;
                            } else if(event.getParam('type') == 'target'){
                                priceBookList[i]['targetEntries'] = response.entries;
                            }
                            let uniqueEntries = helper.removeDuplicates(priceBookList[i], response.lookupData);
                            priceBookList[i].sourcePopulateEntries = uniqueEntries;
                            priceBookList[i].targetPopulateEntries = uniqueEntries;
                            priceBookList[i]['sourceFilterEntries'] = uniqueEntries;
                        	priceBookList[i]['targetFilterEntries'] = uniqueEntries; 
                        }
                    }
                } else {
					debugger;
                    console.log('Error');
                }
                component.set('v.priceBookList', priceBookList);
                component.set('v.isSpin', false);
            }
        });
        $A.enqueueAction(action);
	},
    removeDuplicates: function(priceBookEntries, autoCompleteEntries){
        for(let i = (autoCompleteEntries.length - 1); i >=0 ; i--){
            for(let j = 0; j < priceBookEntries.sourceEntries.length; j++){
                if(autoCompleteEntries[i].value == priceBookEntries.sourceEntries[j].value){
                    autoCompleteEntries.splice(i, 1);
                    break;
                }
            }
            for(let k = 0; k < priceBookEntries.targetEntries.length; k++){
                if(autoCompleteEntries[i].value == priceBookEntries.targetEntries[k].value){
                    autoCompleteEntries.splice(i, 1);
                    break;
                }
            }
        }
        return autoCompleteEntries;
    },
    showModalLoader: function(component, event){
        component.set("v.modalLoading", true);
    },
    hideModalLoader: function(component, event){
        component.set("v.modalLoading", false);
    },
    loadMoreProducts: function(component, event){
        var prods = component.get("v.products");
        var loadMore = component.get("v.loadMoreProducts");
        var offset = 0;
        if(prods && prods.length > 0){
            offset = prods.length;
        }
        var _this = this;
        if(offset < 900 && loadMore){
        	component.set("v.productsLoading", true);
            var action = component.get("c.getProducts");
            action.setParams({
                "productFamily": component.get("v.productFamily"),
                "productGroup": component.get("v.productGroup"),
                "offset": offset,
                "searchText": component.get('v.productSearchText')
            });
            action.setCallback(this, function(response){
                var state = response.getState();
                if (state === "SUCCESS") {
                    var products = JSON.parse(response.getReturnValue());
                    if(products.length <= 0){
                        component.set("v.loadMoreProducts", false);
                    }
                    prods = prods.concat(products);
                    var prodIds = [];
                    for(var i=0; i<prods.length; i++){
                        prodIds.push(prods[i].Id);
                    }
                    component.set("v.products", prods);
                    component.set("v.productIds", prodIds);
                    _this.updateSelectedProductRows(component, event);
                }else{
        			component.set("v.loadMoreProducts", false);
                }
                component.set("v.productsLoading", false);
            });
            $A.enqueueAction(action);
        }
    },
    loadMorePreSelectedProducts: function(component, event){
        component.set("v.preSelectedProductsLoading", true);
        console.log('Loading More Selected Products');
        var action = component.get("c.getProductsFromPBEStaging");
        action.setParams({
            "effectiveStartDate": component.get("v.syncDataEffectiveStartDate"),
            "selectedPBMappingId": component.get("v.selectedPBMappingId"),
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            console.log(state);
            if (state === "SUCCESS") {
                var products = JSON.parse(response.getReturnValue());
                console.log(products);
                var prodIds = [];
                for(var i=0; i<products.length; i++){
                    prodIds.push(products[i].Id);
                }
                component.set("v.products", products);
                component.set("v.allSelectedProducts", products);
                component.set("v.productIds", prodIds);
                component.set('v.selectedProducts', prodIds);
            }
            component.set("v.preSelectedProductsLoading", false);
        });
        $A.enqueueAction(action);
    },
    updateSelectedProductRows: function(component, event){
        var newRowIds = [];
        var allSelectedProducts = component.get("v.allSelectedProducts");
        var products = component.get("v.products");
        var productIds = component.get("v.productIds");
        if(allSelectedProducts &&  allSelectedProducts.length > 0){
			var i = allSelectedProducts.length;
            while (i--) {
                var prodId = allSelectedProducts[i].Id;
                newRowIds.push(prodId);
            }
        }
        component.set('v.selectedProducts', newRowIds);
    },
    loadMorePricebooks: function(component, event){
        var pbs = component.get("v.pricebooks");
        var loadMore = component.get("v.loadMorePriceBooks");
        var offset = 0;
        var selectedPBMappingId = component.get("v.selectedPBMappingId");
        if(pbs && pbs.length > 0){
            offset = pbs.length;
        }
        var _this = this;
        if(offset < 900 && loadMore){
        	component.set("v.pricebooksLoading", true);
            var action = component.get("c.getPriceBooks");
            action.setParams({
                "selectedPBMappingId": selectedPBMappingId,
                "offset": offset,
                "searchText": component.get('v.priceBookSearchText')
            });
            action.setCallback(this, function(response){
                var state = response.getState();
                if (state === "SUCCESS") {
                    var pricebooks = JSON.parse(response.getReturnValue());
                    if(pricebooks.length <= 0){
                        component.set("v.loadMorePriceBooks", false);
                    }else{
                        var pbs = component.get("v.pricebooks");
                        pbs = pbs.concat(pricebooks);
                        var pbIds = [];
                        for(var i=0; i<pricebooks.length; i++){
                            pbIds.push(pricebooks[i].Id);
                        }
                        component.set("v.pricebookIds", pbIds);
                        component.set("v.pricebooks", pricebooks);
                    }
                }else{
        			component.set("v.loadMorePriceBooks", false);
                }
                component.set("v.pricebooksLoading", false);
            });
            $A.enqueueAction(action);
        }
    },
    clearProducts: function (component, event) {
        component.set("v.productIds", []);
        component.set("v.products", []);
        component.set("v.loadMoreProducts", true);
    },
    clearPriceBooks: function (component, event) {
        component.set("v.pricebooks", []);
        component.set("v.loadMorePriceBooks", true);
    },
    continueToSyncPricebook: function(component, event, helper){
        component.set('v.isSyncPriceBookQuestionModalOpen', false);
        component.set("v.questionModalLoading", false);
        component.set('v.isSyncPriceBookModalOpen', true);
        var syncDataRefreshType = component.get("v.syncDataRefreshType");
        if(syncDataRefreshType == 'INCREMENTAL'){
            helper.clearProducts(component, event);
            helper.clearPriceBooks(component, event);
            helper.loadMorePreSelectedProducts(component, event);
            helper.loadMoreProducts(component, event);
            helper.loadMorePricebooks(component, event);
        }  
    },
    checkIfExistingStagingEntriesExists: function(component, event, helper){
        var selectedPBMappingId = component.get("v.selectedPBMappingId");
        component.set("v.existingPBESEntriesModalLoading", true);
        var action = component.get("c.getIfExistingStagingEntriesExists");
        action.setParams({
            "selectedPBMappingId": selectedPBMappingId,
            "effectiveStartDate": component.get("v.syncDataExistingPBESEffectiveStartDate")
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var resp = JSON.parse(response.getReturnValue());
                if(resp.length > 0){
                    component.set("v.existingPBESEntries", resp);
                }else{
                    component.set("v.existingPBESEntries", []);
                }
            }else{
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error!",
                    "type": 'error',
                    "message": 'Unable to fetch existing entries'
                });
                toastEvent.fire(); 
                component.set('v.isSyncExistingPBESModalOpen', false);
            }
            component.set("v.existingPBESEntriesModalLoading", false);
        });
        $A.enqueueAction(action);
    },
    handleExistingPBESSynPriceBook: function(component, event){
        component.set("v.existingPBESEntriesModalLoading", true);
        var action = component.get("c.createPriceJobWithSelectedPBES");
        action.setParams({
            "selectedPBESIds": component.get("v.selectedExistingPBESEntries"),
            "effectiveStartDate": component.get("v.syncDataExistingPBESEffectiveStartDate")
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var resp = JSON.parse(response.getReturnValue());
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                    "type": 'success',
                    "message": 'Job created and marked for publishing successfully.'
                });
                toastEvent.fire(); 
                component.set('v.isSyncExistingPBESModalOpen', false);
            }else{
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error!",
                    "type": 'error',
                    "message": 'Unable to create price job.'
                });
                toastEvent.fire(); 
            }
            component.set("v.existingPBESEntriesModalLoading", false);
        });
        $A.enqueueAction(action);
    },
    handleSyncPriceBook: function(component, event, helper){
        var effectiveStartDate = component.get('v.syncDataEffectiveStartDate');
        var syncDataRefreshType = component.get('v.syncDataRefreshType');
        var productGroup = component.get('v.productGroup');
        var productFamily = component.get('v.productFamily');
        var selectedProducts = component.get('v.allSelectedProducts');
        var selectedPricebooks = component.get('v.allSelectedPricebooks');
        var selectedProductIds = [];
        var selectedPricebookIds = [];
        var selectedPBMappingId = component.get("v.selectedPBMappingId");
        if(selectedProducts){
            for(let i=0; i<selectedProducts.length; i++){
                selectedProductIds.push(selectedProducts[i].Id);
            }
        }
        if(selectedPricebooks){
            for(let i=0; i<selectedPricebooks.length; i++){
                selectedPricebookIds.push(selectedPricebooks[i].Id);
            }
        }
        console.log(effectiveStartDate);
        console.log(syncDataRefreshType);
        console.log(productGroup);
        console.log(productFamily);
        console.log(selectedProductIds);
        console.log(selectedPricebookIds);
        var _this = this;
        _this.showModalLoader(component, event);
        var action = component.get("c.savePriceBookSyncRequest");
        action.setParams({
            "selectedPBMappingId": selectedPBMappingId,
            "effectiveStartDate": effectiveStartDate,
            "syncDataRefreshType": syncDataRefreshType,
            "productGroup": productGroup,
            "productFamily": productFamily,
            "selectedProductIds": selectedProductIds,
            "selectedPricebookIds": selectedPricebookIds
        });
        action.setCallback(this, function(response){
        	_this.hideModalLoader(component, event);
            var state = response.getState();
            _this.clearProducts(component, event);
            _this.clearPriceBooks(component, event);
            component.set("v.syncDataEffectiveStartDate", helper.getTodayDate());
            component.set("v.syncDataRefreshType", "INCREMENTAL");
            if (state === "SUCCESS") {
                var resp = JSON.parse(response.getReturnValue());
                if(resp.status){
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "type": 'success',
                        "message": resp.message
                    });
                    toastEvent.fire(); 
                    component.set("v.selectedPricebooks", []);
                    component.set("v.selectedProducts", []);
                    component.set("v.allSelectedPricebooks", []);
                    component.set("v.allSelectedProducts", []);
            		component.set('v.isSyncPriceBookModalOpen', false);
                }else{
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "type": 'error',
                        "message": resp.message
                    });
                    toastEvent.fire(); 
                }
            }else{
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Error!",
                    "type": 'error',
                    "message": 'Unable to create batch job, please try again'
                });
                toastEvent.fire(); 
            }
            
        });
        $A.enqueueAction(action);
    }
})
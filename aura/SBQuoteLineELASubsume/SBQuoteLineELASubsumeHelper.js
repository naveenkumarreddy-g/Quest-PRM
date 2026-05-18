({
	goBack : function(component, event, helper) {
		var navEvt = $A.get("e.force:closeQuickAction");
        navEvt.fire();
	},
    getAllProductFamilies : function(component, event, helper){
        component.set("v.isLoading", true);
        var action = component.get("c.getProductFamilies");
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var productFamilies = response.getReturnValue();
                component.set("v.productFamilies", JSON.parse(productFamilies));
            }
            component.set("v.isLoading", false);
        });
        $A.enqueueAction(action);
    },
    prefillDefaultValues : function(component, event, helper){
        var action = component.get("c.getQuoteDetails");
        var quoteId = component.get("v.quoteId");
        action.setParams({
            "quoteId": quoteId
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var quote = JSON.parse(response.getReturnValue());
                component.set("v.accountId", quote.account);
            }
        });
        $A.enqueueAction(action);
    },
    getMoreAssetsList : function (component, event, helper){
        var lastChildIds = component.get("v.lastChildAccsQueried");
        if(lastChildIds != null && lastChildIds.trim().length > 0){
            helper.getAssetsList(component, event, helper);
        }else{
            component.set("v.enableInfiniteLoading", false);
        }
    },
    getAssetsList : function (component, event, helper){
        var searchText = component.get('v.searchText');
        var accountId = component.get('v.accountId');
        var productFamily = component.get('v.productFamily');
        var includeFromAccountHierarchy = component.get('v.includeFromAccountHierarchy');
        var lastChildIds = component.get("v.lastChildAccsQueried");
        var quoteLineId = component.get('v.quoteLineId');
        component.set("v.enableInfiniteLoading", true);
        if(accountId != null && accountId != ''){
        	component.set("v.assetsLoading", true);
            var action = component.get("c.getAssetsList");
            action.setParams({ 
                "accountId" : accountId,
                "searchText": searchText,
                "productFamily": productFamily,
                "includeFromHierarchy" : includeFromAccountHierarchy,
                "childAccIds": lastChildIds ? lastChildIds : '',
                "quoteLineId" : quoteLineId
            });
            action.setCallback(this, function(response){
                var state = response.getState();
                if (state === "SUCCESS") {
                    var assetData = response.getReturnValue();
                    if(assetData){
                        assetData = JSON.parse(assetData);
                        var existingAssets = component.get("v.assets");
                        if(lastChildIds == null || lastChildIds.trim().length <= 0){
                            existingAssets = [];
                        }
                        debugger;
                        var selectedAssets = assetData.selectedAssets;
                        component.set("v.selectedRows", selectedAssets);
                        component.set("v.assets", existingAssets.concat(assetData.assets));
                        component.set("v.lastChildAccsQueried", assetData.childAccs);
                    }else{
                        component.set("v.assets", []);
                        component.set("v.lastChildAccsQueried", "");
					}
                }
                component.set("v.assetsLoading", false);
            });
            $A.enqueueAction(action);
        }else{
            component.set("v.assets", []);
            component.set("v.lastChildAccsQueried", "");
		}
    },
    subsumeSelectedAssets : function(component, event, helper) {
        var assetsSelected = component.get("v.selectedList");
        var quoteLineId = component.get('v.quoteLineId');
        if( (assetsSelected == null || assetsSelected.length <= 0) && false){
            this.goBack(component, event, helper);
            
        }else{
            component.set("v.isLoading", true);
            var action = component.get("c.subsumeAssetsSelected");
            var assetIdsSelected = JSON.parse(JSON.stringify(assetsSelected));
            var finalString = '';
            for(var i=0; i<assetIdsSelected.length; i++){
                console.log(assetIdsSelected[i]);
                finalString += assetIdsSelected[i].assetId;
                if(i != (assetIdsSelected.length - 1)){
                    finalString += ',';
                }
            }
            console.log(finalString);
            action.setParams({ 
                "newAssetIds" : finalString,
                "quoteLineId": quoteLineId
            });
            action.setCallback(this, function(response){
                var state = response.getState();
                if (state === "SUCCESS") {
                    this.goBack(component, event, helper);
                }else{
                    alert("Unable to add subsumed assets, please try again");
                }
                component.set("v.isLoading", false);
            });
            $A.enqueueAction(action);
        }
    }
})
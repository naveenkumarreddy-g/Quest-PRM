({
	getPriceForSelection : function(component, event) {
        var _this = this;
        if(this.hasValidInfoForTarget(component, event)){
            var action = component.get("c.getPrices");
            var targetPBId = component.get("v.targetPricebookId");
            var sourcePBId = component.get("v.sourcePricebookId");
            var productId = component.get("v.productId");
            var targetDate = component.get("v.targetDate");
            action.setParams({
                "sourcePBId": sourcePBId,
                "targetPBId": targetPBId,
                "productId": productId,
                "targetDate": targetDate
            });
            component.set("v.loading", true);
            action.setCallback(this, function(response){
                var state = response.getState();
            	component.set("v.loading", false);
                if (state === "SUCCESS") {
                    var prices = response.getReturnValue();
                    component.set("v.sourcePrice", prices.source);
                    component.set("v.targetPrice", prices.target);
                    component.set("v.sourcePriceCurrency", prices.sourceCurrency);
                    component.set("v.targetPriceCurrency", prices.targetCurrency);
                    try{
                        component.set("v.calculationInfo", JSON.parse(prices.calculationTrace));
                    }catch(err){
                        component.set("v.calculationInfo", []);
                    }
                }else{
                    component.set("v.sourcePrice", undefined);
                    component.set("v.targetPrice", undefined);
                    component.set("v.sourcePriceCurrency", undefined);
                    component.set("v.targetPriceCurrency", undefined);
                    component.set("v.calculationInfo", []);
                    var errors = response.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            _this.showMessage(component, 'error', errors[0].message);
                        }
                    } else {
                        _this.showMessage(component, 'error', "Unknown error");
                    }
                }
            });
            $A.enqueueAction(action);
        }else if(this.hasValidInfoForSource(component, event)){
            var action = component.get("c.getSourcePrice");
            var sourcePBId = component.get("v.sourcePricebookId");
            var productId = component.get("v.productId");
            var targetDate = component.get("v.targetDate");
            action.setParams({
                "sourcePBId": sourcePBId,
                "productId": productId,
                "targetDate": targetDate
            });
            action.setCallback(this, function(response){
                var state = response.getState();
                if (state === "SUCCESS") {
                    var price = response.getReturnValue();
                    component.set("v.sourcePrice", price.source);
                    component.set("v.sourcePriceCurrency", price.sourceCurrency);
                }else{
                    component.set("v.sourcePrice", undefined);
                    component.set("v.sourcePriceCurrency", undefined);
                }
            });
            $A.enqueueAction(action);
        }
	},
    hasValidInfoForTarget: function(component, event){
        var targetPBId = component.get("v.targetPricebookId", "");
        var sourcePBId = component.get("v.sourcePricebookId", "");
        var productId = component.get("v.productId", "");
        var targetDate = component.get("v.targetDate");
        if(targetPBId && (targetPBId+'').trim().length > 0 && sourcePBId && (sourcePBId+'').trim().length > 0 &&
           productId && (productId+'').trim().length > 0 && targetDate){
            return true;
        }
        return false;
    },
    hasValidInfoForSource: function(component, event){
        var sourcePBId = component.get("v.sourcePricebookId");
        var productId = component.get("v.productId");
        if(sourcePBId && (sourcePBId+'').trim().length > 0 && productId && (productId+'').trim().length > 0){
            return true;
        }
        return false;
    },
    showMessage: function  (cmp, oppType, msg){
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "type": oppType,
            "message": msg
        });
        toastEvent.fire(); 
    }
})
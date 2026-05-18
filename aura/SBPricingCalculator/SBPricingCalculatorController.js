({
	handleSourcePricebookChange : function(component, event, helper) {
		helper.getPriceForSelection(component, event);
	},
    handleTargetPricebookChange : function(component, event, helper) {
		helper.getPriceForSelection(component, event);
	},
    handleProductChange : function(component, event, helper) {
		helper.getPriceForSelection(component, event);
	},
    handleTargetDateChange: function(component, event, helper) {
		helper.getPriceForSelection(component, event);
	},
    clearAllValues: function(component, event, helper) {
        component.set("v.sourcePrice", "");
        component.set("v.targetPrice", "");
        component.set("v.sourcePriceCurrency", "");
        component.set("v.targetPriceCurrency", "");
        component.set("v.productId", "");
        component.set("v.targetDate", "");
        component.set("v.targetPricebookId", "");
        component.set("v.sourcePricebookId", "");
        component.set("v.calculationInfo", []);
    }
})
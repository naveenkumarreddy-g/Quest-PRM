({
	doInit : function(component, event, helper) {
		helper.doInit(component, event);
	}, 
    
    save : function(component, event, helper) {
		helper.createRebillOrder(component, event);
	},

	onCheck: function(cmp, evt) {
		var checkCmp = cmp.find("delivery");
		console.log('test ',checkCmp.get("v.value"));
		cmp.set("v.rebillHardwareDelivery",  checkCmp.get("v.value"));
		console.log('v.rebillHardwareDelivery ', cmp.get("v.rebillHardwareDelivery"));
	}
})
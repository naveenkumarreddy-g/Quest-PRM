({
	goNext : function(component, event, helper) {
		console.log("go next");
		let body = "Prepare for quoting ...";
		component.set('v.body', body);

		var parent = component.get("v.parent");
		parent.set('v.action', "next");
	},
	goBack : function(component, event, helper) {
		console.log("cancel");
		var parent = component.get("v.parent");
		parent.set('v.action', "cancel");
	}
})
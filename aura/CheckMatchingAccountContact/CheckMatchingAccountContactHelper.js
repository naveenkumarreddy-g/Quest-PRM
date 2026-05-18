({
	showToast: function (options) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams(options);
        toastEvent.fire();
        $A.get("e.force:closeQuickAction").fire();
    }
})
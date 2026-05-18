({
	//Validate the value based off product attribute
	validatePriceRuleValue : function(cmp, reqData, callback) {
        let action = cmp.get('c.validatePriceRule');
        action.setParams({
            "requestData": reqData
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                let res = response.getReturnValue();
                callback(res);
            } else if (state === "ERROR") {
                let errors = response.getError();
                console.error(errors);
                cmp.set('v.isModalSpinner', false);
            }
        }));
        $A.enqueueAction(action);
	},
    //Show toast for any validation
    showToast: function(title, type, message){
        let toast = $A.get("e.force:showToast");
        toast.setParams({
            "title": title,
            "type": type,
            "message": message
        });
        toast.fire();
    },
})
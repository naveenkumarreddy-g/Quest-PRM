({
	init : function(component, event, helper) {
		var recordId = component.get("v.recordId");
		var action = component.get("c.CloudAttachmentsUrl");
        
        action.setParams({quoteId : recordId});
        action.setCallback(this, function(result) {
            var url = result.getReturnValue();
            console.log(url);
            if (url != '')
                window.open(url,'_blank','width=1000,height=700,resizable=yes,scrollbars=yes');
            
            $A.get("e.force:closeQuickAction").fire();
        });
        $A.enqueueAction(action);
	}
})
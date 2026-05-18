({    
    invoke : function(component, event, helper) {
   
		var url = component.get("v.url");
		var recordId = component.get("v.recordId");
		
		if (recordId != null) {
			console.log('here');
			var redirect = $A.get("e.force:navigateToSObject");

			redirect.setParams({
				"recordId": recordId
			});

			redirect.fire();

		} else if (url != null) {
			var redirect = $A.get("e.force:navigateToURL");
			console.log('url = ', url);
			redirect.setParams({
				"url": url
			});

			redirect.fire();
		}
	}
});
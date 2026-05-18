({
	apexExecute : function(component, event, helper) {
		//Call Your Apex Controller Method.
		var action = component.get("c.Translate");
		var recordId = component.get("v.recordId");
        
		action.setParams({
			'ObjectId': recordId,'ObjectType': 'Account','source': '','target': ''
		});

		action.setCallback(this, function(response) {
			var state = response.getState();
			console.log(state);
			
			if (state === "SUCCESS") {
				//after code
				  var result = response.getReturnValue();
  if (result == '') {    window.location.reload();
  } else {    helper.showTextAlert(component, result);
  };

			} else {
				
  txt = 'There was an error on this page.\n\n';
  txt += 'Error Description:' + err.description + '\n\n';
  txt += 'Click OK to continue. \n\n';
  alert(txt);

			}

			
		});

		$A.enqueueAction(action);
	},

	accept : function(component, event, helper) {
		$A.get("e.force:closeQuickAction").fire();
	}
})
({
	init : function(component, event, helper) {
        helper.callScheduleJob(component, event, helper);
	},
    checkingStatus : function(component, event, helper) {
        var batchId = component.get('v.batchId');
        console.log('reSyncBillable checkStatus: ', batchId);
        var action = component.get('c.checkGenerateStatus');
		action.setParams({batchId : batchId});
		action.setCallback(this, function(result) {
			var state = result.getState();
			if (state === 'SUCCESS') {
				var result = result.getReturnValue();
				console.log(result);				if (result.batchStatus == 'Failed') {
                    helper.hideSpinner(component, event, helper);	
                    component.set('v.spinnerMessage','Status : ' +  result.batchMessage);
                    helper.fireToast(result.batchMessage);
                    helper.cancel();
				} else if (result.batchStatus == 'Completed') {
                    helper.hideSpinner(component, event, helper);
                    component.set('v.spinnerMessage','Status : ' +  result.batchMessage);
                    helper.fireToast(result.batchMessage);
                    helper.cancel();
					} else {
                    component.set('v.spinnerMessage','Status : ' +  result.batchMessage);
					window.setTimeout(
						$A.getCallback(function() {
							var a = component.get('c.checkingStatus');
							$A.enqueueAction(a);
						}), 3000
					);
				}


			} else if (state === 'ERROR') {
                helper.hideSpinner(component, event, helper);
				var errors = result.getError();
				var msg = 'Unexpected error in CheckStatus: ';
				if (errors && errors[0] && errors[0].message)
					msg += errors[0].message;
				console.log(msg);
				helper.fireToast(result.batchMessage);
                helper.cancel();
			}
		});
		$A.enqueueAction(action);
    }
    
})
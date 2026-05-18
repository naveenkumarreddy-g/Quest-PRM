({
	callScheduleJob : function(component, event, helper) {
		this.showSpinner(component, event, helper);
        var statusMessage = 'Status : ';	
        component.set('v.spinnerMessage', statusMessage + 'Scheduling');
        var milestoneId = component.get("v.recordId");
        console.log('Re-syncBillableHours.init - milestoneId ', milestoneId);
        var action = component.get("c.reSyncBillable");        
        action.setParams({ "milestoneId" : milestoneId });
        
                    
        action.setCallback(this, function (response) {
            this.hideSpinner(component, event, helper);  
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log('reSyncBillable batch scheduled? ', response.getReturnValue());
                if(response.getReturnValue()['executed'] == 'true'){
      	              
                	var message = 'Re-sync Billable Hours initiated successfully!';
                    this.showSpinner(component, event, helper);
                    component.set('v.spinnerMessage',statusMessage +  'Running');
                     this.fireToast(message);
                    console.log('calling this.checkStatus function initially')
                  component.set('v.batchId', response.getReturnValue()['batchMessage']);
                    var a = component.get('c.checkingStatus');
							$A.enqueueAction(a);
                }
                if(response.getReturnValue()['executed'] == 'false'){
                    this.hideSpinner(component, event, helper);
                    var message = 'Re-sync Billable Hours failed due to : '+ response.getReturnValue()['batchMessage'];
                    component.set('v.spinnerMessage',message);
                    this.fireToast(message);
                }
            }
        });
        $A.enqueueAction(action);
	},
    fireToast : function(message){        
        var toastEvent = $A.get("e.force:showToast");  
        toastEvent.setParams({
        mode : "dismissable",
        message : message,
        type : "success",
        duration : 1000
    	});       
        toastEvent.fire();
    },
    cancel : function(){
        $A.get("e.force:closeQuickAction").fire();
        $A.get('e.force:refreshView').fire();
    },
    showSpinner : function(component, event, helper) {
        component.set("v.showSpinner", true);
    },
    hideSpinner : function(component, event, helper) {
        component.set("v.showSpinner", false);
    }
})
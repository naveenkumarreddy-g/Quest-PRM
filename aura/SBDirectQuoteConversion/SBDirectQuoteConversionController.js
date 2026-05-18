({
    doInit : function(cmp, evt, hlpr) {
        var currentDate = new Date();
        var dateStr = currentDate.toLocaleDateString('en-US');
        //cmp.set('v.contractStartDate', dateStr);
        //cmp.set('v.contractEndDate', dateStr);
        //cmp.set('v.createdDate', dateStr);
        var action = cmp.get("c.getRunningJobStatus");
        action.setCallback(this, function(response){
        var state = response.getState();
            if(state === "SUCCESS"){
                var returnvalue = response.getReturnValue();
                var jsonObj = JSON.parse(returnvalue);
               if(jsonObj.status){
                    if(jsonObj.hasJob){
                        cmp.set('v.showSpinner', true);
                    }
               }
            } else if (state === "INCOMPLETE") {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'Please try again. Might be network issue',
                    "message": 'Please try again. Might be network issue',
                    "type" : "error"
                });
                toastEvent.fire();
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": errors[0].message,
                            "message": errors[0].message,
                            "type" : "error"
                        });
                        toastEvent.fire();

                        console.log("Error message: " + 
                                 errors[0].message);
                    }
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": 'Unknown error',
                        "message": 'Unknown error',
                        "type" : "error"
                    });
                    toastEvent.fire();
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);

    },
       
    handleExecuteClick : function(cmp, evt, hlpr) {
        debugger;
        var contractStartDate = cmp.get('v.contractStartDate');
        var contractEndDate = cmp.get('v.contractEndDate');
        //var createdDate = cmp.get('v.createdDate');
        var createdDate = '';

        var action = cmp.get("c.initiateDirectQuoteJob");
        action.setParams({ contractStartDate : contractStartDate, contractEndDate : contractEndDate, createdDate : createdDate });
        action.setCallback(this, function(response){
        var state = response.getState();
            if(state === "SUCCESS"){
                var returnvalue = response.getReturnValue();
                var jsonObj = JSON.parse(returnvalue);
               if(jsonObj.status){
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Job Initiated Successfuly!",
                        "message": "Job Initiated Successfuly!",
                        "type" : "success"
                    });
                    toastEvent.fire();
                    cmp.set('v.showSpinner', true);
               }else{
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": jsonObj.errorMsg,
                        "message": jsonObj.errorMsg,
                        "type" : "error"
                    });
                    toastEvent.fire();
               }
            } else if (state === "INCOMPLETE") {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": 'Please try again. Might be network issue',
                    "message": 'Please try again. Might be network issue',
                    "type" : "error"
                });
                toastEvent.fire();
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": errors[0].message,
                            "message": errors[0].message,
                            "type" : "error"
                        });
                        toastEvent.fire();

                        console.log("Error message: " + 
                                 errors[0].message);
                    }
                } else {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": 'Unknown error',
                        "message": 'Unknown error',
                        "type" : "error"
                    });
                    toastEvent.fire();
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);

    
    },
})
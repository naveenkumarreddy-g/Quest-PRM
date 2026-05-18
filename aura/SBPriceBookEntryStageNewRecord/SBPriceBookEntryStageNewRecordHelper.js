({
    onContinueAnywayClicked : function(component, event, helper){
        var eventFields = component.get("v.formdata");
        var action1 = component.get("c.createRecord");
        if(eventFields['Effective_Start_Date__c'] && 
          eventFields['price__c'] && 
          eventFields['Product__c'] && 
          eventFields['Price_Book__c'] && 
          eventFields['Effective_Start_Date__c'].trim().length > 0 && 
          eventFields['price__c'].trim().length > 0 && 
          eventFields['Product__c'].trim().length > 0 && 
          eventFields['Price_Book__c'].trim().length > 0){
            var reqParams = {
                startDate: eventFields['Effective_Start_Date__c'],
                price: eventFields['price__c'],
                productId: eventFields['Product__c'],
                pricebookId: eventFields['Price_Book__c']
            };
            console.log(reqParams);
            action1.setParams(reqParams);
        	component.set("v.isModalSpinner", true);
            action1.setCallback(this, function(response) {
                component.set("v.isModalSpinner", false);
                var state = response.getState();
                if (state === "SUCCESS") {
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "type": 'success',
                        "message": "The record has been created successfully."
                    });
                    toastEvent.fire();
                    helper.closeModel(component, event, helper);
                }else{
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Error!",
                        "type": 'error',
                        "message": "Unable to create data."
                    });
                    toastEvent.fire();
                }
            });
            $A.enqueueAction(action1);
        }else{
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Error!",
                "type": 'error',
                "message": "Please enter all fields."
            });
            toastEvent.fire();
        }
    },
	closeModel : function(component, event, helper) {
        component.set("v.isMainModalOpen", true);
        component.set("v.isModalOpen", false);
		var navService = component.find("navService");
        // Uses the pageReference definition in the init handler
        var allListId = component.get("v.allListId");
        var navEvent = $A.get("e.force:navigateToList");
        navEvent.setParams({
            "listViewId": allListId,
            "scope": "Pricebook_Entry_Stage__c"
        });
        navEvent.fire();
	}
})
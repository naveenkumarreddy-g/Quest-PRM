({
    init: function(component, event, helper) {
        var action1 = component.get("c.getAllListId");
        component.set("v.isModalSpinner", true);
        action1.setCallback(this, function(response) {
            component.set("v.isModalSpinner", false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var allListId = response.getReturnValue();
                component.set('v.allListId', allListId);
            }
        });
        $A.enqueueAction(action1);
    },
	closeModel : function(component, event, helper) {
		helper.closeModel(component, event, helper);
	},
	checkForDuplicates : function(component, event, helper) {
        event.preventDefault(); // stop form submission
        var _this = this;
        var eventFields = JSON.parse(JSON.stringify(event.getParam("fields")));
		var action1 = component.get("c.hasDuplicates");
        if(eventFields['Effective_Start_Date__c'] && 
          eventFields['price__c'] && 
          eventFields['Product__c'] && 
          eventFields['Price_Book__c'] && 
          eventFields['Effective_Start_Date__c'].trim().length > 0 && 
          eventFields['price__c'].trim().length > 0 && 
          eventFields['Product__c'].trim().length > 0 && 
          eventFields['Price_Book__c'].trim().length > 0){
            component.set("v.formdata", eventFields);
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
                    component.set("v.isMainModalOpen", false);
                    var dt = JSON.parse(response.getReturnValue());
                    console.log(dt);
                    if(dt && dt.length > 0){
                        console.log(eventFields);
                        component.set("v.tableData", dt);
                        component.set("v.isModalOpen", true);
                    }else{
                        helper.onContinueAnywayClicked(component, event, helper);
                    }
                }else{
                    helper.onContinueAnywayClicked(component, event, helper);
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
    onContinueAnywayClicked: function(component, event, helper) {
        helper.onContinueAnywayClicked(component, event, helper);
    }
})
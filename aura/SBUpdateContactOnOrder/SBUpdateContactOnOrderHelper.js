({
	getInitialValues : function(component, event, helper) {
		component.set("v.showSpinner",true);
        var objectId = component.get("v.recordId");
        var action = component.get("c.getInitialContactnOrderValues");
        action.setParams({ "objectId" : objectId });
        
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.showSpinner",false);
                var resp = JSON.parse(response.getReturnValue());
                component.set("v.orderId", resp.orderId);
                component.set("v.endUserContactName", resp.endUserContactName);
                component.set("v.endUserContactEmail", resp.endUserContactEmail);
                component.set("v.endUserContact", resp.endUserContact);
                component.set("v.billToContactName", resp.billToContactName);
                component.set("v.billToContactEmail", resp.billToContactEmail);
                component.set("v.billToContact", resp.billToContact);
            } else {
                component.set("v.showSpinner",false);
                const toastOptions = {};
                var messageType = 'Error';
                var message = 'Error occurred! Please try again later!';
                toastOptions.message = message;
                toastOptions.title = messageType;
                toastOptions.variant = messageType;
                toastOptions.type = messageType;
                helper.showToast(toastOptions);
                helper.closeDialog(component, event, helper);
            }
        });
        $A.enqueueAction(action);
	},
    saveSelectedValues: function(component, event, helper){
        component.set("v.showSpinner",true);
        var tabId = component.get("v.tabId");
        var objectId = component.get("v.recordId");
        var order = component.get("v.order");
        var billToContact = order.Bill_To_Contact__c;
        var endUserContact = order.End_User_Contact__c;
        var billToContactEmail = component.get("v.billToContactEmailNew");
        var endUserContactEmail = component.get("v.endUserContactEmailNew");
        if((
            tabId == 'ChangeContact' && (!billToContact || billToContact == '') && 
            (!endUserContact || endUserContact == '')
        ) || 
           (
               tabId == 'UpdateEmail' && (!billToContactEmail || billToContactEmail.trim().length <= 0) && 
               (!endUserContactEmail || endUserContactEmail.trim().length <= 0)
           )
          ){
            const toastOptions = {};
            var messageType = 'Success';
            var message = 'No changes were made!';
            toastOptions.message = message;
            toastOptions.title = messageType;
            toastOptions.variant = messageType;
            toastOptions.type = messageType;
            helper.showToast(toastOptions);
            helper.closeDialog(component, event, helper);
        }else {
            var action = component.get("c.updateSelectedValuesAndPublishUpdateEvent");
            if(tabId == 'ChangeContact'){
                action.setParams({ "tabId": tabId, "objectId" : objectId, "billToContact" : billToContact, 
                                  "endUserContact" : endUserContact, "billToContactEmail": "", "endUserContactEmail": "" });
            }else{
                action.setParams({ "tabId": tabId, "objectId" : objectId, "billToContact" : component.get("v.billToContact"), 
                                  "endUserContact" : component.get("v.endUserContact"), "billToContactEmail": billToContactEmail, "endUserContactEmail": endUserContactEmail });
            }
            action.setCallback(this, function (response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    component.set("v.showSpinner",false);
                    const toastOptions = {};
                    var messageType = 'Success';
                    var message = ' updated and published to products.';
                    if(billToContact && billToContact.trim().length > 0 && 
                       endUserContact && endUserContact.trim().length > 0){
                        message = ('Bill To and End User Contacts'+message);
                    }else if(billToContact && billToContact.trim().length > 0){
                        message = ('Bill To Contact'+message);
                    }else if(endUserContact && endUserContact.trim().length > 0){
                        message = ('End User Contact'+message);
                    }else if(billToContactEmail && billToContactEmail.trim().length > 0 && 
                       endUserContactEmail && endUserContactEmail.trim().length > 0){
                        message = ('Bill To and End User Contact Emails'+message);
                    }else if(billToContactEmail && billToContactEmail.trim().length > 0){
                        message = ('Bill To Contact Email'+message);
                    }else if(endUserContactEmail && endUserContactEmail.trim().length > 0){
                        message = ('End User Contact Email'+message);
                    }
                    toastOptions.message = message;
                    toastOptions.title = messageType;
                    toastOptions.variant = messageType;
                    toastOptions.type = messageType;
                    helper.showToast(toastOptions);
                    helper.closeDialog(component, event, helper);
                } else {
                    component.set("v.showSpinner",false);
                    const toastOptions = {};
                    var messageType = 'Error';
                    var message = 'Error occurred! Please try again later!';
                    toastOptions.message = message;
                    toastOptions.title = messageType;
                    toastOptions.variant = messageType;
                    toastOptions.type = messageType;
                    helper.showToast(toastOptions);
                    helper.closeDialog(component, event, helper);
                }
            });
            $A.enqueueAction(action);
        }
    },
    showToast: function (options) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams(options);
        toastEvent.fire();
        $A.get("e.force:closeQuickAction").fire();
    },
    closeDialog: function(component, event, helper){
        $A.get("e.force:closeQuickAction").fire();
    }
})
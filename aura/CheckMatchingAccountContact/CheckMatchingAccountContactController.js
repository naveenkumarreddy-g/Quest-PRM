({
    init: function(component, event, helper) {
        let leadId = component.get("v.recordId");

        // Call Apex method to find duplicates
        let action = component.get("c.findDuplicates");
        action.setParams({ leadId: leadId });

        action.setCallback(this, function(response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                let result = response.getReturnValue();
                console.log('Result from Apex:', result);  // Log result to verify data

                // Set Accounts and Contacts
                component.set("v.duplicateAccounts", result['Accounts']);
                component.set("v.duplicateContacts", result['Contacts']);

            } else {
                let errors = response.getError();
                console.error('Error retrieving duplicates:', errors);
                if (errors && errors[0] && errors[0].message) {
                    component.set("v.errorMessage", errors[0].message);
                }
            }
        });

        $A.enqueueAction(action);
    },
	showSpinner: function(component, event, helper) {
        // make Spinner attribute true for displaying loading spinner 
        component.set("v.spinner", true); 
    },
     
    // function automatic called by aura:doneWaiting event 
    hideSpinner : function(component,event,helper){
        // make Spinner attribute to false for hiding loading spinner    
        component.set("v.spinner", false);
    },
    // Handler for when an account is selected
    handleAccountSelection: function(component, event) {
        let selectedAccountId = event.getSource().get("v.value");
        component.set("v.selectedAccountId", selectedAccountId);
        component.set("v.selectedContactId", null);
        console.log('Selected Account Id:', selectedAccountId);
       },

    // Handler for when a contact is selected
    handleContactSelection: function(component, event) {
        let selectedContactId = event.getSource().get("v.value");
        component.set("v.selectedContactId", selectedContactId);
        console.log('Selected Contact Id:', selectedContactId);
        component.set("v.selectedAccountId", null);
        },
	// Handle Update Lead button click
    handleUpdateLead: function(component, event) {
        let selectedAccountId = component.get("v.selectedAccountId");
        let selectedContactId = component.get("v.selectedContactId");

        // Check if both Account and Contact are selected
        if (!selectedAccountId &&  !selectedContactId) {
            component.set("v.errorMessage", "Please select atleast Account or Contact before updating.");
            return;
        }

        // Call Apex method to update the Lead
        let action = component.get("c.updateLead");
        action.setParams({
            leadId: component.get("v.recordId"),
            accountId: selectedAccountId,
            contactId: selectedContactId
        });

        action.setCallback(this, function(response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                console.log('Lead updated successfully');
                component.set("v.isLeadUpdated", true);
                var toastEvent = $A.get("e.force:showToast");
        		toastEvent.setParams({
            title : 'Info Message',
            message: 'Lead was successfully Updated.',
            duration:' 5000',
            key: 'info_alt',
            type: 'info',
            mode: 'sticky'
        });
        toastEvent.fire();
        $A.get("e.force:closeQuickAction").fire();
                $A.get("e.force:refreshView").fire();
               // component.set("v.isVisible", false);
              //  this.showPopupMessage(component, "Success", "Lead successfully updated.");
            } else {
                let errors = response.getError();
                console.error('Error retrieving duplicates:', errors);
                if (errors && errors[0] && errors[0].message) {
                    component.set("v.errorMessage", errors[0].message);
                }
            }
        });

        $A.enqueueAction(action);
    },
    handleCancel: function(component, event) {
        let action = component.get("c.CreateCaseCancel");
        action.setParams({
            LeadId: component.get("v.recordId"),
            CaseType: 'No Match'
        });
        console.log('parameters:', action);
        action.setCallback(this, function(response) {
            let state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.isVisible", false);
                 var toastEvent = $A.get("e.force:showToast");
        		toastEvent.setParams({
            title : 'Info Message',
            message: 'Case Created with EDQ Team to review.',
            duration:' 5000',
            key: 'info_alt',
            type: 'info',
            mode: 'sticky'
        });
        toastEvent.fire();
        $A.get("e.force:closeQuickAction").fire();
                $A.get("e.force:refreshView").fire();
                console.log('response:', state);
            } else if (state === "ERROR") {
                component.set("v.isVisible", false);
        		$A.get("e.force:closeQuickAction").fire();
                $A.get("e.force:refreshView").fire();
                component.set("v.errorMessage", errors[0].message);
            }
        });
       $A.enqueueAction(action); 
    }
   
})
({
	getLeadAddressDetails : function(component, event, helper) {
		component.set("v.showSpinner", true);
        var action = component.get("c.getLeadAddressDetails");
        action.setParams({
            leadId : component.get("v.recordId")
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            component.set("v.showSpinner", false);
            if (state === "SUCCESS") {
                var data = response.getReturnValue();
                component.set("v.street", data.street);
                component.set("v.city", data.city);
                component.set("v.state", data.state);
                component.set("v.zipcode", data.zipcode);
                component.set("v.country", data.country);
                helper.standardizeAddress(component, event, helper);
            }
        });
        $A.enqueueAction(action);
	},
    standardizeAddress : function(component, event, helper) {
		component.set("v.showSpinner", true);
        var action = component.get("c.verifyAddressForLead");
        action.setParams({
            street: component.get("v.street"), 
            street2: '', 
            city: component.get("v.city"), 
            state: component.get("v.state"), 
            zipCode: component.get("v.zipcode"), 
            country: component.get("v.country")
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            component.set("v.showSpinner", false);
            component.set("v.smartyAddressCalled", true);
            if (state === "SUCCESS") {
                var data = response.getReturnValue();
                component.set("v.smartyStreet", data.street);
                component.set("v.smartyCity", data.city);
                component.set("v.smartyState", data.state);
                component.set("v.smartyZipcode", data.zipcode);
                component.set("v.smartyCountry", data.country);
                component.set("v.validationStatus", data.validationStatus);
            }else{
                component.set("v.validationStatus", 'Error');
                component.set("v.smartyStreet", '');
                component.set("v.smartyCity", '');
                component.set("v.smartyState", '');
                component.set("v.smartyZipcode", '');
                component.set("v.smartyCountry", '');
            }
            helper.updateCheckboxes(component, event, helper);
        });
        $A.enqueueAction(action);
	},
    saveLeadAddress: function(component, event, helper) {
        component.set("v.showSpinner", true);
        var action = component.get("c.saveAddressForLead");
        var streetSelect = component.get("v.streetSelect");
        var citySelect = component.get("v.citySelect");
        var stateSelect = component.get("v.stateSelect");
        var zipcodeSelect = component.get("v.zipcodeSelect");
        var countrySelect = component.get("v.countrySelect");
        action.setParams({
            leadId: component.get("v.recordId"),
            street: streetSelect ? component.get("v.smartyStreet") : component.get("v.street"), 
            street2: '', 
            city:  citySelect ? component.get("v.smartyCity") : component.get("v.city"), 
            state:  stateSelect ? component.get("v.smartyState") : component.get("v.state"), 
            zipCode:  zipcodeSelect ? component.get("v.smartyZipcode") : component.get("v.zipcode"), 
            country:  countrySelect ? component.get("v.smartyCountry") : component.get("v.country"), 
            validationStatus: component.get("v.validationStatus")
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            component.set("v.showSpinner", false);
            if (state === "SUCCESS") {
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    title : 'Success',
                    message: 'Address updated successfully!',
                    duration:'4000',
                    key: 'info_alt',
                    type: 'success',
                    mode: 'dismissible'
                });
                toastEvent.fire();
                $A.get("e.force:closeQuickAction").fire();
                $A.get('e.force:refreshView').fire();
            }
        });
        $A.enqueueAction(action);
    },
    onKeepOriginalAndClose: function(component, event, helper) {
        component.set("v.showSpinner", true);
        var action = component.get("c.saveLeadWithValidationStatus");
        action.setParams({
            leadId: component.get("v.recordId"),
            validationStatus: component.get("v.validationStatus")
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            component.set("v.showSpinner", false);
            $A.get("e.force:closeQuickAction").fire();
            $A.get('e.force:refreshView').fire();
        });
        $A.enqueueAction(action);
    },
    updateCheckboxes: function(component, event, helper) {
        var streetSmarty = component.get("v.smartyStreet").toLowerCase();
        var citySmarty = component.get("v.smartyCity").toLowerCase();
        var stateSmarty = component.get("v.smartyState").toLowerCase();
        var zipCodeSmarty = component.get("v.smartyZipcode").toLowerCase();
        var countrySmarty = component.get("v.smartyCountry").toLowerCase();
        var street = component.get("v.street").toLowerCase();
        var city = component.get("v.city").toLowerCase();
        var state = component.get("v.state").toLowerCase();
        var zipCode = component.get("v.zipcode").toLowerCase();
        var country = component.get("v.country").toLowerCase();
        component.set("v.streetSelect", streetSmarty == street);
        component.set("v.citySelect", citySmarty == city);
        component.set("v.stateSelect", stateSmarty == state);
        component.set("v.zipcodeSelect", zipCodeSmarty == zipCode);
        component.set("v.countrySelect", countrySmarty == country);
        component.set("v.streetReadonly", streetSmarty == street);
        component.set("v.cityReadonly", citySmarty == city);
        component.set("v.stateReadonly", stateSmarty == state);
        component.set("v.zipcodeReadonly", zipCodeSmarty == zipCode);
        component.set("v.countryReadonly", countrySmarty == country);
    }
})
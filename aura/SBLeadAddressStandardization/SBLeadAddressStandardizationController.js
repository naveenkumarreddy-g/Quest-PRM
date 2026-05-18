({
    init : function(component, event, helper) {
        helper.getLeadAddressDetails(component, event, helper);
    },
    onCancelClick: function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    },
    onStandardizeClick: function(component, event, helper) {
        helper.standardizeAddress(component, event, helper);
    },
    onSaveAndCloseClick: function(component, event, helper) {
        component.set("v.OptionSelected", "Continue");
        helper.saveLeadAddress(component, event, helper);
    },
    onKeepOriginalAndClose: function(component, event, helper) {
        component.set("v.OptionSelected", "Close");
        helper.onKeepOriginalAndClose(component, event, helper);
    },
    handleCheckboxChange: function(component, event, helper) {
        var isChecked = event.getSource().get('v.checked');
        var nameValue = event.getSource().get('v.name');
        component.set("v."+nameValue, isChecked);
        if(nameValue == 'selectAll'){
            var streetReadonly = component.get("v.streetReadonly");
            var cityReadonly = component.get("v.cityReadonly");
            var stateReadonly = component.get("v.stateReadonly");
            var zipcodeReadonly = component.get("v.zipcodeReadonly");
            var countryReadonly = component.get("v.countryReadonly");
            if(!streetReadonly){component.set("v.streetSelect", isChecked);}
            if(!cityReadonly){component.set("v.citySelect", isChecked);}
            if(!stateReadonly){component.set("v.stateSelect", isChecked);}
            if(!zipcodeReadonly){component.set("v.zipcodeSelect", isChecked);}
            if(!countryReadonly){component.set("v.countrySelect", isChecked);}
        }else if(!isChecked){
            component.set("v.selectAll", false);
        }
    }
})
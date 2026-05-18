({
    doInit: function(component, event, helper) {
        let evalWrapperMap = new Map();
        let evalWrappers = component.get("v.evals");
        if(evalWrappers.length){
            console.log('evalWrappers.length' + evalWrappers.length);
            //Initialize the Map<SerialNumber,array[entitlementIds]>
            evalWrappers.forEach(item => {
                console.log('evalWrappers forEach item' + item);
                console.log('evalWrappers forEach serialnumber' + item.entSerialNumber);
                evalWrapperMap.set(item.entSerialNumber, []);
            });
            component.set("v.evalsConverted", evalWrapperMap);
            component.set('v.originalEvals',evalWrappers);
        }else{
            component.set('v.NoEval', true);
        }
    },
    hideModal : function (component, event, helper) {
        var compEvent = component.getEvent("evalConversionDestroyEvent");
        compEvent.fire();
        $A.get("e.force:closeQuickAction").fire();
    },
    handleCheckboxChange : function (component, event, helper) {
        let evalsConverted = component.get("v.evalsConverted");
        var selectedItem = event.getSource();// this will give current element
        var selectedSubKey = selectedItem.get("v.name");
        var checked = selectedItem.get("v.checked");
        var selectedRow = document.getElementById(selectedSubKey);
        var selectedEntitlementId = selectedRow.getAttribute("data-selectedEntitlementId");
        var selectedSerialNo = selectedRow.getAttribute("data-selectedSerialNumber");
        var hideNewQuoteBtn = component.get("v.hideNewQuoteBtn");

        if (checked) {
            //disable the Create quote button dynamically
            if (!hideNewQuoteBtn) {
                component.set("v.hideNewQuoteBtn", true);
            }
            var errorThrown = false;
            for (let [key, value] of evalsConverted.entries()) {
                console.log(' key ', key, ' value ', value);
                //Allow only one serial number entitlements for conversion
                if(value != null && key !== selectedSerialNo && !value.includes(selectedEntitlementId) && value.length >0){
                    helper.showToast(component, "Error", "Error", "Eval Conversion is supported for one serial number at any given time");
                    //Uncheck the current input field after throwing the error
                    selectedItem.set("v.checked",false);
                    errorThrown = true;
                }
            }
            //Add the checked entitlement from the array
            if(!evalsConverted.get(selectedSerialNo).includes(selectedEntitlementId) && !errorThrown){
                evalsConverted.get(selectedSerialNo).push(selectedEntitlementId);
            }
        } else {
            //enable the Create quote button dynamically
            if (hideNewQuoteBtn) {
                component.set("v.hideNewQuoteBtn", false);
            }
            const index = evalsConverted.get(selectedSerialNo).indexOf(selectedEntitlementId);
            //remove the unchecked entitlement from the array
            if (index > -1) {
                evalsConverted.get(selectedSerialNo).splice(index, 1);
            }
        }
        component.set("v.evalsConverted", evalsConverted);
    },
    handleSelectedEntitlements: function (component, event, helper) {
        var clickedButton = event.currentTarget;// this will give current element
        var selectedSerialNumber = clickedButton.getAttribute('data-selectedId');
        let evalsConverted = component.get("v.evalsConverted");
        var selectedEvals = evalsConverted.get(selectedSerialNumber);
        if (selectedEvals.length > 0) {
            component.set("v.selectedEntitlements", selectedEvals);
            helper.createNewQuote(component, event, helper);
        } else {
            helper.showToast(component, "Error", "Error", "No Evals selected for conversion");
        }
    },
    createNewQuote: function (component, event, helper) {
        helper.createNewQuote(component, event, helper);
    },
    
    handleEvalSearch: function (component, event, helper) {
        var queryTerm = component.find('evalSearch').get('v.value');
        var cmpEvent = component.getEvent("evalConversionSearchEvent");
        cmpEvent.setParams(
            {
                "searchTerm" : queryTerm
            }
        );
        cmpEvent.fire();
    },
    handleEvalChangeSearch: function (component, event, helper) {
        var queryTerm = component.find('evalSearch').get('v.value');
        if(queryTerm != ''){
            return;
        }
        helper.showSpinner(component, event, helper);
        var cmpEvent = component.getEvent("evalConversionSearchEvent");
        cmpEvent.setParams(
            {
                "searchTerm" : queryTerm
            }
        );
        cmpEvent.fire();  
    },
    handleEvalRecordChange: function (component, event, helper) {
        let evalWrapperMap = new Map();
        let evalWrappers = component.get("v.evals");
        console.log('evalWrappers.length' + evalWrappers.length);
        //Initialize the Map<SerialNumber,array[entitlementIds]>
        evalWrappers.forEach(item => {
            console.log('evalWrappers forEach item' + item);
            console.log('evalWrappers forEach serialnumber' + item.entSerialNumber);
            evalWrapperMap.set(item.entSerialNumber, []);
        });
        component.set("v.evalsConverted", evalWrapperMap);
        component.set('v.originalEvals',evalWrappers);
        if(evalWrappers.length){
            component.set('v.NoEval', false);
        }else{
            component.set('v.NoEval', true);
        }
        helper.hideSpinner(component, event, helper);
    },
    handleSearchKeyUp: function (component, event, helper) {
        var queryTerm = component.find('evalSearch').get('v.value');
        var isEnterKey = event.keyCode === 13;
        if( !isEnterKey){
            return;
        }
        helper.showSpinner(component, event, helper);
        var cmpEvent = component.getEvent("evalConversionSearchEvent");
        cmpEvent.setParams(
            {
                "searchTerm" : queryTerm
            }
        );
        cmpEvent.fire();  
    }
});
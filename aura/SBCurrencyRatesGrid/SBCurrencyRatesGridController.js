/**
 * Created by hmudunuri on 7/26/20.
 */

({
    init: function (cmp, event, helper) {
        var actions = [
            { label: 'Edit', name: 'edit' },
            { label: 'Delete', name: 'delete' }
        ];
        cmp.set('v.mycolumns', [
            {type: "button-icon",
                fixedWidth: 40,
                typeAttributes: {
                    iconName: 'action:add_relationship',
                    name: 'view',
                    title: 'Edit',
                    variant: 'container',
                    alternativeText: 'View Details',
                    disabled: false
                }},
            //{ label: 'Price List', fieldName: 'Target_Price_Book__c', type: 'text',sortable:true},
            { label: 'Source Currency', fieldName: 'Source_Currency_Code__c', type: 'text',sortable:true},
            { label: 'Target Currency', fieldName: 'Target_Currency_Code__c', type: 'text',sortable:true},
            { label: 'Conversion Rate', fieldName: 'Conversion_Rate__c', type: 'double',sortable:true},
            { label: 'Effective Start Date', fieldName: 'Effective_Start_Date__c', type: 'date',sortable:true},
            { label: 'Effective End Date', fieldName: 'Effective_End_Date__c', type: 'date',sortable:true},
            { label: 'Is Active', fieldName: 'IsActive__c', type: 'boolean',sortable:true},
            { type: 'action', typeAttributes: { rowActions: actions } }
        ]);
        helper.getData(cmp);
    },
    // Client-side controller called by the onsort event handler
    updateColumnSorting: function (cmp, event, helper) {
        var fieldName = event.getParam('fieldName');
        var sortDirection = event.getParam('sortDirection');
        // assign the latest attribute with the sorted column fieldName and sorted direction
        cmp.set("v.sortedBy", fieldName);
        cmp.set("v.sortedDirection", sortDirection);
        helper.sortData(cmp, fieldName, sortDirection);
    },
    handleChildRowAction :  function (cmp, event, helper){
        var action = event.getParam('action');
        var row = event.getParam('row');
        var recordId = row.Id;
        var action = event.getParam('action');
        var row = event.getParam('row');
        var recordId = row.Id;
        switch (action.name) {
            case 'Delete Child':
                var action1 = cmp.get("c.deleteCurrencyRateEntry");
                action1.setParams({"recordId" : recordId});
                action1.setCallback(this, function(response) {
                    var state = response.getState();
                    //$A.get('e.force:refreshView').fire();
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "type": 'success',
                        "message": "The record has been delete successfully."
                    });
                    toastEvent.fire();
                    helper.getChildData(cmp,row['Currency_Rate__r'].Id);
                });
                $A.enqueueAction(action1);
                break;
        }
    },
    handleRowAction: function (cmp, event, helper) {
        var action = event.getParam('action');
        var row = event.getParam('row');
        var recordId = row.Id;
        switch (action.name) {
            case 'edit':
                cmp.set('v.currencyRateId', recordId);
                cmp.set('v.objectApiName', 'Currency_Rate__c');
                cmp.set('v.isEditModalOpen', true);
                break;
            case 'delete':

                var action = cmp.get("c.deleteCurrencyRate");
                action.setParams({"recordId" : recordId});
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    var toastEvent = $A.get("e.force:showToast");
                    toastEvent.setParams({
                        "title": "Success!",
                        "type": 'success',
                        "message": "The record has been delete successfully."
                    });
                    toastEvent.fire();
                    helper.getData(cmp);

                });
                $A.enqueueAction(action);
                break;

            case 'view':
                cmp.set('v.currencyRateId', recordId);
                cmp.set('v.isViewModalOpen', true);
                var actions = [
                    { label: 'Edit', name: 'edit' },
                    { label: 'Delete', name: 'delete' }
                ];
                cmp.set('v.myChildColumns', [
                    { label: 'Name', fieldName: 'Name', type: 'text',sortable:true},
                    { label: 'Currency Rate', fieldName: 'Currency_Rate__c', type: 'text',sortable:true},
                    { label: 'Price Book', fieldName: 'Price_Book__c', type: 'double',sortable:true},
                    //{ type: 'action', typeAttributes: { rowActions: actions } },
                    {type: "button-icon",
                        fixedWidth: 40,
                        typeAttributes: {
                            iconName: 'action:delete',
                            name: 'Delete Child',
                            title: 'Delete Child',
                            variant: 'container',
                            alternativeText: 'Delete Child',
                            disabled: false
                        }}
                ]);
                helper.getChildData(cmp,recordId);
                break;
            case  'Delete Child':
        
                break;
        }
    },
    closeModel : function (cmp, event, helper){
        cmp.set('v.isEditModalOpen', false);
        var objName = cmp.get('v.objectApiName');
        if(objName == 'Currency_Rate_Entry__c'){
            cmp.set('v.isViewModalOpen', true);
            helper.getChildData(cmp, cmp.get('v.currencyRateId'));
        }
    },
    onSuccess : function(cmp, event, helper) {
        cmp.set('v.isEditModalOpen', false);
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "type": 'success',
            "message": "The record has been created successfully."
        });
        toastEvent.fire(); 
        var objName = cmp.get('v.objectApiName');
        if(objName == 'Currency_Rate_Entry__c'){
            cmp.set('v.isViewModalOpen', true);
            helper.getChildData(cmp, cmp.get('v.currencyRateId'));
        }else{
        	helper.getData(cmp);
        }
    },
    handleViewModalCancel :function(cmp, event, helper){
        cmp.set('v.isViewModalOpen', false);
    },
    handleSaveEdition: function (cmp, event, helper) {
        var draftValues = event.getParam('draftValues');
        console.log(draftValues);
        var action = cmp.get("c.updateCurrencyRates");
        action.setParams({"currencyRates" : draftValues});
        action.setCallback(this, function(response) {
            var state = response.getState();
            //$A.get('e.force:refreshView').fire();

        });
        $A.enqueueAction(action);

    },
    handleChildSaveEdition: function (cmp, event, helper) {
        var draftValues = event.getParam('draftValues');
        console.log(draftValues);
        var action = cmp.get("c.updateCurrencyRateEntries");
        action.setParams({"currencyRateEntries" : draftValues});
        action.setCallback(this, function(response) {
            var state = response.getState();
            //$A.get('e.force:refreshView').fire();

        });
        $A.enqueueAction(action);

    },
    createNewRates: function (cmp, event, helper) {
        cmp.set('v.objectApiName', 'Currency_Rate__c');
        cmp.set('v.isEditModalOpen', true);
    },
    createNewRateEntries: function (cmp, event, helper) {
        cmp.set('v.objectApiName', 'Currency_Rate_Entry__c');
        cmp.set('v.isEditModalOpen', true);
        cmp.set('v.isViewModalOpen', false);
    },
    // function automatic called by aura:waiting event
    showSpinner: function(component, event, helper) {
        // make Spinner attribute true for displaying loading spinner
        component.set("v.spinner", true);
    },

    // function automatic called by aura:doneWaiting event
    hideSpinner : function(component,event,helper){
        // make Spinner attribute to false for hiding loading spinner
        component.set("v.spinner", false);
    },
    onHandleRateEntrySubmit: function(component,event,helper){
        event.preventDefault();
        let fields = event.getParam('fields');
        console.log(JSON.stringify(fields));
        debugger;
        component.set('v.isModalSpinner', true);
        let reqData = JSON.stringify({
            "priceBook" : fields['Price_Book__c'],
            "currencyRate" : fields['Currency_Rate__c']
        });
        helper.validateRateEntry(component, reqData, function(res){
            //Callback logic
            if(res.success && res.isValidate){
                component.find('rateEntryRecordCreateForm').submit(fields);
            } else if(res.success && !res.isValidate){
                helper.showToast('Error!', 'error', res.message);
            } else {
                //Error Validation
            }
            component.set('v.isModalSpinner', false);
        });
    }
});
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
            //{ label: 'Name', fieldName: 'Name', type: 'text',sortable:true},
            { label: 'Rank', fieldName: 'Rank__c', type: 'double',sortable:true},
            { label: 'Rule Name', fieldName: 'Rule_Name__c', type: 'text',sortable:true},
            { label: 'Operator', fieldName: 'Discount_Operator__c', type: 'text',sortable:true},
            { label: 'Discount / Uplift', fieldName: 'Discount_Uplift__c', type: 'text',sortable:true},
            { label: 'Type', fieldName: 'Discount_Type__c', type: 'text',sortable:true},
            { label: 'Product Attribute', fieldName: 'Product_Attribute__c', type: 'text',sortable:true},
            { label: 'Value', fieldName: 'Value__c', type: 'text',sortable:true},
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
    handleRowAction: function (cmp, event, helper) {
        var action = event.getParam('action');
        var row = event.getParam('row');
        var recordId = row.Id;
        switch (action.name) {
            case 'edit':
                cmp.set('v.priceRuleId', recordId);
                cmp.set('v.objectApiName', 'Price_Copy_Rule__c');
                cmp.set('v.isEditModalOpen', true);
               
                break;
            case 'delete':
                var action = cmp.get("c.deletePriceCopyRule");
                action.setParams({"recordId" : recordId});
                action.setCallback(this, function(response) {
                    var state = response.getState();
                    //$A.get('e.force:refreshView').fire();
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
               /* var rows = cmp.get('v.data');
                var rowIndex = rows.indexOf(row);
                console.log('rowIndex'+rowIndex);
                console.log('rowIndex row'+rows[rowIndex].Id);
                var deleteAct = cmp.get("c.deleteBooks");
                deleteAct.setParams({ ids : rows[rowIndex].Id });
                $A.enqueueAction(deleteAct);
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "title": "Success!",
                    "message": "The record has been delete successfully."
                });
                toastEvent.fire();
                rows.splice(rowIndex, 1);
                cmp.set('v.data', rows); */
                break;

            case 'view':
                cmp.set('v.isViewModalOpen', true);
                cmp.set('v.priceRuleId', recordId);
                var actions = [
                    { label: 'Edit', name: 'edit' },
                    { label: 'Delete', name: 'delete' }
                ];
                cmp.set('v.myChildColumns', [
                    { label: 'Name', fieldName: 'Name', type: 'text',sortable:true},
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
        }
    },
    handleChildRowAction :  function (cmp, event, helper){
        var action = event.getParam('action');
        var row = event.getParam('row');
        var recordId = row.Id;
        var action = event.getParam('action');
        var row = event.getParam('row');
        console.log(JSON.stringify(row));
        var recordId = row.Id;
        switch (action.name) {
            case 'Delete Child':
                var action1 = cmp.get("c.deletePriceCopyEntry");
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
                    helper.getChildData(cmp,row['Price_Copy_Rule__c']);
                });
                $A.enqueueAction(action1);
                break;
        }
    },
    closeModel : function (cmp, event, helper){
        cmp.set('v.isEditModalOpen', false);
    },
    onSuccess : function(cmp, event, helper) {
        
        var isEditModal = cmp.get('v.isEditModalOpen');
        cmp.set('v.isEditModalOpen', false);

        let msg = 'The record has been Created successfully.';
        if(isEditModal){
            msg = 'The record has been Updated successfully.';
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "type": 'success',
            "message": msg
        });
        toastEvent.fire();
        var objName = cmp.get('v.objectApiName');
        if(objName == 'Price_Copy_Entry__c'){
            cmp.set('v.isViewModalOpen', true);
            helper.getChildData(cmp, cmp.get('v.priceRuleId'));
        }else{
        	helper.getData(cmp);
        }
    },
    handleViewModalCancel :function(cmp, event, helper){
        cmp.set('v.isViewModalOpen', false);
    },
    handleViewModalCancel :function(cmp, event, helper){
        cmp.set('v.isViewModalOpen', false);
    },
    handleSaveEdition: function (cmp, event, helper) {
        var draftValues = event.getParam('draftValues');
        console.log(draftValues);
        var action = cmp.get("c.updatePriceRules");
        action.setParams({"priceCopyRules" : draftValues});
        action.setCallback(this, function(response) {
            var state = response.getState();
            //$A.get('e.force:refreshView').fire();

        });
        $A.enqueueAction(action);

    },
    handleChildSaveEdition: function (cmp, event, helper) {
        var draftValues = event.getParam('draftValues');
        console.log(draftValues);
        var action = cmp.get("c.updatePriceCopyEntries");
        action.setParams({"priceCopyEntries" : draftValues});
        action.setCallback(this, function(response) {
            var state = response.getState();
            //$A.get('e.force:refreshView').fire();

        });
        $A.enqueueAction(action);

    },
    //Handle Price Copy Rule Object record submit
    onHandleSubmit: function (cmp, event, helper) {
        event.preventDefault();
        let fields = event.getParam('fields');
        var valueNullAttributes = ['Entire Pricelist', 'All Intl Uplift'];
        debugger;
        //Validating for null values
        if($A.util.isUndefinedOrNull(fields['Value__c']) && 
          valueNullAttributes.indexOf(fields['Product_Attribute__c']) < 0){
            helper.showToast('Error!', 'error', 'Value is missing!');
        } else {
            cmp.set('v.isModalSpinner', true);
            let reqData = JSON.stringify({
                "productAttribute" : fields['Product_Attribute__c'],
                "value" : fields['Value__c']
            });
            helper.validatePriceRuleValue(cmp, reqData, function(res){
                //Callback logic
                if(res.success && res.isValidate){
                    cmp.find('priceRuleRecordForm').submit(fields);
                } else if(res.success && !res.isValidate){
                    helper.showToast('Error!', 'error', 'Entered value is not part of the ' + res.attribute);
                } else {
                    //Error Validation
                }
                cmp.set('v.isModalSpinner', false);
            });
        }
    },
    createNewPriceCopyRule: function (cmp, event, helper) {
        cmp.set('v.objectApiName', 'Price_Copy_Rule__c');
        cmp.set('v.isEditModalOpen', true);
        cmp.set('v.priceRuleId', '');
    },
    createNewPriceRateEntries: function (cmp, event, helper) {
        cmp.set('v.objectApiName', 'Price_Copy_Entry__c');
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
    }
});
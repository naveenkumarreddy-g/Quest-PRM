/**
 * Created by Rajesh Mudunuri on 4/29/20.
 */

({
    doInit: function (cmp, event, helper) {
        cmp.set('v.gridColumns', [
            {label: 'Account Name', fieldName: 'columnA', type: 'text'},
            {label: 'Account Owner', fieldName: 'columnB', type: 'text'},
            {label: 'Billing City', fieldName: 'columnC', type: 'text'}
        ]);
        helper.getData(cmp);
        //cmp.set('v.actionType','MultiContractRenewal');
        //cmp.set('v.showContractSelection',true);
    },

    handleRowToggle: function(cmp, event, helper) { 
        // the new expanded state for this row
        var isExpanded = event.getParam('isExpanded');
        // does the component have children content for this row already?
        var hasChildrenContent = event.getParam('hasChildrenContent');
        // the complete row data
        var row = event.getParam('row');
        // recordId for the current row
        var rowId = row.id;
        // root account Id
        var rootId = row.rootId;
        // if hasChildrenContent is false then we need to react and add children
        if (hasChildrenContent === false && isExpanded === true) {
            // Only expand for child accounts and ignore contract expansion
            if(rowId !== undefined && rowId !== null && rowId.startsWith("001")){
                cmp.set('v.isLoading', true);
                helper.getNestedData(cmp,rowId,rootId);
            }
        }
    },
    handleSelected : function (cmp, event, helper) {
        var actionType = cmp.get("v.actionType");
        var selectedRows = cmp.find("treegrid_async").getSelectedRows();
        var contracts = [];
        // fetching only contracts into an array
        selectedRows.forEach(item => {
            console.log('forEach item' + item);
            if(!contracts.includes(item) && item.id !== undefined && item.id !== null && item.id.startsWith("800")){
                contracts.push(item);
            }
        });
        cmp.set('v.selectedFinalRows',selectedRows);
        cmp.set('v.selectedContracts',contracts);

        if(actionType === 'MultiContractRenewal'){
            cmp.set('v.showContractSelection',true);
        }else if(actionType === 'ContractConsolidation'){
            cmp.set('v.showContractConsolidation',true); 
        }
    },
    handleContractSelectionDestroyEvent: function(component, event, helper){
        component.set('v.showContractSelection', false);
    },
    handleUltimateParentNavigation : function (cmp, event, helper) {
        var treeWrap = cmp.get("v.treeDataWrapper");
        var knownUltimateParent = treeWrap.knownUltimateParent;
        var ultimateParentId = cmp.get("v.ultimateParentId");
        if(ultimateParentId && ultimateParentId !== null && ultimateParentId !== undefined){
            helper.navigateToRecord(cmp,ultimateParentId);
        }else{
            helper.getUltimateParentId(cmp,knownUltimateParent);
        }
    },
    getSelectedRow:function (cmp, event, helper) {
        var selectedRows = event.getParam('selectedRows');
        var finalrows = [];
        selectedRows.forEach(function (row) {
            if(row !== null && row !== undefined && !row.id.startsWith("800") ){
                helper.showToast(cmp, "Error", "Error", "Only Contracts can be selected for renewals");
            }else{
                finalrows.push(row.name);
            }
        });
        // resetting the grid selection after error
        cmp.set("v.selectedRows",finalrows);
    }
});
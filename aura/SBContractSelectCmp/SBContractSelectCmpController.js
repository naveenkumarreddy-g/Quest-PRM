/**
 * Created by hmudunuri on 4/29/20.
 */

({
    doInit: function (cmp, event, helper) {
        helper.getCurrentAccountDetails(cmp);
    },
    handleChange: function (cmp, event) {
        var changeValue = event.getParam("value");
        cmp.set("v.masterContract", changeValue);
    },
    openModel: function (cmp, event, helper) {
        // Set isModalOpen attribute to true
        cmp.set("v.isModalOpen", true);
    },

    closeModel: function (cmp, event, helper) {
        // Set isModalOpen attribute to false
        cmp.set("v.isModalOpen", false);
        var compEvent = cmp.getEvent("contractSelectionDestroyEvent");
        compEvent.fire();
    },

    submitDetails: function (cmp, event, helper) {
        // Set isModalOpen attribute to false
        //Add your code to call apex method or do some processing
        var selectedRows = cmp.get("v.selectedFinalRows");
        var selectedContracts = cmp.get("v.selectedContracts");
        //var masterContract = cmp.get("v.masterContract");
        var masterContract = cmp.find("ContractsAuraId").get("v.value");
        //debugger;
        // building the JSON based on AccountTree apex class properties as keys for easy retrieval
        var selectedRowsJsonString = helper.buildJsonFromArray(selectedRows);
        var selectedContractsJsonString = helper.buildJsonFromArray(selectedContracts);
        //debugger;
        helper.renewContracts(cmp, selectedRowsJsonString, selectedContractsJsonString, masterContract);
    },
    hideSpinner: function (cmp, event, helper) {
       // cmp.set('v.showSpinner', false);
    },
    showSpinner: function (cmp, event, helper) {
       // cmp.set('v.showSpinner', true);
    },
    onDateChange: function (cmp, event, helper) {

    },
    onScriptsLoaded: function(cmp, event, helper) {
        console.log('Scripts initialized');
        // populate values for radio group and initial input date
        var radioGrpValues = helper.populateInitialData(cmp);
        // set data to radio group
        cmp.set("v.optionsList", radioGrpValues);
    },
    mergeAndRenew: function(cmp, event, helper) {
        //Add your code to call apex method or do some processing
        var selectedRows = cmp.get("v.selectedFinalRows");
        var selectedContracts = cmp.get("v.selectedContracts");
        //var masterContract = cmp.get("v.masterContract");
        var masterContract = cmp.find("ContractsAuraId").get("v.value");
        //debugger;
        // building the JSON based on AccountTree apex class properties as keys for easy retrieval
        var selectedRowsJsonString = helper.buildJsonFromArray(selectedRows);
        var selectedContractsJsonString = helper.buildJsonFromArray(selectedContracts);
        cmp.set("v.isSubMerge",true);
        helper.validateMergeContracts(cmp, selectedRowsJsonString, selectedContractsJsonString, masterContract); 
    }
});
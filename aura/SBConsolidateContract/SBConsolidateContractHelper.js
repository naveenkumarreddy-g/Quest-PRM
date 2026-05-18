/**
 * Created by hmudunuri on 11/30/20.
 */

({
    getCurrentAccountDetails: function (cmp) { 
        var currentOpptyAccountId = cmp.get("v.oppAccountId");
        var action = cmp.get("c.getCurrentAccountWrapper");
        action.setParams({
            currentAccId : currentOpptyAccountId
        });

        var _self = this;
        action.setCallback(this, function (response) {
            var state = response.getState();
            cmp.set("v.showSpinner", false);
            console.log('Multi contract response %o', response.getReturnValue());
            if (state === "SUCCESS") {
                var data = response.getReturnValue();
                var opts = [];
                var FinalOpts = this.fetchAccountData(cmp.get("v.gridData"), opts, cmp);
                var currentAccountIndex;
                var hasCurrentIndex = false;
                var counter = 0;
                FinalOpts.forEach(function (option) {
                    ;                   if(option.value === currentOpptyAccountId){
                        hasCurrentIndex = true
                        currentAccountIndex = counter;
                    }
                    counter++;
                });
                if(hasCurrentIndex === false){
                    FinalOpts.push(
                        {value: data.currentAccountId, label: data.site}
                    );
                    var secondCounter = 0;
                    FinalOpts.forEach(function (option) {
                        if(option.value === currentOpptyAccountId){
                            currentAccountIndex = secondCounter;
                        }
                        secondCounter++;
                    });
                }
                cmp.set("v.options", FinalOpts);
                // needed to set the default after the initial picklist data load
                // need set timeout for the rendering to complete and re-render
                window.setTimeout(
                    $A.getCallback(function () {
                        // Now set our preferred default value
                        cmp.find("accountSelectId").set("v.value", FinalOpts[currentAccountIndex].value ); //currentOpptyAccountId
                    }));
                cmp.set("v.showSpinner", false);
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);  
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },
    consolidateContracts: function (cmp, selectedRows, selectedContracts, masterContract) {
        var action = cmp.get("c.consolidateMultipleContracts");
        var startDate = cmp.get("v.startDate");
        var masterstartDate = cmp.find("startDateId").get("v.value");
        var masterAccount = cmp.find("accountSelectId").get("v.value");
        console.log('masterstartDate type of'+typeof masterstartDate);
        cmp.set("v.showSpinner",true);
        action.setParams({
            selectedRows: selectedRows,
            selectedContracts: selectedContracts,
            masterContract: masterContract,
            selectedMasterAccount: masterAccount,
            selectedStartDate : startDate,
            opportunityId : cmp.get("v.recordId")
        });

        var _self = this;
        action.setCallback(this, function (response) {
            var state = response.getState();
            //cmp.set("v.showSpinner", false);
            console.log('Multi contract response %o', response.getReturnValue());
            if (state === "SUCCESS") {
                var renewContractInfo = response.getReturnValue();
                var renewContractJson = JSON.parse(renewContractInfo);
                _self.createConsolidateQuote(cmp, renewContractJson);
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    createConsolidateQuote: function (cmp, renewContractJson) {
        var action = cmp.get("c.createConsolidatedQuote");
        action.setParams({
            opportunityId : cmp.get("v.recordId"),
            startDate : cmp.get("v.startDate"),
            endDate : cmp.get("v.endDate") 
        });
        var _self = this;
        action.setCallback(this, function (response) {
            var state = response.getState();
            //cmp.set("v.showSpinner", false);
            console.log('Multi contract response %o', response.getReturnValue());
            if (state === "SUCCESS") {
                var quoteId = response.getReturnValue();
                _self.terminateContracts(cmp, renewContractJson, quoteId);
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    terminateContracts: function (cmp, renewContractJson, quoteId) {
        var action = cmp.get("c.queueContractsToTerminate");
        var startDate = cmp.get("v.startDate");
        var endDate = cmp.get("v.endDate");

        action.setParams({
            quoteId : quoteId,
            contractIds : renewContractJson.contractIds,
            startDate : startDate,
            endDate : endDate

        });
        var _self = this;
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var jobId = response.getReturnValue();
                if(jobId){
                   this.showSuccess(cmp, "Consolidation Job Queued Successfully. An email will be sent once the Quote is ready");
                }
                // Close the action panel
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
                /*    var quoteId = response.getReturnValue();
                    //_self.buildExtensionQuote(cmp, quoteId);
                    cmp.find("navigation")
                        .navigate({
                            "type" : "standard__recordPage",
                            "attributes": {
                                "recordId"      : quoteId,
                                "actionName"    : "view"   //clone, edit, view
                            }
                        }, true); */
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                // Close the action panel
                var dismissActionPanel = $A.get("e.force:closeQuickAction");
                dismissActionPanel.fire();
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    buildExtensionQuote: function (cmp, quoteId) {
        var action = cmp.get("c.queueContractsToTerminate");
        action.setParams({
            quoteId : quoteId
        });
        var _self = this;
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var resp = response.getReturnValue();
                //var quoteId =
                cmp.find("navigation")
                    .navigate({
                        "type" : "standard__recordPage",
                        "attributes": {
                            "recordId"      : resp,
                            "actionName"    : "view"   //clone, edit, view
                        }
                    }, true);
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    buildJsonFromArray: function (selectedRows) {
        var selectedRowsJsonArray = [];
        selectedRows.forEach(function (column) {
            var selectedRowsJson = {};
            var columnName = 'name';
            selectedRowsJson[columnName] = column.name + column.id;
            var columnId = 'id';
            selectedRowsJson[columnId] = column.id;
            var columnA = 'columnA';
            selectedRowsJson[columnA] = column.columnA;
            var columnB = 'columnB';
            selectedRowsJson[columnB] = column.columnB;
            var columnC = 'columnC';
            selectedRowsJson[columnC] = column.columnC;
            var rootId = 'rootId';
            selectedRowsJson[rootId] = column.rootId;
            var nodes = 'nodes';
            selectedRowsJson[nodes] = null;
            selectedRowsJsonArray.push(selectedRowsJson);
        });
        var selectedRowsJsonString = JSON.stringify(selectedRowsJsonArray);
        return selectedRowsJsonString;
    },
    handleSpinnerTextDynamically: function (cmp, textBody) {
        $A.createComponents(
            [
                ['aura:html',
                    {
                        tag: 'div',
                        body: textBody
                    }
                ]
            ],
            function (components, status) {
                if (status === 'SUCCESS') {
                    var paragraphElement = components[0];
                    var spinnerTextDiv = cmp.find('spinnerTextDiv').get('v.body');
                    spinnerTextDiv.push(paragraphElement);
                    cmp.find('spinnerTextDiv').set('v.body', spinnerTextDiv);
                }
            }
        );
    },
    populateInitialData: function (cmp) {
        var values = [];
        var contracts = cmp.get("v.selectedContracts");
        var contractIds = [];
        var selectedRowsJsonArray = [];
        contracts.forEach(item => {
            contractIds.push(item.id);
            var selectedRowsJson = {};
            var columnId = 'id';
            selectedRowsJson[columnId] = item.id;
            var rootId = 'defaultValue';
            selectedRowsJson[rootId] = item.id + ',' + item.rootId; // setting default value key
            selectedRowsJsonArray.push(selectedRowsJson);
            // pushing data to radio group
            values.push({
                class: 'optionClass',
                label: item.columnA + ' ' + item.columnB + ' ' + item.columnC,
                value: item.id + ',' + item.rootId
            });

        });
        var selectedRowsJsonString = JSON.stringify(selectedRowsJsonArray);
        this.getCoTermDates(cmp,contractIds,selectedRowsJsonString);
        return values;
    },

    getCoTermDates: function(cmp,contractIds,selectedRowsJsonString){
        var action = cmp.get('c.getCoTermEndDate');
        action.setParams({
            "contractIds" : contractIds,
            "selectedContracts":selectedRowsJsonString
        });
        action.setCallback(this, function(a){
            var state = a.getState(); // get the response state
            if(state == 'SUCCESS') {
                var response = a.getReturnValue();
                // setting the default date to today's date for contract termination
                cmp.set("v.startDate", response.startDate);
                cmp.set("v.endDate", response.endDate);

                // default radio group value
                cmp.set("v.value",response.defaultValue);
                console.log("response"+response);
                //debugger;
            } else if (state === "ERROR") {
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },
    fetchAccountData: function (currentData, opts, cmp) {
        for (var i in currentData) {
            var currentRow = currentData[i];
            //skipping contracts and subscriptions for traversing as we only need nested accounts
            if (currentRow !== null && currentRow.id !== null && currentRow.id.startsWith("001")) {
                // identifies child node key
                var hasChildNode = currentRow.hasOwnProperty('_children');
                if (currentRow !== null && typeof (currentRow) === "object") {
                    opts.push(
                        {value: currentRow.id, label: currentRow.columnA}
                    );
                    // Traversing the Json for the accountId
                    if (hasChildNode === true) {
                        //going one step down in the object tree if child nodes exists!!
                        this.fetchAccountData(currentRow._children, opts, cmp);
                    }
                }
            }
        }
        return opts;
    },
    handleErrors: function (errors) {
        // Configure error toast
        var toastParams = {
            title: "Error",
            message: "Unknown error", // Default error message
            type: "error"
        };
        // Pass the error message if any
        if (errors && Array.isArray(errors) && errors.length > 0) {
            toastParams.message = errors[0].message;
        }
        // Fire error toast
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams(toastParams);
        toastEvent.fire();
    },
    showSuccess : function(cmp, successMessage) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title : 'Success',
            message: successMessage,
            duration:' 5000',
            key: 'info_alt',
            type: 'success',
            mode: 'pester' 
        });
        toastEvent.fire();
    }
});
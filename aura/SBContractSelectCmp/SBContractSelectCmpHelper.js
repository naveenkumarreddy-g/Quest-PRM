/**
 * Created by hmudunuri on 4/29/20.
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

            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },
    renewContracts: function (cmp, selectedRows, selectedContracts, masterContract) {
        var action = cmp.get("c.renewMultipleContracts");
        var endDate = cmp.get("v.endDate");
        var masterEndDate = cmp.find("endDateId").get("v.value");
        var masterAccount = cmp.find("accountSelectId").get("v.value");
        console.log('masterEndDate type of'+typeof masterEndDate);
        cmp.set("v.showSpinner",true);
        action.setParams({
            selectedRows: selectedRows,
            selectedContracts: selectedContracts,
            masterContract: masterContract,
            selectedMasterAccount: masterAccount,
            selectedEndDate : endDate,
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
                _self.removeOLIForMasterContract(cmp, renewContractJson);
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    validateMergeContracts: function (cmp, selectedRows, selectedContracts, masterContract) {
        debugger;
        var action = cmp.get("c.validateMergeContracts");
        var endDate = cmp.get("v.endDate");
        var masterEndDate = cmp.find("endDateId").get("v.value");
        var masterAccount = cmp.find("accountSelectId").get("v.value");
        console.log('masterEndDate type of'+typeof masterEndDate);
        cmp.set("v.showSpinner",true);
        action.setParams({
            selectedRows: selectedRows,
            selectedContracts: selectedContracts,
            masterContract: masterContract,
            selectedMasterAccount: masterAccount,
            selectedEndDate : endDate,
            opportunityId : cmp.get("v.recordId")
        });
        var _self = this;
        action.setCallback(this, function (response) {
            var state = response.getState();
            console.log('Multi contract response %o', response.getReturnValue());
            if (state === "SUCCESS") {
                var renewContractInfo = response.getReturnValue();
                var isValidMerge = renewContractInfo.isValidMerge
                var isDifferentCurrency = renewContractInfo.isDifferentCurrency;
                var isValidPack = renewContractInfo.isValidPack;
                var renewContractJson = JSON.parse(renewContractInfo.contractJson);
                if(isDifferentCurrency){
                    this.handleValidations("Currencies associated with the Contracts selected do not match. System cannot create a Renewal Quote from these Contracts.");
                    cmp.set("v.showSpinner",false);
                }else if(!isValidPack){
                    this.handleValidations("Cannot consolidate Quote Lines from Contracts that don't have the same Pack components structure");
                    cmp.set("v.showSpinner",false);
                }
                else if(isValidMerge && isValidMerge === true){
                    _self.removeOLIForMasterContract(cmp, renewContractJson);
                }else{
                    this.handleValidations("Consolidation validation failed to find matching products to merge. Please ensure you have at least one matching product with the same end dates");
                    cmp.set("v.showSpinner",false);
                }
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);

                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    removeOLIForMasterContract: function (cmp, renewContractJson) {
        debugger;
        var action = cmp.get("c.removeOLIForMasterContract");
        console.log('SBContractSelectCmpHelper: removeOLIForMasterContract: renewContractJson %o', renewContractJson);
		var masterContractId = renewContractJson.masterContractId;
		var opportunityId = renewContractJson.opportunityId; 
		var rootAccountId = renewContractJson.rootAccountId; 
		var selectedEndDate = renewContractJson.selectedEndDate; 
		var finalSubscriptionsMapByIds = renewContractJson.finalSubscriptionsMapByIds;
        
        var _self = this;
       //	cmp.set("v.showSpinner", true); 
        action.setParams({
            masterContractId: masterContractId,
            rootAccountId: rootAccountId,
            opportunityId: opportunityId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            //cmp.set("v.showSpinner", false);
            console.log('Update Opty line items %o', response.getReturnValue());
            if (state === "SUCCESS") {
            	console.log('Update Opty line items successful %o', response.getReturnValue());
                _self.updateMasterContract(cmp, renewContractJson);
            } else if (state === "ERROR") {
                var errors = response.getError();
        console.log('SBContractSelectCmpHelper: removeOLIForMasterContract: errors %o', errors);
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    updateMasterContract: function (cmp, renewContractJson) {
        debugger;
        var action = cmp.get("c.updateMasterContract");
        console.log('SBContractSelectCmpHelper: updateMasterContract: renewContractJson %o', renewContractJson);
        var masterContractId = renewContractJson.masterContractId;
        var opportunityId = renewContractJson.opportunityId;
        var rootAccountId = renewContractJson.rootAccountId;
        var selectedEndDate = renewContractJson.selectedEndDate;
        var finalSubscriptionsMapByIds = renewContractJson.finalSubscriptionsMapByIds;

        var _self = this;
        //cmp.set("v.showSpinner", true);
        action.setParams({
            masterContractId: masterContractId,
            rootAccountId: rootAccountId,
            opportunityId: opportunityId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            //cmp.set("v.showSpinner", false);
            console.log('Update Opty line items %o', response.getReturnValue());
            if (state === "SUCCESS") {
                console.log('Update Opty line items successful %o', response.getReturnValue());
                _self.updateRenewalOpportunity(cmp, renewContractJson);
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.log('SBContractSelectCmpHelper: removeOLIForMasterContract: errors %o', errors);
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    updateRenewalOpportunity: function (cmp, renewContractJson) {
        debugger;
        var action = cmp.get("c.updateRenewalOpportunity");
        console.log('SBContractSelectCmpHelper: updateRenewalOpportunity: renewContractJson %o', renewContractJson);
        var masterContractId = renewContractJson.masterContractId;
        var opportunityId = renewContractJson.opportunityId;
        var rootAccountId = renewContractJson.rootAccountId;
        var selectedEndDate = renewContractJson.selectedEndDate;
        var finalSubscriptionsMapByIds = renewContractJson.finalSubscriptionsMapByIds;

        var _self = this;
       // cmp.set("v.showSpinner", true);
        action.setParams({
            masterContractId: masterContractId,
            rootAccountId: rootAccountId,
            opportunityId: opportunityId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            //cmp.set("v.showSpinner", false);
            console.log('Update Opty line items %o', response.getReturnValue());
            if (state === "SUCCESS") {
                console.log('Update Opty line items successful %o', response.getReturnValue());
                _self.updateRenewContracts(cmp, renewContractJson);
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.log('SBContractSelectCmpHelper: removeOLIForMasterContract: errors %o', errors);
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    updateRenewContracts: function(cmp, renewContractJson) {
        debugger;
        var _self = this;
    	var contractIds = renewContractJson.contractIds; 
        console.log('updateRenewContracts: contractIds %o', contractIds);
        
        cmp.set('v.contractsToBeUpdated', contractIds.length);
        for (var i=0;i<contractIds.length;i++) {
            _self.updateMasterAccountOnContract(cmp, renewContractJson, contractIds[i]);
        }
    },
    
    updateMasterAccountOnContract: function (cmp, renewContractJson, contractId) {
        var action = cmp.get("c.moveContractToMasterAccount");
		var masterContractId = renewContractJson.masterContractId;
		var opportunityId = renewContractJson.opportunityId; 
		var rootAccountId = renewContractJson.rootAccountId; 
		var selectedEndDate = renewContractJson.selectedEndDate; 
		var finalSubscriptionsMapByIds = renewContractJson.finalSubscriptionsMapByIds;
        console.log('updateMasterAccountOnContract: Contract Id %o', contractId);
        
        var _self = this;
       	//cmp.set("v.showSpinner", true);
        action.setParams({
            rootAccountId: rootAccountId,
            contractId: contractId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            //cmp.set("v.showSpinner", false);
            console.log('updateMasterAccountOnContract: contract %o', contractId);
            if (state === "SUCCESS") {
                var contractCount = cmp.get('v.contractsToBeUpdated');
                cmp.set('v.contractsToBeUpdated', contractCount - 1);
                console.log('updateMasterAccountOnContract: Remaining contracts to be updated %o', contractCount);
                if (contractCount == 1) {
                    console.log('updateMasterAccountOnContract: All contracts updated ########');
                	_self.createRenewalQuoteEx(cmp, renewContractJson,true);
                }
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    }, 

    createRenewalQuoteEx: function (cmp, renewContractJson,firstExecution) {
        var action = cmp.get("c.createRenewalQuoteEx");
        var masterContractId = renewContractJson.masterContractId;
        var contractIds = renewContractJson.contractIds;
        var rootAccountId = renewContractJson.rootAccountId;
        console.log('createRenewalQuote: contractIds %o', contractIds);

        var _self = this;
        //cmp.set("v.showSpinner", true);
        action.setParams({
            masterContractId: masterContractId,
            contractIds: contractIds,
            rootAccountId: rootAccountId,
            firstExecution:firstExecution,
            queueId : cmp.get("v.queueId")
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            var data =  response.getReturnValue();
            console.log('createRenewalQuote: renewal quote response %o', response.getReturnValue());
            if (state === "SUCCESS") {
                if(firstExecution === true){
                    cmp.set("v.jobId",data.jobId);
                    cmp.set("v.queueId",data.queueId);
                } 
                if (data.renewalQuoteId){
                    //cmp.set("v.showSpinner", false);
                    var quoteId = data.renewalQuoteId;
                    console.log('createRenewalQuote: quoteId %o', quoteId);
                    _self.cleanupRenewalQuote(cmp, renewContractJson, quoteId);
                }else{
                    _self.createRenewalQuoteEx(cmp, renewContractJson,false);
                }

            } else if (state === "ERROR") {
                cmp.set("v.showSpinner", false);
                var errors = response.getError();
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },
   
    cleanupRenewalQuote: function (cmp, renewContractJson, quoteId) {
        debugger;
        var action = cmp.get("c.removeNonSelectedSubQuoteLines");
    	var contractIds = renewContractJson.contractIds; 
    	var subscriptionIds = renewContractJson.subscriptionIds; 
    	var selectedEndDate = renewContractJson.selectedEndDate; 
        console.log('cleanupRenewalQuote: quoteId %o', quoteId);
        console.log('cleanupRenewalQuote: contractIds %o', contractIds);
        console.log('cleanupRenewalQuote: subscriptionIds %o', subscriptionIds);
        console.log('cleanupRenewalQuote: selectedEndDate %o', selectedEndDate);
        
        var _self = this;
       	//cmp.set("v.showSpinner", true);
        action.setParams({
            quoteId: quoteId,
            contractIds: contractIds,
            subscriptionIds: subscriptionIds,
            selectedEndDate: selectedEndDate
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            //cmp.set("v.showSpinner", false);
	        console.log('cleanupRenewalQuote: renewal quote response %o', response.getReturnValue());
            if (state === "SUCCESS") {
		        this.updateRenewalQuote(cmp,quoteId);
                
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
                // Error handling here
            }
        });
        $A.enqueueAction(action);
    },

    updateRenewalQuote: function (cmp, quoteId) {
        var action = cmp.get("c.updateRenewalQuote");
        console.log('updateRenewalQuote: quoteId %o', quoteId);

        var _self = this;
       // cmp.set("v.showSpinner", true);
        action.setParams({
            quoteId: quoteId,
            isMerge : cmp.get("v.isSubMerge") 
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            cmp.set("v.showSpinner", false);
            console.log('updateRenewalQuote: renewal quote response %o', response.getReturnValue());
            if (state === "SUCCESS") {
                console.log('updateRenewalQuote: successfully updated quote %o', quoteId);
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                  "recordId": quoteId
                });
                navEvt.fire();
                
                /*
                var baseUrl = decodeURIComponent(window.location.hostname);
                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    //"url": ' https://' + baseUrl + '/apex/SBQuoteDispatcherPage?id=' + quoteId
                    "url": ' https://' + baseUrl + '/id=' + quoteId
                });
                urlEvent.fire();
                */

            } else if (state === "ERROR") {
                var errors = response.getError();
                this.handleErrors(errors);
                cmp.set("v.showSpinner", false);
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
        this.getCoTermEndDate(cmp,contractIds,selectedRowsJsonString);
        return values;
    },

    getCoTermEndDate: function(cmp,contractIds,selectedRowsJsonString){
        var action = cmp.get('c.getCoTermEndDate');
        action.setParams({
            "contractIds" : contractIds,
            "selectedContracts":selectedRowsJsonString
        });
        action.setCallback(this, function(a){
            var state = a.getState(); // get the response state
            if(state == 'SUCCESS') {
                var response = a.getReturnValue();
                // default end date (latest end date + 12 months)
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
    handleValidations: function (errorMsg) {
        // Configure error toast
        var toastParams = {
            title: "Error",
            message: errorMsg, // Default error message
            type: "error"
        };
        // Fire error toast
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams(toastParams);
        toastEvent.fire();
    }
});
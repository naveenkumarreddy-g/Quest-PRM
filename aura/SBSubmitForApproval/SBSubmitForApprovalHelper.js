/**
 * Created by hmudunuri on 8/4/20.
 */

({
    callApprovalScreenFlow :function(cmp){
        var flow = cmp.find("flowId");
        var inputVariables = [
            {
                name : "recordId",
                type : "String",
                value: cmp.get("v.recordId")
            }
        ];
        flow.startFlow("Quote_Submit_for_Approval", inputVariables);
    },
    fetchLostRevenueDetails:function(cmp){
        var action = cmp.get("c.getLostRevenueDetails");
        action.setParams({ quoteId : cmp.get("v.recordId") });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var serverData = response.getReturnValue();
                cmp.set("v.quote",serverData);
                if(serverData.Deleted_Renew_Lines_Count__c >0 || serverData.Has_Downgraded_Renew_Lines__c === true){
                    cmp.set("v.showRenewalDialog",true);
                }else{
                    this.callApprovalScreenFlow(cmp);
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },
    
    validateQuoteLines : function(component) {
        component.set("v.showSpinner",true);
        var quoteId = component.get("v.recordId");
        console.log('SBSubmitforApprovalHelper.validateQuoteLines - quoteId ', quoteId);
        var action = component.get("c.validateQuoteLines");
        action.setParams({ "quoteId" : quoteId });
        var pageSource = component.get("v.pageSource");
        action.setCallback(this, function (response) {
            component.set("v.showSpinner", false);
            var state = response.getState();
            if (state === "SUCCESS") {
                var rtnVal = response.getReturnValue();

                if (rtnVal && rtnVal.length > 0) {
                    const toastOptions = {};
                    var messageType = 'Error';
                    var returnMessages = rtnVal;
                    var message = 'Please correct the following errors and try again.\n\n';
                    if (returnMessages) {
                        var count = 1;
                        for (var msg in returnMessages) {
                            message += count + '. ' + returnMessages[msg] + ' \n ';
                            count++;
                        }
                    }
                    toastOptions.message = message;
                    toastOptions.mode = 'sticky';
                    
                    toastOptions.title = messageType;
                    toastOptions.variant = messageType;
                    toastOptions.type = messageType;
                    this.showToast(toastOptions);
                    $A.get("e.force:closeQuickAction").fire();
                } else {
                    if (pageSource) {
                        if (pageSource === 'BypassApproval') {
                            this.callBypassApprovalScreenFlow(component);
                        } else if (pageSource === 'PreviewApproval') {
                            this.callPreviewApprovalScreenFlow(component);
                        }
                    } else {
                    	this.fetchLostRevenueDetails(component);
                    }
                }
                console.log('SBSubmitforApprovalHelper.validateQuoteLines - getReturnValue ', rtnVal);
            } 
        });
        $A.enqueueAction(action);
    },
    
     callBypassApprovalScreenFlow : function(component) {
        var flow = component.find("flowId");
        var inputVariables = [
            {
                name : "recordId",
                type : "String",
                value: component.get("v.recordId")
            }
        ];
        flow.startFlow("Quote_ByPass_Approval", inputVariables);
    },
    
    callPreviewApprovalScreenFlow : function(component) {
        var flow = component.find("flowId");
        var inputVariables = [
            {
                name : "recordId",
                type : "String",
                value: component.get("v.recordId")
            }
        ];
        flow.startFlow("Quote_Preview_Approval", inputVariables);
    },
    
    showToast: function (options) {
        if(!document.getElementById('toastCustomCss')){
            var style = document.createElement('style');
            style.type = 'text/css';
            style.id = 'toastCustomCss';
            style.innerHTML = '.forceToastManager .toastContainer>* {white-space : break-spaces !important;}.toastMessage.forceActionsText{white-space : pre-line !important;}';    
            
            document.getElementsByTagName('head')[0].appendChild(style);
        }
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams(options);
        toastEvent.fire();
    },
    
});
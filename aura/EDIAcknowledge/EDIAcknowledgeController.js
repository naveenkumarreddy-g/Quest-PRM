({
	handlePODataloaded: function(component, event, helper) {
        console.log('handlePODataLoaded: ' + event.getParams().changeType);
		switch(event.getParams().changeType) {
			case "ERROR":
				// handle error
                console.log('handlePODataLoaded changeType error: ' + event.getParam('message'));
			break;
			case "LOADED":
                console.log('handlePODataLoaded changeType loaded: ' + JSON.parse(JSON.stringify(component.get("v.purchaseOrderRecord"))));
                console.log('quote ' + component.get("v.purchaseOrderRecord")['Quote__c']);
                console.log('line count ' + component.get("v.purchaseOrderRecord")['Quote_Line_Count__c']); 


				// check if reviewed
				if (component.get("v.purchaseOrderRecord")['Line_Review_Done__c'] == false ||
                    component.get("v.purchaseOrderRecord")['Opty_Review_Done__c'] == false ||
                    component.get("v.purchaseOrderRecord")['Party_Match_Done__c'] == false) 
                {
					component.set('v.errorMessage', 'Purchase Order review does not appear to be complete, cannot continue.');
					helper.showView('error', component);
				} 


                //Check for validation
                else if (component.get("v.purchaseOrderRecord")['Validation_Passed__c'] == false ) 
                {
					component.set('v.errorMessage', 'Purchase Order has not been validated, cannot continue.');
					helper.showView('error', component);
				} 


                //See if we already have quote & lines
                else if (component.get("v.purchaseOrderRecord")['Quote__c'] != null &&
                    	 component.get("v.purchaseOrderRecord")['Quote_Line_Count__c'] > 0 ) 
                {
					component.set('v.errorMessage', 'Purchase Order already has a quote with lines associated, cannot continue.');
					helper.showView('error', component);
				} 


                else 
                {
					var a = component.get('c.gen');
					$A.enqueueAction(a);	
				}
			break;	
		}
    },


    gen: function (cmp, event, helper) {
        cmp.set('v.genHeader', 'Purchase Order Acknowledgement');
        var a = cmp.get('c.startGenerate');
        $A.enqueueAction(a);	
	},

    startGenerate: function (cmp, event, helper) {
        helper.showView('generate', cmp);
        var quote = cmp.get('v.purchaseOrderRecord');
        window.setTimeout(
            $A.getCallback(function() {
                var a = cmp.get('c.createParties');
                $A.enqueueAction(a);
            }), 1000
        );

    },
	createParties: function (cmp, event, helper) {
		console.log('createParties');
		cmp.set('v.genStep', '2');
		cmp.set('v.genStatus', 'Creating PO Parties');
        var next = function() {
            console.log('createParties next');

            var a = cmp.get('c.createOppty');
            $A.enqueueAction(a);	
        }

        var quote = cmp.get('v.purchaseOrderRecord');
        var action = cmp.get("c.ProcessPOParties");
        action.setParams({'poId' : cmp.get("v.recordId")});
        action.setCallback(this, function(result) {
            var state = result.getState();
            console.log('createParties - callback checking state ' + state);

            if (state === 'SUCCESS') {
                var res = result.getReturnValue();

                console.log('createParties SUCCESS res = ' + res);
                if (res.success === true) {
                    next();
                } else {
                    console.log('here');
                    helper.genError(res.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
	},
    createOppty: function (cmp, event, helper) {
        console.log('createOppty');

        cmp.set('v.genStep', '3');
        cmp.set('v.genStatus', 'Creating Opportunity');
        // next step function
        var next = function() {
            console.log('createOppty in next');
            var a = cmp.get('c.createQuote');
            $A.enqueueAction(a);	
        }

        var quote = cmp.get('v.purchaseOrderRecord');
        var action = cmp.get("c.ProcessPOOpportunity");
        action.setParams({'poId' : cmp.get("v.recordId")});
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var res = result.getReturnValue();


                console.log('createOppty res ' + res);
                if (res.success === true) {
                    next();
                } else {
                    helper.genError(res.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    createQuote: function (cmp, event, helper) {
        console.log('createQuote');

        cmp.set('v.genStep', '4');
        cmp.set('v.genStatus', 'Creating Quote');
		// next step function
		var next = function() {
			var a = cmp.get('c.createQuoteLines');
			$A.enqueueAction(a);	
		}
        var quote = cmp.get('v.purchaseOrderRecord');
        var action = cmp.get("c.ProcessPOQuote");
        action.setParams({'poId' : cmp.get("v.recordId")});
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var res = result.getReturnValue();
                if (res.success === true) {
                    cmp.set('v.quoteId', res.quoteId);
                    next();
                } else {
                    helper.genError(res.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    createQuoteLines: function (cmp, event, helper) {
        console.log('createQuoteLines');

        cmp.set('v.genStep', '5');
        cmp.set('v.genStatus', 'Creating Quote Lines');
		// next step function
		var next = function() {
            console.log('createQuoteLines in next');


            var a = cmp.get('c.checkForPSO');
            $A.enqueueAction(a);	
        }
        var quote = cmp.get('v.purchaseOrderRecord');
        var action = cmp.get("c.ProcessPOQuoteLines");
        action.setParams({'poId' : cmp.get("v.recordId")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log('createQuoteLines 1');

            if (state === "SUCCESS") {
                var toastEvent = $A.get("e.force:showToast");
                console.log('createQuoteLines toast');
                cmp.set('v.genBatchStatus', 'Quote Line batch job has started');
                if (state === "SUCCESS"){
                    var interval = setInterval($A.getCallback(function () {
                        var jobStatus = cmp.get("c.getBatchJobStatus");
                        console.log('createQuoteLines jobStatus ' + jobStatus);
                        if(jobStatus != null){
                            var res = response.getReturnValue();
                            console.log('createQuoteLines res ' + res);
                            jobStatus.setParams({ jobID : res.jobId});
                            jobStatus.setCallback(this, function(jobStatusResponse){
                                var state = jobStatusResponse.getState();
                                if (state === "SUCCESS"){
                                    var job = jobStatusResponse.getReturnValue();
                                    cmp.set('v.apexJob',job);
                                    var jobStatus = job.Status;
                                    var extendedStatus = job.ExtendedStatus;
                                    if (extendedStatus == null) extendedStatus = '';
                                    if (jobStatus == 'Completed' && extendedStatus == '')

                                    {
                                        cmp.set('v.genBatchStatus', 'Quote Line batch job has finished successfully');
                                        cmp.set('v.progress', clearInterval(interval));
                                        next();
                                    }


                                    else if (jobStatus == 'Failed' || jobStatus == 'Aborted' || extendedStatus != '')
                                    {
                                        cmp.set('v.genBatchStatus', 'Quote Line batch job has failed');
                                        cmp.set('v.errorMessage', extendedStatus);
                                        cmp.set('v.progress', clearInterval(interval));

                                        helper.showView('error', cmp);

                                    }
                                    else
                                    {
                                        var ct = cmp.get('v.progress');
                                        ct ++;
                                        if (ct > 5 || ct == 0) ct = 1;
                                        var show = '*';
                                        show = show.repeat(ct);


                                        cmp.set('v.genBatchStatus', 'Quote Line batch job status ' + jobStatus + ' ' + show);
                                        cmp.set('v.progress', ct);
                                    }
                                }


                            });
                            $A.enqueueAction(jobStatus);
                        }
                    }), 2000);
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    createQuoteLines_OLD: function (cmp, event, helper) {
        console.log('createQuoteLines');
        cmp.set('v.genStep', '5');
        cmp.set('v.genStatus', 'Creating Quote Lines');
        // next step function
        var next = function() {
            console.log('createQuoteLines in next');
            var a = cmp.get('c.checkForPSO');
            $A.enqueueAction(a);	
        }

        var quote = cmp.get('v.purchaseOrderRecord');
        var action = cmp.get("c.ProcessPOQuoteLines");
        action.setParams({'poId' : cmp.get("v.recordId")});
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var res = result.getReturnValue();


                console.log('createQuoteLines res ' + res);
                if (res.success === true) {
                    next();
                } else {
                    helper.genError(res.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    checkForPSO: function (cmp, event, helper) {
        console.log('createSalesCredits');

        cmp.set('v.genStep', '6');
        cmp.set('v.genStatus', 'Creating Sales Credits');
		// next step function
		var next = function() {

            var a = cmp.get('c.createSalesCredits');

			$A.enqueueAction(a);	
		}
        var quote = cmp.get('v.purchaseOrderRecord');
        var action = cmp.get("c.ProcessPOQuotePSO");
        action.setParams({'poId' : cmp.get("v.recordId")});
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {


                var res = result.getReturnValue();
                if (res.success === true) {
                    next();
                } else {
                    helper.genError(res.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    createSalesCredits: function (cmp, event, helper) {
        console.log('createSalesCredits');

        cmp.set('v.genStep', '7');
        cmp.set('v.genStatus', 'Creating Sales Credits');
        // next step function
        var next = function() {
            var a = cmp.get('c.updatePOStatus');
            $A.enqueueAction(a);	
        }
        var quote = cmp.get('v.purchaseOrderRecord');
        var action = cmp.get("c.ProcessPOQuoteSalesCredits");
        action.setParams({'poId' : cmp.get("v.recordId")});
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {


                var res = result.getReturnValue();
                if (res.success === true) {
                    next();
                } else {
                    helper.genError(res.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    updatePOStatus: function (cmp, event, helper) {
        console.log('updatePOStatus');

        cmp.set('v.genStep', '8');
        cmp.set('v.genStatus', 'Updating PO Status');
		// next step function
		var next = function() {
			var a = cmp.get('c.redirect');
			$A.enqueueAction(a);	
		}
        var quote = cmp.get('v.purchaseOrderRecord');
        var action = cmp.get("c.ProcessPOStatus");
        action.setParams({'poId' : cmp.get("v.recordId")});
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {


                var res = result.getReturnValue();
                if (res.success === true) {
                    next();
                } else {
                    helper.genError(res.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    redirect: function (cmp, event, helper) {
        cmp.set('v.genStep', '9');
        cmp.set('v.genStatus', 'Purchase Order has been processed successfully.');
        cmp.set('v.genBatchStatus', '');

        var elements = document.getElementsByClassName("gen-spinner");
        elements[0].style.display = 'none';
        /*
		var qId = cmp.get("v.recordId");


		var url  = '/' + qId;		//<-- why is quote undefined??
		var redirect = $A.get("e.force:navigateToURL");
		console.log('url = ', url);
		redirect.setParams({"url": url});
		redirect.fire();
        */
	},
    handleDone : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire(); 
    },


    handleClose : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
    }
})
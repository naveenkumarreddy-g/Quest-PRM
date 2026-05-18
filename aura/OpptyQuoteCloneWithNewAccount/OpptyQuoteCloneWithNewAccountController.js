({
	handleOpptyClone: function(cmp, event, helper) {
        console.log('handleOpptyClone: ' + event.getParams().changeType);
		switch(event.getParams().changeType) {
			case "ERROR":
				// handle error
                console.log('handleOpptyClone changeType error: ' + event.getParam('message'));
                break;
                
			case "LOADED":
                console.log('handleOpptyClone changeType loaded: ' + JSON.parse(JSON.stringify(cmp.get("v.opportunityRecord"))));
                console.log('oppty ' + cmp.get("v.opportunityRecord")['Id']);

                console.log('acctId ' + cmp.get('v.accountId'));
                console.log('contactId ' + cmp.get('v.contactId'));
                console.log('opptyId ' + cmp.get('v.opptyId'));
                            
				// check if all variables passed.  quote id is optional
				if (cmp.get("v.accountId") == null ||
                    cmp.get("v.contactId") == null || 
                    cmp.get("v.opptyId") == null)
                {
					cmp.set('v.errorMsg', 'Opportunity, Account and Contact Id are required.');
					helper.showView('error', cmp);
				} 
                else
                {
                    var a = cmp.get('c.gen');
                    $A.enqueueAction(a);	
                    break;	
                }
		}
    },


    gen: function (cmp, event, helper) {
        cmp.set('v.genHeader', '');
        var a = cmp.get('c.startGenerate');
        $A.enqueueAction(a);	
	},

    startGenerate: function (cmp, event, helper) {
        helper.showView('generate', cmp);
        var quote = cmp.get('v.opportunityRecord');
        
        window.setTimeout(
            $A.getCallback(function() {
                var a = cmp.get('c.cloneOpportunity');
                $A.enqueueAction(a);
            }), 1000
        );

    },
	cloneOpportunity: function (cmp, event, helper) {
		console.log('cloneOpportunity');
		cmp.set('v.genStep', helper.constants.CLONE_OPPTY);
		cmp.set('v.genStatus', 'Cloning Opportunity');
        var next = function() {
            console.log('cloneOpportunity next');

            var a = cmp.get('c.setOpptyCloseDate');
            $A.enqueueAction(a);	
        }

        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessOpptyClone");
        
        action.setParams({'opptyId' : cmp.get("v.opptyId"), 'accountId' : cmp.get("v.accountId"), 'contactId' : cmp.get('v.contactId')});
        
        action.setCallback(this, function(result) {
            var state = result.getState();
            console.log('cloneOpportunity - callback checking state ' + state);

            if (state === 'SUCCESS') {
                var ret = result.getReturnValue();

                console.log('cloneOpportunity SUCCESS res = ' + ret);
                if (ret.success === true) {
                    cmp.set('v.clonedOpptyId', ret.clonedOpptyId);
                    cmp.set('v.genStatusNewOppty', 'New Opportunity: ' + ret.clonedOpptyName);
                    next();
                } else {
                    console.log('here');
                    helper.genError(ret.message, cmp);
                }

            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
	},
    
	setOpptyCloseDate: function (cmp, event, helper) {
		console.log('setOpptyCloseDate');
		cmp.set('v.genStep', helper.constants.CLONE_OPPTY);
		cmp.set('v.genStatus', 'Setting Close Date');
        var next = function() {
            console.log('setOpptyCloseDate next');

            var a = cmp.get('c.addOpptyPartners');
            $A.enqueueAction(a);	
        }

        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessOpptyCloseDate");
        
        action.setParams({'opptyId' : cmp.get("v.opptyId"), 'newOpptyId' : cmp.get("v.clonedOpptyId")});
        
        action.setCallback(this, function(result) {
            var state = result.getState();
            console.log('setOpptyCloseDate - callback checking state ' + state);

            if (state === 'SUCCESS') {
                var ret = result.getReturnValue();

                console.log('setOpptyCloseDate SUCCESS res = ' + ret);
                if (ret.success === true) {
                    next();
                } else {
                    console.log('here');
                    helper.genError(ret.message, cmp);
                }

            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
	},
    
    addOpptyPartners: function (cmp, event, helper) {
        console.log('addOpptyPartners');

        cmp.set('v.genStep', helper.constants.OPP_PARTNERS);
        cmp.set('v.genStatus', 'Adding Opportunity Partners');
		// next step function
		var next = function() {
            var qId = cmp.get('v.quoteId');
            var a = null;
            
            //Only do products if we have no quote.  If we have a quote they will populate on quote-->oppty sync.
            if (qId == null || qId == '')
                var a = cmp.get('c.addOpptyProducts');
            else
                var a = cmp.get('c.cloneQuote');
            
			$A.enqueueAction(a);	
		}
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessOpptyPartners");
        
        action.setParams({'opptyId' : cmp.get("v.opptyId"), 'newOpptyId' : cmp.get("v.clonedOpptyId") });
                
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var ret = result.getReturnValue();
                if (ret.success === true) {
                    next();
                } else {
                    helper.genError(ret.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    addOpptyProducts: function (cmp, event, helper) {
        console.log('addOpptyProducts');

        cmp.set('v.genStep', helper.constants.OPP_PRODUCTS);
        cmp.set('v.genStatus', 'Adding Opportunity Products');
		// next step function
		var next = function() {
            var qId = cmp.get('v.quoteId');
            var a = null;
            
            //Only do forecast groups if we have no quote.  If we have a quote they will populate on quote-->oppty sync.
            if (qId == null || qId == '')
                var a = cmp.get('c.addOpptyForecastGroups');
            else
                var a = cmp.get('c.cloneQuote');
            
			$A.enqueueAction(a);	
		}
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessOpptyProducts");
        
        action.setParams({'opptyId' : cmp.get("v.opptyId"), 'newOpptyId' : cmp.get("v.clonedOpptyId") });
                
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var ret = result.getReturnValue();
                if (ret.success === true) {
                    next();
                } else {
                    helper.genError(ret.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    addOpptyForecastGroups: function (cmp, event, helper) {
        console.log('addOpptyForecastGroups');

        cmp.set('v.genStep', helper.constants.OPP_GROUPS);
        cmp.set('v.genStatus', 'Adding Opportunity Forecast Groups');
		// next step function
		var next = function() {
            var qId = cmp.get('v.quoteId');
            var a = null;
            
            //If we're just cloning an oppty, no quote, skip to the end
            if (qId == null || qId == '')
                var a = cmp.get('c.updateOpptyStatus');
            else
                var a = cmp.get('c.cloneQuote');
            
			$A.enqueueAction(a);	
		}
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessOpptyForecastGroups");
        
        action.setParams({'opptyId' : cmp.get("v.opptyId"), 'newOpptyId' : cmp.get("v.clonedOpptyId") });
                
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var ret = result.getReturnValue();
                if (ret.success === true) {
                    next();
                } else {
                    helper.genError(ret.message, cmp);
                }


            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    cloneQuote: function (cmp, event, helper) {
        console.log('cloneQuote');

        cmp.set('v.genStep', helper.constants.CLONE_QUOTE);
        cmp.set('v.genStatus', 'Cloning Quote');
        
		// next step function
		var next = function() {
            var a = cmp.get('c.addQuotePartners');
            $A.enqueueAction(a);	
        }
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessCloneQuote");

        console.log(cmp.get('v.clonedOpptyId'));
        console.log(cmp.get('v.quoteId'));
        
        action.setParams({'newOpptyId' : cmp.get("v.clonedOpptyId"), 'quoteId' : cmp.get("v.quoteId"), 'newPB' : cmp.get('v.newPB') });
        
        console.log(action.getParams());
        console.log(action.getParam("newOpptyId"));
        console.log(action.getParam("quoteId"));
        
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var ret = result.getReturnValue();
                
                if (ret.success === true) {
                    cmp.set('v.clonedQuoteId', ret.clonedQuoteId);
                    cmp.set('v.genStatusNewQuote', 'New Quote: ' + ret.clonedQuoteName);
                    next();
                } else {
                    helper.genError(ret.message, cmp);
                }

            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    addQuotePartners: function (cmp, event, helper) {
        console.log('addQuotePartners');

        cmp.set('v.genStep', helper.constants.QUOTE_PARTNERS);
        cmp.set('v.genStatus', 'Adding Quote Partners');
		// next step function
		var next = function() {
            var a = cmp.get('c.addQuoteLines');
            $A.enqueueAction(a);	
        }
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessQuotePartners");

        console.log(cmp.get('v.clonedOpptyId'));
        console.log(cmp.get('v.quoteId'));
        
        action.setParams({'newOpptyId' : cmp.get("v.clonedOpptyId"), 'newQuoteId' : cmp.get("v.clonedQuoteId") });
        
        console.log(action.getParams());
        console.log(action.getParam("newOpptyId"));
        console.log(action.getParam("newQuoteId"));
        
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var ret = result.getReturnValue();
                if (ret.success === true) {
                    next();
                } else {
                    helper.genError(ret.message, cmp);
                }

            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },
    
    addQuoteLines: function (cmp, event, helper) {
        console.log('addQuotePartners');

        cmp.set('v.genStep', helper.constants.QUOTE_LINES);
        cmp.set('v.genStatus', 'Adding Quote Lines');
		// next step function
		var next = function() {
            var a = cmp.get('c.addSalesCredits');
            $A.enqueueAction(a);	
        }
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessQuoteLines");

        console.log(cmp.get('v.clonedOpptyId'));
        console.log(cmp.get('v.quoteId'));
        
        action.setParams({'quoteId' : cmp.get("v.quoteId"), 'newQuoteId' : cmp.get("v.clonedQuoteId"), 'newPB' : cmp.get('v.newPB') });
        
        console.log(action.getParams());
        console.log(action.getParam("quoteId"));
        console.log(action.getParam("newQuoteId"));
        console.log(action.getParam("newPB"));
        
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {
                var ret = result.getReturnValue();
                if (ret.success === true) {
                    cmp.set('v.quoteLineMap', ret.oldQuoteLinesToNew);
                    next();
                } else {
                    helper.genError(ret.message, cmp);
                }

            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },
    
    addSalesCredits: function (cmp, event, helper) {
        console.log('addSalesCredits');

        cmp.set('v.genStep', helper.constants.QUOTE_CREDITS);
        cmp.set('v.genStatus', 'Adding Sales Credits');
        // next step function
        var next = function() {
            var a = cmp.get('c.syncToOppty');
            $A.enqueueAction(a);	
        }
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessQuoteSalesCredits");
        
        action.setParams({'newQuoteId' : cmp.get("v.clonedQuoteId"), 'lineMap' : cmp.get("v.quoteLineMap") });
        
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {

                var ret = result.getReturnValue();
                if (ret.success === true) {
                    next();
                } else {
                    helper.genError(ret.message, cmp);
                }

            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },
    
    syncToOppty: function (cmp, event, helper) {
        console.log('syncToOppty');

        cmp.set('v.genStep', helper.constants.SYNC_QUOTE);
        cmp.set('v.genStatus', 'Syncing Quote to Opportunity');
        // next step function
        var next = function() {
            var a = cmp.get('c.updateOpptyStatus');
            $A.enqueueAction(a);	
        }
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessQuoteSync");
        
        action.setParams({'newQuoteId' : cmp.get("v.clonedQuoteId") });
        
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {

                var ret = result.getReturnValue();
                if (ret.success === true) {
                    next();
                } else {
                    helper.genError(ret.message, cmp);
                }

            } else if (state === 'ERROR') {
                var errors = result.getError();
                var msg = (errors && errors[0] && errors[0].message) ? errors[0].message : 'Unknown error';
                helper.genError(msg, cmp);
            }
        });
        $A.enqueueAction(action);
    },

    updateOpptyStatus: function (cmp, event, helper) {
        console.log('updateOpptyStatus');

        cmp.set('v.genStep', helper.constants.OPP_STATUS);
        cmp.set('v.genStatus', 'Cancelling Original Opportunity and Quote');
		// next step function
		var next = function() {
			var a = cmp.get('c.redirect');
			$A.enqueueAction(a);	
		}
        var quote = cmp.get('v.opportunityRecord');
        var action = cmp.get("c.ProcessOpptyStatus");
        action.setParams({'opptyId' : cmp.get("v.opptyId")});
        action.setCallback(this, function(result) {
            var state = result.getState();
            if (state === 'SUCCESS') {


                var ret = result.getReturnValue();
                if (ret.success === true) {
                    next();
                } else {
                    helper.genError(ret.message, cmp);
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
        cmp.set('v.genStep', helper.constants.DONE);
        cmp.set('v.genStatus', 'Opportunity / Quote Clone has been processed successfully.');
	},
    
    handleClickOppty: function (cmp, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": cmp.get("v.clonedOpptyId")
        });
        navEvt.fire();
    },

    handleClickQuote: function (cmp, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": cmp.get("v.clonedQuoteId")
        });
        navEvt.fire();
    },

    handleClickRetry: function (cmp, event, helper) {
		var step = cmp.get('v.genStep');
        var code = helper.getFunction(step);
        if (code == '')
        {
            cmp.set('v.genStatusRetry', 'Sorry no retry available for this step');
        }
        else
        {
            helper.clearError(cmp);
            var a = cmp.get(code);
            $A.enqueueAction(a);
        }
    }       
})
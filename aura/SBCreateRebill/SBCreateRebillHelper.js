({
	doInit : function(component, event) {
		console.log('SBCreateRebillHelper.doInit : orderId ', orderId);

		var orderId = component.get('v.recordId');
		var action = component.get('c.init');

		action.setParams({'orderId': orderId});
		component.set('v.showSpinner',true);

		action.setCallback(this, function (response) {
			var state = response.getState();
			component.set('v.showSpinner',false);
			if (state === 'SUCCESS') {
				var res = JSON.parse(response.getReturnValue());
				console.log('SBCreateRebillHelper.doInit - getReturnValue ', res);
				console.log('SBCreateRebillHelper.doInit - getReturnValue ', res.order);
				if (res.errors != null) {
					this.showErrorToast(res.errors)
				}
				console.log('res.hasOwnProperty(order)', res.hasOwnProperty('order')); 
				console.log('res.order.hasOwnProperty(Hardware_Fulfillment_Required__c)', res.order.hasOwnProperty('Hardware_Fulfillment_Required__c')); 

				if (res.hasOwnProperty('order') && res.order.hasOwnProperty('Hardware_Fulfillment_Required__c')) {
					console.log('res.order.Hardware_Fulfillment_Required__c = ', res.order.Hardware_Fulfillment_Required__c);
					component.set('v.hasHardware', res.order.Hardware_Fulfillment_Required__c);
				}

				
			} else {
				component.set('v.showSpinner', false);
				this.showToast({message:'Error occurred during  Rebill, please try again.', mode:'sticky', title : 'Error', variant : 'Error', type : 'Error'});
			}
		});
		$A.enqueueAction(action);
	},
	
	createRebillOrder : function(component, event) {
		component.set("v.showSpinner",true);
		var objectId = component.get("v.recordId");
		console.log('SBCreateRebillHelper.doInit - objectId ', objectId);
		var action = component.get("c.createRebillWithReason");
		action.setParams({ "strObjectId" : objectId , "strReason":component.get("v.rebillReason"), "delivery": component.get('v.rebillHardwareDelivery') });
		
		action.setCallback(this, function (response) {
			var state = response.getState();
			
			if (state === "SUCCESS") {
				var rtnVal = response.getReturnValue();

				if (rtnVal) {
					if (rtnVal['REBILLED_OPPORTUNITY_ID']) {
						var rebillOpportunityId = rtnVal['REBILLED_OPPORTUNITY_ID'][0];
						var sourceOpportunityId = rtnVal['SOURCE_OPPORTUNITY_ID'][0];
						var orderId ;
						if (rtnVal['ORDER_ID']) {
							orderId = rtnVal['ORDER_ID'][0];
						}
						this.createRebillQuote(component, event, sourceOpportunityId, rebillOpportunityId, orderId);
					}  else {
						//alert(rtnVal['ERRORS']);
						const toastOptions = {};
						var messageType = 'Error';
						var returnMessages = rtnVal['ERRORS'];
						var message = '';
						if (returnMessages) {
							for (var msg in returnMessages) {
								 message += returnMessages[msg] + ' \n ';
							}
						}
						toastOptions.message = message;
						toastOptions.mode = 'sticky';

						toastOptions.title = messageType;
						toastOptions.variant = messageType;
						toastOptions.type = messageType;

						this.showToast(toastOptions);
					}
				}
				console.log('SBCreateRebillHelper.doInit - getReturnValue ', rtnVal);
			} else {
				component.set("v.showSpinner",false);
				const toastOptions = {};
				var messageType = 'Error';
				var message = 'Error occurred during  Rebill, please try again after sometime!';
				toastOptions.message = message;
				toastOptions.mode = 'sticky';
				toastOptions.title = messageType;
				toastOptions.variant = messageType;
				toastOptions.type = messageType;
				this.showToast(toastOptions);
			}
		});
		$A.enqueueAction(action);
	},
	
	
	createRebillQuote : function(component, event, sourceOpportunityId, rebillOpportunityId, orderId) {
		console.log('SBCreateRebillHelper.createRebillQuote - sourceOpportunityId ', sourceOpportunityId);
		console.log('SBCreateRebillHelper.createRebillQuote - rebillOpportunityId ', rebillOpportunityId);
		console.log('SBCreateRebillHelper.createRebillQuote - orderId ', orderId);
		var action = component.get("c.createRebillQuote");
		action.setParams({ "sourceOpportunityId" : sourceOpportunityId, 
						  "rebillOpportunityId" : rebillOpportunityId,
						  "orderId": orderId});
		
		action.setCallback(this, function (response) {
			var state = response.getState();
		   
			if (state === "SUCCESS") {
				var rtnVal = response.getReturnValue();

				if (rtnVal) {
					if (rtnVal['REBILLED_QUOTE_ID']) {
						var rebilledQuoteId = rtnVal['REBILLED_QUOTE_ID'][0];
						var sourceQuoteId = rtnVal['SOURCE_QUOTE_ID'][0];
						this.createRebillQuoteLine(component, event, orderId, sourceQuoteId, rebilledQuoteId);
					}  else {
						const toastOptions = {};
						var messageType = 'Error';
						var returnMessages = rtnVal['ERRORS'];
						var message = '';
						if (returnMessages) {
							for (var msg in returnMessages) {
								 message += returnMessages[msg] + ' \n ';
							}
						}
						toastOptions.message = message;
						toastOptions.mode = 'sticky';

						toastOptions.title = messageType;
						toastOptions.variant = messageType;
						toastOptions.type = messageType;

						this.showToast(toastOptions);
					}
				}
				console.log('SBCreateRebillHelper.createRebillQuote - getReturnValue ', rtnVal);
			} else {
				component.set("v.showSpinner" , false);
				const toastOptions = {};
				var messageType = 'Error';
				var message = 'Error occurred during  Rebill, please try again after sometime!';
				toastOptions.message = message;
				toastOptions.mode = 'sticky';
				toastOptions.title = messageType;
				toastOptions.variant = messageType;
				toastOptions.type = messageType;
				this.showToast(toastOptions);
			}
			
		});
		$A.enqueueAction(action);
	},
	
	createRebillQuoteLine : function(component, event, orderId, sourceQuoteId, rebilledQuoteId) {
		console.log('SBCreateRebillHelper.createRebillQuoteLine - rebilledQuoteId ', rebilledQuoteId);
		console.log('SBCreateRebillHelper.createRebillQuoteLine - orderId ', orderId);
		console.log('SBCreateRebillHelper.createRebillQuoteLine - sourceQuoteId ', sourceQuoteId);
		var action = component.get("c.createRebillQuoteLines");
		action.setParams({ "orderId" : orderId, "sourceQuoteId" : sourceQuoteId, "targetQuoteId" : rebilledQuoteId});
		
		action.setCallback(this, function (response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var rtnVal = response.getReturnValue();
				if (rtnVal) {
					if (rtnVal['QUOTE_ID']) {
						var rebilledQuoteId = rtnVal['QUOTE_ID'][0];
						this.cancelOrder(component, event, orderId, sourceQuoteId, rebilledQuoteId);
					}  else {
						const toastOptions = {};
						var messageType = 'Error';
						var returnMessages = rtnVal['ERRORS'];
						var message = '';
						if (returnMessages) {
							for (var msg in returnMessages) {
								message += returnMessages[msg] + ' \n ';
							}
						}
						toastOptions.message = message;
						toastOptions.mode = 'sticky';
						
						toastOptions.title = messageType;
						toastOptions.variant = messageType;
						toastOptions.type = messageType;
						
						this.showToast(toastOptions);
					}
				}
				console.log('SBCreateRebillHelper.createRebillQuote - getReturnValue ', rtnVal);
			} else {
				const toastOptions = {};
				var messageType = 'Error';
				var message = 'Error occurred during  Rebill, please try again after sometime!';
				toastOptions.message = message;
				toastOptions.mode = 'sticky';
				toastOptions.title = messageType;
				toastOptions.variant = messageType;
				toastOptions.type = messageType;
				this.showToast(toastOptions);
			}
			component.set("v.showSpinner" , false);
			
		});
		$A.enqueueAction(action);
	},
	
	cancelOrder : function(component, event, orderId, sourceQuoteId, rebilledQuoteId) {
		console.log('SBCreateRebillHelper.cancelOrder - rebilledQuoteId ', rebilledQuoteId);
		console.log('SBCreateRebillHelper.cancelOrder - orderId ', orderId);
		console.log('SBCreateRebillHelper.cancelOrder - sourceQuoteId ', sourceQuoteId);
		var action = component.get("c.cancelOrder");
		action.setParams({ "orderId" : orderId, "sourceQuoteId" : sourceQuoteId, "targetQuoteId" : rebilledQuoteId});
		
		action.setCallback(this, function (response) {
			$A.get("e.force:closeQuickAction").fire();
			var state = response.getState();
			if (state === "SUCCESS") {
				var rtnVal = response.getReturnValue();
				
				if (rtnVal) {
					if (rtnVal['QUOTE_ID']) {
						var rebilledQuoteId = rtnVal['QUOTE_ID'][0];
						this.redirectToSObject(rebilledQuoteId);
					}  else {
						const toastOptions = {};
						var messageType = 'Error';
						var returnMessages = rtnVal['ERRORS'];
						var message = '';
						if (returnMessages) {
							for (var msg in returnMessages) {
								message += returnMessages[msg] + ' \n ';
							}
						}
						toastOptions.message = message;
						toastOptions.mode = 'sticky';
						
						toastOptions.title = messageType;
						toastOptions.variant = messageType;
						toastOptions.type = messageType;
						
						this.showToast(toastOptions);
					}
				}
				console.log('SBCreateRebillHelper.createRebillQuote - getReturnValue ', rtnVal);
			} else {
				const toastOptions = {};
				var messageType = 'Error';
				var message = 'Error occurred during  Rebill, please try again after sometime!';
				toastOptions.message = message;
				toastOptions.mode = 'sticky';
				toastOptions.title = messageType;
				toastOptions.variant = messageType;
				toastOptions.type = messageType;
				this.showToast(toastOptions);
			}
			component.set("v.showSpinner" , false);
			
		});
		$A.enqueueAction(action);
	},

	showErrorToast : function(errors) {
		
		if (errors.length <= 0) 
			return;
		
		var message  = errors.join('<br/>');

		const toastOptions = {
			message : message,
			mode : 'sticky',
			title : 'Error',
			variant : 'Error',
			type : 'Error'
		};

		var messageType = 'Error';

		this.showToast(toastOptions);
	},

	redirectToSObject : function (objectId) {
		$A.get("e.force:closeQuickAction").fire();
		var navEvt = $A.get("e.force:navigateToSObject");
		navEvt.setParams({
			"recordId": objectId,
			"slideDevName": "detail"
		});
		navEvt.fire();
	},

	showToast: function (options) {
		var toastEvent = $A.get("e.force:showToast");
		toastEvent.setParams(options);
		toastEvent.fire();
		$A.get("e.force:closeQuickAction").fire();
	},
})
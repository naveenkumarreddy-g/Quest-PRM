({
	handleQuoteDataloaded: function(component, event, helper) {

		console.log(event.getParams().changeType);

		switch(event.getParams().changeType) {
			case "ERROR":
				// handle error
				console.log(event.getParam('message'));
			break;
			case "LOADED":
				console.log(JSON.parse(JSON.stringify(component.get("v.quoteRecord"))));

				// set default document language
				helper.setDefaultLanguage(component, helper);

				// check line count
				if (component.get("v.quoteRecord")['SBQQ__LineItemCount__c'] == 0) {

					component.set('v.errorMessage', 'Quote must have products to generate quote');
					helper.showView('error', component);

				} else {
					var a = component.get('c.quoteLineCheck');
					$A.enqueueAction(a);	
				}
			break;
		}

	},

	quoteLineCheck: function (component, event, helper) {
		
		var recordId = component.get("v.recordId");
		var shipToLegalEntity = component.get("v.quoteRecord")['ShipToLegalEntity__c'];
		var action = component.get("c.isIAMOrgOnQuoteWithSIMOrSTSProduct");
		console.log('LE Check: '+shipToLegalEntity);
		if(shipToLegalEntity != null){
			action.setParams({'qId' : recordId, quoteBillToLegalEntity: component.get("v.quoteRecord")['ShipToLegalEntity__c']});
			action.setCallback(this, function(result) {
				var state = result.getState();
				if (state === 'SUCCESS') {

					console.log('isIAMOrgOnQuoteWithSIMOrSTSProduct = ', result.getReturnValue());
					
					if (result.getReturnValue() != false) {	
						component.set('v.errorMessage', 'Document generation is not allowed for OneIdentity quote with SIM or STS products.');
						helper.showView('error', component);
					} else {
						console.log('here');
						var a = component.get('c.loadLanguageMap');
						$A.enqueueAction(a);	
					}
				} else if (state === 'ERROR') {
					var errors = result.getError();
					var msg = 'Unexpected error in quoteLineCheck: ';
					if (errors && errors[0] && errors[0].message)
						msg += errors[0].message;
					
					console.log(msg);
					component.set('v.errorMessage', msg);
					helper.showView('error', component);                
				}
			});
			$A.enqueueAction(action);
		} else {
				var msg = 'Ship To Legal Entity is blank, update this field and retry the Document Generation.';
				console.log(msg);
				component.set('v.errorMessage', msg);
				helper.showView('error', component); 
		}
	},

	loadLanguageMap: function (component, event, helper) {
		console.log('Loading lang map.....');
		var action = component.get('c.getLanguageMap');
		action.setCallback(this, function(result) {
			var state = result.getState();
				if (state === 'SUCCESS') {
					var sel = component.get('v.selectedLanguage');

					var langOpts = [];
					var results =result.getReturnValue();	
					for (var i in results) {
						var row = results[i];
						langOpts.push({
							value : row.SFDCLanguageCode__c,
							text: row.LanguageDisplayValue__c,
							selected: (row.SFDCLanguageCode__c == sel ? true : false)
						});
					}

					component.set('v.langOptions', langOpts);

					console.log("loadLanguageMap", result);
           			var a = component.get('c.loadSettings');
					$A.enqueueAction(a);	

				} else if (state === 'ERROR') {
					var errors = result.getError();
					var msg = 'Unexpected error in fetch language map: ';
					if (errors && errors[0] && errors[0].message)
						msg += errors[0].message;
					console.log(msg);
					component.set('v.errorMessage', msg);
					helper.showView('error', component);
				}
		});
		$A.enqueueAction(action);
	},

	loadSettings: function (component, event, helper) {
		// Load the button enabled settings
		var recordId = component.get("v.recordId");
		var action = component.get("c.btnEnabledForStatus");
		
		action.setParams({'buttons' : ['Generate_Document_Enabled__c', 'eSign_Enabled__c'], status: component.get("v.quoteRecord")['SBQQ__Status__c']});
		action.setCallback(this, function(result) {
			var state = result.getState();
			if (state === 'SUCCESS') {
				var settings = result.getReturnValue()
				console.log(result.getReturnValue());
				
				if (settings.hasOwnProperty('Generate_Document_Enabled__c'))
					component.set('v.generateDocEnabled', settings.Generate_Document_Enabled__c);
                console.log("Is Channel Quote: ", component.get("v.quoteRecord")['Quote_Source__c']);
				if (settings.hasOwnProperty('eSign_Enabled__c') && component.get("v.quoteRecord")['Quote_Source__c']!='Channel')
					component.set('v.esignEnabled', settings.eSign_Enabled__c);
				

				
				helper.showView('button', component);
				helper.initButtons(component, helper);

			} else if (state === 'ERROR') {
				var errors = result.getError();
				var msg = 'Unexpected error in loadSettings: ';
				if (errors && errors[0] && errors[0].message)
					msg += errors[0].message;
				
				console.log(msg);
				component.set('v.errorMessage', msg);
				helper.showView('error', component); 
			}
		});
		$A.enqueueAction(action);
	},

	gen: function (cmp, event, helper) {
		var btn = cmp.find('gen-btn');
		if (!$A.util.hasClass(btn, 'link-inactive')) {
			cmp.set('v.clickedButton', 'generate');
			cmp.set('v.genHeader', 'Generating quote document');
			var a = cmp.get('c.startGenerate');
			$A.enqueueAction(a);	
	} 
	},

	esign: function (cmp, event, helper) {
		var btn = cmp.find('esign-btn');
		if (!$A.util.hasClass(btn, 'link-inactive')) {
			cmp.set('v.clickedButton', 'esign');
			cmp.set('v.genHeader', 'Generate and send for e-signature');
			var a = cmp.get('c.startGenerate');
			$A.enqueueAction(a);
		} 
	},

	startGenerate: function (cmp, event, helper) {
		
		helper.showView('generate', cmp);

		var quote = cmp.get('v.quoteRecord');
		
		window.setTimeout(
			$A.getCallback(function() {
		
				if (quote.SBQQ__Status__c == '6 - Created Order') {
					var a = cmp.get('c.generateDoc');
					$A.enqueueAction(a);
				} else {
					var a = cmp.get('c.getVAT');
					$A.enqueueAction(a);
				}
		
			}), 1000
		);
	},

	getVAT: function (cmp, event, helper) {
		console.log('get vat');
		cmp.set('v.genStep', '2');
		cmp.set('v.genStatus', 'Getting VAT Information');

		var next = function() {
			var a = cmp.get('c.getTax');
			$A.enqueueAction(a);	
		}

		var quote = cmp.get('v.quoteRecord');

		// check if VAT call is required
		if ((quote.Oracle_VAT_Status__c == '' || quote.Oracle_VAT_Status__c == null || quote.Oracle_VAT_Status__c == 'undefined') && quote.Is_VAT_Required__c === true) {

			var action = cmp.get("c.GetVAT");
			action.setParams({'quoteId' : cmp.get("v.recordId")});
			action.setCallback(this, function(result) {
				var state = result.getState();
				if (state === 'SUCCESS') {

					var res = result.getReturnValue();
					if (res.success === true) {
						next();
					} else {
						console.log('here');
						helper.genError(res.message, cmp);
						next();
					}

				} else if (state === 'ERROR') {
					var errors = result.getError();
					var msg = 'Unexpected error in getVAT: ';
					if (errors && errors[0] && errors[0].message)
						msg += errors[0].message;
					
					console.log(msg);
					component.set('v.errorMessage', msg);
					helper.showView('error', component); 
				}
			});
			$A.enqueueAction(action);
		} else {
			next();
		}
	},

	getTax: function (cmp, event, helper) {
		console.log('GetTax');

		cmp.set('v.genStep', '3');
		cmp.set('v.genStatus', 'Calculating tax');

		// next step function
		var next = function() {
			var a = cmp.get('c.generateDoc');
			$A.enqueueAction(a);
		}

		var quote = cmp.get('v.quoteRecord');

		// check if TAX call is required
		if (quote.Tax_Call_Flag__c || quote.Estimated_Tax__c == '') {

			var action = cmp.get("c.GetTAX");
			action.setParams({'quoteId' : cmp.get("v.recordId")});
			action.setCallback(this, function(result) {
				var state = result.getState();
				if (state === 'SUCCESS') {

					var res = result.getReturnValue();
					if (res.success === true) {
						next();
					} else {
						//helper.genError(res.message, cmp); 
					   console.log('GetTax - error'); next();
					}

				} else if (state === 'ERROR') {
					var errors = result.getError();
					var msg = 'Unexpected error in getTAX: ';
					if (errors && errors[0] && errors[0].message)
						msg += errors[0].message;
					
					console.log(msg);
					component.set('v.errorMessage', msg);
					helper.showView('error', component); 
				}
			});
			$A.enqueueAction(action);


		} else {
			next();
		}

	},

	generateDoc : function(cmp, event, helper) {

		cmp.set('v.genStep', '4');
		cmp.set('v.genStatus', 'Preparing...');
		
		var qId = cmp.get('v.recordId');
		var selectedLanguage = cmp.get('v.selectedLanguage');
		var selectedLangText = helper.getSelectedLangText(cmp);
		
		var clicked = cmp.get('v.clickedButton');
		var type = (clicked == 'esign') ? 'esign' : 'preview';

		var action = cmp.get('c.generateDocument');
		var params = {'quoteId' : qId, 'selectedLanguage' : selectedLanguage, 'selectedLanguageText': selectedLangText, 'type' : type};
		console.log(params);
		
		action.setParams(params);
		action.setCallback(this, function(result) {
			var state = result.getState();
			if (state === 'SUCCESS') {

				var batchId = result.getReturnValue();
				console.log('BatchId=',batchId)
				cmp.set('v.batchId', batchId);
				cmp.set('v.genStatus', 'Queued ...');

				var a = cmp.get('c.checkStatus');
				$A.enqueueAction(a);

			} else if (state === 'ERROR') {
				var errors = result.getError();
				var msg = 'Unexpected error in Generate Doc: ';
				if (errors && errors[0] && errors[0].message)
					msg += errors[0].message;
				console.log(msg);
				component.set('v.errorMessage', msg);
				helper.showView('error', component); 
			}
		});
		$A.enqueueAction(action);
		
	},

	checkStatus : function(cmp, event, helper) {
		console.log('check status :');
		var qId = cmp.get('v.recordId');
		var batchId = cmp.get('v.batchId');

		var action = cmp.get('c.checkGenerateStatus');
		action.setParams({batchId : batchId, quoteId : qId});
		action.setCallback(this, function(result) {
			var state = result.getState();
			if (state === 'SUCCESS') {

				var result = result.getReturnValue();
				console.log(result);

				cmp.set('v.genStatus', result.batchStatus + '...');


				if (result.batchStatus == 'Failed') {
					cmp.set('v.errorMessage', result.message);
					helper.showView('error', cmp); 
				} else if (result.batchStatus == 'Completed') {
					
					cmp.set('v.docId', result.docId);
					cmp.set('v.quoteDocId', result.quoteDocId);
					if (result.hasOwnProperty('agreementId')) {
						cmp.set('v.agreementId', result.agreementId);
					}
					// redirect to doc viewer
					window.setTimeout(
						$A.getCallback(function() {
							var a = cmp.get('c.redirect');
							$A.enqueueAction(a);
						}), 2000
					);
					

				} else {
					window.setTimeout(
						$A.getCallback(function() {
							var a = cmp.get('c.checkStatus');
							$A.enqueueAction(a);
						}), 3000
					);
				}


			} else if (state === 'ERROR') {
				var errors = result.getError();
				var msg = 'Unexpected error in CheckStatus: ';
				if (errors && errors[0] && errors[0].message)
					msg += errors[0].message;
				console.log(msg);
				component.set('v.errorMessage', msg);
				helper.showView('error', component); 
			}
		});
		$A.enqueueAction(action);
	},

	redirect: function (cmp, event, helper) {
		cmp.set('v.genStep', '4');
		cmp.set('v.genStatus', 'Redirecting...');
		
		var qId = cmp.get("v.recordId");
		var quote = cmp.get('v.quoteRecord');
		var docId = cmp.get('v.docId');
		var quoteDocId = cmp.get('v.quoteDocId');
		var clicked = cmp.get('v.clickedButton');
		var agreementId = cmp.get('v.agreementId');

		var type = (clicked == 'esign') ? 'esign' : 'preview';

		var url  = '/apex/QuoteDocumentViewer?scontrolCaching=1&Id=' + quoteDocId + '&quoteId=' + qId + '&type=' + type+'&docId=' + docId;
		if (agreementId != null)
			url+='&agreementId='+agreementId;
			
		console.log('QuoteDocumentViewer URL = ', url);
		var redirect = $A.get("e.force:navigateToURL");
		redirect.setParams({"url": url});
		redirect.fire();
		$A.get("e.force:closeQuickAction").fire();
	}

})
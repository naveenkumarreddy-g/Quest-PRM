({
	showView : function(view, cmp) {
		
		var currentView = cmp.get('v.view');
		console.log('current view ? ', currentView);
		console.log('next view ? ', view);

		var currentViewCmp = cmp.find(currentView+'-view');
		$A.util.toggleClass(currentViewCmp, 'active')

		var nextViewCmp = cmp.find(view+'-view');
		$A.util.toggleClass(nextViewCmp, 'active');

		cmp.set('v.view', view);

	},

	genError: function (msg, cmp) {

		cmp.set('v.genError', true);
		cmp.set('v.genStatus', msg);
		var genSpinner = cmp.find('gen-spinner');
		$A.util.toggleClass(genSpinner, 'hide');

		var genStatus = cmp.find('gen-status');
		$A.util.toggleClass(genStatus, 'slds-text-color_success');
		$A.util.toggleClass(genStatus, 'slds-text-color_error');
	},


})
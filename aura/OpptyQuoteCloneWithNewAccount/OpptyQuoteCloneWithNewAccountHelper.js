({
    constants: {
        'VALIDATE': '1',
        'CLONE_OPPTY': '2',
        'CLOSE_DATE': '3',
        'OPP_PARTNERS': '4',
        'OPP_PRODUCTS': '5',
        'OPP_GROUPS': '6',
        'CLONE_QUOTE': '7',
        'QUOTE_PARTNERS': '8',
        'QUOTE_LINES': '9',
        'QUOTE_CREDITS': '10',
        'SYNC_QUOTE': '11',
        'OPP_STATUS': '12',
        'DONE': '13'
    },
    
    getFunction : function(step) {
        switch (step)
        {
            case this.constants.CLONE_OPPTY:
                return 'c.cloneOpportunity';

            case this.constants.CLOSE_DATE:
                return 'c.setOpptyCloseDate';

            case this.constants.OPP_PARTNERS:
                return 'c.addOpptyPartners';

            case this.constants.OPP_PRODUCTS:
                return 'c.addOpptyProducts';

            case this.constants.OPP_GROUPS:
                return 'c.addOpptyForecastGroups';
                
            case this.constants.CLONE_QUOTE:
                return 'c.cloneQuote';
                
            case this.constants.QUOTE_PARTNERS:
                return 'c.addQuotePartners';
                
            case this.constants.QUOTE_LINES:
                return 'c.addQuoteLines';
                
            case this.constants.QUOTE_CREDITS:
                return 'c.addSalesCredits';
                
            case this.constants.SYNC_QUOTE:
                return 'c.syncToOppty';
                
            case this.constants.OPP_STATUS:
                return 'c.updateOpptyStatus';
                
            default:
                return '';
        }
    },
    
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
        cmp.set('v.errorMsg', msg);
        cmp.set('v.genStatusRetry', 'RETRY STEP');
        
		var genStatus = cmp.find('gen-status');
		$A.util.removeClass(genStatus, 'slds-text-color_success');
		$A.util.addClass(genStatus, 'slds-text-color_error');
	},

    clearError: function (cmp) {
		cmp.set('v.genError', false);
		cmp.set('v.genStatus', '');
        cmp.set('v.errorMsg', '');
        cmp.set('v.genStatusRetry', '');
        
		var genStatus = cmp.find('gen-status');
		$A.util.removeClass(genStatus, 'slds-text-color_error');
		$A.util.addClass(genStatus, 'slds-text-color_success');
    }
})
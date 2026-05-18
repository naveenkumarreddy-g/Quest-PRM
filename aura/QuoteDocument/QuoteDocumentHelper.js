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

	initButtons: function(cmp, helper) {

		var genBtn = cmp.find('gen-btn');
		// check if the generated doc button is enabled for the status
		if (cmp.get('v.generateDocEnabled') == false) {
			$A.util.addClass(genBtn,'link-inactive');
			cmp.set('v.genBtnDesc', 'Not available for the current quote status');
		}

		var esignBtn = cmp.find('esign-btn');

		// Check if the esign button is enabled
		console.log('init button esignEnabled', cmp.get('v.esignEnabled'));
		if (cmp.get('v.esignEnabled') == false) {
			$A.util.addClass(esignBtn,'link-inactive');
			cmp.set('v.esignBtnDesc', 'Not available for the current quote status/ Channel Quotes');
		} else {
			var quote = cmp.get("v.quoteRecord");
			if (quote.Primary_Contact_Email__c == $A.get('$SObjectType.CurrentUser.Email')) {
				$A.util.addClass(esignBtn,'link-inactive');
				cmp.set('v.esignBtnDesc', 'Current logged in user cannot be equal to primary contact on the Quote');
			}
		}

	},

	setDefaultLanguage: function (cmp, helper) {

		var defaultLang = null;
		var langMap = {
			'APJ' : {
				'China' : 'zh_CN',
				'Japan' : 'ja',
				'_' : 'en_MY'
			},
			'EMEA' : {
				'France' : 'fr',
				'Germany' : 'de',
				'Italy' : 'it',
				'Spain' : 'es',
				'_' : 'en_GB'
			},
			'NAM' : {
				'Canada' : 'en_CA',
				'_' : 'en_US'
			},
			'LATAM' : {
				'Brazil' : 'pt_BR',
				'_' : 'es_MX'
			}
		}
		var quote = cmp.get('v.quoteRecord');
        console.log("LanguageMap :", langMap);
		if (quote.Ship_To_Region__c != null && langMap.hasOwnProperty(quote.Ship_To_Region__c)) {
			var cMap = langMap[quote.Ship_To_Region__c];
			var _default = cMap['_'];
            console.log("LanguageMap :", cMap);
			defaultLang = (cMap.hasOwnProperty(quote.SBQQ__ShippingCountry__c) ? cMap[quote.SBQQ__ShippingCountry__c] : _default);
            console.log("LanguageMap :", defaultLang);
		}
        console.log("LanguageMap :", defaultLang);
		cmp.set('v.selectedLanguage', defaultLang);
		return defaultLang;
	},

	getSelectedLangText : function(cmp) {
		var lang = cmp.get('v.selectedLanguage');
		var opts = cmp.get('v.langOptions');
		for(var i in opts) {
			var opt = opts[i];
			if (opt.value == lang) {
				return opt.text;
			}
		}
		return null;
	}
})
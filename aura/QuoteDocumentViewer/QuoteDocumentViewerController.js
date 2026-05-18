({	
	init:  function (cmp, event, helper) {
		
		var url = '/apex/SBQQ__ViewDocument?id=' + cmp.get('v.recordId');
		console.log('url=', url);
		cmp.set('v.pageUrl', url);

		var type = cmp.get('v.type');
		if (type == 'esign') {
			cmp.set('v.isEsign', true);
		}
	},

	back : function(cmp, event, helper) {
		
		var navEvt = $A.get("e.force:navigateToSObject");
		navEvt.setParams({
			"recordId": cmp.get('v.quoteId'),
			"slideDevName": "Detail"
		});
		navEvt.fire()
	}, 

	viewAgreement : function (cmp, event, helper) {
		var navEvt = $A.get("e.force:navigateToSObject");
		navEvt.setParams({
			"recordId": cmp.get('v.agreementId'),
			"slideDevName": "Detail"
		});
		navEvt.fire()
	}
})
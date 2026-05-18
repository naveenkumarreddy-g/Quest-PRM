({
    handleActive: function (cmp, event) {
        var tab = event.getSource();

        var attr = {
            'accountId'   : cmp.get('v.accountId'), 
            'productId'   : cmp.get('v.productId'),
            'quoteId'     : cmp.get('v.quoteId'),
            'quoteLineId' : cmp.get('v.quoteLineId'),
        };

        switch(tab.get('v.id')) {
            case 'asset' :
                // Config asset component to go here
                //this.injectComponent('c:QuoteLineAssetConfig', attr, tab);
                this.injectComponent('c:quoteLineConfigureAsset', attr, tab);
                break;
            case 'partial' :
                this.injectComponent('c:qlePartialPackRenewal', attr, tab);
                break;
            case 'subsume' :
                this.injectComponent('c:SBQuoteLineELASubsume', attr, tab);
                break;
        }
    },
    injectComponent: function (name, attr, target) {
        $A.createComponent(name, attr, function (contentComponent, status, error) {
            if (status === "SUCCESS") {
                target.set('v.body', contentComponent);
            } else {
                throw new Error(error);
            }
        });
    },

    handleTabs: function(cmp, helper) {
        var ws = cmp.find("workspace");
		ws.getAllTabInfo().then(function(response){
			console.log('tabs', response);
			for(var i = 0; i <= response.length-1; i++) {
				var tab = response[i];
				if (tab.hasOwnProperty('subtabs') && tab.subtabs.length > 0) {
					for(var n = 0; n <= tab.subtabs.length-1; n++) {
						var subtab = tab.subtabs[n];
						var attr = subtab.pageReference.attributes;

						if (attr.hasOwnProperty('componentName') && attr.componentName == 'c__QuoteLineSettings') {
							helper.setSubTab(cmp, ws, subtab);
						}
					}
				}
			}
		});
    },

    setSubTab: function(cmp, wsAPI, tab) {
        cmp.set('v.tabId', tab.tabId);
        console.log('Setting Tab ::', tab);
        wsAPI.setTabLabel({
            tabId: tab.tabId,
            label: 'Line Settings'
        });
        wsAPI.setTabIcon({
            tabId: tab.tabId,
            icon: 'utility:settings',
            iconAlt: 'Quote Line Settings'
        });
  
        wsAPI.disableTabClose({
            tabId: tab.tabId,
            disabled: false,
            closeable:true
        });
    },

    closeTab: function(cmp) {

        console.log('QuoteLineSettings.closeTab');
        var ws = cmp.find("workspace");

        ws.getFocusedTabInfo().then(function(response) {
            console.log('response.parentTabId: ', response.parentTabId);
            ws.refreshTab({tabId: response.parentTabId, includeAllSubtabs: true});
        });

        ws.closeTab({tabId: cmp.get('v.tabId')});
       
    },
    getQuoteDataJS : function(component, event, helper) {
        
        let quoteId = component.get('v.quoteId');
        let action = component.get("c.getQuoteData");
        helper.showSpinner(component, event, helper);
        let reqWrp = {};
        reqWrp['quoteId'] = quoteId;
        action.setParams({'reqDataStr' : JSON.stringify(reqWrp)});
        action.setCallback(this, function(response) {
            let state = response.getState();
            if (state === "SUCCESS" ) {
                let resultData = JSON.parse(response.getReturnValue());
                if(resultData.status){
                    let quoteData = resultData.quoteData;
                    if( typeof quoteData != 'undefined' && quoteData != null){
                        component.set('v.showAssetTab', quoteData.isRenewalQuote);
                        component.set('v.showPartialPackRenewalTab', quoteData.isRenewalQuote);
                    }
                }
            }else if (state === "ERROR"){
                let errors = response.getError();
                if(errors) {
                    if (errors[0] && errors[0].message) {
                        let toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "title": "Error!",
                            "type": 'error',
                            "message": errors[0].message
                        });
                        toastEvent.fire(); 
                    }
                }else {
                }
            } 
            helper.hideSpinner(component, event, helper);   
        });
        $A.enqueueAction(action);
    },
    showSpinner : function(component) {
        component.set("v.IsSpinner", true);
    },
    hideSpinner : function(component) {
        component.set("v.IsSpinner", false);
    }
})
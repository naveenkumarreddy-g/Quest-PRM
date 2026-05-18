({
    doInit : function(cmp, event, helper) {

        var myPageRef = cmp.get("v.pageReference");
        var quoteId = myPageRef.state.c__quoteId;
        var quoteLineId = myPageRef.state.c__quoteLineId;
        var productId = myPageRef.state.c__productId;
        var accountId = myPageRef.state.c__accountId;

        cmp.set('v.accountId', accountId)
        cmp.set('v.productId', productId);
        cmp.set('v.quoteId', quoteId);
        cmp.set('v.quoteLineId', quoteLineId);

        //  Process tabs
		helper.handleTabs(cmp, helper);

        // load quote details
        helper.getQuoteDataJS(cmp, event, helper);
        // set visibility flags on tabs

    },

    handleActive: function (cmp, event, helper) {
        helper.handleActive(cmp, event);
    },
    onCloseTab: function(cmp, event, helper) {
        helper.closeTab(cmp);
    },

    closeTab: function(cmp){
        console.log('QuoteLineSettings.closeTab');
        var ws = cmp.find("workspace");

        ws.getFocusedTabInfo().then(function(response) {
            console.log('response.parentTabId: ', response.parentTabId);
            ws.refreshTab({tabId: response.parentTabId, includeAllSubtabs: true});
        });

        ws.closeTab({tabId: cmp.get('v.tabId')});
    },

    onTabClosed: function(cmp, event, helper) {
        var ws = cmp.find("workspace");

        var closedTabId = event.getParam('tabId');
        var settingsTabId = cmp.get('v.tabId');

        console.log('closedTabId = ', closedTabId);
        console.log('settingsTabId = ', settingsTabId);

        if (closedTabId == settingsTabId) {
            
            ws.getFocusedTabInfo().then(function(response) {
                console.log('response.parentTabId: ', response.parentTabId);
                ws.refreshTab({tabId: response.parentTabId, includeAllSubtabs: true});
            });

        }
	},
    onQuoteLineSettingsMessage: function(cmp, message, helper) {
        console.log('received message : ', message.getParam('action'));

        if (message != null) {
            var action = message.getParam('action');

            if (action == 'closeSettingsTab') {
                helper.closeTab(cmp);
            }
        }
    }


})
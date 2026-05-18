({
    checkQuotecalculationStatus: function (component, event, helper, navigationType, count) {
        const maxCount = navigationType === 'UpdateSegment' ? 4 : 10;
        const action = component.get("c.isQuoteCalculationDone");
        action.setParams({ quoteId: component.get("v.quoteId") });
        
        action.setCallback(this, (resp) => {
            
            const state = resp.getState();

            if (!component.isValid()) return;
            if (state === "SUCCESS") {
                const isReady = resp.getReturnValue() === true;
                console.log('isReady: '+isReady);
                if (isReady || count > maxCount) {
                    component.set("v.isLoading", false);
                    component.set("v.loadingText", "");
                    if (navigationType === 'UpdateSegment') {
                        component.set("v.invokeSegmentUpliftUpdate", true);
                        component.set("v.displayLWC", false);

                    } else {
                        component.set("v.displayLWC", true);
                        component.set("v.invokeSegmentUpliftUpdate", false);
                    }
                    return;
                }
                window.setTimeout(() => {
                    this.checkQuotecalculationStatus(component, event, helper, navigationType, count + 1);
                },4000);

            } else if (state === "ERROR") {
                console.log('error quote calc: '+resp.getReturnValue());
                window.setTimeout(() => {
                    this.checkQuotecalculationStatus(component, event, helper, navigationType, count + 1);
                },4000);
            }
        });

        $A.enqueueAction(action);
        console.log("API Call Fired");
    },
    refreshFocusedTab : function(component, event, helper) {
        var workspaceAPI = component.find("workspace");
        if(!workspaceAPI){
            helper.redirectToQLE(component, event, helper);
            return;
        }
        workspaceAPI.getFocusedTabInfo().then(function(response) {

            var focusedTabId = response.tabId;
            //var parentTabId = response.parentTabId;
            helper.redirectToQLE(component, event, helper);
            workspaceAPI.closeTab({tabId: focusedTabId})
            .catch(function(error) {
                console.log(error);
            });
        })
        .catch(function(error) {
            helper.redirectToQLE(component, event, helper);
        }); 
        
    },
    processNavigation : function(component, event, helper) {
        var pageRef = component.get("v.pageReference");
        if (!pageRef || !pageRef.state) {
            console.log('pageReference not available yet');
            setTimeout(() => {
                helper.processNavigation(component, event, helper);
            }, 2000);
            return;
        }
        component.set("v.displayLWC", false);
        component.set("v.invokeSegmentUpliftUpdate", false);
        component.set("v.isLoading", true);
        component.set("v.loadingText", "Waiting for quote calculation to finish...");

        var quoteId = pageRef.state.c__quoteId;
        var navigationType = pageRef.state.c__actionType;

        console.log('Processing navigation', quoteId, navigationType);

        component.set("v.quoteId", quoteId);
        helper.checkQuotecalculationStatus(component, event, helper, navigationType, 1);
    },
    redirectToQLE: function(component, event, helper){
        var quoteId = component.get('v.quoteId');
        var baseUrl = decodeURIComponent(window.location.hostname);
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": 'https://' + baseUrl + '/apex/SBQuoteDispatcherPage?id=' + quoteId + '&time=' + Date.now()
        });
        urlEvent.fire();
        /*setTimeout(() => {
            try{
                window.location.reload();
            }catch(err){}
        }, 5000);*/
    }
})
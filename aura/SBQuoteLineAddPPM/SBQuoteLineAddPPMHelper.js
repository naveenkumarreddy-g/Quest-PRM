({
    
    getQuoteLinesData : function(component, event, helper) {
        var action = component.get("c.getQuoteLinesData");
        this.showSpinner(component, event, helper);
        var reqWrp = {};
        reqWrp['quoteId'] = component.get('v.quoteId');
        reqWrp['opertaion'] = 'ADDPPM';
        reqWrp['offset'] = component.get('v.offset');
    
        action.setParams({'reqDataStr' : JSON.stringify(reqWrp)});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                if(resultData != ''){
                    resultData = resultData.replaceAll('childQuoteLinesWrpList', '_children');
                    resultData = JSON.parse(resultData);  
                    if(resultData.status){

                        if(resultData.isAnyRecord){
                            let nestedData = resultData.quoteWrp;
                            if(nestedData.length){
                                let existingData = component.get('v.gridDataTemp');
                                let allData = existingData.concat(nestedData);
                                component.set('v.gridDataTemp', allData);
                            }
                            let currentOffset = component.get('v.offset');
                            component.set('v.offset', currentOffset + 50);
                            helper.getQuoteLinesData(component, event, helper);
                        }else{
                            let existingData = component.get('v.gridDataTemp');
                            if(existingData.length){
                                component.set('v.isValidOrder', true);
                                component.set('v.isNotValidOrder', false);
                                component.set('v.gridData', existingData);
                                component.set('v.quoteNumber', existingData[0].quoteName);
                                setTimeout(function(){
                                    var tree = component.find('treeGrid');
                                    tree.expandAll();
                                },1000);
                            }else{
                                component.set('v.isValidOrder', false);
                                component.set('v.isNotValidOrder', true);
                            }
                        }
                    }else{
                    }
                }
            }else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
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
            this.hideSpinner(component, event, helper);   
        });
        $A.enqueueAction(action);
    },

    addPPM : function(component, event, helper, lineItemIds) {
        debugger;
        var action = component.get('c.addPPM');
        this.showSpinner(component, event, helper);
        var reqWrp = {};
        let lineItemIdsTemp = [];
        let processedRecords = component.get('v.processedRecords');
        if( (lineItemIds.length - processedRecords) > 20 ){
            lineItemIdsTemp = lineItemIds.slice(processedRecords, processedRecords + 20);
        }else{
            lineItemIdsTemp = lineItemIds.slice(processedRecords, lineItemIds.length);
        }
        
        reqWrp['lineItemsIds'] = lineItemIdsTemp.join(',');
        reqWrp['quoteId'] = component.get('v.quoteId');
        action.setParams({'reqDataStr' : JSON.stringify(reqWrp)});
        action.setCallback(this, function(response) {
            var state = response.getState();
        
            if (state === "SUCCESS" ) {
                var resultData = response.getReturnValue();
                if(resultData != ''){
                    resultData = JSON.parse(resultData);
                    if(resultData.status){

                        let processedRecords = component.get('v.processedRecords');
                        if(lineItemIds.length > processedRecords){
                            component.set('v.processedRecords', processedRecords + 20 );
                            helper.addPPM(component, event, helper, lineItemIds);
                        }else{
                            var toastEvent = $A.get("e.force:showToast");
                            toastEvent.setParams({
                                "mode": "sticky",
                                "title": "Success!",
                                "type": 'success',
                                "message": 'PPM Quote Line(s) added Successfully.'
                            });
                            //toastEvent.fire(); 
                            //var navEvt = $A.get("e.force:closeQuickAction");
                            //navEvt.fire();
                            helper.refreshFocusedTab(component, event, helper);
                        }
                        
                    }else{
                        var toastEvent = $A.get("e.force:showToast");
                        if(resultData.error){
                            toastEvent.setParams({
                                "mode": "sticky",
                                "title": "Error!",
                                "type": 'error',
                                "message":'Invalid pack, we cannot break it.'
                            });
                        }else{
                            toastEvent.setParams({
                                "mode": "sticky",
                                "title": "Error!",
                                "type": 'error',
                                "message":'Error occured during creation of PPM Quote Line(s)'
                            });
                        }
                        toastEvent.fire(); 
                    }
                }
            }else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                    if (errors[0] && errors[0].message) {
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "mode": "sticky",
                            "title": "Error!",
                            "type": 'error',
                            "message": errors[0].message
                        });
                        toastEvent.fire(); 
                    }
                }else {
                }
            }  
            this.hideSpinner(component, event, helper);  
        });
        $A.enqueueAction(action);
    },
    showSpinner : function(component) {
        component.set("v.IsSpinner", true);
    },
    hideSpinner : function(component) {
        component.set("v.IsSpinner", false);
    },
    refreshFocusedTab : function(component, event, helper) {
        debugger;
        
        var workspaceAPI = component.find("workspace");
        workspaceAPI.getFocusedTabInfo().then(function(response) {

            var focusedTabId = response.tabId;
            workspaceAPI.closeTab({tabId: focusedTabId})
            .catch(function(error) {
                console.log(error);
            });
           
            focusedTabId = response.parentTabId;
            workspaceAPI.refreshTab({
                tabId: focusedTabId,
                includeAllSubtabs: true
            });

            var quoteId = component.get('v.quoteId');
            var baseUrl = decodeURIComponent(window.location.hostname);
            var urlEvent = $A.get("e.force:navigateToURL");
            urlEvent.setParams({
                "url": ' https://' + baseUrl + '/apex/SBQuoteDispatcherPage?id=' + quoteId
            });
            urlEvent.fire();
        
        })
        .catch(function(error) {
            console.log(error);
            if(error.indexOf('Error: API') != -1){
                $A.get('e.force:refreshView').fire();
                //window.history.back();
                var quoteId = component.get('v.quoteId');
                var baseUrl = decodeURIComponent(window.location.hostname);
                var urlEvent = $A.get("e.force:navigateToURL");
                urlEvent.setParams({
                    "url": ' https://' + baseUrl + '/apex/SBQuoteDispatcherPage?id=' + quoteId
                });
                urlEvent.fire();
            }
        }); 
        
    } 
})
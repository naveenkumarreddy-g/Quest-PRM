({
    loadAllData : function(cmp, event, helper) {
        helper.showSpinner(cmp);
        Promise.all([
            helper.getQuoteData(cmp, helper.getQuoteDataResponseHandler),
            helper.getQuoteLineData(cmp, helper.getQuoteLineDataResponseHandler)
        ]).then(function(response){

            helper.hideSpinner(cmp);
            
            var data =  cmp.get('v.quoteData');
            if (data.permission != true) {
                // show error message
                var toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({
                    "duration" : 10000,
                    "title": "Error!",
                    "message": 'You do not have sufficient privileges to access this app',
                    "type" : "error"
                });
                toastEvent.fire();
    
                helper.closeTab(cmp);
            }

        }).catch(function(error) {
            //cmp.set("v.status" ,error ) ; 
            console.log(error);
            helper.hideSpinner(cmp);
        });
    },  

    loadQuoteData : function(cmp) {
        console.log('cc: loadQuoteData');
        var hlp = this;
        return new Promise( $A.getCallback( function(resolve, reject) {

            hlp.getQuoteData(cmp).then(function(result){

                hlp.getQuoteDataResponseHandler(cmp, result);

                resolve( result );
            }).catch(function(result){
                reject(result)
            });
        }));

    },

   

    getQuoteData : function(cmp, handler) {
        console.log('cc: getQWuoteData');
        return this._call(cmp, 'getQuoteData', {'quoteId' : cmp.get('v.quoteId')}, handler);
    }, 
    getQuoteDataResponseHandler: function (cmp, result) {
        console.log('cc:gere', result);
        cmp.set('v.quoteData', result.data);
        cmp.set('v.quoteNumber', result.data.name);
        cmp.set('v.currencyCode', result.data.currencyCode);
        cmp.set('v.quoteTotal', result.data.total);
        cmp.set('v.quoteType', result.data.type);
    },

    getQuoteLineData: function(cmp, handler) {
        return this._call(cmp, 'getQuoteLineData', {'quoteId' : cmp.get('v.quoteId')}, handler);
    }, 
    
    getQuoteLineDataResponseHandler: function(cmp, result) {
        var hlp = this;
        console.log('cc:Quotelinedata', result.data);
        var lines = result.data;
        var quoteType = cmp.get('v.quoteType');

        //data = hlp.quoteLineRules(data);
        for (var i in lines) {
            var line = lines[i];

            line.editable = true;
            if (line.sku.endsWith('-PK') || line.sku.endsWith('-KS') || line.sku.endsWith('-CK') || line.sku.indexOf('-PK-') > -1 || line.sku.indexOf('-KS-') > -1 || line.sku.indexOf('-CK-') > -1) {
                line.editable = false;
            }
            if (quoteType == 'Renewal' && (line.sku.endsWith('-PB') || line.sku.endsWith('-CB') || line.sku.indexOf('-PB-') > -1) || line.sku.endsWith('-PL') ) {
                line.editable = false;
            }


            lines[i] = line;
        }
        var data = lines;

        cmp.set('v.quoteLineData', data);
        cmp.set('v.editorData', data);     

    },

    _call : function (cmp, method, params, resultHandler) {
        console.log('cc:here _get');
        
        return new Promise( $A.getCallback(function(resolve, reject) {

            var action = cmp.get( "c." + method );

            action.setParams( {'req' : JSON.stringify(params)} );
            action.setCallback( this , function(response) {
                if(response.getState()=='SUCCESS') {
                    var result = response.getReturnValue();
                    
                    result = JSON.parse(result);
                    console.log('result', JSON.stringify(result));


                    if (result.success == true) {
                        console.log('cc: resultHandler?', resultHandler);
                        if (resultHandler != null && typeof resultHandler == 'function') {
                            resultHandler(cmp, result);
                        }

                        resolve( result );
                    } else {

                        // show error message
                        var toastEvent = $A.get("e.force:showToast");
                        toastEvent.setParams({
                            "duration" : 10000,
                            "title": "Error!",
                            "message": result.msg,
                            "type" : "error"
                        });
                        toastEvent.fire();

                        reject( result );
                    }
                }

                if(response.getState()=='ERROR') {
                    console.log('cc:ERROR', response.getError() ); 
                    reject( response.getError() );
                }

            });

            $A.enqueueAction( action );
        }));
    },

    quoteLineRules: function(lines) {

        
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

						if (attr.hasOwnProperty('componentName') && attr.componentName == 'c__QuoteLineOverride') {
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
            label: 'Override'
        });
        wsAPI.setTabIcon({
            tabId: tab.tabId,
            icon: 'utility:payment_gateway',
            iconAlt: 'Quote Line Override'
        });
  
        wsAPI.disableTabClose({
            tabId: tab.tabId,
            disabled: false,
            closeable:true
        });
    },
    
    save: function(cmp, close) {
        var _self = this;
        
        
        var data = cmp.find('line-editor').getOverrideData();
        console.log('Saving...', JSON.stringify(data));
        if (data.length > 0) {
            _self.showSpinner(cmp);
            this._call(cmp, 'saveOverride', {'data' : data}, null)
                .then(function(response){
                    
                    cmp.find('line-editor').commitValues();

                    _self.hideSpinner(cmp);

                    if (close == true) {
                        setTimeout( $A.getCallback(function(){
                            _self.closeTab(cmp);
                        }), 1500);
                    }

                }).catch(function(error) {
                    console.log(error);
                    _self.hideSpinner(cmp);
                });
        } else {
            if (close == true) {
                _self.closeTab(cmp);
            }
        }
	},

    closeTab: function(cmp) {

        // refresh parent tab and close
        var ws = cmp.find("workspace");
        ws.getFocusedTabInfo().then(function(response) {
            if (cmp.get('v.tabId') == response.tabId) {
                
                if(response.hasOwnProperty('parentTabId') && response.parentTabId != undefined) {
                    ws.refreshTab({tabId: response.parentTabId, includeAllSubtabs: true});
                }


                ws.closeTab({tabId: response.tabId});
            }
        });
       
    },

    showSpinner: function(cmp) {
        cmp.set('v.isLoading', true);
    },

    hideSpinner: function(cmp) {
        setTimeout( $A.getCallback(function(){
            cmp.set('v.isLoading', false);
        }), 1000);
    }
})
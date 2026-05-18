({
    doInit :  function(component, event, helper) {
        debugger;
        try{
            var myPageRef = component.get("v.pageReference");
            var quoteId = myPageRef.state.c__quoteId;
            component.set('v.quoteId', quoteId);

            /*
            var workspaceAPI = component.find("workspace");
            workspaceAPI.getFocusedTabInfo().then(function(response) {
                var focusedTabId = response.tabId;

                workspaceAPI.setTabLabel({
                    tabId: focusedTabId,
                    label: 'ADD PPM'
                });  
            })
            .catch(function(error) {
                console.log(error);
            }); 
            */
            
        }catch(e){}

        var columns = [
            {
                type: 'text',
                fieldName: 'productCode',
                label: 'PRODUCT CODE',
                initialWidth: 250
            },
            {
                type: 'text',
                fieldName: 'productDesc',
                label: 'PRODUCT DESCRIPTION',
                initialWidth: 400
            },
            {
                type: 'text',
                fieldName: 'renewalAssetId',
                label: 'RENEWED ASSET',
                initialWidth: 200
            },
            {
                type: 'text',
                fieldName: 'quoteType',
                label: 'QUOTE LINE TYPE',
                initialWidth: 200
            },
            {
                type: 'text',
                fieldName: 'startDate',
                label: 'START DATE',
                initialWidth: 150
            },
            {
                type: 'text',
                fieldName: 'endDate',
                label: 'END DATE',
                initialWidth: 150
            },
            {
                type: 'number',
                fieldName: 'quantiity',
                label: 'QUANTITY'
            },
            {
                type: 'currency',
                fieldName: 'netUnitPrice',
                label: 'NET UNIT PRICE'
                
            }
        ];
        component.set('v.gridColumns', columns);
        helper.getQuoteLinesData(component, event, helper);
    },
    handleAddPPM: function(component, event, helper) {
        debugger;
        let selectedRows = component.get('v.selectedRows');
        let lineItemIds = [];
        for(let i=0;i<selectedRows.length; i++){
            lineItemIds.push(selectedRows[i].id);
        }
        if(lineItemIds.length){
            helper.addPPM(component, event, helper, lineItemIds);
        }else{
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "mode": "sticky",
                "title": "Error!",
                "type": 'error',
                "message":'Please select at least one Line Item'
            });
            toastEvent.fire(); 
        }
    },
    onSelected : function( component, event, helper ) {
       debugger;
        var selectedRows = event.getParam( 'selectedRows' );
        component.set( 'v.selectedRows', selectedRows );
    },
    handleAddPPMBack: function( component, event, helper ) {
        debugger;
        helper.refreshFocusedTab(component, event, helper);
    }
})
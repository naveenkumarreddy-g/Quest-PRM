/**
 * Created by Rajesh Mudunuri on 4/29/20.
 */

({
    getData: function (cmp) {
        cmp.set('v.isLoading', true);
        var action = cmp.get("c.getTreeGridData");
        var rootId = cmp.get("v.recordId");
        action.setParams({
            parentAccountId: null,
            rootId: rootId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var serverData = response.getReturnValue();
                cmp.set("v.treeDataWrapper",serverData);
                var data = serverData.jsonTree;
                cmp.set("v.ultimateParentId",serverData.ultimateParent);
                console.log('Data From Server data type'+ typeof data);
                console.log('Data From Server'+data);
                console.log('String Json Data'+JSON.stringify(data));
                var parsedGridData = JSON.parse(JSON.stringify(data).split('nodes').join('_children'));
                console.log('parsedGridData'+parsedGridData);
                cmp.set('v.gridData', JSON.parse(parsedGridData));
                cmp.set('v.isLoading', false);
            } else if (state === "ERROR") {
                cmp.set('v.isLoading', false);
                // Error handling here
            }
            // error handling when state is "INCOMPLETE" or "ERROR"
        });
        $A.enqueueAction(action);
    },

    getNestedData: function (cmp, rowId, rootId) {
        var action = cmp.get("c.getTreeGridData");
        action.setParams({
            parentAccountId: rowId,
            rootId: rootId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var serverData = response.getReturnValue();
                var data = serverData.jsonTree;
                console.log('date type'+ typeof data);
                cmp.set('v.isLoading', false);
                //Formatted server side child data
                var parsedNodeData = JSON.parse(JSON.stringify(data).split('nodes').join('_children'));
                var currentGridData = cmp.get("v.gridData");
                // Appending the nested tree asynchronously to the existing grid json
                var newGridData = this.replaceRowData(currentGridData, rowId, parsedNodeData, cmp);
                //resetting the grid with latest data from server
                cmp.set("v.gridData", newGridData);
            } else if (state === "ERROR") {
                cmp.set('v.isLoading', false);
                // Error handling here
            }
            // error handling when state is "INCOMPLETE" or "ERROR"
        });
        $A.enqueueAction(action);
    },

    replaceRowData: function (currentData, rowId, data, cmp) {
        for (var i in currentData) {
            var currentRow = currentData[i];
            //skipping contracts and subscriptions for traversing as we only need nested accounts
            if (currentRow !== null && currentRow.id !== null && currentRow.id.startsWith("001")) {
                var hasChildNode = currentRow.hasOwnProperty('_children'); // identifies child node key
                if (currentRow !== null && typeof (currentRow) == "object") {
                    // Dynamically add the child node to existing JSON
                    if (currentRow.id === rowId) {
                        // replaces current child node with node from server
                        currentData[i]['_children'] = JSON.parse(data)[0]['_children'];
                        //traversing the tree for child nodes
                    } else if (hasChildNode === true) {
                            //going one step down in the object tree if child nodes exists!!
                            this.replaceRowData(currentRow._children, rowId, data, cmp);
                        }
                }
            }
        }
        return currentData;
    },

    showToast: function (component, title, type, msg) {
        let toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "type": type,
            "message": msg
        });
        toastEvent.fire();
    },

    getUltimateParentId: function (cmp,knownParent) {
        var action = cmp.get("c.getTreeGridData");
        action.setParams({ knownParentId : knownParent });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var serverData = response.getReturnValue();
                if(serverData.ultimateParent){
                    cmp.set("v.ultimateParentId",serverData.ultimateParent);
                }else{
                    //Break aura boxcar to initiate new apex transaction
                    // 1 second time lag to break boxcar
                    var timeOut = 1000;
                    window.setTimeout(
                        $A.getCallback(function () {
                            if (cmp.isValid()) {
                                this.getUltimateParentId(cmp,serverData.knownUltimateParent);
                            }
                        }), timeOut);
                }
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                            errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },

    navigateToRecord : function (cmp,accountId) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": accountId,
            "slideDevName": "detail"
        });
        navEvt.fire();
    }
});
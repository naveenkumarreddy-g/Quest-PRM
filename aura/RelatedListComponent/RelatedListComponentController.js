({
    init: function (cmp, event, helper) {
        var object = cmp.get("v.object");
        var fields = cmp.get("v.fields");    
        var relationship = cmp.get("v.relationship");
        var sortOrder = cmp.get("v.sortOrder");
        var conditions = cmp.get("v.conditions");
        var recordId = cmp.get("v.recordId");
        var recordLimit = cmp.get("v.recordLimit");
        
        cmp.set('v.actionNew',cmp.get('v.actionList') ? cmp.get('v.actionList').includes('new') : false);
        
        //LDW these calls apparently don't finish in time for the main fetchData call, so columns is sometimes blank
        //Need to rewrite them so they're sequential.
        
        /*
        helper.getObjLabel(cmp,object);
        helper.getIconName(cmp,object);
        helper.getMaxCount(cmp,recordId,object,conditions,relationship);
        helper.fetchColumns(cmp,event,helper, recordId, fields, object);
        helper.fetchData(cmp,event,helper, recordId, fields, object, sortOrder, conditions, relationship,recordLimit);
        */
        
        var a = cmp.get('c.doObjLabel');
        $A.enqueueAction(a);        
    },

    doObjLabel : function (cmp, event, helper) {
        var next = function() {
            console.log('doIconName next');

            var a = cmp.get('c.doIconName');
            $A.enqueueAction(a);	
        }

        var obj = cmp.get("v.object");
        var action = cmp.get("c.getObjLabel");
        console.log(obj);
        action.setParams({
            "objAPIName": obj
        });
        
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var label = response.getReturnValue();
                cmp.set('v.objectLabel', label);
                console.log('ObjLabel: ' + cmp.get('v.objectLabel'));
                
                next();
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },

    doIconName : function(cmp, event, helper){
        var next = function() {
            console.log('getMaxCount next');

            var a = cmp.get('c.doMaxCount');
            $A.enqueueAction(a);	
        }
        
        var obj = cmp.get("v.object");
        var action = cmp.get("c.getIconName");
        action.setParams({
            "sObjectName": obj
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var iconName = response.getReturnValue();
                if (!cmp.get('v.iconName')) {cmp.set('v.iconName', iconName)};
                console.log('iconName: ' + cmp.get('v.iconName'));
                
                next();
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },

    doMaxCount : function(cmp, event, helper){
        var next = function() {
            console.log('fetchColumns next');

            var a = cmp.get('c.doFetchColumns');
            $A.enqueueAction(a);	
        }
                
        var object = cmp.get("v.object");
        var relationship = cmp.get("v.relationship");
        var conditions = cmp.get("v.conditions");
        var recordId = cmp.get("v.recordId");
        var action = cmp.get("c.getCountRecords");
        action.setParams({
            "recId": recordId,
            "relatedObjectName" : object,
            "conditions" : conditions,
            "relationship" : relationship
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var maxCount = response.getReturnValue();
                cmp.set('v.maxCount', maxCount);
                console.log('maxCount: ' + cmp.get('v.maxCount'));
                
                next();
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },

    doFetchColumns : function(cmp, event, helper) {

        var next = function() {
            console.log('fetchData next');

            var a = cmp.get('c.doFetchData');
            $A.enqueueAction(a);	
        }

        var relatedObjectName = cmp.get("v.object");
        var fields = cmp.get("v.fields");    
        var recordId = cmp.get("v.recordId");
        
        var tableActions = helper.getTableActions(cmp);
        var tileAction 	= helper.setTileActions(cmp);
        var action = cmp.get("c.getColumns");
        action.setParams({
            "recId": recordId,
            "fields": fields,
            "relatedObjectName": relatedObjectName
        });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var columns = response.getReturnValue();
                tableActions.length != 0 ? columns.push({ type: 'action', typeAttributes: { rowActions: tableActions } }) : '';
                cmp.set('v.columns', columns);
                console.log('COLUMNS: ' + JSON.stringify(columns));
                
                next();
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },

    doFetchData : function(cmp, event, helper) {

        var relatedObjectName = cmp.get("v.object");
        var fields = cmp.get("v.fields");    
        var relationship = cmp.get("v.relationship");
        var sortOrder = cmp.get("v.sortOrder");
        var conditions = cmp.get("v.conditions");
        var recordId = cmp.get("v.recordId");
        var recordLimit = cmp.get("v.recordLimit");

        var action = cmp.get("c.getRecords");
        action.setParams({
            "recId": recordId,
            "fields": fields,
            "relatedObjectName": relatedObjectName, 
            "conditions": conditions,
            "sortOrder": sortOrder, 
            "relationship": relationship,
            "recordLimit" : recordLimit.toString()
        });
        console.log("sortOrder: "+ sortOrder);
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var data = response.getReturnValue();
                console.log("raw data:"+JSON.stringify(data));

                if (cmp.get("v.displayFormat") == "List"){
                    cmp.set('v.data', helper.toListData(data,cmp.get("v.columns")));    
                } else {
                    cmp.set('v.data', helper.toTileData(data,cmp.get("v.columns")));  
                }
                console.log('DATA: ' + JSON.stringify(cmp.get('v.data')));
                
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },

    
    newRecord:function(cmp,event,helper){
        console.log("Clicked related");
        var recordTypeModal = cmp.find("rTModal");
        recordTypeModal.createRecord();
    },
    handleRowAction: function (cmp, event, helper) {
        var action = event.getParam('action');
        var row = event.getParam('row');
        switch (action.name) {
            case 'editRecord':
                helper.editRecord(row['Id']);
                break;
            case 'viewRecord':
                helper.viewRecord(row['Id']);
                break;
        }
    },
    viewAll:function(cmp,event,helper){
        var navService = cmp.find("navService");
        var pageReference =        {    
            "type": "standard__component",
            "attributes": {
                "componentName": "c__RelatedListWindow"    
            },    
            "state": {
                "c__object": cmp.get("v.object"),
                "c__objectLabel":cmp.get("v.objectLabel"),
                "c__iconName":cmp.get("v.iconName"),
                "c__fields":cmp.get('v.fields'),
                "c__relationship" : cmp.get("v.relationship"),
                "c__sortOrder" : cmp.get("v.sortOrder"),
                "c__conditions" : cmp.get("v.conditions"),
                "c__recordId" : cmp.get("v.recordId"),
                "c__columns" : cmp.get("v.columns"),
                "c__maxCount" : cmp.get("v.maxCount"),
                'c__actionList': cmp.get("v.actionList") 
            }
        };
        navService.navigate(pageReference);
    },
    refreshTab:function(component,event,helper){
      var workspaceAPI = component.find("workspace");
        workspaceAPI.getEnclosingTabId().then(function(tabId) {
            workspaceAPI.refreshTab({
                      tabId: tabId,
                      includeAllSubtabs: true
             });
        })
        .catch(function(error) {
            console.log(error);
        });  
    },
    onTabRefreshed : function(component, event, helper) {
        var refreshedTabId = event.getParam("tabId"); 
        var workspaceAPI = component.find("workspace"); 
        workspaceAPI.getEnclosingTabId().then(function(tabId) {
            if (refreshedTabId == tabId){
                var action = component.get('c.init');
                component.set('v.data','Spinner');
                $A.enqueueAction(action);
            }
       })
        .catch(function(error) {
            console.log(error);
        });
    } 
})
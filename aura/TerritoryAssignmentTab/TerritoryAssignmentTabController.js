({
	fetchRecords : function(component, event, helper) {
		var rowActions = helper.getRowActions.bind(this, component);
		var sObjectType = component.get("v.sObjectName");
		
		component.set('v.loaded', false);
		component.set("v.isOpen", false);
		component.set("v.isMsgOpen", false);

		//Get column headings
		var columns = helper.setColumnNames(component, rowActions);
		component.set('v.columns', columns);

		//Get territories
		var action = component.get("c.fetchTerritories");
		action.setParams({"acctId" : component.get('v.recordId')});
		action.setCallback(this, function(response){
			var state = response.getState();
			if (state === "SUCCESS") {
				component.set("v.terrList", response.getReturnValue());
				component.set('v.rawData', response.getReturnValue());
				
                var terrList = component.get("v.terrList");
                if (terrList != null && terrList.length > 0) {
					component.set("v.terrMsg", terrList[0].msg);
                } else {
                    component.set("v.terrMsg", "");
                }
				var msg = component.get("v.terrMsg");
                if (msg != null && msg.length > 0) {
                    component.set("v.showMessage", true);
                } else {
                    component.set("v.showMessage", false);
                }
                var show = component.get("v.showMessage");
                
				//Default sort
				helper.doSort('terrName', 'asc', component);

				//Add header actions if successful
				var action = component.get("c.getPicklistValues");
				action.setParams({ });
				action.setCallback(this, function(response){
					var state = response.getState();
					if (state === "SUCCESS") {
						var ret = response.getReturnValue();
						
						//Add header filters
						helper.addHeaderFilters(component, ret);

						//Simulate first filter to exclude territory admin records
						helper.doHeaderAction(component, helper, 'user|Exclude Sharktank', 'userName');
					}
				});
				$A.enqueueAction(action);
		
			}
			component.set('v.loaded', true);
		});
		$A.enqueueAction(action);
		
		//Only enable add button for accounts, not leads
		if (sObjectType == 'Account')
		{
			var action2 = component.get("c.canAddTerritory");
			action2.setParams({ 
			});
			action2.setCallback(this, function(response){
				var state = response.getState();
				if (state === "SUCCESS") {
					console.log(response.getReturnValue());
					component.set("v.canAddTerritory", response.getReturnValue());
				}
			});
			$A.enqueueAction(action2);
		}
		
	},
	
	addTerritory: function (component, event, helper) {
		component.set("v.isOpen", true);
	},
    
	cancelEdit: function (component, event, helper) {
		component.set("v.isOpen", false);
	},
	
	saveTerritory: function (component, event, helper) {
		var terrId = component.get("v.territoryId");
		console.log('selected territory ' + terrId);
		
		var action = component.get("c.addAcctToTerritory");
		action.setParams({"acctId" : component.get('v.recordId'), 
						  "terrId" : component.get("v.territoryId")
						 });
		action.setCallback(this, function(response){
			var state = response.getState();
			
			//error success, there's a message
			component.set("v.isOpen", false);            
			component.set("v.isMsgOpen", true); 
            component.set("v.messageTitle", "Add Territory");
			component.set("v.territoryId", '');   
			
			console.log(response.getReturnValue());
			component.set("v.message", response.getReturnValue());
			
		});
		
		$A.enqueueAction(action);

	}, 
	
    refreshNamedAccount: function (component, event, helper) {
		var aId = component.get("v.recordId");
		console.log('selected acct ' + aId);
		
		var action = component.get("c.refreshNamedAccountFields");
		action.setParams({"acctId" : component.get("v.recordId")
						 });
		action.setCallback(this, function(response){
			var state = response.getState();
            
            component.set("v.isMsgOpen", true); 
            component.set("v.messageTitle", "Refresh Named Account Fields");
            
            console.log(response.getReturnValue());
            component.set("v.message", response.getReturnValue());            
		});
		
		$A.enqueueAction(action);
	}, 
    
	handleRowAction: function (component, event, helper) {
		var action = event.getParam('action');
		var row = event.getParam('row');

		console.log(row.rowId);
		
		if (action.name == 'delete') {
			var action = component.get("c.removeTerritory");
			action.setParams({"acctId" : component.get('v.recordId'), 
							  "rowId" : row.rowId
							 });
			action.setCallback(this, function(response){
				var state = response.getState();
				
				//error success, there's a message
				component.set("v.isOpen", false);            
				component.set("v.isMsgOpen", true); 
				component.set("v.messageTitle", "Delete Territory");
                
				console.log(response.getReturnValue());
				component.set("v.message", response.getReturnValue());
				
			});
			
			$A.enqueueAction(action);            
		}
	},

	handleHeaderAction: function (component, event, helper) {
		var colDef = event.getParam('columnDefinition');
		
		//Filter & column selected
		var filterSelection = event.getParam('action').name;
		var filterCol = colDef.fieldName;

		helper.doHeaderAction(component, helper, filterSelection, filterCol);
	},

	handleSort: function(component, event, helper) {
		helper.handleSort(component, event);
	}	
})
({
		getTerritoryModelList : function(component) {

			//hide output until a territory is selected            
			var theTree = component.find("terrTree");
			$A.util.addClass(theTree, "slds-hide");
			var theDetail = component.find("terrDetail");
			$A.util.addClass(theDetail, "slds-hide");            
			
			//Load list
			var action = component.get('c.getTerritoryModels');
			action.setCallback(this, function(response){
				var state = response.getState();
				if(state === 'SUCCESS'){
					component.set('v.options', response.getReturnValue());
				}else{
					alert('ERROR');
				}
			});
			$A.enqueueAction(action);   
	},

	getTerritorytree : function(component, territoryId) {
		var action = component.get('c.getTerritoryTree');
		action.setParams({
			territoryId : territoryId
		});
        component.set("v.spinner",true);

		action.setCallback(this, function(response){
			var state = response.getState();
			component.set("v.spinner",false);
			if(state === 'SUCCESS'){
				//get lead and respective task list, and initialize with items
				var ret = response.getReturnValue();
				component.set('v.items', ret.items);
				component.set('v.modelName', ret.modelName);
			}else{
				alert('ERROR');
			}
			
			//Set up user grid
			var actions = [{ label: 'Edit', name: 'edit' },
						   {label: 'Delete', name: 'delete'}]            
			component.set('v.userColumns',[
				{label: 'Name', fieldName: 'name', type: 'text'},
				{label: 'Role in Territory', fieldName: 'role', type: 'text'},
				{ type: 'action', typeAttributes: { rowActions: actions } }
			])
		
			//Set up rule grid
			component.set('v.ruleColumns',[
				{label: 'Name', fieldName: 'name', type: 'text', wrapText: true, fixedWidth: 300},
				{label: 'Inherited', fieldName: 'inherited', type: 'boolean', wrapText: false, fixedWidth: 100},
				{label: 'Rule Criteria', fieldName: 'rule', type: 'text', wrapText: true}
			])
			
			//show output
			var theTree = component.find("terrTree");
			$A.util.removeClass(theTree, "slds-hide");
			var theDetail = component.find("terrDetail");
			$A.util.removeClass(theDetail, "slds-hide");              
		});
		$A.enqueueAction(action);
		
	},

	getNodeDetails : function(component, NodeId) {
		var action = component.get('c.getTerritoryDetails');
		
		component.set("v.spinner",true);

		action.setParams({
			recordId : NodeId
		});
		action.setCallback(this, function(response){
			var state = response.getState();
			component.set('v.terr', response.getReturnValue());
		});
		$A.enqueueAction(action);    
		
		//Load user roles list
		action = component.get('c.getUserRoles');
		action.setCallback(this, function(response){
			var state = response.getState();
			component.set("v.spinner",false);
			if(state === 'SUCCESS'){
				component.set('v.roleOptions', response.getReturnValue());
			}else{
				alert('ERROR');
			}
		});
		$A.enqueueAction(action);          
	},
	
	updateUser: function (component, recordId, userId, userRole) {
		var action = component.get('c.updateTerritoryUser');
		
		action.setParams({
			recordId : recordId,
			userId : userId,
			role : userRole,
			terrId : component.get('v.terr.id')
		});
		action.setCallback(this, function(response){
			var state = response.getState();
			if(state === 'SUCCESS'){
				this.getNodeDetails(component, component.get('v.terr.id'));
			}else{
				alert('ERROR');
			}
		});
		$A.enqueueAction(action);  
	},
	
	removeUser: function (component, recordId) {
		var action = component.get('c.removeTerritoryUser');
		
		action.setParams({
			recordId : recordId
		});
		action.setCallback(this, function(response){
			var state = response.getState();
			if(state === 'SUCCESS'){
				this.getNodeDetails(component, component.get('v.terr.id'));
			}else{
				alert('ERROR');
			}
		});
		$A.enqueueAction(action); 
	}
	   
})
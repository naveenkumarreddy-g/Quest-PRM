({
	doInit: function (component, event, helper) {
		
		var workspaceAPI = component.find("workspace");
		workspaceAPI.getFocusedTabInfo().then(function(response) {}).then(function(subtabId) {
			// the subtab has been created, use the Id to set the label
			workspaceAPI.setTabLabel({
				tabId: subtabId,
				label: " Territory Management"
			});
			workspaceAPI.setTabIcon({
				tabId: subtabId,
				icon: "utility:world",
				iconAlt: "Territory Management"
			});

			workspaceAPI.focusTab({tabId : subtabId});                                
		}).catch(function(error) {
			console.log("error in container");
			console.log(error);
		});

		helper.getTerritoryModelList(component);
	},
	
	onChange: function (component, event, helper) {
		var selectedItem = component.find('territoryId').get('v.value');
		component.set('v.terr', null);
		helper.getTerritorytree(component, selectedItem);
	},

	showDetails: function(component,event, helper) {
		var TerrId = event.getParam('name');  
		helper.getNodeDetails(component,TerrId);
	},
   
	handleRowAction: function (component, event, helper) {
		var action = event.getParam('action');
		var row = event.getParam('row');

		switch (action.name) {
			case 'edit':
				component.set("v.editingUser", row);
				component.set("v.editingUserIdBefore", row.userId);
				component.set("v.editingRoleBefore", row.role);
				
				//set this last so that the values above are set before being passed to the custom component, otherwise default user id is null
				component.set("v.isOpen", true);
				
				break;
			case 'delete':
				if(confirm("Are you sure you want to remove this user from the territory?"))
				{
					helper.removeUser(component, row.Id);
				}
				break;
		}
	},

	addUser: function (component, event, helper) {
		const row = new Object();
		row.userId = null;
		row.role = '';

		component.set("v.editingUser", row);
		component.set("v.editingUserIdBefore", row.userId);
		component.set("v.editingRoleBefore", row.role);
		
		//set this last so that the values above are set before being passed to the custom component, otherwise default user id is null
		component.set("v.isOpen", true);
	},

	cancelEdit: function (component, event, helper) {
		component.set("v.isOpen", false);
	},
	
	saveUser: function (component, event, helper) {
		var recordId = component.get('v.editingUser.Id');
		var idBefore = component.get('v.editingUserIdBefore');
		var idAfter = component.get('v.editingUser.userId');
		var roleBefore = component.get('v.editingRoleBefore');
		var roleAfter = component.get('v.editingUser.role');
		
		if (idBefore === idAfter && roleBefore === roleAfter) {
			//alert('same user, no change');
		}
		else {
			//alert('user changed from ' + idBefore + ' to ' + idAfter);
			//alert('role changed from ' + roleBefore + ' to ' + roleAfter);
			helper.updateUser(component, recordId, idAfter, roleAfter);
		}
		component.set("v.isOpen", false);
	}

})
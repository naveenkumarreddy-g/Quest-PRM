({
	handleSort: function(component, event) {
		//Sort from UI event
		var sortedBy = event.getParam('fieldName');
        var sortDirection = event.getParam('sortDirection');
		var oldSortDirection = component.get('v.sortDirection');
		var oldSortedBy = component.get('v.sortedBy');
	  	
		this.doSort(sortedBy, sortDirection, component);
	},
	
	doSort: function(sortedBy, sortDirection, component) {
		//above, or do the initial sort
		var rows = component.get('v.terrList');
		var reverse = sortDirection !== 'asc';

		component.set('v.sortDirection', sortDirection);
        component.set('v.sortedBy', sortedBy);

		rows.sort(this.sortBy(sortedBy, reverse));
        
        component.set('v.terrList', rows);
	},
	
    sortBy: function(field, reverse) {
        var key = function(x) {
                  return x[field];
              };
		reverse = !reverse ? 1 : -1;
		
        return function(a, b) {
            a = key(a)?key(a):'';
            b = key(b)?key(b):'';
            return reverse * ((a > b) - (b > a));
        };
    },
	
	getRowActions: function (component, row, doneCallback) {
		var actions = [];
		var canEdit = component.get("v.canAddTerritory");
		
		var deleteAction = {
			'label': 'Delete',
			'iconName': 'utility:delete',
			'name': 'delete'
		};

		if (row.asgnMethod != 'Named Account' || !canEdit) {
			deleteAction.disabled = 'true';
		}

		actions.push(deleteAction);

		// simulate a trip to the server
		setTimeout($A.getCallback(function () {
			doneCallback(actions);
		}), 200);
	},

	setColumnNames: function (component, rowActions) {
		component.set("v.userCol",0);
		component.set("v.roleCol",1);
		component.set("v.teamCol",3);
		component.set("v.methodCol",4);
		component.set("v.compCol",6);
		component.set("v.dealCol",7);
		component.set("v.prodCol",8);

		return [
			{label: 'User Name', fieldName: 'userName', columnKey: 'userName', type: 'text', initialWidth: 150, sortable: true},
			{label: 'Role', fieldName: 'userRole', columnKey: 'userRole', type: 'text', initialWidth: 90, sortable: true},
			{label: 'Territory', fieldName: 'terrName', columnKey: 'terrName', type: 'Text', initialWidth: 200, sortable: true},
			{label: 'Sales Team', fieldName: 'terrType', columnKey: 'terrType', type: 'Text', initialWidth: 110, sortable: true},
			{label: 'Assignment Type', fieldName: 'asgnMethod', columnKey: 'asgnMethod', type: 'Text', initialWidth: 150, sortable: true},
			{label: 'SRC', fieldName: 'srcName', columnKey: 'srcName', type: 'URL', initialWidth: 80, sortable: true},
			{label: 'Comp Type', fieldName: 'compType', columnKey: 'compType', type: 'Text', initialWidth: 110, sortable: true},
			{label: 'Deal Reg', fieldName: 'dealReg', columnKey: 'dealReg', type: 'Text', initialWidth: 100, sortable: true},
			{label: 'Products', fieldName: 'products', columnKey: 'products', type: 'Text', initialWidth: 150, wrapText: true, sortable: true},
			{type: 'action', typeAttributes: { rowActions: rowActions } }
		];
	},

	addHeaderFilters: function(component, ret) {
		var columns = component.get('v.columns');

		var userCol = component.get("v.userCol");
		var roleCol = component.get("v.roleCol");
		var teamCol = component.get("v.teamCol");
		var methodCol = component.get("v.methodCol");
		var compCol = component.get("v.compCol");
		var dealCol = component.get("v.dealCol");
		var prodCol = component.get("v.prodCol");

		var colIndex = -1;
		var fieldName = '';

		for (let i = 0; i < ret.length; i++ ) {
			//Which column
			if (ret[i].column == 'user') {
				fieldName = 'v.userFilter';
				colIndex = userCol;
			} else if (ret[i].column == 'role') {
				fieldName = 'v.roleFilter';
				colIndex = roleCol;
			} else if (ret[i].column == 'deal') {
				fieldName = 'v.dealFilter';
				colIndex = dealCol;
			} else if (ret[i].column == 'comp') {
				fieldName = 'v.compFilter';
				colIndex = compCol;
			} else if (ret[i].column == 'method') {
				fieldName = 'v.methodFilter';
				colIndex = methodCol;
			} else if (ret[i].column == 'prod') {
				fieldName = 'v.prodFilter';
				colIndex = prodCol;
			}

			//Add actions (same steps for all above just using different index & field to store in)
			var actions = ret[i].actions;
			const actionSet = [actions[0].name];
			component.set(fieldName, actionSet);
			columns[colIndex].actions = actions;
		}

		//Team Member Role actions should come from results to weed out the junk values
		var teamActions = this.getSalesTeamList(component);
		const actionSet = [teamActions[0].name];
		component.set('v.teamFilter', actionSet);
		columns[teamCol].actions = teamActions;

		//Save
		component.set('v.columns', columns);
	},

	getSalesTeamList: function(component) {
		var terrList = component.get('v.terrList');
		var teamSet = new Set([]);
		for (let t in terrList) {
			if (!teamSet.has(terrList[t].terrType)) teamSet.add(terrList[t].terrType);
		}

		var ret = [{label: 'All', checked: true, name: 'team|All'} ];
		for (const t of teamSet) {
			ret.push({label: t, checked: false, name: 'team|' + t});
		}

		return ret;
	},

	getSelectedColumn: function(columns, filterCol) {
		var idx = -1;

		for (let i = 0; i < columns.length; i++ )
		{
			if (columns[i].fieldName === filterCol) {
				idx = i;
				break;
			}
		}	
		
		return idx;
	},

	doHeaderAction: function(component, helper, filterSelection, filterCol) {
		//Skip the default actions
		if (filterSelection == 'clipText' || filterSelection == 'wrapText') return;

		var columns = component.get('v.columns');

		//Get the selected column number
		var idx = helper.getSelectedColumn(columns, filterCol);

		var filterKey = '';
		var filterName = '';

		//Which action is selected
		var actions = columns[idx].actions;

		//Save the current filter selections
		if (filterCol == 'userName') {
			filterKey = 'user|';
			filterName = 'v.userFilter';
		}
		else if (filterCol == 'userRole') {
			filterKey = 'role|';
			filterName = 'v.roleFilter';
		}
		else if (filterCol == 'asgnMethod') {
			filterKey = 'method|';
			filterName = 'v.methodFilter';
		}
		else if (filterCol == 'compType') {
			filterKey = 'comp|';
			filterName = 'v.compFilter';
		}
		else if (filterCol == 'dealReg') {
			filterKey = 'deal|';
			filterName = 'v.dealFilter';
		}
		else if (filterCol == 'products') {
			filterKey = 'prod|';
			filterName = 'v.prodFilter';
		}
		else if (filterCol == 'terrType') {
			filterKey = 'team|';
			filterName = 'v.teamFilter';
		}		

		//Get the stored filters by name.  If 'all' was selected, remove the other options; else remove 'all' and/or include new 
		// filter value. If value selected is already in the list though, they're unselecting so remove it. If they removed
		// the only filter then default to All. then save
		var filterSet = component.get(filterName);
		if (filterSelection == filterKey + 'All') {
			filterSet = [filterSelection];
		} else {
			if (filterSet.includes(filterKey + 'All')) {
				filterSet.splice(filterSet.indexOf(filterKey + 'All'), 1); // 2nd parameter means remove one item only
				filterSet.push(filterSelection);	
			} else if (filterSet.includes(filterSelection)) {
				filterSet.splice(filterSet.indexOf(filterSelection), 1); // 2nd parameter means remove one item only
				if (filterSet.length == 0) {
					filterSelection = filterKey + 'All';
					filterSet = [filterSelection];
				}
			} else {
				filterSet.push(filterSelection);	
			}
		}
		component.set(filterName, filterSet);

		//Do the checkbox selection on the action list
		actions.forEach(function (action) {
			action.checked = (filterSet.includes(action.name));
			console.log(action);
		});

		//Highlight or clear highlight - don't highlight user column
		if (filterSelection.endsWith('|All') || filterCol == 'userName')
			columns[idx].cellAttributes = { class: {fieldName: ''} };
		else
			columns[idx].cellAttributes = { class: {fieldName: 'highlighted'} };


		//*********** Filter the rows *********** 
		var rows = component.get('v.rawData');
		var filteredRows = rows;
		
		//Need all filter options
		var userFilter = component.get('v.userFilter');
		var roleFilter = component.get('v.roleFilter');
		var methodFilter = component.get('v.methodFilter');
		var compFilter = component.get('v.compFilter');
		var dealFilter = component.get('v.dealFilter');
		var prodFilter = component.get('v.prodFilter');
		var teamFilter = component.get('v.teamFilter');

		//Filter the rows
		filteredRows = rows;

		if (!userFilter.includes('user|All')) {
			filteredRows = filteredRows.filter(function (row) {
				return (row.userName != 'Territory Administrator');
			});
		}

		if (!roleFilter.includes('role|All')) {
			filteredRows = filteredRows.filter(function (row) {
				return (roleFilter.includes('role|' + row.userRole));
			});
		}
		
		if (!methodFilter.includes('method|All')) {
			filteredRows = filteredRows.filter(function (row) {
				return (methodFilter.includes('method|' + row.asgnMethod));
			});					
		}

		if (!compFilter.includes('comp|All')) {
			filteredRows = filteredRows.filter(function (row) {
				return (compFilter.includes('comp|' + row.compType));
			});
						}
		
		if (!dealFilter.includes('deal|All')) {
			filteredRows = filteredRows.filter(function (row) {
				return (dealFilter.includes('deal|' + row.dealReg));
			});
		}

		if (!prodFilter.includes('prod|All')) {
			filteredRows = filteredRows.filter(function (row) {
				//Can be only product, last product, or in the middle.  Can't just use 'contains' because 
				// one product could be substring of another
				if (row.products == '' || row.products == null) return false;

				const prodSplit = row.products.split(";");
				for (const prod of prodSplit)
				{
					if (prodFilter.includes('prod|' + prod.trim())) 
						return true;
				}
				return false;
			});
		}

		if (!teamFilter.includes('team|All')) {
			filteredRows = filteredRows.filter(function (row) {
				return (teamFilter.includes('team|' + row.terrType));
			});
		}

		//Save rows & columns
		component.set('v.terrList', filteredRows);
		component.set('v.columns', columns);

		//Redo the sort
		var sortDirection = component.get('v.sortDirection');
		var sortedBy = component.get('v.sortedBy');
		helper.doSort(sortedBy, sortDirection, component);
	}
})
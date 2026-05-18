import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import getData from '@salesforce/apex/ContractConsolidationController.getData';
import getSubscriptions from '@salesforce/apex/ContractConsolidationController.getSubscriptions';
import saveData from '@salesforce/apex/ContractConsolidationController.saveData';

import hasConsolidateContractPermission from '@salesforce/customPermission/Consolidate_Contract';


const CANCELLED_CONSOLIDATED = 'Cancelled - Consolidated';

const COLUMNS = [
	{ fieldName: 'name', label: 'SUBSCRIPTION' },
	{ fieldName: 'code', label: 'PRODUCT' },
	{ fieldName: 'desc', label: 'DESCRIPTION'},
	{ fieldName: 'qty', label: 'RENEWAL QTY'},
	{ fieldName: 'startdate', label: 'START DATE'},
	{ fieldName: 'enddate', label: 'END DATE'},
	{ fieldName: 'renewalprice', label: 'RENEWAL BASE PRICE'},
	{
		type: 'button-icon',
		typeAttributes:{
			iconName: 'utility:edit',
			name: 'edit'
		},
		cellAttributes : {
			class : 'merge-edit-cell'
		}
	}
];


const COLUMNS_WITH_MERGE = [
	{ fieldName: 'NewQuantity', label: 'New Quantity'},
]

const SELECT_COLUMNS = [
	{ fieldName: 'name', label: 'SUBSCRIPTION' },
	{ fieldName: 'code', label: 'PRODUCT' },
	{ fieldName: 'desc', label: 'DESCRIPTION'},
	{ fieldName: 'qty', label: 'RENEWAL QTY'},
	{ fieldName: 'startdate', label: 'START DATE'},
	{ fieldName: 'enddate', label: 'END DATE'},
	{ fieldName: 'renewalprice', label: 'RENEWAL BASE PRICE'}
];

const DIALOG_MSG = {
	'REVERT' : {
		title   : 'Revert Contract Consolidation',
		message :'revert',
		content : 'Are you sure you would like to revert consolidation? This operation cannot be undone.'
	},
	'MERGE' : {
		title   : 'Save Contract Consolidation',
		message : 'merge',
		content : 'Are you sure you would like to save the current consolidation configuration?'
	}
};


export default class ContractConsolidation extends LightningElement {
	//static renderMode = 'light'; 

	@api recordId;

	listview=true;  
	listselection=false;
	selectedSubscriptionId=null;

	loading = false;
	loaded = false;
	contract=null;
	contractNumber=null;
	columns=COLUMNS;
	// Raw sub results
	subResults=null;
	// Complete list of subscriptions
	subscriptions={};
	// Key Map
	keyMap={};
	keyIdMap={};
	// Data that is display on the UI, holds the current consolidation matches and mapping data
	subData=null;

	selectData = null
	selectColumns = SELECT_COLUMNS;
	selectedRows = [];

	@track isDialogVisible = false;
	@track dialogTitle;
	@track originalMessage;
	@track dialogMessage;

	get hasPermission() {
		return hasConsolidateContractPermission;
	}

	/**
	 * Component Init
	 */
	connectedCallback() {
		// get data
		console.log('ContractConsolidation, ', this.recordId);
		
		this.initData();
	}   

	/**
	 * Initailize Data
	 */
	initData() {

		this.startLoading();
		
		getData({contractId: this.recordId})
		.then((result, error)=>{
			if (result) {
				this.contract = result;
				this.contractNumber = this.contract.ContractNumber;
				console.log('contract = ', this.contract);
				
				// if result exists...
				return getSubscriptions({contractId: this.recordId});

			} else if (error) {
				console.error(error);
			}
		})
		.then((result, error)=>{
			if (result) {
				this.processSubscriptionData(result);
			} else if (error) {
				console.error(error);
			}
		})
		.finally(()=> {
			this.loaded = true;
			this.stopLoading();
		});

	}

	/**
	 * Process the loading subscription data
	 * Get the top level subs and build the keys
	 * the keys will be used to compare one top level sub to another. 
	 */

	processSubscriptionData(subs) {

		if (subs.length > 0) {
			this.subResults = subs;
			
			// build Sub Heirarchy - get all top level subs
			this.buildSubscriptionData();
			this.buildKeyMap();
			this.buildSubData();

			console.log('subscriptions = ', this.subscriptions);
			console.log('keyMap = ', this.keyMap);
			console.log('subData = ', this.subData);
		}
	}

	_initSubData(sub) {
		// Parse json consolidated data
		if (sub.hasOwnProperty('Consolidate_Data__c'))
			sub.Consolidate_Data__c = JSON.parse(sub.Consolidate_Data__c);
		else
			sub.Consolidate_Data__c = {original: Object.assign({}, sub)};   

		if (!sub.hasOwnProperty('Consolidated_With__c'))
			sub.Consolidated_With__c=null;

		return sub;
	}

	buildSubscriptionData() {

		let subData = this.subResults;

		// merge
		console.log('this.subResults = ',this.subResults);

		for (var i in this.subResults) {
			var sub = this.subResults[i];

			if (!sub.hasOwnProperty('SBQQ__RequiredById__c') && (!this._IsRevised(sub))) {

				sub = this._initSubData(sub);

				// find revised
				var rev = this._findRevisedSubs(this.subResults, sub.Id);
				
				if (rev.subs.length > 0) {
					sub['_revisedQuantity'] = sub.SBQQ__RenewalQuantity__c + rev.quantity;
					sub['_revisions'] = rev.subs;
				}

				// look for child subs
				var children = this._findSubsByRequiredBy(this.subResults, sub.Id);
				if (children.length>0) {
					for (let c in children)
						children[c] = this._initSubData(children[c]);
					sub.components = children;
				}
				this.subscriptions[sub.Id] = sub;
			}
		}
	}

	_IsRevised(sub) {
		return (sub.hasOwnProperty('SBQQ__RevisedSubscription__c') && sub.SBQQ__RevisedSubscription__c != null) ? true : false
	}

	_findRevisedSubs(subs, revId) {
		var result = {
			quantity:0,
			subs:[]
		};
		for (var i in subs) {
			var sub = subs[i];
			if (this._IsRevised(sub) && sub.SBQQ__RevisedSubscription__c == revId) {
				result.quantity += sub.SBQQ__RenewalQuantity__c;
				var revSub = this._initSubData(sub);
				result.subs.push(revSub);
			}
		}
		return result;
	}

	_findSubsByRequiredBy(subs, requiredById) {
		var result = [];
		for (var i in subs) {
			var sub = subs[i];
			if (sub.SBQQ__RequiredById__c==requiredById && !this._IsRevised(sub)) {

				// find revisions
				var rev = this._findRevisedSubs(this.subResults, sub.Id);
				if (rev.subs.length > 0) {
					sub['_revisedQuantity'] = sub.SBQQ__RenewalQuantity__c + rev.quantity;
					sub['_revisions'] = rev.subs;
				}

				result.push(sub);
			}
		}
		return result;
	}

	buildKeyMap() {
		
		for (var i in this.subscriptions) {
			var sub = this.subscriptions[i];
			var key = sub.SBQQ__ProductName__c+':'+sub.SBQQ__EndDate__c;

			if (sub.hasOwnProperty('components') && sub.components.length>0) {
				var codeArray = [];
				for(var c in sub.components)
					codeArray.push(sub.components[c].SBQQ__ProductName__c);

				codeArray.sort();
				key+='::'+codeArray.join(';');
			}

			this.keyIdMap[sub.Id] = key;
			if (!this.keyMap.hasOwnProperty(key)) 
				this.keyMap[key] = [];

			this.keyMap[key].push(sub.Id);
		}

	}

	/**
	 * Loop Subscriptions and build the data record set
	 */
	buildSubData() {

		var data = [];
		
		for (var s in this.subscriptions) {
			var sub = this.subscriptions[s];
			if (this.hasMatches(sub.Id) && (!sub.hasOwnProperty('Consolidated_With__c') || (sub.hasOwnProperty('Consolidated_With__c') && sub.Consolidated_With__c==null))) {

				sub.Consolidated_Map = {};

				// check if row has consolidated with lines
				var withSubs = this._findConsolidatedWith(this.subscriptions, sub.Id);
				var children = [];
				if (withSubs.length > 0) {
					for (var w in withSubs) {
						var csub = withSubs[w];
						console.log('csub = ', csub.Id);
						sub.Consolidated_Map[csub.Id] = csub; // keep track of merged lines

						let mdl = this._convertToRowModel(csub);
						mdl._child = true;
						children.push(mdl);
					}
				}

				var row = this._convertToRowModel(sub);
				if (children.length > 0)
					row['_children'] = children;

				data.push(row);
			}
		}

		this.subData = data;
	}

	_convertToRowModel(data) {

		var qty = '';
		if (data.hasOwnProperty('Consolidated_Map') && Object.keys(data.Consolidated_Map).length>0)
			qty = data.SBQQ__RenewalQuantity__c;
		else if (data.hasOwnProperty('_revisedQuantity'))
			qty = data['_revisedQuantity'];
		else if (data.hasOwnProperty('SBQQ__RenewalQuantity__c'))
			qty = data.SBQQ__RenewalQuantity__c 
		
		var row = {
			'Id' : data.Id,
			'name' : data.Name,
			'code' : data.SBQQ__ProductName__c,
			'desc' : (data.hasOwnProperty('SBQQ__Product__r') ? data.SBQQ__Product__r.Description : ''),
			'qty' : qty,
			'startdate' : data.SBQQ__StartDate__c,
			'enddate' : data.SBQQ__EndDate__c,
			'renewalprice' : data.Renewal_Base_Price__c,
		};
		return row;
	}

	_findConsolidatedWith(subs, withId) {
		var result = [];
		for (var i in subs) {
			var sub = subs[i];
			if (sub.Consolidated_With__c==withId)
				result.push(sub);
		}
		return result;
	}

	_hasConsolidatedWith(subs, withId) {
		let result = this._findConsolidatedWith(subs,withId);
		return (result.length > 0 ? true : false);
	}


	/**
	 * Check if a subscription has key matches
	 */
	hasMatches(id) {

		if (this.keyIdMap.hasOwnProperty(id)) {
			var key = this.keyIdMap[id];

			if (this.keyMap.hasOwnProperty(key) && this.keyMap[key].length > 1) {
				return true;
			}
		}

		return false;
	}

	handleRowAction(event) {
		const actionName = event.detail.action.name;
		if (actionName == 'edit') {
			const row = event.detail.row;
			if (!row.hasOwnProperty('_child'))
				this.openSelector(row.Id);  
		}
	}

	openSelector(subId) {
		this.selectedSubscriptionId = subId;
		this.listview=false;
		this.listselection=true;
		this.selectedRows=[];
		// build the selector list
		this.buildSelectData(subId);
	}

	handleRowSelection(event){
		
	}
	
	/**
	 * Load all matching subs and exclude current sub
	 */
	buildSelectData(subId) {
		// collect sub id from the matching keys
		
		if (this.keyIdMap.hasOwnProperty(subId)) {
			var key = this.keyIdMap[subId];
			console.log('key = ', key);
 
			if (this.keyMap.hasOwnProperty(key)) {
				var matches = this.keyMap[key];
				console.log('matches = ', matches);

				var data = [];

				// loop matching subs and build the data set for consolidate selection
				for (var i in matches) {
					var sId = matches[i];
					if (sId == subId)
						continue;
					
					if (this.subscriptions.hasOwnProperty(sId)) {
						var sub = this.subscriptions[sId]
						if ((sub.Consolidated_With__c == null || sub.Consolidated_With__c == subId) && this._hasConsolidatedWith(this.subscriptions, sub.Id) == false) {

							var qty = '';
							if (sub.hasOwnProperty('_revisedQuantity'))
								qty = sub['_revisedQuantity'];
							else if (sub.hasOwnProperty('SBQQ__RenewalQuantity__c'))
								qty = sub.SBQQ__RenewalQuantity__c 

							console.log(sub);
							data.push({ 
								'Id' : sub.Id,
								'name' : sub.Name,
								'code' : sub.SBQQ__ProductName__c,
								'desc' : (sub.hasOwnProperty('SBQQ__Product__r') ? sub.SBQQ__Product__r.Description : ''),
								'qty' : qty,
								'startdate' : sub.SBQQ__StartDate__c,
								'enddate' : sub.SBQQ__EndDate__c,
								'renewalprice' : sub.Renewal_Base_Price__c
							});

							// check if consolidated with the selected, check the box
							if (sub.Consolidated_With__c == subId)
								this.selectedRows.push(sub.Id);
						}
					}
				}
				this.selectData = data;
			}
		} else {
			console.log('noope')
		}
	}

	handleOk() {

		this.resetSubsriptionBySelected();

		var selected = this.template.querySelector('.selector').getSelectedRows();
		console.log('selected-rows, ', selected);
		console.log('this.selectedRows, ', this.selectedRows);

		this.mergeSelected(this.selectedSubscriptionId, selected);
		this.buildSubData();

		// clear selections
		this.selectedSubscriptionId = null;
		this.listview=true;
		this.listselection=false;
		this.selectData = null;
		this.selectedRows = [];
	}

	mergeSelected(selectedId, selected) {

		// add selected to the parent
		let topSub = this.subscriptions[selectedId];
		topSub.Consolidated_Map = {};
		let totalQty = this._qty(topSub);
		let topComps = null;

		console.log('merge top sub, ', topSub);

		
		topSub = this.terminateRevised(topSub);
		
		if (topSub.hasOwnProperty('components') && topSub.components.length > 0)
			topComps = topSub.components;

		for (let s in selected) {
			let sId = selected[s].Id;
			let sub =  this.subscriptions[sId];

			sub = this.terminateRevised(sub);

			sub.Consolidated_With__c = selectedId;
			sub.Status__c = CANCELLED_CONSOLIDATED;
			sub.SBQQ__RenewalQuantity__c = 0;
			sub.SBQQ__TerminatedDate__c = this._getToday();
			sub.updated=true;
			totalQty += this._qty(sub);
			topSub.Consolidated_Map[sId]=sub;

			// terminate children / merge comps
			if (sub.hasOwnProperty('components') && sub.components.length > 0) {
				console.log('merging comps', sub.components);

				if (topComps!=null)
					topComps = this.mergeComponents(topComps, sub.components);

				sub.components = this.terminateComponents(sub.components);
			}

			this.subscriptions[sId] = sub;
		}

		topSub.SBQQ__Quantity__c = totalQty;
		topSub.SBQQ__RenewalQuantity__c = totalQty;
		if(topComps!=null)
			topSub.components = topComps;
		topSub.updated=true;
		this.subscriptions[selectedId] = topSub;
		console.log('this.subscriptions :: ', this.subscriptions);
	}

	mergeComponents (targets, sources) {
		//loop target comps, and match with source comp and sum quantity
		for (let t in targets) {

			for (let s in sources) {
				if (targets[t].SBQQ__ProductName__c == sources[s].SBQQ__ProductName__c) {

					// when a component match is found check if the target renewal quantity has been baselined (regular vs revises quantity)
					// we do this here to always ensusre the base line is set for component matches only and only dont once for the topComps
					if (!targets[t].hasOwnProperty('baselineQty') || targets[t].baselineQty==null) {
						targets[t].baselineQty = (targets[t].hasOwnProperty('_revisedQuantity'))? targets[t]['_revisedQuantity'] : targets[t].SBQQ__RenewalQuantity__c;
						targets[t].SBQQ__RenewalQuantity__c = targets[t].baselineQty
					} 

					let sourceQty = (sources[s].hasOwnProperty('_revisedQuantity'))? sources[s]['_revisedQuantity'] : sources[s].SBQQ__RenewalQuantity__c;
					
					targets[t].SBQQ__RenewalQuantity__c += sourceQty;
					break;
				}
			}
		}
		return targets;
	}

	terminateComponents (comps) {
		for (let c in comps) {
			let comp = comps[c];
			comp.Status__c = CANCELLED_CONSOLIDATED;
			comp.SBQQ__RenewalQuantity__c = 0;
			comp.SBQQ__TerminatedDate__c = this._getToday();
			comp.updated=true;
			comps[c] = comp;
		}
		return comps;
	}

	resetSubsriptionBySelected() {
		this.resetSubscription(this.selectedSubscriptionId);

		for (let i in this.selectData) {
			let sub = this.selectData[i];
			this.resetSubscription(sub.Id);
		}
	}

	/**
	 * if a sub record has revised subs linked, then they all must be terminated
	 * since the quantity has been merged with the related 'parent' sub
	 */
	terminateRevised(sub) {
		if (sub.hasOwnProperty('_revisions') && sub['_revisions'].length > 0)
			sub['_revisions'] = this.terminateComponents(sub['_revisions']);

		if (sub.hasOwnProperty('components') && sub.components.length > 0)
			for (let c in sub.components)
				sub.components[c] = this.terminateRevised(sub.components[c]);

		return sub;
	}

	/**
	 * Geneneric reset to reset subscription date to original state.
	 */
	resetSubscription(id) {

		let sub = this.subscriptions[id];
		sub.Consolidated_With__c = null;

		let orig = sub.Consolidate_Data__c.original;
		sub.Status__c = orig.Status__c;
		sub.SBQQ__Quantity__c = orig.SBQQ__Quantity__c;
		sub.SBQQ__RenewalQuantity__c = orig.SBQQ__RenewalQuantity__c;
		sub.SBQQ__TerminatedDate__c = null;
		sub.updated=true;

		this.resetRevised(sub);

		// reset components
		if (sub.hasOwnProperty('components') && sub.components.length > 0) {
			console.log('resetting comps', sub.components);
			sub.components = this.resetComponents(sub.components);
		}

		this.subscriptions[id] = sub;
	}

	resetComponents (comps) {
		for (let c in comps) {
			let comp = comps[c];
			if (comp.hasOwnProperty('Consolidate_Data__c')) {
				let orig = comp.Consolidate_Data__c.original;
				comp.Status__c = orig.Status__c;
				comp.SBQQ__Quantity__c = orig.SBQQ__Quantity__c;
				comp.SBQQ__RenewalQuantity__c = orig.SBQQ__RenewalQuantity__c;
				comp.SBQQ__TerminatedDate__c = null;
				comp.baselineQty=null;
				comp.updated=true;
				comps[c] = comp;
			}
		}
		return comps;
	}

	 resetRevised(sub) {
		if (sub.hasOwnProperty('_revisions') && sub['_revisions'].length > 0)
			sub['_revisions'] = this.resetComponents(sub['_revisions']);

		if (sub.hasOwnProperty('components') && sub.components.length > 0)
			for (let c in sub.components)
				sub.components[c] = this.resetRevised(sub.components[c]);

		return sub;
	}

	_getToday () {
		let curDate = new Date();
		let fmt = new Intl.DateTimeFormat('en', {year: 'numeric', month: '2-digit', day: '2-digit'});
		const [{value: mo}, , {value: da}, , {value: ye}] = fmt.formatToParts(curDate);
		let fmtDate = `${ye}-${mo}-${da}`;

		return fmtDate;
	}

	handleClick(event) {
		try {
			var config = null;
			if (event.target.name=='revert')
				config = DIALOG_MSG.REVERT;
			else if (event.target.name=='merge')
				config = DIALOG_MSG.MERGE;
			
			if (config!=null) {
				this.dialogTitle = config.title;  
				this.dialogMessage = config.content;
				this.originalMessage = config.message;
				this.isDialogVisible=true;
			}
		} catch (e) {
		}
	}


	handleDialogClick(event) {
	  
		try {
			if (event.target.name === 'confirmModal') {
				if (event.detail !== 1) {
					if (event.detail.status === 'confirm') {
						if (event.detail.message == 'revert') {
							console.log('confirm revert');
							try {
								this.doRevert();
							} catch (e) {
								console.log('Do Consolidate ex = ', e);
							}
						} else if (event.detail.message == 'merge') {
							console.log('confirm merge');
							try {
								this.doConsolidate();
							}catch (e) {
								console.log('Do Consolidate ex = ', e);
							}
						}

						this.isDialogVisible=false;
					} else if (event.detail.status === 'cancel') {
						this.isDialogVisible=false;
					}
				}
			}
		} catch (err) {
			//console.log(err);
		}
	}

	/**
	 * Revert all lines and save
	 */
	doRevert() {
		console.log('in revert');
		this.startLoading();

		let subs = this.subscriptions;
		for (let sId in subs) {
			this.resetSubscription(sId);
		}
		this.buildSubData();

		subs = this.subscriptions;
		let subscriptions = this._getSubs(subs);
		// revert paid load
		let contract = {
			contractId : this.recordId,
			subscriptions : subscriptions
		}
		console.log(subscriptions);
		
		// Save condolidation
		saveData({wrapperData: JSON.stringify(contract)})
		.then((result, error)=>{
			if (result) {
			   console.log(result);
			   this.showToast('Revert Consolidation', 'Consolidation reverted successfully', 'success');
			} else if (error) {
				console.error(error);
				this.showToast('Save Error', 'There was an error reverting the contract: '+error, 'error');
			}
		})
		.finally(()=> {
			this.loaded = true;
			this.stopLoading();
		});
	}

	/**
	 * Process the consolidation
	 */
	doConsolidate () {
		console.log('in consolidate');
		this.startLoading();

		let subs = this.subscriptions;
		let subscriptions = this._getSubs(subs);
		console.log('this.subscriptions: ', subs);
		console.log(subscriptions);
		let contract = {
			contractId : this.recordId,
			subscriptions : subscriptions
		}

		if (subscriptions.length == 0) {
			//show alerty
			this.showToast('Save Consolidation', 'No changes detected', 'warning');
			this.stopLoading();
			return;
		}
		
		console.log(contract);
		try {
			console.log('trying');
			// Save condolidation
			saveData({wrapperData: JSON.stringify(contract)})
			.then((result, error)=>{
				if (result) {
					console.log(result);
					this.showToast('Save Consolidation', 'Contract consolidation saved successfully', 'success');
				} else if (error) {
					console.error(error);
					this.showToast('Save Error', 'There was an error saving subscriptions: '+error, 'error');
				}
			})
			.finally(()=> {
				this.loaded = true;
				this.stopLoading();
			});
		} catch(e) {
			console.log('e = ', e);
		}
	}

	_getSubs(subs) {
		let result = [];

		for (let i in subs) {
			let sub = subs[i];
			
			if (sub.hasOwnProperty('updated') && sub.updated == true) {
				result.push(this._toSaveModel(sub));

				if (sub.hasOwnProperty('_revisions') && sub['_revisions'].length > 0) {
					var revs = this._getSubs(sub['_revisions']);
					if (revs.length > 0)
						result = result.concat(revs);
				}

				if (sub.hasOwnProperty('components') && sub.components.length > 0) {
					var comps = this._getSubs(sub.components);
					if (comps.length > 0)
						result = result.concat(comps);
				} 
			}
		}

		return result;
	}

	_toSaveModel(sub) {
		var mdl = {
			Id: sub.Id,
			Status__c: (sub.hasOwnProperty('Status__c') && sub.Status__c != undefined ? sub.Status__c : null),
			SBQQ__Quantity__c: sub.SBQQ__Quantity__c,
			SBQQ__RenewalQuantity__c: sub.SBQQ__RenewalQuantity__c,
			SBQQ__TerminatedDate__c:  (sub.hasOwnProperty('SBQQ__TerminatedDate__c') ? sub.SBQQ__TerminatedDate__c : null),
			Consolidated_With__c : (sub.hasOwnProperty('Consolidated_With__c') ? sub.Consolidated_With__c : null),
			Consolidate_Data__c : (sub.hasOwnProperty('Consolidate_Data__c') ? JSON.stringify(sub.Consolidate_Data__c) : null),
		};
		return mdl;
	}

	_qty(sub) {
		return (sub.hasOwnProperty('_revisedQuantity'))? sub['_revisedQuantity'] : sub.SBQQ__Quantity__c;
	}

	_activeSub(sub) {
		return ((sub.Status__c == '' || sub.Status__c=='Active') && sub.SBQQ__RenewalQuantity__c > 0)? true : false;
	}

	showToast(title, message, variant) {
		const event = new ShowToastEvent({
			title: title,
			message: message,
			variant : variant
		});
		this.dispatchEvent(event);
	}
	
	startLoading() {
		this.loading = true;
	}

	stopLoading() {

		setTimeout(()=>{
			this.loading =false;
		}, 1000);

	}
}
import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';
import { loadStyle} from 'lightning/platformResourceLoader';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue, createRecord } from 'lightning/uiRecordApi';
import {CurrentPageReference} from 'lightning/navigation';

import getAccountByMDMId from '@salesforce/apex/LeadHelper.getAccountByMDMId';
import convertLead from '@salesforce/apex/LeadHelper.convertLead';

import Lead from "./leadDTO";
const FIELDS = Lead.fields;

export default class LeadConvert  extends NavigationMixin(LightningElement) {
	isExecuting = false;
	loaded=false;
	disabled = false;
	activeSections = ['Account', 'Contact', 'Opp'];
	
	@track inputs = {
		createContact: 'new',
		createOpp: 'new',
		noOpp: false
	};

	data;
	account;

	@api recordId;

	@wire(CurrentPageReference)
	getStateParameters(currentPageReference) {
		if (currentPageReference) {
			this.recordId = currentPageReference.state.recordId;
			
		}
	}

	connectedCallback() {
		console.log('recordId = ',this.recordId);

		
	}
	
	@wire(getRecord, { recordId: "$recordId", fields: FIELDS })
	wiredLead({ error, data }) {
		this.data = {
			MDM_Account_Id__c : getFieldValue(data, Lead.ref.MDM_Account_Id__c),
			Salutation : getFieldValue(data, Lead.ref.Salutation),
			FirstName : getFieldValue(data, Lead.ref.FirstName),
			LastName : getFieldValue(data, Lead.ref.LastName),
			RecordTypeId : getFieldValue(data, Lead.ref.RecordTypeId),
			Name : getFieldValue(data, Lead.ref.Name)
		};

		if (this.data.MDM_Account_Id__c != null) {	
			this.loadAccountData();
		}
	}
	
	async loadAccountData() {
		let params = {mdmAccountId: this.data.MDM_Account_Id__c};
		console.log('params ', params);
		try{
			this.account = await getAccountByMDMId(params);

			if (this.account.hasOwnProperty('Id') && this.account.Id != null) {
				this.loaded = true;
			}

		} catch (error) {
			this.dispatchEvent(new ShowToastEvent({title: 'Error Loading Account',message: error.body.message,variant: 'error',}),);
		}
		console.log('account = ',this.account);
	}
	handleCancel(event) {
		this.dispatchEvent(new CloseActionScreenEvent());
	}

	async handleSubmit(e) {

		this.isExecuting =true;

		var params = {
			leadId: this.recordId,
			accountId: this.account.Id,
			contactId: null, 
			oppId: null,
			noOpp: this.inputs.noOpp
		}

		if (this.inputs.createContact == 'existing' && (this.inputs.hasOwnProperty('ConvertContact__c') && this.inputs.ConvertContact__c != ''))
			params.contactId = this.inputs.ConvertContact__c;

		if (this.inputs.noOpp == false && this.inputs.createOpp == 'existing' && (this.inputs.hasOwnProperty('ConvertOpportunity__c') && this.inputs.ConvertOpportunity__c != ''))
			params.oppId = this.inputs.ConvertOpportunity__c;

		try {
			var result = await convertLead(params);
			this.isExecuting =true;
			if (result.success == true) {

				this.dispatchEvent(new ShowToastEvent({ title: "Success", message: "Lead Converted", variant: "success",}));		

				this[NavigationMixin.Navigate]({
					type: 'standard__recordPage',
					attributes: {
						recordId: result.contactId,
						actionName: 'view'
					}
				});
				this.dispatchEvent(new CloseActionScreenEvent());
				return true;
			} else {
				//ADO 18193 cannot just show generic error then have dev do debug logs to figure out it's something
				// the user could have fixed themselves.  Show an actual error message.  Also clear isExecuting so
				// screen doesn't hang...not a good user experience.
				this.isExecuting =false;
				console.log('Error Converting Lead error', result.msg);
				this.dispatchEvent(new ShowToastEvent({title: 'Error Converting Lead',message: result.msg,variant: 'error',}),);
				return false;
			}
		} catch (error) {
			this.isExecuting =false;
			console.log('Error Converting Lead error', error);
			this.dispatchEvent(new ShowToastEvent({title: 'Error Converting Lead',message: error.body.message,variant: 'error',}),);
			return false;
		}

	}


	handleSectionToggle(event) {
		const openSections = event.detail.openSections;

		if (openSections.length === 0) {
			
		} else {
			
		}
	}


	handleInputChange(event) {

		var nameKey = (event.target.tagName == 'LIGHTNING-INPUT-FIELD') ? event.target.fieldName : event.target.name;
		if (event.target.name == 'noOpp') {
			this.inputs[nameKey] = event.target.checked;
		} else {
			this.inputs[nameKey] = event.target.value;
		}
		console.log(nameKey + ' now is set to ' + this.inputs[nameKey]);
	}
}
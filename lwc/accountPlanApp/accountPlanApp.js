import { LightningElement, api, wire } from 'lwc';
import {CurrentPageReference} from 'lightning/navigation';
import getMetadataRecords from '@salesforce/apex/LWCUtils.getMetadataRecords';
import hasPermission from "@salesforce/customPermission/Account_Planning_App";


export default class AccountPlanApp extends LightningElement {
	@api recordId;

	@wire(CurrentPageReference)
	getStateParameters(currentPageReference) {
		if (currentPageReference) {
			console.log('currentPageReference = ',currentPageReference);
			this.recordId = currentPageReference.attributes.attributes.recordId;
		}
	}

	results = [];
	error;

	@wire(getMetadataRecords, {metadataTypeApiName: 'Account_Planning_App'})
	wiredMetadata({ data, error }) {
		if (data) {
			this.results = data;
			this.error = undefined;
		} else if (error) {
			this.results = [];
			this.error = error;
			console.error('Metadata retrieval error:', error);
		}
	}

	get isAppVisible() {

		return hasPermission;

	}

	get url() {

		console.log('Results = ', this.results);

		if (this.results.length > 0) {
			let res = this.results[0];

			// Construct the URL with query parameters
			return `${res.URL__c}${this.recordId}`;
			

		} else {
			return 'http://localhost'
		}
	}
}
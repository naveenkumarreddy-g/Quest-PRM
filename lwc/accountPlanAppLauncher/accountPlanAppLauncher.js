import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import LightningAlert from "lightning/alert";
import getMetadataRecords from '@salesforce/apex/LWCUtils.getMetadataRecords';
import hasPermission from "@salesforce/customPermission/Account_Planning_App";

export default class NavigateToAppAction extends NavigationMixin(LightningElement) {
	@api recordId;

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

	@api invoke() {
		if (hasPermission) {
			let params = {componentDef: "c:accountPlanApp",attributes: {recordId: this.recordId}};
			let paramsStr = btoa(JSON.stringify(params));

			if (this.results.length > 0) {
				let res = this.results[0];

				if (res.Type__c == 'New Tab'){
					window.open(`${res.URL__c}${this.recordId}`, "_blank");
				} else {
					this[NavigationMixin.Navigate]({
						type: 'standard__webPage',
						attributes: {
							url: '/one/one.app#' + paramsStr
						}
					});
				}

			}

		} else {
			
			LightningAlert.open({
				message: "You do not have permission to access this page, please contact your administrator", 
				theme: "warning", 
				label: "Error!"
			});
			
		}
	}
}
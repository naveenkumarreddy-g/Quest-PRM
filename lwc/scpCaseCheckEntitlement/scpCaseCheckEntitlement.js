import { LightningElement, api, wire } from "lwc";
import { getRecord, getFieldDisplayValue, getRecordNotifyChange } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent'
import checkEntitlement from '@salesforce/apex/CaseEntitlementCheckServiceLayer.checkEntitlement';

import ENTITLEMENTSTATUS_FIELD from '@salesforce/schema/Case.SCP_Entitlement_Status__c';
const fields = [ENTITLEMENTSTATUS_FIELD];

export default class scp_CaseCheckEntitlement extends LightningElement {
    isExecuting = false;
    toastTitle = '';
    toastMessage = '';
    toastVariant = '';
    initialEntitlementStatus = '';

    @api recordId; 

    @api async invoke() {
        if (this.isExecuting) {
            return;
        }
        this.isExecuting = true;

        this.setInitialEntitlementStatus();
        this.doEntitlementCheck()
    }

    @wire(getRecord, { recordId: '$recordId', fields })
    initialCase;
    
    doEntitlementCheck() {
        checkEntitlement({ 
            caseId: this.recordId,
            doUpdate: true
        })
        .then(caseRecord => {
            
            if(caseRecord.SCP_Entitlement_Status__c === this.initialEntitlementStatus) {
                this.toastTitle = 'Entitlement Check Completed!';
                this.toastMessage = 'Entitlement was rechecked and no change in status made';
                this.toastVariant = 'info';
            } else if (caseRecord.SCP_Entitlement_Status__c === 'True' && this.initialEntitlementStatus === 'False') {
                this.toastTitle = 'Entitlement Check Completed!';
                this.toastMessage = 'Entitlement was rechecked and now is entitled. The case is now reopened.';
                this.toastVariant = 'success';
            } else if (caseRecord.SCP_Entitlement_Status__c !== 'True' && this.initialEntitlementStatus === 'True') {
                this.toastTitle = 'Entitlement Check Completed!';
                this.toastMessage = 'Entitlement was rechecked and is no longer entitled.  The case is now closed.';
                this.toastVariant = 'warning';
            } else if (caseRecord.SCP_Entitlement_Status__c === 'True' && this.initialEntitlementStatus === 'Incomplete') {
                this.toastTitle = 'Entitlement Check Completed!';
                this.toastMessage = 'Entitlement was rechecked and now is entitled.';
                this.toastVariant = 'success';
            }

            this.showNotification();
            this.isExecuting = false;
            getRecordNotifyChange([{recordId: this.recordId}]);
        })
        .catch( error => {
            this.toastTitle = 'Entitlement check did not complete';
            this.toastMessage = error.body.message;
            this.toastVariant = 'error';
            this.showNotification();
            this.isExecuting = false;
        });
    }

    showNotification() {
        const evt = new ShowToastEvent({
            title: this.toastTitle,
            message: this.toastMessage,
            variant: this.toastVariant
        });
        this.dispatchEvent(evt);
    }

    
    setInitialEntitlementStatus() {
        this.initialEntitlementStatus = getFieldDisplayValue(this.initialCase.data, ENTITLEMENTSTATUS_FIELD);
    }
}
import { LightningElement, api } from 'lwc';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import { subscribe, onError } from 'lightning/empApi';

export default class scp_CaseEntitlementListener extends LightningElement {
    channelName = '/data/CaseChangeEvent';
    
    // Initializes the component
    connectedCallback() {
        // Subscribe to object specific channel
        this.subscribeChannel();

        // Register error listener
        this.registerErrorListener();
    }

    subscribeChannel() {
        // Callback invoked whenever a new event message is received
        const messageCallback = function (response) {
            // Response contains the payload of the new message received
            const subscriptionFields = response?.data?.payload?.ChangeEventHeader?.changedFields;
            if( subscriptionFields !== null && subscriptionFields !== undefined && subscriptionFields.includes('SCP_Entitlement_Last_Checked__c')) {
                const changedRecords = response.data.payload.ChangeEventHeader?.recordIds;
                let changedIds = [];
                changedRecords.forEach(element => {
                    const splitArray = element.split(' ');
                    let record = {};
                    record.recordId = splitArray[splitArray.length-1];
                    changedIds.push(record);
                });
                getRecordNotifyChange(changedIds);
            }
        };

        // Invoke subscribe method of empApi. Pass reference to messageCallback
        subscribe(this.channelName, -1, messageCallback);
    }

    registerErrorListener() {
        // Invoke onError empApi method
        onError((error) => {
            // Error contains the server-side error
            console.log('Received error from server: ', JSON.stringify(error));
        });
    }
}
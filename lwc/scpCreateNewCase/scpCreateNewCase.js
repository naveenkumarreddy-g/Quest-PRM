/**
 * NOTE: THIS COMPONENT USES AN UNSUPPORTED PARAMETER FOR THE OOTB
 *          NAVIGATIONMIXIN COMPONENT: "useRecordTypeCheck".
 *          IF THIS COMPOENENT BREAKS, THIS SECTION WILL NEED TO BE
 *          REVISED
 */

import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { encodeDefaultFieldValues } from 'lightning/pageReferenceUtils';
import { getRecord, getFieldValue  } from 'lightning/uiRecordApi';

import ACCOUNTID_FIELD from '@salesforce/schema/Contact.AccountId';
const fields = [ACCOUNTID_FIELD];

export default class scp_CreateNewCase  extends NavigationMixin(LightningElement)  {

    @api recordId;

    isExecuting = false;

    @api async invoke() {
        
        if (this.isExecuting) {
            return;
        }

        this.isExecuting = true;

        this.navigateToCaseCreate();

        this.isExecuting = false;
    }

    @wire(getRecord, { recordId: '$recordId', fields })
    contactRecord;

    navigateToCaseCreate() {

        const encodedDefaultValues = encodeDefaultFieldValues({
            ContactId: this.recordId,
            AccountId: getFieldValue(this.contactRecord.data, ACCOUNTID_FIELD)
        });

        this[NavigationMixin.Navigate]({
            type: "standard__objectPage",
            attributes: {
              objectApiName: "Case",
              actionName: "new"
            },
            state: {
                useRecordTypeCheck: 1,
                defaultFieldValues: encodedDefaultValues
            }
          });
    }
}
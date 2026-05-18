import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { CloseActionScreenEvent } from 'lightning/actions';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord, getFieldValue, createRecord } from 'lightning/uiRecordApi';
import getScpRecordTypes from '@salesforce/apex/SCP_Utilities.getScpCaseRecordTypePicklist'
import Case from "./scpCaseObjectSchema";
import modalCss from '@salesforce/resourceUrl/SCPLWCModalCss';
import { loadStyle} from 'lightning/platformResourceLoader';
import assignCase from '@salesforce/apex/SCPCaseHelper.assignCase';

const FIELDS = Case._fields;

export default class ScpCreateRelatedCase extends NavigationMixin(LightningElement) {
    
    isExecuting = false;
    @track isSupportProductRequired = false;
    @track isAccountDisabled = true;
    @track isContactDisabled = true;

    @api recordId;
    
    rtOptions;

    recordTypeId;
    recordTypeName;

    parentAccountId;
    parentContactId;
    parentEndUserAccountId;
    parentDescription;
    parentSubject;
    parentSupportProductId;
    parentSupportProductModule;
    parentSupportProductSubProduct;
    parentSupportProductVersion;

    connectedCallback() {

        Promise.all([
             loadStyle(this, modalCss)
         ]);
            
     }

    @wire(getRecord, {recordId: '$recordId', fields: FIELDS})
    wiredCase({ error, data }) {
        if(data) {

            this.recordTypeId = getFieldValue(data, Case._ref.RecordTypeId);
            this.recordTypeName = getFieldValue(data, Case._ref.RecordTypeName);  
            this.parentAccountId = getFieldValue(data, Case._ref.AccountId);
            this.parentContactId = getFieldValue(data, Case._ref.ContactId);
            this.parentEndUserAccountId = getFieldValue(data, Case._ref.EndUserAccountId);
            this.parentDescription = getFieldValue(data, Case._ref.Description);
            this.parentSubject = getFieldValue(data, Case._ref.Subject);
            this.parentSupportProductId = getFieldValue(data, Case._ref.SupportProductId);
            this.parentSupportProductModule = getFieldValue(data, Case._ref.SupportProductModule);
            this.parentSupportProductSubproduct = getFieldValue(data, Case._ref.SupportProductSubProduct);
            this.parentSupportProductVersion = getFieldValue(data, Case._ref.SupportProductVersion);
            
            if(this.recordTypeName) {
                this.isSupportProductRequired = this.setSupportProductRequired();
                this.isAccountDisabled = this.setAccountDisabled();
                this.isContactDisabled = this.setContactDisabled();
            }
            
        } else if(error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error Retrieving Parent Case Data',
                    message: error.body.message,
                    variant: 'error',
                }),
            );
        }
    }

    @wire(getScpRecordTypes)
    wiredRecordTypes({ error, data }) {
        if (data) {
            this.rtOptions = data;

        } else if (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error Retrieving CaseTypes',
                    message: error.body.message,
                    variant: 'error',
                }),
            );
        }
    }

    handleCancel(event) {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handleSave(event) {
        this.template.querySelectorAll('lightning-input-field').forEach(element => element.reportValidity());
    }

    handleSubmit(event) {
        
        // stop the form from submitting
        event.preventDefault();

        this.isExecuting = true;

        const fields = event.detail.fields;
        fields['sObjectType'] = 'Case';
        fields[Case.ParentId] = this.recordId;
        fields[Case.RecordTypeId] =  this.recordTypeId;

        if(fields[Case.SupportProductId] === this.parentSupportProductId) {
            fields[Case.SupportProductModule] = this.parentSupportProductModule;
            fields[Case.SupportProductSubProduct] = this.parentSupportProductSubProduct;
            fields[Case.SupportProductVersion] = this.parentSupportProductVersion;
        }

        assignCase({cases: [fields], assignmentRuleName: 'Quest Master Case Assignement Rule' })
            .then(cases => {
                this.isExecuting = false;
        
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Related Case Created',
                        variant: 'success'
                    }),
                );
    
                this[NavigationMixin.Navigate]({
                    type: 'standard__recordPage',
                    attributes: {
                        recordId: cases[0].Id,
                        actionName: 'view'
                    }
                });                
                this.dispatchEvent(new CloseActionScreenEvent());

            }).catch((error) => {
                this.isExecuting = false;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error Creating Related Case',
                        message: error.body.message,
                        variant: 'error',
                    }),
                );
            });
   }

    handleCaseTypeChange(event) {
        this.recordTypeId = event.detail.value;
        var index = this.rtOptions.findIndex(x => x.value === event.detail.value);
        if(index != -1) {
            this.recordTypeName = this.rtOptions[index].label;
            this.isSupportProductRequired = this.setSupportProductRequired();
            this.isAccountDisabled = this.setAccountDisabled();
            this.isContactDisabled = this.setContactDisabled();
        }
    }

    setSupportProductRequired() { 
        return this.recordTypeName === 'Technical Support';
    }

    setAccountDisabled() { 
        let accountField = this.template.querySelector('.accountField');
        if(this.recordTypeName !== 'Technical Support' && accountField.value !== this.parentAccountId){
            accountField.value = this.parentAccountId;
        }
        return this.recordTypeName !== 'Technical Support';
    }

    setContactDisabled() { 
        let contactField = this.template.querySelector('.contactField');
        if(this.recordTypeName !== 'Technical Support' && contactField.value !== this.parentContactId){
            contactField.value = this.parentContactId;
        }
        return this.recordTypeName !== 'Technical Support';
    }

}
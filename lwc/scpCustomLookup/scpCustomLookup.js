import { LightningElement,api,track,wire } from 'lwc';
import SupportProductsFuzzySearch from '@salesforce/apex/SCP_Utilities.supportProductsFuzzySearch';

export default class ScpCustomLookup extends LightningElement {

    @api value;
    @api iconName;
    @api label;
    @api placeholder;
    @api recordTypeName;
    @api required = false;
    @api objectName;
    @track searchString;
    @track selectedRecord;
    @track recordsList;
    @track message;
    @track showPill = false;
    @track showSpinner = false;
    @track showDropdown = false;
    selectedRecordName;
    selectedRecordId;

    fetchData() {
        this.showSpinner = true;
        this.message = '';
        this.recordsList = [];

        console.log('fetchdata value ' + this.value);
        console.log('fetchdata this.searchString ' + this.searchString);
        SupportProductsFuzzySearch({searchTerm : this.searchString, filter : this.value})
        .then(result => {
            if(result && result.length > 0) {
                if(this.value) {
                    this.selectedRecord = result[0];
                    this.selectedRecordId = result[0].Id;
                    
                    this.showPill = true;
                } else {
                    this.recordsList = result;
                }
            } else {
                this.message = "No Records Found for '" + this.searchString + "'";
            }
            this.showSpinner = false;
        }).catch(error => {
            this.message = error.message;
            this.showSpinner = false;
        })
        if(!this.value) {
            this.showDropdown = true;
        }
    }

    blurEvent() {
        this.showDropdown = false;
    }

    connectedCallback() {
        if(this.value)
            this.fetchData();
    }

    required() {
        return this.recordTypeName == 'SCP_' ||
               this.recordTypeName == '';
    }

    onRecordRemove(event) {
        const passEventr = new CustomEvent('selectionremove', { detail: {}});  
           this.dispatchEvent(passEventr);  
    }
    
    onRecordSelection(event) {
        const passEventr = new CustomEvent('recordselection', {  
            detail: { selectedRecordId: this.selectedRecordId, selectedValue: this.selectedRecordName }  
           });  
           this.dispatchEvent(passEventr);  
    }

    removeItem() {
        this.showPill = false;
        this.value = '';
        this.selectedRecord = '';
        this.searchString = '';
        this.onRecordRemove();
    }

    searchRecords(event) {
        this.searchString = event.target.value;
        if(this.searchString) {
            this.fetchData();
        } else {
            this.showDropdown = false;
        }
    }

    selectItem(event) {
        console.log('select event target key ' + event.currentTarget.dataset.key);
         
        if(event.currentTarget.dataset.key) {
            var index = this.recordsList.findIndex(x => x.Id === event.currentTarget.dataset.key)
            console.log('event.currentTarget.dataset.key ' + event.currentTarget.dataset.key);
            console.log('event.currentTarget.dataset.name ' + event.currentTarget.dataset.name);
             
            if(index != -1) {
                this.selectedRecord = this.recordsList[index];
                this.value = this.selectedRecord.Id;
                this.showDropdown = false;
                this.showPill = true;
                this.selectedRecordId = event.currentTarget.dataset.key;  
                this.selectedRecordName = event.currentTarget.dataset.name;

                this.onRecordSelection();
            }
        }
    }
 
    // method called by parent to set a defult record
    @api
    setDefaultSupportProduct() {
        this.fetchData();
    }

    showRecords() {
        if(this.recordsList && this.searchString) {
            this.showDropdown = true;
        }
    }

    @api
    isInputValid() { 
        console.log('child isInputValid');
        let isValid= true;
        let inputFields = this.template.querySelectorAll('.validate');

        inputFields.forEach(inputField => {
            console.log('child inputFIeld = ' + inputField);
            if(!inputField.checkValidity()) {
                console.log('child inputFIeld report = ' + inputField.reportValidity());
                inputField.reportValidity();
                isValid = false;
            }
        });
        this.uiIsvalid = isValid;
        return isValid;
    }
}
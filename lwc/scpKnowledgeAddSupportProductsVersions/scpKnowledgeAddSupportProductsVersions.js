import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

import getSupportProductVersions from '@salesforce/apex/SCP_KnowledgeLWCHelper.getExistingArticleSupportProductVersions';
import createASPVs from '@salesforce/apex/SCP_KnowledgeLWCHelper.createKnowledgeSupportProductsVersions';

export default class ScpKnowledgeAddSupportProductsVersions extends LightningElement {


    @api recordId;
    isExecuting = false;
    spvSelectAllLabel = 'Select all';
    isSaveDisabled = false;

    allSupportProducts;


    connectedCallback() {
        this.getSPVData();
    }
    
    getSPVData() {
        this.isExecuting = true;
        getSupportProductVersions({ 
            knowledgeArticleVersionId: this.recordId
        })
        .then(data => {
            this.allSupportProducts = data;
            this.isExecuting = false;
            this.setIsSaveDisabled();
        })
        .catch( error => {
            this.isExecuting = false;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error Retrieving Support Products & Versions',
                    message: error.body.message,
                    variant: 'error',
                }),
            );
        });
    }

    handleSupportProductChange(event) {
        console.log(event);

        this.allSupportProducts = this.allSupportProducts
            .map(sp => ({
                ...sp,
                spChecked: (sp.spId === event.target.value) ? event.target.checked : sp.spChecked
            })
        );
        
        //if support product is unchecked, uncheck all related versions
        if(!event.target.checked) {
            this.allSupportProducts = this.allSupportProducts
                .map(sp => ({
                    ...sp,
                    versions: sp.versions.map(spv =>({
                        ...spv,
                        checked: (sp.spId === event.target.value) ? event.target.checked : spv.checked
                    }))
                })
            );
        }

        this.setIsSaveDisabled();
    }

    handleSupportProductVersionChange(event) {
        console.log(event);

        this.allSupportProducts = this.allSupportProducts
            .map(sp => ({
                ...sp,
                versions: sp.versions.map(spv =>({
                    ...spv,
                    checked: (spv.spvId === event.target.value || sp.spId === event.target.value) ? event.target.checked : spv.checked
                }))
            })
        );

        if(event.target.label !== this.spvSelectAllLabel) {
            this.determineSelectAllStatus();
        }

        this.setIsSaveDisabled();
    }

    determineSelectAllStatus() {
        console.log(this.allSupportProducts);

        this.allSupportProducts = this.allSupportProducts
            .map(sp => ({
                ...sp,
                versions: sp.versions.map(spv =>({
                    ...spv,
                    checked: spv.label !== this.spvSelectAllLabel ? spv.checked : this.allVersionsChecked(sp.versions) ? true : false
                }))
            })
        );
    }

    allVersionsChecked(versionsArray) {
        
        let allVersionsSelected = true;
        for(let i = 0; i < versionsArray.length; i++) {
            let spv = versionsArray[i];
            if(spv.label !== this.spvSelectAllLabel && !spv.checked) {
                allVersionsSelected = false;
                break;
            }
        }

        return allVersionsSelected;
    }

    setIsSaveDisabled() {
        let disableSave = false;

        let spsWithoutSPV = this.allSupportProducts
            .filter(sp => sp.spChecked && sp.versions.filter(spv => spv.checked).length < 1);

        if(spsWithoutSPV.length > 0) {
            disableSave = true;
        }

        this.isSaveDisabled = disableSave;
    }

    handleCancel(event) {
        // Add your cancel button implementation here
        this.dispatchEvent(new CustomEvent('CloseModal'));
    }
    
    handleSubmit(e) {
         // Add your updateRecord implementation
         this.isExecuting = true;
         createASPVs({ 
            knowledgeArticleVersionId: this.recordId,
            spspvRecords: this.allSupportProducts
        })
        .then(data => {
            // Close the modal window and display a success toast
            this.dispatchEvent(new CustomEvent('CloseModal'));
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Article Support Products and Version details updated!',
                    variant: 'success'
                })
            );
        })
        .catch( error => {
            this.isExecuting = false;
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error Updating Support Products & Versions',
                    message: error.body.message,
                    variant: 'error',
                }),
            );
        });       
    }
}
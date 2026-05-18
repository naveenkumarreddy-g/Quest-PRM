import { LightningElement, wire, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

// Import message service features required for publishing and the message channel
import { publish, MessageContext } from 'lightning/messageService';
import quotelineSettingChannel from '@salesforce/messageChannel/QuoteLineSettingsChannel__c';

import getData from '@salesforce/apex/QLEPartialPackRenewalController.getData';
import getLines from '@salesforce/apex/QLEPartialPackRenewalController.getLines';
import partialRenew from '@salesforce/apex/QLEPartialPackRenewalController.partialRenew';



var columns = [
    { fieldName: 'SBQQ__ProductCode__c', label: 'PRODUCT CODE' },
    { fieldName: 'Renewed_Asset__c', label: 'RENEWED ASSET' },
    { fieldName: 'Quote_Line_Type__c', label: 'QUOTE LINE TYPE' },
    { fieldName: 'SBQQ__StartDate__c', label: 'START DATE' },
    { fieldName: 'SBQQ__EndDate__c', label: 'END DATE' },
    { fieldName: 'SBQQ__Quantity__c', label: 'QUANTITY' },
    { fieldName: 'SBQQ__NetPrice__c', label: 'NET UNIT PRICE' }
];


export default  class QlePartialPackRenewal extends LightningElement {
    @api quoteId;
    @api accountId;
    @api quoteLineId;
    @api productId;

    loading = false;
    invalidLine = false;
    loaded = false;
    showComponents = false;
    showActions = true;
    line = null;
    columns = columns;
    data = [];

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        console.log('quoteId = '+this.quoteId);
        console.log('accountId = '+this.accountId);
        console.log('quoteLineId = '+this.quoteLineId);
        console.log('productId = '+this.productId);

        getData({quoteLineId: this.quoteLineId})
        .then((result, error)=>{
            if (result) {
                this.line = result;
                console.log('line = ', this.line);
                this.loaded = true;
                
                // Make sure the line is a maintenance pack
                if (this.line.SBQQ__ProductCode__c.indexOf('-KS') > -1) {
                    this.loadComponents();
                } else {
                    this.invalidLine = true;
                }


            } else if (error) {
                console.error(error);
            }
        });

    }

    loadComponents() {

        getLines({quoteLineId: this.quoteLineId})
        .then((result, error)=>{
            if (result) {
                this.data = result;
                if (this.data.length>0)
                    this.showComponents=true;

            } else if (error) {
                console.error(error);
            }
        });

    }


    renew() {
        var selectedRows = this.template.querySelector('lightning-datatable').getSelectedRows();  

        console.log('selectedRows', selectedRows)

        let lineDeletes = [];
        let lineKeeps = [];

        if (selectedRows.length == 0) {
            this.toast('Renew', 'Atleast 1 component must be selected', 'warning');
            return;
        }

        // Add Pack header line
        lineDeletes.push(this.line.Id);

        for(var s in selectedRows) {
            var row = selectedRows[s];
            lineKeeps.push(row.Id);
        }

        //populate remaining deletes
        
        for (var r in this.data) {
            var line = this.data[r];
            console.log(line.Id);
            //if its not in keeps then delete
            if (!lineKeeps.includes(line.Id)) {
                lineDeletes.push(line.Id);
            }
        }

        console.log(lineDeletes);
        console.log(lineKeeps);

        this.showComponents=false;
        this.showActions=false;
        this.loading=true;
        partialRenew({deletes: lineDeletes, keeps: lineKeeps, quoteId:this.quoteId})
            .then((result, error) => {
                if (result) {
                    console.log('save result ', result);
                    this.toast('Renew', 'Partial renewal processed successfully', 'success');
                    publish(this.messageContext, quotelineSettingChannel, {action: 'closeSettingsTab'});
                } else if (error) {
                    console.error(error);
                    this.showComponents=true;
                    this.showActions=true;
                }
            }).finally(()=>{
                this.loading=false;
            })
    }   

    toast(title, message,variant='success', mode='dismissable') {

        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: mode
        });
        this.dispatchEvent(event);

    }
}
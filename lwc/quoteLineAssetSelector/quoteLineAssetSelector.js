import { LightningElement, wire, api } from 'lwc';
import loadAssetList from '@salesforce/apex/QuoteLineAssetConfigController.loadAssetList';

const columns = [
    { label: 'Asset', fieldName: 'Name' },
    { label: 'Status', fieldName: 'Status' },
    { label: 'Product', fieldName: 'ProductCode' },
    { label: 'Start', fieldName: 'Maint_Curr_Start_Date__c' },
    { label: 'End', fieldName: 'Maint_End_Date__c' }
];

export default class QuoteLineAssetSelector extends LightningElement {

    @api loading = false;

    @api quoteId;
    @api accountId;
    @api quoteLineId;
    @api productId;
    @api selectedRow;

    error;  
    columns = columns;
    assets = [];
    data = [];

    connectedCallback() {
        console.log('quoteId = '+this.quoteId);
        console.log('accountId = '+this.accountId);
        console.log('quoteLineId = '+this.quoteLineId);
        console.log('productId = '+this.productId);

        loadAssetList({quoteId : this.quoteId, accountId : this.accountId, quoteLineId : this.quoteLineId, productId : this.productId})
        .then((result, error) => {
            if (result) {

                this.assets = result
                this.data = result;
             } else if (error) {
                 console.error(error);
             }
        });
    }

    handleRowSelection = event => {
        const rows = event.detail.selectedRows;
        var row = rows[0];
        this.dispatchEvent(new CustomEvent('selected', { detail: row.Id}));
        
    }



    handleKeyUp(evt) {
        console.log(evt.target.value);
    }
}
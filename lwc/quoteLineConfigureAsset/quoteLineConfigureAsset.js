import { LightningElement, wire, api } from 'lwc';
import getData from '@salesforce/apex/QuoteLineAssetConfigController.getData';
import saveAsset from '@salesforce/apex/QuoteLineAssetConfigController.saveAsset';
import removeRenewedAsset from '@salesforce/apex/QuoteLineAssetConfigController.removeRenewedAsset';
export default class QuoteLineConfigureAsset extends LightningElement {

    @api quoteId;
    @api accountId;
    @api quoteLineId;
    @api productId;
    

    loading = false;

    assetName;
    linkedAsset;
    isLinked=false;
    quoteline; 

    addAssetDialogLabel = 'Add Asset';
    dialogLabel = 'Add Asset'
    /**
     * Component Init
     */
     connectedCallback() {
        // get data
        console.log('QuoteLineConfigureAsset');
        
        this.initData();
    }

    /**
     * Initailize Data
     */
    initData() {

        console.log('quoteLineId = ', this.quoteLineId);
        this.startLoading();

        this.assetName='';
        this.linkedAsset=null;
        this.isLinked=false;
        this.quoteline=null;

        getData({id : this.quoteLineId})
            .then((result, error) => {
                if (result) {

                    this.quoteline = result;
                    if (result != null && result.hasOwnProperty('Asset__c'))
                        this.setLinkedAsset(result.Asset__c);

                    if (result != null && result.hasOwnProperty('Renewed_Asset__c'))
                        this.assetName = result.Renewed_Asset__c;
                    
                } else if (error) {
                    console.error(error);
                }
            })
            .finally(()=> {
                this.stopLoading();
            });

    }


    setLinkedAsset(assetId) {
        this.linkedAsset = assetId;
        this.isLinked = false;
        this.dialogLabel = 'Add Asset';
        this.addAssetDialogLabel = 'Asset Asset';
        if (assetId != null) {
            this.isLinked = true;
            this.dialogLabel = 'Change Asset';
            this.addAssetDialogLabel = 'Change Asset';
        }
    }

    openAssetDialog() {
        console.log('opening dialog...')
        this.template.querySelector('c-quote-line-asset-dialog').open();
    }

    closeAssetDialog() {
        console.log('opening dialog...')
        this.template.querySelector('c-quote-line-asset-dialog').close();
    }

    removeAsset() {
        this.startLoading();

        removeRenewedAsset({id: this.quoteLineId})
            .then((result, error) => {
                if (result) {

                    this.initData();

                } else if (error) {
                    console.error(error);
                }
            })
            .finally(()=> {
                this.stopLoading();
            });
    }   


    updateAsset(assetId) {

        this.startLoading();

        saveAsset({quoteLineId: this.quoteLineId, assetId: assetId})
            .then((result, error) => {
                if (result) {

                    this.closeAssetDialog();
                    this.initData();


                } else if (error) {
                    console.error(error);
                }
            })
            .finally(()=> {
                this.stopLoading();
            });

    }



    handleChangeAsset (event) {
        console.log('handle Change asset: ', event.detail);
        if (event.detail != null) {
            this.updateAsset(event.detail);
        }
    }

    startLoading() {
        this.loading = true;
    }

    stopLoading() {

        setTimeout(()=>{
            this.loading =false;
        }, 1000);

    }
    
}
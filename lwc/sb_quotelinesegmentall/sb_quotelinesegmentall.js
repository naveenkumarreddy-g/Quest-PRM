import { LightningElement, api, track } from 'lwc';
import segmentOrDesegmentAll from  '@salesforce/apex/SBQuoteLineSegmentAllController.segmentOrDesegmentAll';
import quoteSegmentationStatus from  '@salesforce/apex/SBQuoteLineSegmentAllController.quoteSegmentationStatus';
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class Sb_quotelinesegmentall extends LightningElement {
    @api quoteId;
    @track isLoading = false;
    @track loadingMessage = '';

    @track partiallySegmented = false;
    @track performSegmentation = true;
    @track errorMessage = null;

    connectedCallback() {
        this.isLoading = true;
        this.loadingMessage = 'Retrieving quote status...';
        quoteSegmentationStatus({"quoteId": this.quoteId})
        .then(response => {
            if(response.segmentNotEligibleError){
                this.isLoading = false;
                this.errorMessage = response.segmentNotEligibleError;
            }else if(response.notEligibleForSegments){
                this.showToastEvent('Success', 'Quote has no eligible lines for segments', 'error');
                this.redirectToQLE();
            }else if(response.partiallySegmented){
                this.isLoading = false;
                this.partiallySegmented = response.partiallySegmented;
            }else if(response.fullySegmented){
                this.performSegmentation = false;
                this.callSegmentDesegment();
            }else{
                this.performSegmentation = true;
                this.callSegmentDesegment();
            }
        })
        .catch(error => {
            this.showToastEvent('Unable to perform action', this.reduceErrors(error), 'error');
            this.redirectToQLE();
        });
    }

    segmentAllLines(){
        this.performSegmentation = true;
        this.partiallySegmented = false;
        this.callSegmentDesegment();
    }

    desegmentAllLines(){
        this.performSegmentation = false;
        this.partiallySegmented = false;
        this.callSegmentDesegment();
    }

    callSegmentDesegment(){
        this.isLoading = true;
        this.loadingMessage = this.performSegmentation ? 'Quote Segmentation is in progress...' : 'Quote de-segmentation is in progress...';
        segmentOrDesegmentAll({
            request: {
                "performSegmentation": this.performSegmentation,
                "quoteId": this.quoteId
            }
        })
        .then(response => {
            this.showToastEvent('Success', this.performSegmentation ? 'Quote segmented successfully!' : 'Quote de-segmented successfully!', 'success');
            setTimeout(() => {
                this.redirectToQLE();
            }, 4000);
        })
        .catch(error => {
            this.showToastEvent('Error', this.reduceErrors(error), 'error');
            this.redirectToQLE();
        });
    }

    redirectToQLE(){
        const event = new CustomEvent('redirecttoqle', {
            detail: { message: 'redirecttoqle' },
            bubbles: true,
            composed: true
        });
        this.dispatchEvent(event);
    }

    showToastEvent(title, message, variant){
        const evt = new ShowToastEvent({
            "title": title,
            "message": message,
            "variant": variant,
            "mode": "dismissable"
        });
        this.dispatchEvent(evt);
    }

    reduceErrors(error) {
        console.log('RAW ERROR', JSON.stringify(error));

        const errors = [];

        if (!error) {
            return 'Unknown error';
        }

        if (Array.isArray(error.body)) {
            error.body.forEach(e => {
                if (e?.message) {
                    errors.push(e.message);
                }
            });
        }

        else if (error.body?.message) {
            errors.push(error.body.message);
        }

        if (error.body?.fieldErrors) {
            Object.values(error.body.fieldErrors).forEach(fieldErrorArray => {
                fieldErrorArray.forEach(fe => {
                    if (fe?.message) {
                        errors.push(fe.message);
                    }
                });
            });
        }

        if (error.body?.pageErrors) {
            error.body.pageErrors.forEach(pe => {
                if (pe?.message) {
                    errors.push(pe.message);
                }
            });
        }

        if (!errors.length && error.message) {
            errors.push(error.message);
        }

        if (!errors.length) {
            errors.push('Unknown error');
        }

        return errors.join(' • ');
    }

}
import { LightningElement, api } from 'lwc';

export default class QuoteLineAssetDialog extends LightningElement {

    @api quoteId;
    @api accountId;
    @api quoteLineId;
    @api productId;
    @api quoteline;

    visible=false;
    selected;

    @api 
    open () {
        console.log('open dialog')
        this.visible=true;
    }

    @api 
    close () {
        this.visible=false;
    }

    handleSelected(event) {
        const id = event.detail;
        if (id != null) {
            console.log('g')
            this.selected = id;
        }
    }

    ok (event) {
        console.log('this.selected = ', this.selected);
        if (this.selected != null) {
            this.dispatchEvent(new CustomEvent('changeasset', { detail: this.selected}));
        }
    }
}
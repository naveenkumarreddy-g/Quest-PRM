import { LightningElement, wire, api, track } from 'lwc';
import getIframeUrl from '@salesforce/apex/CFM_ApiServiceLayer.getIframeUrl';

export default class CFM_CloudAttachmentsRecordPageTab extends LightningElement {

    @api recordId;
    @api iframeAction;

    directproperty;
    manageImages;
    imageUrl = '';
    imageTag = '';
    altTag = '';

    @wire(getIframeUrl, { recordId: '$recordId', action: '$iframeAction' })
    iframeUrl;

    handleUrlChange(event) {
        var image = this.template.querySelector('[data-id="image-url"]');
        this.imageUrl = image.value;
        var altT = this.template.querySelector('[data-id="alt-tag"]');
        this.altTag = altT.value;
        if (this.altTag && this.imageUrl) {
            this.imageTag = '<p><img src=\"' + this.imageUrl + '\" alt=\"' + this.altTag + '\" /></p>';
        }
        else {
            this.imageTag = '';
        }
    }

    connectedCallback() {
        this.directproperty = this.iframeAction;
        this.manageImages = this.iframeAction == 'Images';
    }
}
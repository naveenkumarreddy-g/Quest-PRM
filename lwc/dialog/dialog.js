import { LightningElement, api, track } from 'lwc';

export default class Dialog extends LightningElement {

    //type modal window, alert,confirm
    @track modalType = 'alert';
    @api 
    get type () {
        return this.modalType;
    }
    set type(value) {
        this.modalType = value;
        this.showCancelBtn = (this.modalType=='confirm' ? true : false);
    }

    @api visible; //used to hide/show dialog
    @api title; //modal title
    @api name; //reference name of the component
    @api message; //modal message
    @api confirmLabel; //confirm button label
    @api cancelLabel; //cancel button label
    @api originalMessage; //any event/message/detail to be published back to the parent component
    
    showCancelBtn=false;
    

    //handles button clicks
    handleClick(event){
        //creates object which will be published to the parent component
        let finalEvent = {
            message: this.originalMessage,
            status: event.target.name
        };
        //dispatch a 'click' event so the parent component can handle it
        this.dispatchEvent(new CustomEvent('click', {detail: finalEvent}));
        
    }
}
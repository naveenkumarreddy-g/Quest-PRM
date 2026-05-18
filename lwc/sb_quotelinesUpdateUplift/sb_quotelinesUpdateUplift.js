import { LightningElement, api, track, wire } from "lwc";
import { CurrentPageReference,NavigationMixin } from "lightning/navigation";
import getSegmentData from "@salesforce/apex/SBQuoteLineUpliftUpdateController.getCurrentSegments";
import saveSegmentData from '@salesforce/apex/SBQuoteLineUpliftUpdateController.updateSegmentData';
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class sb_quotelinesUpdateUplift extends LightningElement {
    @api quoteId;
    @track isLoading = false;
    @track segmentRows = [];
    @track allSegment = {
        segment: 'All Lines',
        uplift: null,
        upliftClear : false,
        upliftDisabled: false,
        discount: null,
        discountType: '%',
        discountClear: false,
        discountDisabled: false
    };


    @wire(CurrentPageReference)
    setCurrentPageReference(currentPageReference) {
        this.isLoading=true;
        this.initialize();
    }

    initialize() {
        this.getCurrentSegmentData();
    }

    get discountTypeOptions() {
        return [
            { label: '%', value: '%' },
            { label: 'Amt', value: 'Amt' }
        ];
    }


    getCurrentSegmentData() {

        getSegmentData({ quoteId: this.quoteId })
            .then((result) => {
                console.log('Apex Result: ', result);
                if(result.errorMessage != null){
                    const evt = new ShowToastEvent({
                        title: 'Error',
                        message: result.errorMessage,
                        variant: "error",
                        mode: "dismissable"
                    });
                    this.dispatchEvent(evt);
                    return;
                }
                const allSegmentRows = [];
                if(result.segmentLabels != null){
                    for(let i=0; i<result.segmentLabels.length; i++){
                        allSegmentRows.push({
                            segment: result.segmentLabels[i],
                            uplift: null,
                            upliftClear : false,
                            upliftDisabled: false,
                            upliftVisible: result.isRenewalQuote || result.segmentLabels[i] != 'Year  1',
                            discount: null,
                            discountType: '%',
                            discountClear : false,
                            discountDisabled: false
                        });
                    }
                }
                this.segmentRows = allSegmentRows;
                this.isLoading=false;
            })
            .catch((error) => {
                console.error('Error fetching segment data', error);
            });
    }


    handleSegmentValueChange(event) {
        const segment = event.target.dataset.segment;
        const inputkey = event.target.dataset.inputkey;
        const inputextrakey = event.target.dataset.inputextrakey;
        const inputtype = event.target.dataset.inputtype;
        const value = inputtype == 'checkbox' ? event.target.checked : event.target.value;
        this.segmentRows = this.segmentRows.map(row => {
            if(row.segment === segment){
                const dt = {...row};
                dt[inputkey+(inputextrakey != null ? inputextrakey : '')] = value;
                if(inputtype == 'checkbox' && value){
                    dt[inputkey] = null;
                }
                dt[inputkey+'Disabled'] = dt[inputkey+'Clear'];
                return dt;
            }else{
                return row;
            }
        });
        //If some input got changed we need to set all value to false
        if(inputtype == 'checkbox'){
            this.allSegment[inputkey+'Clear'] = false;
        }
        if(inputkey != 'discountType'){
            this.allSegment[inputkey] = inputtype == 'checkbox' ? false : null;
        }
        this.allSegment[inputkey+'Disabled'] = this.allSegment[inputkey+'Clear'];
    }

    handleAllValueChange(event){
        const inputkey = event.target.dataset.inputkey;
        const inputextrakey = event.target.dataset.inputextrakey;
        const inputtype = event.target.dataset.inputtype;
        const value = inputtype == 'checkbox' ? event.target.checked : event.target.value;
        this.allSegment[inputkey+(inputextrakey != null ? inputextrakey : '')] = value;
        if(inputtype == 'checkbox' && value){
            this.allSegment[inputkey] = null;
        }
        this.allSegment[inputkey+'Disabled'] = this.allSegment[inputkey+'Clear'];
        const data = JSON.parse(JSON.stringify(this.segmentRows));
        data.forEach(segData => {
            segData[inputkey+(inputextrakey != null ? inputextrakey : '')] = value;
            if(inputtype == 'checkbox'){
                if(value){
                    segData[inputkey] = null;
                }
            }else if(value != null && (value+'').length > 0 && segData[inputkey+'Clear']){
                segData[inputkey+'Clear'] = false;
            }
            segData[inputkey+'Disabled'] = segData[inputkey+'Clear'];
        });
        this.segmentRows = data;
    }

    handleSave() {
        this.isLoading=true;
        const payload = {
            'updateData':[]
        };
        [...this.segmentRows, this.allSegment].forEach(segData => {
            payload.updateData.push({
                'segment': segData.segment,
                'uplift': segData.uplift != null && segData.upliftVisible ? parseFloat(segData.uplift) : null,
                'discount': segData.discount != null ? parseFloat(segData.discount) : null,
                'discountType': segData.discountType,
                'upliftClear': segData.upliftClear ? true : false,
                'discountClear': segData.discountClear ? true : false
            })
        });
        console.log(JSON.stringify(payload));
        saveSegmentData({
            quoteId: this.quoteId,
            lineModel: payload
        }).then((result) => {
            console.log(' Update result '+JSON.stringify(result));
            this.isLoading=false;
            if(result.errorMessage != null){
                const evt = new ShowToastEvent({
                    title: 'Failure',
                    message: result.errorMessage,
                    variant: 'error',
                    mode: 'dismissable'
                });
                this.dispatchEvent(evt);
            }else{
                const evt = new ShowToastEvent({
                    title: 'Success',
                    message: 'QuoteLine(s) updated succesfully!',
                    variant: "success",
                    mode: "dismissable"
                });
                this.dispatchEvent(evt);
                this.handleReturn();
            }
        })
        .catch(err => {
            console.log(JSON.stringify(err));
        });
    }

    handleReturn(event) {
        event = new CustomEvent('redirecttoqle', {
            detail: { message: 'redirecttoqle' },
            bubbles: true,
            composed: true
        });
        this.dispatchEvent(event);
    }

}
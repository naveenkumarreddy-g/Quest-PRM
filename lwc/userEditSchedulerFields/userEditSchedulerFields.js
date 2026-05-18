import { LightningElement, api }  from 'lwc';
import SCHEDULER_BU from "@salesforce/schema/User.Scheduler_BU__c";
import SCHEDULER_SALES_TEAM from "@salesforce/schema/User.Sales_Team__c";

export default class UserEditSchedulerFields extends LightningElement {

  // Flexipage provides recordId and objectApiName
    @api recordId;
    @api objectApiName;

    fields = [SCHEDULER_BU, SCHEDULER_SALES_TEAM];
}
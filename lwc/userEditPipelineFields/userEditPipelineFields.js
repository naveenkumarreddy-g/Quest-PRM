import { LightningElement, api } from 'lwc';
import SUFF_LICENSE from "@salesforce/schema/User.Sufficiency_Target_License__c";
import SUFF_MAINT from "@salesforce/schema/User.Sufficiency_Target_Maintenance__c";
import SUFF_PSO from "@salesforce/schema/User.Sufficiency_Target_PSO__c";
import PIPE_LICENSE from "@salesforce/schema/User.Pipeline_Creation_Goal_License__c";
import PIPE_MAINT from "@salesforce/schema/User.Pipeline_Creation_Goal_Maintenance__c";
import PIPE_PSO from "@salesforce/schema/User.Pipeline_Creation_Goal_PSO__c";

export default class UserEditPipelineFields extends LightningElement {

  // Flexipage provides recordId and objectApiName
  @api recordId;
  @api objectApiName;

  fields = [SUFF_LICENSE, PIPE_LICENSE, SUFF_MAINT, PIPE_MAINT, SUFF_PSO, PIPE_PSO];
}
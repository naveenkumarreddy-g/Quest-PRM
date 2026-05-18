/**
 * Auto Generated and Deployed by the Declarative Lookup Rollup Summaries Tool package (dlrs)
 **/

//#19263 these should not be before & after

trigger dlrs_Opportunity_Forecast_GroupTrigger on Opportunity_Forecast_Group__c
	(after delete, after insert, after undelete, after update)
{
    dlrs.RollupService.triggerHandler(Opportunity_Forecast_Group__c.SObjectType);
}
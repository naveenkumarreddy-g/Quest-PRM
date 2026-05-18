/**
 * Auto Generated and Deployed by the Declarative Lookup Rollup Summaries Tool package (dlrs)
 **/

//#19263 these should not be before & after

trigger dlrs_SBQQ_SubscriptionTrigger on SBQQ__Subscription__c
	(after delete, after insert, after undelete, after update)
{
    dlrs.RollupService.triggerHandler(SBQQ__Subscription__c.SObjectType);
}
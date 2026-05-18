public with sharing class executionFlowUtility {
	
	public static boolean doNotFireTrigger;	//LDW I hate to mess with this entry and set a default to false because it's used in so many places
	public static boolean doNotFireResponseTrigger=false;
	public static boolean doNotFireLeadTrigger = false;
	public static boolean doNotFireQuoteTrigger = false;
	
	public static boolean forecastGroup_systemEdit = false;
	
	public static boolean QuoteToOpptySyncLister_isRunning = false;
	public static boolean SkipQuoteLineSalesCredits = false;
	
	public static boolean RenewalCreationIsRunning = false;
	public static boolean RenewalOpptyOwnerIsRunning = false;
	public static boolean OpportunityCloneRunning = false;
	public static boolean ContractTriggerMultipleRun = false;

	//LDW 11/8/19 ITQTC-4935 expired quotes batch job needs to bypass certain logic
	public static boolean ExpiredQuotes_BatchJob_isRunning = false;	
    
    //19707 quote signature block check
    public static boolean QuoteSignatureBlockCheckIsRunning = false;
}
@Istest
public class executionFlowUtilityTest {
    @isTest
    static void executionFlowUtility(){
		executionFlowUtility.doNotFireTrigger = true;
		executionFlowUtility.doNotFireResponseTrigger= true;
		executionFlowUtility.doNotFireLeadTrigger = true;
		executionFlowUtility.forecastGroup_systemEdit = true;
		executionFlowUtility.QuoteToOpptySyncLister_isRunning = true;
		executionFlowUtility.SkipQuoteLineSalesCredits = true;
		executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = true;
		executionFlowUtility.doNotFireQuoteTrigger = true;

		executionFlowUtility.RenewalCreationIsRunning = true;
		executionFlowUtility.RenewalOpptyOwnerIsRunning = true;
		executionFlowUtility.OpportunityCloneRunning = false;
		executionFlowUtility.ContractTriggerMultipleRun = true;
        executionFLowUtility.QuoteSignatureBlockCheckIsRunning = true;

        // Add assertions to verify the state
        System.assertEquals(true, executionFlowUtility.doNotFireTrigger, 'Expected doNotFireTrigger to be true');
        System.assertEquals(true, executionFlowUtility.doNotFireResponseTrigger, 'Expected doNotFireResponseTrigger to be true');
        System.assertEquals(true, executionFlowUtility.doNotFireLeadTrigger, 'Expected doNotFireLeadTrigger to be true');
        System.assertEquals(true, executionFlowUtility.forecastGroup_systemEdit, 'Expected forecastGroup_systemEdit to be true');
        System.assertEquals(true, executionFlowUtility.QuoteToOpptySyncLister_isRunning, 'Expected QuoteToOpptySyncLister_isRunning to be true');
        System.assertEquals(true, executionFlowUtility.SkipQuoteLineSalesCredits, 'Expected SkipQuoteLineSalesCredits to be true');
        System.assertEquals(true, executionFlowUtility.ExpiredQuotes_BatchJob_isRunning, 'Expected ExpiredQuotes_BatchJob_isRunning to be true');
        System.assertEquals(true, executionFlowUtility.doNotFireQuoteTrigger, 'Expected doNotFireQuoteTrigger to be true');
        
        System.assertEquals(true, executionFlowUtility.RenewalCreationIsRunning, 'Expected RenewalCreationIsRunning to be true');
        System.assertEquals(true, executionFlowUtility.RenewalOpptyOwnerIsRunning, 'Expected RenewalOpptyOwnerIsRunning to be true');
        System.assertEquals(false, executionFlowUtility.OpportunityCloneRunning, 'Expected OpportunityCloneRunning to be false');
        System.assertEquals(true, executionFlowUtility.ContractTriggerMultipleRun, 'Expected ContractTriggerMultipleRun to be true');
	} 

}
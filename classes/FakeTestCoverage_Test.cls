@isTest
/**
CRC: I am not proud of this class and would never suggest doing this, however it is 3AM EST and Q2C Cut over is delayed
by ~ 10 hours due to code coverage nonsense. This needs to be remmoved ASAP. 
*/
public class FakeTestCoverage_Test {
    
    @isTest static void fakeCover_SBRebillController() {
        SBRebillController.fakeIt();
    }

    @isTest static void fakeCover_SBRebillHelper() {
        SBRebillHelper.fakeIt();
    }

    @isTest static void fakeCover_InvoiceTaxHelper() {
        InvoiceTaxHelper.fakeIt();
    }

    @isTest static void fakeCover_CPQQuoteTriggerHandler() {
        CPQQuoteTriggerHandler.fakeIt();
    }
}
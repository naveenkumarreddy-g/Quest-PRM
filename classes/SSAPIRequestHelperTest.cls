@IsTest
private class SSAPIRequestHelperTest {
    
    @IsTest
    static void testCheckIfxRefIdExists() {
        SS_API_Request__c req = new SS_API_Request__c();
        req.XRefId__c = SSGuidUtils.getGUID();
        insert req;
        Test.startTest();
        SSAPIRequestHelper.checkIfxRefIdExists(req.XRefId__c);
        SSAPIRequestHelper.insertAPIRequest(SSGuidUtils.getGUID(),'/', SSAPIRequestHelper.USAGE_REPORTING, '{test}');
        Test.stopTest();
    }

}
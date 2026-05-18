@isTest
class SBCyberSourceHelperTest {
    @IsTest
    static void testSettleTransaction() {
        Test.setMock(HttpCalloutMock.class, new SBCyberSourceHttpCalloutMock());
        Map<String, String> iMap = new Map<String, String>();       
        iMap.put('method' , 'POST');
        iMap.put('mRefernceCode', '6yydhi89');
        iMap.put('requestId', '789654');
        iMap.put('region', 'NAM');
        Test.startTest();
        Map<String , String> returnMap = SBCyberSourceHelper.settleTransaction(iMap);
        Test.stopTest();
        System.assertNotEquals(null, returnMap);
    }

}
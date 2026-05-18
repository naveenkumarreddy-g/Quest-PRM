@isTest
global class SSUtilTest {

    @isTest
    static void getValueFromMapTest(){
        Map<String, Object> valueMap = new Map<String, Object>();
        valueMap.put('test', 'test');
        SSUtil.getValueFromMap(valueMap, 'test');
    }
    
    @isTest
    static void getSObjectUrlTest(){
        SSUtil.getSObjectUrl('');
    }
    
    @isTest
    static void getDateTimeTest(){
        SSUtil.getDateTime((DateTime.now()).date());
    }
    
    @isTest
    static void getDateTimeValueTest(){
        Test.setMock(HttpCalloutMock.class, new SBQuoteDocMockTest());
        SSUtil.getDateTimeStartOfDay((DateTime.now()).date());
        SSUtil.getDateTimeValue((DateTime.now()).date());
        SSUtil.isSameDateTime((DateTime.now()).date(),(DateTime.now()).date());
        SSUtil.makeFutureHttpRequest('test','test','test');
       	SSUtil.makeFutureHttpRequest('test','GET', 'quote/generateDocumentForRequest?quoteDocGenerateRequestId=');
        SSUtil.getActivityAPI('test');
        SSUtil.getYYYYMMDDFromdate((DateTime.now()).date());
    }
    
}
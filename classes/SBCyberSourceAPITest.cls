@isTest
class SBCyberSourceAPITest {
    
   
    
    @IsTest
    static void testCCCapture() {
        Map<String, String> iMap = getInputMap();
        iMap.put('firstName' , 'test' );
        iMap.put('lastName' , 'test'  );
        iMap.put('street' , '123 Street');
        iMap.put('city' , 'Atlanta'); 
        iMap.put('state' , 'GA');
        iMap.put('postalCode' , '30030' );
        iMap.put('country' , 'US');
        iMap.put('email' , 'email@email.com');
        iMap.put('currency' , 'USD');
        iMap.put('cardNumber' , '4111111111111111');
        iMap.put('expMonth' , '12');
        iMap.put('expYear' , '2020');
        iMap.put('cardType' , '001');
        iMap.put('recuringSubscription' , 'YES');
        iMap.put('subAmount' , '');
        iMap.put('region' , 'NAM'); 
        iMap.put('subNoOfPayments' , '');
        iMap.put('subAutoRenew' , ''); 
        iMap.put('subFrequency' , '');
        iMap.put('subStartDate' , '');
        Test.startTest();
        String rtnXml = SBCyberSourceAPI.ccCapture(iMap);
        Test.stopTest();
        System.assertNotEquals(null, rtnXml);
    }

    private static Map<String, String> getInputMap() {
        Map<String, String> iMap = new Map<String, String> ();
        iMap.put('userName', 'testName');
        iMap.put('password', 'password');
        iMap.put('merchantId', 'merchantId');
        return iMap;
    }


}
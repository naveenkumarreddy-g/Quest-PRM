/**
 * Created by Quest
 */

/****************************************************************************************************
*                            M O D I F I C A T I O N   L O G                                        *
*****************************************************************************************************
*   Date        Developer   Description                                                             *
*   ----------  ----------- ------------------------------------------------------------------------*
*   2018-12-10  Quest  		Initial Creation                                                        *
*                                                                                                   *
*****************************************************************************************************
*/
/**
* @description Test class for BoomiService apex class
* @author Quest
* @date 2018-12-10
*/


@isTest class BoomiServiceTest {
    @testSetup static void testSetup() {
        Q2CTestDataHelper.testSetup();
    }

    @isTest static void testBoomiServiceAPI() {
        Test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        Contact myContact = Q2CTestDataHelper.con;

        System.assert(quote != null && quote.Id != null, 'A quote record is created');

        BoomiService.sendContactToBoomi(myContact);
        Account acct = Q2CTestDataHelper.a;
        BoomiService.sendAccountToBoomi(acct);

        Test.stopTest();

    }
    @isTest static void testBoomiServiceMergeAPI() {
        Test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote = Q2CTestDataHelper.q;
        Contact myContact = Q2CTestDataHelper.con;

        System.assert(quote != null && quote.Id != null, 'A quote record is created');
        Account acct = Q2CTestDataHelper.a;
        BoomiService.sendAccountMergeToBoomi(acct.Id,'1-10000',new Set<String>{'1-2000','1-3000'});

        HttpRequest req = BoomiService.generateAccountMergeRequest('1-10000',new Set<String>{'1-2000','1-3000'});
        System.assert(req != null, 'A request is returned');

        req = BoomiService.generateSimpleAccountRequest(acct);
        System.assert(req != null, 'A request is returned');


        req = BoomiService.generateRequest(myContact);
        System.assert(req != null, 'A request is returned');

        Test.stopTest();

    }
}
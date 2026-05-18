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
* @description Test class for GetQuoteLine apex class
* @author Quest
* @date 2018-12-10
*/

@isTest class GetQuoteLineTest {
    @testSetup static void testSetup() {
        Q2CTestDataHelper.testSetup();
    }

    @isTest static void testGetLineInfo() {
        Test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;

        System.assert(quote != null && quote.Id != null,'A quote record is created');

        GetQuoteLine tt = new GetQuoteLine();
        tt.QLId=quote.Id;
        tt.GetQuoteLine();
        tt.getQLId();
        tt.setQLId(null);


        Test.stopTest();

    }

}
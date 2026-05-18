/**
 * Created by Quest
 */

/****************************************************************************************************
*                            M O D I F I C A T I O N   L O G                                        *
*****************************************************************************************************
*   Date        Developer   Description                                                             *
*   ----------  ----------- ------------------------------------------------------------------------*
*   2018-11-28  Quest  		Initial Creation                                                        *
*                                                                                                   *
*****************************************************************************************************
*/
/**
* @description Test class for QueryUtility apex class
* @author Quest
* @date 2018-10-28
*/

@isTest class QueryUtilityTest {

    @isTest static void testQueryUtility() {
        String oppQuery = QueryUtility.getObjectFieldsQuery('Opportunity');
        System.assert(oppQuery != null, 'Opp query is not returned');
        String quoteQuery = QueryUtility.getObjectFieldsQuery('SBQQ__Quote__c');
        System.assert(quoteQuery != null, 'Quote query is not returned');
        String orderQuery = QueryUtility.getObjectFieldsQuery('Order');
        System.assert(orderQuery != null, 'Order query is not returned');

    }
}
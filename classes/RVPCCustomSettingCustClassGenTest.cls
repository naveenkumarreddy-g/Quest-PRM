/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVPCCustomSettingCustClassGen class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVPCCustomSettingCustClassGenTest {
    @TestVisible
    static testMethod void testBehavior() {
    
        final String contentIn = 'The cat ate the rat.';
    
        RVPCCustomSettingCustClassGen classGen = new RVPCCustomSettingCustClassGen();
    
        classGen.ApexClassContent = contentIn;
        
        final String contentOut = classGen.ApexClassContent;
        
        System.assertEquals(contentIn, contentOut);
    }
}
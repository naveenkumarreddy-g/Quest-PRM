/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVSFFieldMapping class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVSFFieldMappingTest {
    
    /***
     * Given an sObject type of theObjectType parameter, returns the sibling sObject
     * that is mapped to the theObjectType type.
     *
     * Example:
     *  Given rvpe__RVAccount__c returns Account
     *  Given Account returns rvpe__RVAccount__c
     ***/
    @IsTest @TestVisible
    private static void testGetMappedObjectFor() {
        RVSFLinkAndSyncTestUtil.initEnvironment();
    
        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();
    
        Schema.SObjectType testSObjectType = RVSFFieldMapping.getMappedObjectFor(rvAccount.getSObjectType());
    
        // We expect the RV account object to map to the SFDC account object
        System.assertEquals(Account.getSObjectType(), testSObjectType);
    
        testSObjectType = RVSFFieldMapping.getMappedObjectFor(rvMember.getSObjectType());
    
        // We expect the RV member object to map to the SFDC contact object
        System.assertEquals(Contact.getSObjectType(), testSObjectType);
    }
}
/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * Provides unit test coverage of the RVCache class.
 */
@IsTest @TestVisible
private class RVCacheTest {
    @TestVisible
    static testMethod void testBehavior() {
        final Organization org = RVCache.SFDCOrganization;
        final List<RecordType> recordTypes = RVCache.RecordTypes;
        final List<User> activeUsers = RVCache.ActiveUsers;
        final Map<String, User> lookupActiverUsersByName = RVCache.LookupActiveUsersByUserName;
        final Map<Id, User> lookupActiveUsersById = RVCache.LookupActiveUsersById;
    
        System.assertNotEquals(null, org);
        // System.assertNotEquals(0, recordTypes.size());   // This may or may not be true.  Do not test.
        System.assertNotEquals(0, activeUsers.size());
        System.assertNotEquals(0, lookupActiverUsersByName.size());
        System.assertNotEquals(0, lookupActiveUsersById.size());
    }
}
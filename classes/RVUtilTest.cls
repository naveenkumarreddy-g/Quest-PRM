/***
 * @author(s): Rick Baker, Treehouse Interactive.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVUtilTest {
    private static final String TstValAccountName_1 = 'The Beatles 1';
    private static final String TstValAccountName_2 = 'The Beatles 2';
    private static final String TstValAccountName_3 = 'The Beatles 3';
    private static final String TstValAccountName_4 = 'The Beatles 4';

    private static final String TstValContactLastName_1 = 'Lennon';
    private static final String TstValContactLastName_2 = 'McCartney';
    private static final String TstValContactLastName_3 = 'Harrison';
    private static final String TstValContactLastName_4 = 'Starr';

    private static final Double TstValExtLinkId_1 = 12121212;
    private static final Double TstValExtLinkId_2 = 23232323;
    private static final Double TstValExtLinkId_3 = 34343434;
    private static final Double TstValExtLinkId_4 = 45454545;

    @IsTest @TestVisible
    private static void testGetSObjectFieldSet() {
        RVTestEngine.initEnvironment();

        Set<String> fieldSet = RVUtil.getSObjectFieldSet(rvpe__RVAccount__c.getSObjectType());
        System.assertNotEquals(null, fieldSet);
        System.assertEquals(false, fieldSet.isEmpty());
        System.assertEquals(true, fieldSet.contains('rvpe__SFAccount__c'));
    }

    @IsTest @TestVisible
    private static void testGetIdSetByFieldName() {
        RVTestEngine.initEnvironment();

        Account sfAccount = RVTestEngine.createAccount();
        sfAccount.Name = RVTestDefines.TstValRVAccountName;
        RVTestEngine.insertAccount(sfAccount);

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        rvAccount.Name = RVTestDefines.TstValRVAccountName;
        rvAccount.rvpe__ExtAccountId__c = 1000;
        rvAccount.rvpe__SFAccount__c = sfAccount.Id;

        List<rvpe__RVAccount__c> rvAccounts = new List<rvpe__RVAccount__c> {
            rvAccount
        };
        RVTestEngine.insertrvAccounts(rvAccounts);

        Test.startTest();

        System.assertNotEquals(null, RVUtil.getIdSetByFieldName(rvAccounts, 'rvpe__SFAccount__c'));

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testGetIdListByFieldName() {
        RVTestEngine.initEnvironment();

        Account sfAccount = RVTestEngine.createAccount();
        sfAccount.Name = RVTestDefines.TstValRVAccountName;
        RVTestEngine.insertAccount(sfAccount);

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        rvAccount.Name = RVTestDefines.TstValRVAccountName;
        rvAccount.rvpe__ExtAccountId__c = 1000;
        rvAccount.rvpe__SFAccount__c = sfAccount.Id;

        List<rvpe__RVAccount__c> rvAccounts = new List<rvpe__RVAccount__c> {
            rvAccount
        };
        RVTestEngine.insertRVAccounts(rvAccounts);

        Test.startTest();

        System.assertNotEquals(null, RVUtil.getIdListByFieldName(rvAccounts, 'rvpe__SFAccount__c'));

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testGetRVExtIdSetByFieldName() {
        RVTestEngine.initEnvironment();

        final Decimal expectedExternId = 1000;

        Account sfAccount = RVTestEngine.createAccount();
        sfAccount.Name = RVTestDefines.TstValRVAccountName;
        RVTestEngine.insertAccount(sfAccount);

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        rvAccount.Name = RVTestDefines.TstValRVAccountName;
        rvAccount.rvpe__ExtAccountId__c = 1000;
        rvAccount.rvpe__SFAccount__c = sfAccount.Id;

        List<rvpe__RVAccount__c> rvAccounts = new List<rvpe__RVAccount__c> {
            rvAccount
        };
        RVTestEngine.insertRVAccounts(rvAccounts);

        Test.startTest();

        Set<Decimal> externIds = RVUtil.getRVExtIdSetByFieldName(rvAccounts, 'rvpe__ExtAccountId__c');

        Test.stopTest();

        System.assertNotEquals(null, externIds);
        System.assertEquals(1, externIds.size());
    }

    @IsTest @TestVisible
    private static void testGetMappingByExternalId() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // Create some RV Members
        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();
        RVTestEngine.insertRVMembers(rvMembers);

        List<rvpe__RVAccount__c> rvAccountsVerify = [SELECT Name, rvpe__ExtAccountId__c FROM rvpe__RVAccount__c];
        List<rvpe__RVMember__c> rvMembersVerify = [SELECT Name, rvpe__ExtMemberId__c FROM rvpe__RVMember__c];

        Test.startTest();

        System.assertEquals(3, rvAccountsVerify.size());
        System.assertEquals(3, rvMembersVerify.size());

        Map<Decimal, rvpe__RVAccount__c> extIdMappingAccountMap = RVUtil.getMappingByExternalId(rvAccountsVerify);
        for (rvpe__RVAccount__c rvAccount : rvAccountsVerify) {
            rvpe__RVAccount__c lookupRvAccount = extIdMappingAccountMap.get(rvAccount.rvpe__ExtAccountId__c);
            System.assertEquals(rvAccount.Name, lookupRvAccount.Name);
        }

        Map<Decimal, rvpe__RVMember__c> extIdMappingMemberMap = RVUtil.getMappingByExternalId(rvMembers);
        for (rvpe__RVMember__c rvMember : rvMembers) {
            rvpe__RVMember__c lookupRvMember = extIdMappingMemberMap.get(rvMember.rvpe__ExtMemberId__c);
            System.assertEquals(rvMember.Name, lookupRvMember.Name);
        }

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testGetActiveUsers() {
        RVTestEngine.initEnvironment();

        System.assertNotEquals(null, RVCache.ActiveUsers);
    }

    @IsTest @TestVisible
    private static void testWriteLogEntry() {
        RVTestEngine.initEnvironment();

        String myString = null;
        try {
            String mySubString = myString.substring(15);
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    }

    @IsTest @TestVisible
    private static void testGetActiveUserIdByName() {
        RVTestEngine.initEnvironment();

        // Fetch an existing user in this SFDC environment
        User aUser = RVCache.ActiveUsers[0];

        Test.startTest();

        Id aUserId = RVUtil.getActiveUserIdByUserName(aUser.Username);
        System.assertEquals(aUser.Id, aUserId);

        Test.stopTest();
    }
}
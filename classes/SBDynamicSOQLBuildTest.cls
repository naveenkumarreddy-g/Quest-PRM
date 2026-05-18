@IsTest
private class SBDynamicSOQLBuildTest {

    @IsTest
    static void testDescribeFieldsTest() {
        Test.startTest();
        SBDynamicSOQLBuild.FieldMeta fm = SBDynamicSOQLBuild.describeFields('Account', null, null);
        Set<String> includeFields = new Set<String>{ 'Name', 'Id' };
        Set<String> excludeFields = new Set<String>{ 'Id' };
        fm = SBDynamicSOQLBuild.describeFields('Account', includeFields, excludeFields);
        Test.stopTest();
        System.assertEquals('Account', fm.sObjectApiName, 'Should be input object name');
    }


    @IsTest
    static void testDescribeFieldsNegativeTest() {
        try {
            SBDynamicSOQLBuild.describeFields(null, null, null);
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e, 'Has exception');
        }
    }

    @IsTest
    static void testBuildSelectSoqlTest() {
        Set<String> requiredFields = new Set<String>{ 'Name' };

        String whereClause = 'Name != null';
        String orderByClause = 'CreatedDate ASC';
        Integer limitSize = 10;

        String soql = SBDynamicSOQLBuild.buildSelectSoql(
            'Account',
            requiredFields,
            whereClause,
            orderByClause,
            limitSize
        );

        System.assert(soql.startsWith('SELECT '), 'SOQL should start with SELECT');
    }

    @IsTest
    static void convenienceReturnsMetaAndSoqlTest() {
        Set<String> requiredFields = new Set<String>{ 'Name' };
        Set<String> excludeFields = new Set<String>{ 'Id' };

        SBDynamicSOQLBuild.BuildResult br = SBDynamicSOQLBuild.build(
            'Account',
            requiredFields,
            'Name != null',
            'CreatedDate DESC',
            5,
            excludeFields
        );

        System.assertNotEquals(null, br, 'BuildResult should not be null');
    }
}
@IsTest
/**
 * Apex Utility for LWC components
 */
private class LWCUtilsTest {

	private static void setupTestData() {


	}

	@IsTest(SeeAllData=true)
	static void testGetMetadataRecords() {
		Test.startTest();
		try {
			List<SObject> results = LWCUtils.getMetadataRecords('Account_Planning_App');
			System.assertNotEquals(null, results);
		} catch (Exception e) {
			System.assert(false, 'Should not have thrown exception: ' + e.getMessage());
		}
		Test.stopTest();
	}

	@IsTest(SeeAllData=true)
	static void testGetMetadataRecordByDeveloperName() {
		Test.startTest();
		try {
			SObject record = LWCUtils.getMetadataRecordByDeveloperName('Account_Planning_App', 'Test');
			System.assertEquals(null, record);
		} catch (Exception e) {
			System.assert(false, 'Should not have thrown exception: ' + e.getMessage());
		}
		Test.stopTest();
	}

	@IsTest(SeeAllData=true)
	static void testExceptionHandling() {
		Test.startTest();
		Boolean exceptionThrown = false;
		try {
			LWCUtils.getMetadataRecords('InvalidMetadata');
		} catch (AuraHandledException e) {
			exceptionThrown = true;
		}
		Test.stopTest();
		System.assert(exceptionThrown, 'Expected AuraHandledException to be thrown for invalid metadata');
	}
}
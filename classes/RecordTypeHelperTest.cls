@Istest
public class RecordTypeHelperTest {
	@isTest
	public static void GetRecordTypeById(){
		RecordType recordtype = RecordTypeHelper.GetRecordType('01230000000wvEvAAI'); 
		System.assertNotEquals(recordtype, null);
		
		//	Test Again to Evaluate Retrieve from Cache
		RecordType recordtype2 = RecordTypeHelper.GetRecordType('01230000000wvEvAAI');
		System.assertNotEquals(recordtype2, null);
	}
	
    @isTest
	public static void GetRecordType(){
		RecordType recordtype = RecordTypeHelper.GetRecordType('Account', 'Partner Account Record Type');
		System.assertNotEquals(recordtype, null);
		
		//	Test Again to Evaluate Retrieve from Cache
		RecordType recordtype2 = RecordTypeHelper.GetRecordType('Account', 'Partner Account Record Type');
		System.assertNotEquals(recordtype2, null);
	}
}
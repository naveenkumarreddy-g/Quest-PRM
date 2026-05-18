@IsTest
public class AWSCloudAttachURLRequest_Test {
	
	static testMethod void testParse() {
		
		AWSCloudAttachURLRequest obj = AWSCloudAttachURLRequest.parse(AWSCloudAttachURLRequest.myString);
		System.assert(obj != null);
	}
}
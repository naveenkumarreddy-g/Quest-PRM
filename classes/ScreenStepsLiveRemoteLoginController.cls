public class ScreenStepsLiveRemoteLoginController {
    public string md5String {get;set;}
    private string ssliveToken = '9d9d3ec2db2f08b40c390e5095cb81';
    
    public ScreenStepsLiveRemoteLoginController () {
        // UserInfo does not expost the email address
        String theUserName = UserInfo.getUserName();
        User activeUser = [Select Email From User where Username = : theUserName limit 1];
        String theEmail = activeUser.Email;
        String theOrgName = ''; //UserInfo.getOrganizationName(); (not available in apex page)

        String theReturnToURL = ApexPages.CurrentPage().getParameters().get('return_to_url');
        String theTimeStamp = ApexPages.CurrentPage().getParameters().get('timestamp');
        
        String theStringToHash = UserInfo.getFirstName() + UserInfo.getLastName() + 
        theEmail + UserInfo.getUserId() + theOrgName + 
        this.ssliveToken + theTimeStamp;
        
        Blob keyblob = Blob.valueof(theStringToHash);
        Blob key = Crypto.generateDigest('MD5',keyblob);
        md5String = encodingUtil.convertToHex(key);
    }
    
    
    /* Moved test logic to a new class - (Modified by Shubham - 01/19/2025)
    @IsTest
    static testMethod void testTheController() {
        ScreenStepsLiveRemoteLoginController login = new ScreenStepsLiveRemoteLoginController();
    }
    */
}
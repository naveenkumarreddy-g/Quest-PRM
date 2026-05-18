@isTest
public class SSContactModelTest {
    

    public static String TEST_EMAIL = 'test@gmail.com';
    public static String TEST_FIRST_NAME = 'Test';
    public static String TEST_LAST_NAME = 'LastName';
    public static String TEST_MOBILE = '+19999999999';
    
    @testSetup
    static void setup(){
        Contact contact = new Contact(
                FirstName = TEST_FIRST_NAME,
                LastName = TEST_LAST_NAME,
                Local_First_Name__c = TEST_FIRST_NAME,
                Local_Last_Name__c = TEST_LAST_NAME,
                Phone = TEST_MOBILE,
                Email_Opt_in__c = true,
                Job_Title__c  = 'Test',
            	Email = TEST_EMAIL
            );
       	insert contact;

    }

    @isTest
    public static void SSContactModelTestMethod(){
        /*Contact contact = [SELECT Id, Email, FirstName, LastName, Job_Title__c, Phone, Email_Opt_in__c,
                          Role__c, Culture__c, ccrz__CompanyName__c FROM Contact WHERE Email =: SBSSTestUtils.TEST_EMAIL LIMIT 1];*/
        Contact contact = [SELECT Id, Email, FirstName, LastName, Job_Title__c, Phone, Email_Opt_in__c,

                          Role__c, Culture__c,Siebel_Row_Id__c FROM Contact WHERE Email =: TEST_EMAIL LIMIT 1];

        SSContactModel mod = new SSContactModel(contact);
    }
    
}
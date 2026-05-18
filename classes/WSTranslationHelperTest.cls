@isTest  
public class WSTranslationHelperTest {
    static testmethod void translationClass(){
        String result;
        String source = '';
        String target = '';
        WSTranslationHelper.InDebugMode = true;
        GoogleTranslateResponse gt = new GoogleTranslateResponse();
        //  Turn On Testing Mode for Webservice
       // Test.setMock(HttpCalloutMock.class, new MockGoogleTranslationWS());

        //  Test Translation with Account (No Exceptions)
        Account acc = TestGenerateData.createAccount('Test Account','Commercial');
        acc.Name = 'XXXXX';
        acc.BillingStreet = 'XXXXX';
        acc.BillingCity = 'XXXXX';
        acc.BillingCountry = 'XXXXX';
        acc.BillingPostalCode = 'XXXXX';
        acc.Province__c = 'XXXXX';
        update acc;
        
        //try
        //{
        
            Test.startTest();
            result = WSTranslationHelper.Translate(acc.Id, 'Account', null, null);
        //  System.assertEquals(result,'');
//          Test.stopTest();

        //  Test Translation with Contact (No Errors)
            Contact con = TestGenerateData.createContact(acc.Id);
            con.Title = 'XXXXX';
            con.FirstName = 'XXXXX';
            con.LastName = 'XXXXX';
            update con;
        
        
            result = WSTranslationHelper.Translate(con.Id, 'Contact', null, null);
        //  System.assertEquals(result,'');
        
        //  Test Translation with Account (Exception: BillingPostalCode Absent/No Exception: Province Absent)
            acc.BillingPostalCode = '';
            acc.Province__c = '';
            update acc;
            
            result = WSTranslationHelper.Translate(acc.Id, 'Account', null, null);
        
        
       //   System.assertEquals(result,'BillingPostalCode Field is empty\n\n');

        //  Test Translation (Exception: Local Fields Populated)
            acc.BillingPostalCode = 'XXXXX';    //  Add the field back.
            acc.Local_Account_Name__c = 'XXXXX';
            acc.Local_Address__c = 'XXXXX';
            acc.Local_City__c = 'XXXXX';
            acc.Local_Postal_Code__c = 'XXXXX';
            acc.Local_Province__c = 'XXXXX';
            acc.Local_State__c  = 'XXXXX';
            update acc;

            result = WSTranslationHelper.Translate(acc.Id, 'Account', null, null);
        //  System.assertEquals(result, 'In order to translate to business standard language, the target local account fields must be empty. Please review the fields before proceeding.');

            //  Test Translation (Exception: Unknown Object)
            result = WSTranslationHelper.Translate('000000000000000AAA', 'Unknown', null, null);
            System.assertEquals(result,'An error occurred.  The specified object was not found.');

            //  Test Translation (Exception Handler)
            WSTranslationHelper.ThrowException = true;
            result = WSTranslationHelper.Translate('000000000000000AAA', 'Unknown', null, null);
            System.assertEquals(result,WSTranslationHelper.DefaultException);

            Test.stopTest();
        }
        public class translationClass{
            public String translatedText{get; set;}
        }
        
        public class dataClass{
            public List<translationClass>  translations {get;set;}
        }
        
        public class GoogleTranslateResponse{
            public dataClass data {get; set;}
        }
    
}
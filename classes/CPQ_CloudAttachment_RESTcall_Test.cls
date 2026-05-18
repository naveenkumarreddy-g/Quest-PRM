@isTest(seeAllData= False)
global class CPQ_CloudAttachment_RESTcall_Test implements HttpCalloutMock{

       
        
    

    global HTTPResponse respond(HTTPRequest request) {
        // Create a fake response
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        response.setBody('oVNcZTWp2n8MspKYf8p5LY9zyqbkIlGaWJidtHgEf28CUatrYkdU-BjahVOiualisrcBrkAV_o4PJK3vHzDvId8siJQWASUTdrd2MJUvDSnx4n6J5wcOOlitQFFF1i8ch9qz9VRiP7jNjLTKlmtbzL3YSvvnM9ZnP4ZG-kwnzgrogsrv7Q8wRHNi7UH6JNgoEOYH8IyW_ddCARA-l0j-P_zrsy4rXm_n6-sXUbCUMJbNQZgOFulwhyEL-T7xD-rlgKnkHYsSrZBCh1gWZQoVtxtJmFXjM3lhtQpEZTczSmQ1');
        response.setStatusCode(200);
        return response; 
    }

    @isTest    
   static void testPostCallout() {
     
        // Create ServerUrl__c Custom Setting
        ServerUrl__c serverURLCustomSetting = new ServerUrl__c();         
        serverURLCustomSetting.Name = 'Webportal_CloudAttachment';        
        serverURLCustomSetting.ServerUrl__c = 'https://cfm.quest.com/encryptionservice';        
        insert serverURLCustomSetting;
    Test.startTest();
    Test.setMock(HttpCalloutMock.class, new CPQ_CloudAttachment_RESTcall_Test()); 
    String res=CPQ_CloudAttachment_RESTcall.getToken('Q-34034');
    Test.stopTest();
  }
}
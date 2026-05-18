@isTest
class SBServiceModelTest {
    
    @isTest
    public static void serviceResponseTest(){
        Test.startTest();
        SBServiceModel.ServiceResponse resp = new SBServiceModel.ServiceResponse();
        resp.success = true;
        resp.message = 'test';
        resp.dataCategory = 'test';
        resp.totalRecordCount = 0;
        resp.processedRecordCount = 0;
        resp.failedRecordCount = 0;
        resp.ignoredRecordCount = 0;
        resp.records = new List<SBServiceModel.ResponseData>();
        resp.processedRecords = new List<SBServiceModel.ResponseData>();
        resp.ignoredRecords = new List<SBServiceModel.ResponseData>();
        resp.failedRecords = new List<SBServiceModel.ResponseData>();
        resp.errors = new List<SBServiceModel.ServiceError>(); 
        resp.dataCorrectionMap = new Map<String, SB_Data_Correction__c>();
        Test.stopTest();
    }
    
    @isTest
    public static void serviceErrorTest(){
        Test.startTest();
        SBServiceModel.ServiceError resp = new SBServiceModel.ServiceError();
        resp.code = '';
        resp.source = '';
        resp.data = '';
        resp.description = '';
        Test.stopTest();
    }
    
    @isTest
    public static void responseDataTest(){
        Test.startTest();
        SBServiceModel.ResponseData resp = new SBServiceModel.ResponseData();
        resp.record = new List<SBDataMap>();
        Test.stopTest();
    }
}
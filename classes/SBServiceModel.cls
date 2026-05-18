// =================================================================
// Component: Salesforce CPQ Data Fix Service Model
//    Author: Ramesh Bellamkonda
// Copyright: 2020 by Quest Software
//   Purpose: Model class used by all Data fix services
// =================================================================
// ChangeLog: 2020-11-18 RB Initial version.
// =================================================================

global class SBServiceModel {
    
    global class ServiceResponse {
        global Boolean success;
        global String message;
        global String dataCategory;
        global Integer totalRecordCount;
        global Integer processedRecordCount;
        global Integer failedRecordCount;
        global Integer ignoredRecordCount;
        global List<ResponseData> records;
        global List<ResponseData> processedRecords;
        global List<ResponseData> ignoredRecords;
        global List<ResponseData> failedRecords;
        global List<ServiceError> errors; 
        global Map<String, SB_Data_Correction__c> dataCorrectionMap;
        
        global ServiceResponse(){
            
        }
    }
    
    global class ServiceError {
        global String code;
        global String source;
        global String data;
        global String description;
        
        global ServiceError(){
            
        }
    }
    
    global class ResponseData {
        global List<SBDataMap> record;
        global ResponseData(){
            
        }
    }
    
}
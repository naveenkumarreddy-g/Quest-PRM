@isTest
public class SSResponseModelTest {

    @isTest
    public static void ssResponseModelTest(){
        SSResponseModel model = new SSResponseModel ();
        Integer tt = model.totalRecords;
        Integer recordsProcessed  = model.recordsProcessed ;
        Integer recordsFailed  = model.recordsFailed;
        Map<String, List<String>> data= model.data;
        List<SSErrorModel> errors = model.errors;
        
     
    }
    
}
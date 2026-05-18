@isTest
public class SSBaseModelTest {

    @isTest
    public static void baseModelTest(){
        SSBaseModel model = new SSBaseModel();
        model.setErrorMessage('Error');
        model.setSuccess(true);
        model.getErrorMessage();
        model.getSuccess();
        model.setStatus(true);
        model.getStatus();
    }
    
}
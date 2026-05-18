@isTest
public class SSCartAddToServiceModelsTest {
     @isTest
    static void testmodel(){
        SSCartAddToServiceModels.RequestModel b= new  SSCartAddToServiceModels.RequestModel();
        b.xRefId='344';
        b.userLocale='us';
        b.userCurrency='dollar';
        b.cartId ='654';
        b.cartEncryptedId='435';
        
        SSCartAddToServiceModels.ResponseModel a= new  SSCartAddToServiceModels.ResponseModel();
        a.xRefId='43';
    }

}
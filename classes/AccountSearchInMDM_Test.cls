/**
/**
* @description Test class for AccountSearchInMDM apex class
*/
@isTest 
public class AccountSearchInMDM_Test {
 @isTest
    public static void CallService(){
 	AccountSearchInMDM.SearchDTO params= new AccountSearchInMDM.SearchDTO();
    params.companyName= 'TEST ACCOUNT';
    params.city= 'PANAMA';
    params.street= 'SAMPLE STREET';
    params.country= 'Panama';
    params.State= '';
    params.securityGroup = 'Federal';
    params.postalCode= 'EC2M 2SN';
    params.phone= '12163577076';
    AccountSearchInMDM.CallMDMService(params);
    
  
    }
    
}
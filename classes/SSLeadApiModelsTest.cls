@isTest
public class SSLeadApiModelsTest
{
    public static testMethod void test1()
    {
        SSLeadApiModels.RequestModel reqCls = new SSLeadApiModels.RequestModel();
        reqCls.TransRefId = 'Test';
        reqCls.SourcePlatform = 'Test';
        
        SSLeadApiModels.ResponseModel resCls = new SSLeadApiModels.ResponseModel();
        resCls.ContactId = 'Test';
        resCls.ResponseId = 'Test';
        resCls.Status = 1;
        resCls.Success = true;
        
        SSLeadApiModels.SSLeadApiContact LACClas = new SSLeadApiModels.SSLeadApiContact();
        LACClas.CompanyName = 'test';
        LACClas.Email = 'test';
        LACClas.FirstName = 'test';
        LACClas.LastName = 'test';
        LACClas.JobTitle = 'test';
        LACClas.OptIn = true;
        LACClas.Phone = 'test';
        
        SSLeadApiModels.SSLeadApiAddress LACls = new SSLeadApiModels.SSLeadApiAddress();
        LACls.City = 'test';
        LACls.Country = 'test'; 
        LACls.PostalCode = 'test'; 
        LACls.StateProvince = 'test';
        LACls.Street = 'test';
        
        SSLeadApiModels.SSLeadApiInfo LAICls = new SSLeadApiModels.SSLeadApiInfo();
        LAICls.AssetCode = 'test';
        LAICls.TacticCode = 'test';
        
        SSLeadApiModels.SSLeadApiError LAECls = new SSLeadApiModels.SSLeadApiError();
        LAECls.Type = 'test';
        LAECls.Message = 'test';
    }
}
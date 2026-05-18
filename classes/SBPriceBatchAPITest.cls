@isTest
public class SBPriceBatchAPITest {
    
    @isTest
	static void getPricingTest(){
        
        RestRequest request = new RestRequest();
        RestResponse res = new RestResponse();
        request.requestUri ='/services/apexrest/api/v1/priceBatch';
        request.httpMethod = 'GET';
		
        RestContext.request = request;
		SBPriceBatchAPI.getPricing();
        res = RestContext.response;
        String actual = res.responseBody.toString(); //Convert Blob to String
        Map<string,object> Jsonrespone= (Map<string,object>)JSON.deserializeUntyped(actual);
		//String expected = '{"Parent Account Name":null,"Site Account Name":"ABC"}'; //Your expected output
		System.assertEquals('Source Price Book missing', string.valueof(Jsonrespone.get('message')));
		
	}
     @isTest
	static void getPricingtargetPriceBookIdTest(){
        RestRequest request = new RestRequest();
        RestResponse res = new RestResponse();
        request.requestUri ='/services/apexrest/api/v1/priceBatch';
        request.httpMethod = 'GET';
		request.addParameter('sourcePriceBookId', 'sourceprice');
        RestContext.request = request;
		SBPriceBatchAPI.getPricing();
        res = RestContext.response;
        String actual = res.responseBody.toString(); //Convert Blob to String
        Map<string,object> Jsonrespone= (Map<string,object>)JSON.deserializeUntyped(actual);
		System.assertEquals('Target Price Book missing', string.valueof(Jsonrespone.get('message')));
	
	}
     @isTest
	static void getPricingtargetproductIdTest(){
         RestRequest request = new RestRequest();
        RestResponse res = new RestResponse();
        request.requestUri ='/services/apexrest/api/v1/priceBatch';
        request.httpMethod = 'GET';
		request.addParameter('sourcePriceBookId', 'sourceprice');
        request.addParameter('targetPriceBookId', 'trialprice');
        RestContext.request = request;
		SBPriceBatchAPI.getPricing();
        res = RestContext.response;
        String actual = res.responseBody.toString(); //Convert Blob to String
        Map<string,object> Jsonrespone= (Map<string,object>)JSON.deserializeUntyped(actual);
		System.assertEquals('Product Id missing', string.valueof(Jsonrespone.get('message')));
        
       
	}
      @isTest
	static void getPricingtargetproductIdResponseTest(){
                Product2 product2Obj = new Product2(
            Name = 'troy-troy-pb',
            ProductCode = 'troy-troy-pb',
            IsActive = true,
            Family = 'License',
            CurrencyIsoCode = 'USD',
            StockKeepingUnit = 'troy-troy-pb-1',
            SBQQ__AssetConversion__c = 'One per quote line',
            SBQQ__BlockPricingField__c = 'Quantity',
            SBQQ__DefaultQuantity__c = 1,
            SBQQ__OptionSelectionMethod__c = 'Click',
            SBQQ__PricingMethod__c = 'List',
            SBQQ__QuantityEditable__c = true,
            SBQQ__SubscriptionBase__c = 'List',
            SBQQ__SubscriptionType__c = 'Renewable',
            Add_Warranty__c = 'Yes',
            EU_Reg_Not_Reqd__c = true,
            Standard_Warranty_Options__c = 'Parts Only',
            SBQQ__AssetAmendmentBehavior__c = 'Default',
            Include_on_Price_Book__c = true,
            Include_on_Price_List__c = true,
            Product_Class__c = 'A',
            Quoteable__c = true,
            Status__c = 'Active');
         insert product2Obj;
        Id pb2 = Test.getStandardPricebookId();
        
        RestRequest request = new RestRequest();
        request.requestUri ='/services/apexrest/api/v1/priceBatch';
        request.httpMethod = 'GET';
        request.addParameter('sourcePriceBookId', pb2);
        request.addParameter('targetPriceBookId',pb2);
        request.addParameter('productId', product2Obj.id);
		
        RestContext.request = request;
        
        SBPriceBatchAPI.SBPriceBatchAPIResponse sobJson=new SBPriceBatchAPI.SBPriceBatchAPIResponse();
         sobJson.price=2090.00;
         sobJson.isExcluded=True;
         sobJson.xRefId='xRefId';
         sobJson.pricingStackTrace='pricingStackTrace';
		//SBPriceBatchAPI.getPricing();
		
		
	}

}
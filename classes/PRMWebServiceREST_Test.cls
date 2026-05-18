@isTest
private class PRMWebServiceREST_Test {

  static {
    // setup test data  
  }

  static testMethod void testGetData() {

    RestRequest req = new RestRequest(); 
    RestResponse res = new RestResponse();

    req.requestURI = '/services/apexrest/PRMWebService?accountId=0013000000jckjOAAQ&opportunityId=0061400001IFuB9AAL';  //'https://cs9.salesforce.com/services/apexrest/v.9/member/me/results/today';  
    req.httpMethod = 'GET';
    RestContext.request = req;
    RestContext.request.params.put('accountId', '0013000000jckjOAAQ');
    RestContext.request.params.put('opportunityId', '0061400001IFuB9AAL');
    RestContext.response = res;

    PRMWebServiceREST.returnData results = PRMWebServiceREST.getData();

    System.assertEquals('true', results.success);
    System.assertEquals('Query executed successfully.', results.message);

  }

}
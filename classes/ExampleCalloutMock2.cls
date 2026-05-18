@isTest
global class ExampleCalloutMock2 implements HttpCalloutMock{
  global HttpResponse respond(HTTPRequest req){
    HttpResponse res = new HttpResponse();
    res.setStatus('OK');
    res.setStatusCode(400);
    res.setBody('{"foo":"bar"}');
    return res;
  }
}
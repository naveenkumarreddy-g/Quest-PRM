@isTest
global class SBCyberSourceHttpCalloutMock implements HttpCalloutMock {
    
    global HttpResponse respond(HTTPRequest req){
        HttpResponse res = new HttpResponse();
        res.setStatus('OK');
        res.setStatusCode(200);
        String responseBody = '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"><soap:Header>      <wsse:Security xmlns:wsse="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd">         <wsu:Timestamp wsu:Id="Timestamp-1757833804" xmlns:wsu="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd">            <wsu:Created>2019-03-04T23:30:04.607Z</wsu:Created>         </wsu:Timestamp>      </wsse:Security>   </soap:Header>   <soap:Body>      <c:replyMessage xmlns:c="urn:schemas-cybersource-com:transaction-data-1.129">         <c:merchantReferenceCode>d6cc76ac5f1feabd560751b2e5f57ca9</c:merchantReferenceCode>         <c:requestID>5517422044466028404011</c:requestID>         <c:decision>ACCEPT</c:decision>         <c:reasonCode>100</c:reasonCode>         <c:requestToken>Ahj/7wSTKxmcxOMTHt0rESDdgzasW7FlUp1WDmLCkqNPwq/7GAVGn4Vf9jaQAjZ4ZNJMvRiu6hpgTkysZnMTjEx7dKwA4xNb</c:requestToken>         <c:purchaseTotals>            <c:currency>USD</c:currency>         </c:purchaseTotals>         <c:ccAuthReply>            <c:reasonCode>100</c:reasonCode>            <c:amount>0.00</c:amount>            <c:authorizationCode>888888</c:authorizationCode>            <c:avsCode>X</c:avsCode>            <c:avsCodeRaw>I1</c:avsCodeRaw>            <c:authorizedDateTime>2019-03-04T23:30:04Z</c:authorizedDateTime>            <c:processorResponse>100</c:processorResponse>            <c:reconciliationID>70351712TSU09EBI</c:reconciliationID>            <c:paymentNetworkTransactionID>123456789000000</c:paymentNetworkTransactionID>         </c:ccAuthReply>         <c:paySubscriptionCreateReply>            <c:reasonCode>100</c:reasonCode>            <c:subscriptionID>5517422044466028404011</c:subscriptionID>         </c:paySubscriptionCreateReply>      </c:replyMessage>   </soap:Body></soap:Envelope>';
        res.setBody(responseBody);
        return res;
    }
}
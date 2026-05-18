/**
* 
*  @Name:          SBCyberSourceAPI
*  @Description:   Helper class to prepae various SOAP envelops.
*
**/
public class SBCyberSourceAPI {
    
    /**
        * Prepare SOAP Envelop with the given parameters. 
        * @param Map<String, String> input map 
        **/
    public static String ccCapture(Map<String, String> params) {
        integer i =0;
        String strxml='';
        strxml +=  '<?xml version="1.0" encoding="UTF-8"?>';
        strxml +=  '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/">';
        strxml +=  '<soapenv:Header>';
        strxml +=  '  <wsse:Security soapenv:mustUnderstand="1" xmlns:wsse="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd">';
        strxml +=  '   <wsse:UsernameToken>';
        strxml +=  '     <wsse:Username>'+params.get('userName')+'</wsse:Username>';
        strxml +=  '     <wsse:Password Type="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-username-token-profile-1.0#PasswordText">'+params.get('password')+'</wsse:Password>';
        strxml +=  '   </wsse:UsernameToken>';
        strxml +=  ' </wsse:Security>';
        strxml +=  ' </soapenv:Header>';
        strxml +=  '<soapenv:Body>';
        strxml += '<requestMessage xmlns="urn:schemas-cybersource-com:transaction-data-1.129">';
        
        strxml +='<merchantID>'+ params.get('merchantId') + '</merchantID>';
        strxml +='<merchantReferenceCode>'+ params.get('mRefernceCode') +'</merchantReferenceCode>';
        
        strxml +='<purchaseTotals>';
        strxml +='<currency>'+params.get('currency')+'</currency>';
        strXml +='<grandTotalAmount>'+params.get('totalAmount')+'</grandTotalAmount>';
        strxml +='</purchaseTotals>';
        strxml += '<recurringSubscriptionInfo>';
        strxml += '	<subscriptionID>'+params.get('requestId')+'</subscriptionID>';
        strxml += '</recurringSubscriptionInfo>';
        strxml +='<ccAuthService  run="true"/>';
        strxml +='<ccCaptureService run="true"/>';
        strxml +='</requestMessage>';
        strxml += ' </soapenv:Body>';
        strxml += '</soapenv:Envelope>';
        return strxml;
    }
}
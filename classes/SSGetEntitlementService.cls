/**
 * Created by Ramesh Bellamkonda on 5/3/2020.
 */
@RestResource(urlMapping='/api/v1/entitlement/*')
global class SSGetEntitlementService {
    
    global static final String SERIAL_NUMBER = 'SERIAL_NUMBER';
    global static final String VERSION_NUMBER = 'VERSION_NUMBER';
    global static final String TIMS_FULFILMENT = 'timsFulfilment';

    /**
 *  Method Name: getEntitlementLicense
 *  Description: Get entitlement records based on serial number and ordergroupId
 *  Param: serial number / Order Group Id
 *  Return: MktpEntitlementModel
 */
    @HttpGet
    global static void getEntitlementLicense() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();

        PRVEntitlementModel response = new PRVEntitlementModel();
        RestRequest req = RestContext.request;
        
        String xRefId = req.params.get('xRefId');
        if(String.isBlank(xRefId)){
            xRefId = SSGuidUtils.getGUID();
        }
        
        Boolean includeAll = null;
        try{
            if(req.params.containsKey('includeAll')){
                includeAll = Boolean.valueOf(req.params.get('includeAll'));
            }
        }catch(Exception e){}
        
        Map<String, String> serialNumNOrderGrpId = getSerialNumberAndOrderGroupIdFromURL(req.requestURI);
        String verNum = serialNumNOrderGrpId.get(VERSION_NUMBER);
        Double versionNumber;
        if (String.isNotBlank(verNum)) {
            if(verNum.toLowerCase().compareTo('latestversion') == 0){
                versionNumber = Double.valueOf('-1');
            }else{
                versionNumber = Double.valueOf(verNum);
            }
        }
        String serialNumber = serialNumNOrderGrpId.get(SERIAL_NUMBER);
        System.debug('SSGetEntitlementService : getEntitlementLicense : VersionNumber: '+versionNumber);
        System.debug('SSGetEntitlementService : getEntitlementLicense : Serial Number: '+serialNumber);
        
        String entitlementId = req.params.get('entitlementId');
        System.debug('SSGetEntitlementService : getEntitlementLicense : entitlementId: '+entitlementId);
        String TimsLicNum = req.params.get('timsLicenseNumber');
        List<PRVEntitlementModel.EntitlementErrors> entitlementErrorList = new List<PRVEntitlementModel.EntitlementErrors>();
        if(String.isNotBlank(entitlementId)){
            response = PRVEntitlementHelper.getEntitlementLicenseByEntId(entitlementId);
            response.xRefId = xRefId;
            if(response.entitlement == null){
                setReponse(res, response, SSConstants.NOT_FOUND);
            }else{
                setReponse(res, response, SSConstants.SUCCESS);
            }
        }
        else if(String.isNotBlank(TimsLicNum)){
            response = PRVEntitlementHelper.getEntitlementLicenseTims(TimsLicNum);
            response.xRefId = xRefId;
            if(response.entitlement == null){
                setReponse(res, response, SSConstants.NOT_FOUND);
            }else{
                setReponse(res, response, SSConstants.SUCCESS);
            }
        }
        //check for the serial number which is a mandatory field.
        else if (String.isBlank(serialNumber)) {
            entitlementErrorList.add(getErrors('EntitlementService.InvalidSerialNumber', 'License Service', 'Invalid Serial Number', 'A valid Serial Number needs to be passed.'));
            response.errors = entitlementErrorList;
            setReponse(res, response, SSConstants.BAD_REQUEST);
        } /*else if (versionNumber == null) {
            entitlementErrorList.add(getErrors('EntitlementService.InvalidVersionNumber', 'License Service', 'Invalid Version Number', 'A valid Version Number needs to be passed.'));
            response.errors = entitlementErrorList;
            setReponse(res, response, SSConstants.BAD_REQUEST);
        }*/ else {
            response = PRVEntitlementHelper.getEntitlementLicense(serialNumber, versionNumber, includeAll);
            response.xRefId = xRefId;
            if(response.entitlements == null || response.entitlements.size() <= 0){
                setReponse(res, response, SSConstants.NOT_FOUND);
            }else{
                setReponse(res, response, SSConstants.SUCCESS);
            }
        }
    }
    
    
    /**
 *  Method Name: updateEntitlementService
 *  Description: Update entitlement records based on serial number and ordergroupId
 *  Param: serial number / Order Group Id
 *  Return: MktpEntitlementModel
 */
    @HttpPost
    global static void updateEntitlementService() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();

        PRVEntitlementModel response = new PRVEntitlementModel();
        RestRequest req = RestContext.request;
        
        Map<String, String> serialNumNOrderGrpId = getSerialNumberAndOrderGroupIdFromURL(req.requestURI);
        String verNum = serialNumNOrderGrpId.get(VERSION_NUMBER);
        Double versionNumber;
        if (String.isNotBlank(verNum)) {
            if(verNum.toLowerCase().compareTo('latestversion') == 0){
                versionNumber = Double.valueOf('-1');
            }else{
                versionNumber = Double.valueOf(verNum);
            }
        }
        String serialNumber = serialNumNOrderGrpId.get(SERIAL_NUMBER);
		System.debug('SSGetEntitlementService : updateEntitlementService : Version Number: '+versionNumber);
        System.debug('SSGetEntitlementService : updateEntitlementService : Serial Number: '+serialNumber);
        
        List<PRVEntitlementModel.EntitlementErrors> entitlementErrorList = new List<PRVEntitlementModel.EntitlementErrors>();
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSGetEntitlementService: updateEntitlementService: requestBody ....... ' + requestBody);
        PRVEntitlementModel request = (PRVEntitlementModel) JSON.deserialize(requestBody, PRVEntitlementModel.class);
        request.versionNumber = versionNumber;
        request.serialNumber = serialNumber;
        if(String.isBlank(request.xRefId)){
            request.xRefId = SSGuidUtils.getGUID();
        }
        System.debug('SSGetEntitlementService: updateEntitlementService: requestBody ' + request);
        response = PRVEntitlementHelper.updateEntitlementLicense(serialNumber, versionNumber, request);
        response.xRefId = request.xRefId;
        if(response.errors != null && response.errors.size() <= 0){
            setReponse(res, response, SSConstants.BAD_REQUEST);
        }else if(response.entitlements == null || response.entitlements.size() <= 0){
            setReponse(res, response, SSConstants.NOT_FOUND);
        }else{
            setReponse(res, response, SSConstants.SUCCESS);
        }
    }
    
    @TestVisible
    private static Map<String, String> getSerialNumberAndOrderGroupIdFromURL(String uri){
        List<String> queryStrings = uri.split('entitlement/');
        String queryString = '';
        if(queryStrings.size() > 1){
            queryString = queryStrings.get(1);
        }
        String versionNumber = null;
        String serialNumber = null;
        if (String.isNotBlank(queryString)) {
            List<String> queryParams = queryString.split('/');
            if (queryParams != null) {
                if (queryParams.size() > 0) {
                    serialNumber = queryParams.get(0);
                }
                if (queryParams.size() > 1) {
                    versionNumber = queryParams.get(1);
                }
            }
        }
        Map<String, String> response = new Map<String, String>();
        response.put(SERIAL_NUMBER, serialNumber);
        response.put(VERSION_NUMBER, versionNumber);
        return response;
    }

    @TestVisible
    private static void setReponse(RestResponse res, PRVEntitlementModel response, Integer statusCode) {
        res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        res.statusCode = statusCode;
        res.addHeader('Content-Type', 'application/json');
    }
    @TestVisible
    private static PRVEntitlementModel.EntitlementErrors getErrors(String code, String source, String data, String description) {
        PRVEntitlementModel.EntitlementErrors entitlementError = new PRVEntitlementModel.EntitlementErrors();
        entitlementError.code = code;
        entitlementError.source = source;
        entitlementError.data = data;
        entitlementError.description = description;
        return entitlementError;
    }

}
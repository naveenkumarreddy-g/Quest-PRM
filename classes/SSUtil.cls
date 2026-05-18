global class SSUtil {
    
    global static final String DATE_FORMAT = 'yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'';
    
    global static Object getValueFromMap(Map<String, Object> valueMap, String valueKey) {
        if (valueMap.get(valueKey) != null)
            return valueMap.get(valueKey);
        
        return '';
    }
    
    global static String getSObjectUrl(String sObjectId) {
        if(String.isNotBlank(sObjectId)){
            return URL.getSalesforceBaseUrl().toExternalForm()+'/'+sObjectId;
        }
        return null;
    }
    
    global static String getActivityAPI(String activityId) {
        if(String.isNotBlank(activityId)){
            return URL.getSalesforceBaseUrl().toExternalForm()+'/services/apexrest/api/v1/activity/'+activityId;
        }
        return null;
    }
    
    global static String getDateTimeStartOfDay(Date dt) {
        String formattedDate = '';
        try {
            Datetime dtm = Datetime.newInstance(dt.year(), dt.month(), dt.day(), 0,0, 0);
            formattedDate = dtm.format(DATE_FORMAT);
        } catch (Exception ex) {
            System.debug('Error while parsing date into date time.');
        }
        if (String.isBlank(formattedDate)) {
            formattedDate = String.valueOf(dt);
        }
        return formattedDate;
    }
    
    global static String getDateTime(Date dt) {
        String formattedDate = '';
        try {
            Datetime dtm = Datetime.newInstance(dt.year(), dt.month(), dt.day(), 23, 59, 59);
            formattedDate = dtm.format(DATE_FORMAT);
        } catch (Exception ex) {
            System.debug('Error while parsing date into date time.');
        }
        if (String.isBlank(formattedDate)) {
            formattedDate = String.valueOf(dt);
        }
        return formattedDate;
    }
    
    global static Datetime getDateTimeValue(Date dt) {
        try {
            Datetime dtm = Datetime.newInstance(dt.year(), dt.month(), dt.day());
            return dtm;
        } catch (Exception ex) {
            System.debug('Error while parsing date into date time.');
        }
        return null;
    }
    
    global static Boolean isSameDateTime(DateTime dt1, DateTime dt2) {
        return (
        	dt1.day() == dt2.day() &&
            dt1.month() == dt2.month() &&
            dt1.year() == dt2.year() &&
            dt1.hour() == dt2.hour() &&
            dt1.minute() == dt2.minute() &&
            dt1.second() == dt2.second()
        );
    }
    
    global static String getYYYYMMDDFromdate(Date input){
        return DateTime.newInstance(
            input.year(), input.month(), input.day()
        ).format('yyyy-MM-dd');
    }
    
    @future(callout=true)
    global static void makeFutureHttpRequest(String reqBody, String method, String api) {
        makeHttpRequest(reqBody, method, api);
    }
    
    global static String makeHttpRequest(String reqBody, String method, String api){
        List<SB_Rest_Service_Setting__mdt> sbRestServices = [SELECT End_Point__c, HttpMethod__c, Access_Key_Name__c, Access_Key__c, 
            Base_Domain__c FROM SB_Rest_Service_Setting__mdt WHERE MasterLabel = 'SS_Generic_self_sandbox_api'];
        if(sbRestServices.size() > 0){
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(URL.getSalesforceBaseUrl().toExternalForm()+sbRestServices.get(0).End_Point__c+api);
            req.setHeader('Accept', 'application/json');
            req.setHeader('Content-Type', 'application/json');
            req.setMethod(method);
            req.setTimeout(60000);
            if(String.isNotBlank(reqBody)){
                req.setBody(reqBody);
            }
            req.setHeader('Authorization', 'OAuth '+UserInfo.getSessionId());
            HTTPResponse res = http.send(req);
            System.debug('Http request result: '+res.getBody());
            System.debug('Http Request Status:'+res.getStatus());
            return res.getBody();
        }
        return '';
    }

}
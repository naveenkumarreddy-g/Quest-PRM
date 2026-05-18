global class WSTranslationHelper {
    public static boolean InDebugMode = false;
    public static boolean ThrowException = false;
    public static String DefaultException = 'An undefined exception has occurred.  Please contact your administrator.';
    
    public class WSTranslationException extends Exception{}
    
    public class translationClass{
        public String translatedText{get; set;}
    }
    
    public class dataClass{
        public List<translationClass>  translations {get;set;}
    }
    
    public class GoogleTranslateResponse{
        public dataClass data {get; set;}
    }
    
@AuraEnabled
    webservice static String Translate(Id ObjectId, String ObjectType, String source, String target){

system.debug('@@@ObjectId: ' + ObjectId);
system.debug('@@@ObjectType: ' + ObjectType);
system.debug('@@@source: ' + source);
system.debug('@@@target: ' + target);
        
        source = 'ja';
        target = 'en';
        
        final String apiKey = 'AIzaSyBK5T25I2tgJgrpnmffjSHzxsjVKip8cNI';
        
        //final String apiKey = GoogleApiKey__c.getValues('ApiKey').Key__c;
        String message = '';
        String s2 = '';
        String s3 = '';
        String status = '';
        
        try{
            if(WSTranslationHelper.InDebugMode && WSTranslationHelper.ThrowException)
                throw new WSTranslationException(WSTranslationHelper.DefaultException);
            
            boolean localIsBlank = false;
            
            List<Sobject> sObjList = new List<Sobject>();
            String req = '';

            List<String> DefaultFieldList;
            List<String> CustomFieldList;
            List<String> LocalFieldList;
            
            if(ObjectType == 'Account')
            {
                //  Retrieve Salesforce Object
                  
                
                sObjList = [Select Id, Name, 
                    BillingStreet, BillingCity, BillingCountry, BillingPostalCode, Province__c,  
                    Local_Account_Name__c, Local_Address__c, Local_City__c, 
                    Local_Postal_Code__c, Local_Province__c, Local_State__c,Status__c 
                from Account Where Id =: ObjectId];

                DefaultFieldList = new String[]{'Name', 'BillingStreet', 'BillingCity', 'BillingPostalCode', 'Province__c'};
                CustomFieldList = new String[]{'Name', 'Street__c', 'City__c', 'Zip_Postal_Code__c','Province__c'};
                LocalFieldList = new String[]{'Local_Account_Name__c', 'Local_Address__c', 'Local_City__c', 'Local_Postal_Code__c','Local_State__c'};
            }
            else if(ObjectType=='Contact')
            {
                sObjList = [Select Id, Title, FirstName, LastName,
                    Local_Contact_Title__c, Local_First_Name__c, Local_Last_Name__c, Status__c
                from Contact Where Id =: ObjectId];

                DefaultFieldList = new String[]{'FirstName', 'LastName'};
                CustomFieldList = new String[]{'FirstName', 'LastName'};
                LocalFieldList = new String[]{'Local_First_Name__c', 'Local_Last_Name__c'};
            }
                
            //   Validate that Object Exists
            if(sObjList.size() > 0)
            {
                sObject obj = sObjList[0]; 
//              localIsBlank = (obj.get(LocalFieldList[0]) == null);
                
                // if interfaced account then cancel translation process
                if ((String)obj.get('Status__c') == 'Interfaced')
                {
                    message='Translation cancelled. Account has a status of Interfaced';                    
                    return message;
                }
                    
//              if(localIsBlank){
                message = validateObject(obj, ObjectType, DefaultFieldList, LocalFieldList);
                if(message == '')
                {
                    //  Create list of words to Translate
                    List<String> forTranslationList = new List<String>();
                    for(integer i = 0;i<DefaultFieldList.size();i++ )
                    {
                       // System.debug('@@@ForTranslate' + (String)obj.get(DefaultFieldList[i]));    
                        
                        forTranslationList.add((String)obj.get(DefaultFieldList[i]));
                    }
                    
                                      
                    String forTranslationStr = forTranslation(forTranslationList);
                    
                    //  Create Translation Query
                    req = 'https://www.googleapis.com/language/translate/v2?key={0}&source={1}&target={2}{3}';
                    req = String.format(req, new String[]{apiKey, source, target, forTranslationStr});

                    Httpresponse resp = GetResponse(req);

                    system.debug('@@@resp: ' + resp.getBody());

                    //  Send Request
                    WSTranslationHelper.GoogleTranslateResponse translationList = 
                      (WSTranslationHelper.GoogleTranslateResponse)JSON.deserialize(resp.getBody(), WSTranslationHelper.GoogleTranslateResponse.class);

                    if(translationList != null && translationList.data.translations.size() > 0)
                    {
                        for(Integer i=0; i<translationList.data.translations.size(); i++)
                        {
                            obj.put(LocalFieldList[i], obj.get(DefaultFieldList[i]));
                            obj.put(CustomFieldList[i], translationList.data.translations[i].translatedText);
                        }
                        

                        // RESTRICT FIELD SIZES FOR LOCAL AND CUSTOM FIELDS 
                        for (Integer j=0; j<LocalFieldList.size(); j++)
                        {
                            if (LocalFieldList[j] == 'Local_Account_Name__c' || LocalFieldList[j]=='Local_City__c' || LocalFieldList[j]=='Local_Postal_Code__c' || LocalFieldList[j]=='Local_State__c')
                            {
                                //Local Fields truncate to 49 character limit
                                s2=(String)obj.get(LocalFieldList[j]);
                                s2 = s2.left(49);                                        
                                obj.put(LocalFieldList[j], s2);                   
                                
                                //Custom field list update to 49 character limit
                        system.debug('TRANSLATEDTEXTINFO:' + translationList.data.translations[j].translatedText);
                                s3=translationList.data.translations[j].translatedText;
                                s3 = s3.left(49);
                                obj.put(CustomFieldList[j], s3);
                                
                            }
                            //address truncation to 199 characters
                            if (LocalFieldList[j] == 'Local_Address__c')
                            {
                                //Local address field truncation
                                s2=(String)obj.get(LocalFieldList[j]);
                                s2 = s2.left(199);                                        
                                obj.put(LocalFieldList[j], s2);       
                                
                                //Custom address field truncation
                                s3=translationList.data.translations[j].translatedText;
                               s3 = s3.left(199);
                                obj.put(CustomFieldList[j], s3);
                                                     
                            }                        
                        }
                    }

system.debug('@@@obj: ' + obj);

                    update obj;
                    
//              }else{
//                    message = String.format('In order to translate to business standard language, the target local {0} fields must be empty. Please review the fields before proceeding.',
//                                            new String[]{ObjectType.toLowerCase()});
                }
                    
            }
            else
            {
                message = 'An error occurred.  The specified object was not found.';
            }

        }catch(Exception ex){
            system.debug('@@@ex: ' + ex);
            message = ex.getMessage();
        }

system.debug('@@@message: ' + message);
        
        return message;
    }

    private static String validateObject(sObject item, String ObjectType, String [] defaultfieldList, String[] localfieldList){
        String message = '';       
        String fieldcontent = '';
        String acc_name = '';
        for(integer i = 0;i<defaultfieldList.size();i++ )
        {
            fieldcontent = (String)item.get(defaultfieldList[i]);

//system.debug('@@@FIELDCONTENT: ' + defaultfieldList[i]);
            
            if (fieldcontent == null)
            {
                if(defaultfieldList[i] == 'Province__c')
                {
                    item.put(defaultfieldList[i], 'None Specified');
                }
                else
                {
                    message += defaultfieldList[i] + ' Field is empty\n\n';
                    
                }
            }
                                  
                 
        }
        //  Validate specific fields on object
/*      for(String field : defaultfieldList){
            if(field == 'Site'){
                if((String)item.get(field) == null){
                    //  If 'Site' field value is missing, the issue is likely due to the account not being synced with Siebel.
                    message = 'The account does not appear to be synced.  Please wait for sync before attempting to translate.';
                    break;
                }
            }
        }
*/      
        //  Validate Local fields Are Not Selected
        if(message == '')
        {
            system.debug('@@@LOCALFLEA:' + localfieLdList);
            for(integer j = 0;j<localfieldList.size();j++ )
            {
                if (item.get(localfieldList[j]) != null)
                    message += String.format('{0} field must be empty. Please review the fields before proceeding.', new String[] {localfieldList[j]});
            }
          //  if(item.get(localfieldList[0]) != null)
          //      message = String.format('In order to translate to business standard language, the target local {0} fields must be empty. Please review the fields before proceeding.',
           //                                 new String[]{ObjectType.toLowerCase()});
        }
        
        return message;
    }
    
    private static String forTranslation (List<String> forTranslation){
        String ret = '';
        for(String item : forTranslation)
            ret += '&q=' + Encodingutil.urlEncode(item,'UTF-8');

        return ret;
    }
    
    public  static HttpResponse GetResponse(String reqStr){

        Httprequest req = new Httprequest();
        Httpresponse res = new Httpresponse();
        Http http = new Http();
        
        req.setMethod('GET');
        req.setEndpoint(reqStr);

        if(!WSTranslationHelper.InDebugMode){
            res = http.send(req);
        }else{
            res = new HttpResponse();
            res.setBody('{ "data": {  "translations": [   {    "translatedText": "FUJITSU SOFTWARE TECHNOLOGIES LTD"   },   {    "translatedText": "MissFuji Kasai Yokohama, 2-4-19 Shin-Yokohama, Kokoku-ku"   },  {   "translatedText": "YOKOHAMA"   },   {    "translatedText": "222-0033"   },   {    "translatedText": "None Specified"   }  ] }}');
        }
        
        return res;
    }
}
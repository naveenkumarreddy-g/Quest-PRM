/**
* 
*  @Name:          SBCyberSourceHelper
*  @Description:   Cybersource helper class to make various http soap calls to cybersource for payment processing..
*
**/
global class SBCyberSourceHelper {
    
    /**
     * Make a call to Cybersource to settle the Transaction.
     * @param Map<String, String> input map 
     * @return Map<String, String> response map.
     **/
    global static Map<String , String> settleTransaction(Map<String , String> iMap){
        Map<String, String> sMap = new Map<String, String>();
        try {
            String profile = iMap.get('region');
            System.debug('SBCyberSourceHelper.settleTransaction profile ' +  + ' inputMap ' + iMap);
            
            SBCyberSource_Config_Details__mdt cConfig = getCybersourceConfig(profile);
            
            iMap.put('userName' , cConfig.Username__c);
            iMap.put('password' , cConfig.Secret_Key__c);
            iMap.put('endPointURL' , cConfig.Secure_Acceptance_Endpoint__c);
            iMap.put('method' , 'POST');
            iMap.put('merchantId' , cConfig.Profile_Id__c);

            String xmlStr = SBCyberSourceAPI.ccCapture(iMap);
            System.debug('SBCyberSourceHelper.settleTransaction payload ' + xmlStr);
            HttpRequest req = new HttpRequest();
            req.setEndpoint(iMap.get('endPointURL'));
            req.setMethod(iMap.get('method'));
            req.setbody(xmlStr);
            Http http = new Http();
            HTTPResponse res = http.send(req);
            //System.debug('ccResp = '+ccResp);
            String strMessage = res.getBody();
            System.debug(' SBCyberSourceHelper.settleTransaction res.getBody = '+strMessage);
            
            DOM.Document doc=new DOM.Document();
            doc.load(strMessage);
            DOM.XmlNode rootNode=doc.getRootElement();
            parseXML(rootNode , sMap);
            for (String key : sMap.keySet()) {
                System.debug('key ' + key + ' value ' + sMap.get(key));
            }
        } catch (Exception e) {
            System.debug('Exception in SBCyberSourceHelper.settleTransaction ' + e.getMessage());
        }
        
        return sMap;
        
    }
    
    /**
     * Parse XML data into a Map. 
     * @param DOM.XMLNode dom object
     * @param Map<String, String> input map 
     **/
    private static void parseXML(DOM.XMLNode node , Map<String , String> sMap) {
        //System.debug('node.getNodeType() = '+node.getNodeType());
        if (node.getNodeType() == DOM.XMLNodeType.ELEMENT) {
            if(sMap.get(node.getName()) == null){
                //system.debug('node.getName() = '+node.getName());
                //System.debug('node.getText() = '+node.getText());
                sMap.put(node.getName() , node.getText());
            }
        }
        for (Dom.XMLNode child: node.getChildElements()) {
            parseXML(child , sMap);
        }
    } 
    
    public static SBCyberSource_Config_Details__mdt getCybersourceConfig(String profile){
        List<SBCyberSource_Config_Details__mdt> cybersourceConfig = 
            [SELECT Id, Label, Username__c, Secret_Key__c, Secure_Acceptance_Endpoint__c, Profile_Id__c 
            FROM SBCyberSource_Config_Details__mdt 
            WHERE Label =: profile];
        
        if(!cybersourceConfig.isEmpty()){
            return cybersourceConfig[0];
        }
        return null;
    }
}
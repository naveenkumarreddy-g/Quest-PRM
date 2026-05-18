/**
 * Description: Service layer class for Service cloud project CR Api logic
 *              Will be called by the SCP_CollabRequestApi handler classes and will call into 
 *              SCP_CollabRequestApiDomain class
 *  
 */
public with sharing class SCP_CollabRequestAPIServiceLayer {
    
    /**
    * @description Retrieves CR and activity information for a CR id
    * @params None
    * @return CRDetailDto
    **/
    public static SCP_CollabRequestApiDomain.CRDetailDto searchForCollabRequest(Id crId, string crNum) {

        SCP_CollabRequestApiDomain crDomain = new SCP_CollabRequestApiDomain();
        crDomain.crId = crId;
        crDomain.crNum = crNum;
        return crDomain.searchForCR();
    }

}
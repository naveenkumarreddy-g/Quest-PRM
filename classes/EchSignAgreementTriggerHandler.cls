public class EchSignAgreementTriggerHandler {
    public List<echosign_dev1__SIGN_Agreement__c> recordNewList = new List<echosign_dev1__SIGN_Agreement__c>();
    public List<echosign_dev1__SIGN_Agreement__c> recordOldList = new List<echosign_dev1__SIGN_Agreement__c>();
    public Map<Id,echosign_dev1__SIGN_Agreement__c> recordNewMap = new Map<Id,echosign_dev1__SIGN_Agreement__c>();
    public Map<Id,echosign_dev1__SIGN_Agreement__c> recordOldMap = new Map<Id,echosign_dev1__SIGN_Agreement__c>();
    public Boolean isInsertFlag = false;
    public Boolean isUpdateFlag = false;
    public EchSignAgreementTriggerHandler(List<echosign_dev1__SIGN_Agreement__c> recordNewList,
                                          List<echosign_dev1__SIGN_Agreement__c> recordOldList,
                                          Map<Id,echosign_dev1__SIGN_Agreement__c> recordNewMap,
                                          Map<Id,echosign_dev1__SIGN_Agreement__c> recordOldMap,
                                          Boolean isInsertFlag,
                                          Boolean isUpdateFlag){
        this.recordNewList = recordNewList;
        this.recordOldList = recordOldList;
        this.recordNewMap = recordNewMap;
        this.recordOldMap = recordOldMap;
        this.isInsertFlag = isInsertFlag;
        this.isUpdateFlag = isUpdateFlag;
    }
    
    public void onAfterInsertEvents(){

    }
    
    public void onAfterUpdateEvents(){
		processCloudAttachment();
    }
    public void processCloudAttachment(){
        Set<Id> sSubmittedAgreements = new Set<Id>();
        Set<Id> sQuoteDocIds = new Set<Id>();
        for(echosign_dev1__SIGN_Agreement__c newAgreement : recordNewList){
            echosign_dev1__SIGN_Agreement__c oldRecord = recordOldMap != null ? recordOldMap.get(newAgreement.Id) : null;
            if(oldRecord != null &&
               !newAgreement.Amazon_Upload_Status__c && 
               newAgreement.echosign_dev1__Status__c =='Signed' && 
               newAgreement.echosign_dev1__Status__c  != oldRecord.echosign_dev1__Status__c ){
            	sSubmittedAgreements.add(newAgreement.Id);    
            }
        }
        if(!sSubmittedAgreements.isEmpty()){
            for(SBQQ__QuoteDocument__c myQD : [SELECT Id,Name,SBQQ__Quote__c, SBQQ__SignatureStatus__c,SBQQ__Quote__r.Name,SBQQ__Quote__r.Siebel_Row_Id__c, SBQQ__Quote__r.Doc_Cloud_Upload_Status__c,SBES__Agreement__c FROM SBQQ__QuoteDocument__c WHERE SBES__Agreement__c =:sSubmittedAgreements AND SBQQ__Quote__r.Siebel_Row_Id__c != null]){
                sQuoteDocIds.add(myQD.Id);
            }
        }
        if(!sQuoteDocIds.isEmpty()){
            CloudAttachmentService.processQuoteDocument(sQuoteDocIds);    
        }
        
    }
}
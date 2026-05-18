/**
 * @description       : 
 * @author            : Foundry52 a Diabsolut Company
 * @group             : 
 * @last modified on  : 01-07-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-01-2021   Foundry52       Initial Version
 * 1.1   07-07-2021   Michael Allen   Added logic for handling miscellaneous adjustments
 *                                    and allow manually entered Draft Revenue Events
 *                                    to process without error
 * 1.2   09-09-20201  Michael Allen   Set currency code on staging record to the
 *                                    currency code on the draft revenue events record
 * 1.3   09-24-20201  Yurii Pinchuk   handlePrestageUpdateResults method added
**/
public with sharing class QSI_Utils {
    public static final Id PRODUCT_TRACKING_RECORD_TYPE_ID = Schema.Sobjecttype.pse__Milestone__c.getRecordTypeInfosByDeveloperName().get('QSI_Product_Tracking').getRecordTypeId();
    public static final String LABEL_QSI_ASSIGNMENT_ERROR_MESSAGE = Label.QSI_Assignment_Error_Message;
    public static final String PSA_CONVERSION_USER_NAME = Label.QSI_PSA_CONVERSION_USER;
    
    // Prestage Source Object fields
    public static final String SOURCE_MILESTONE = 'Milestone';
    public static final String SOURCE_ASSIGNMENT = 'Assignment';
    public static final String SOURCE_MANUAL = 'Manual Entry';
    public static final String SOURCE_MISC_ADJUSTMENT = 'Miscellaneous Adjustment';

    // Project Billing type fields
    public static final String FIXED_PRICE_TYPE = 'Fixed Price';
    public static final String TIME_AND_MATERIALS_TYPE = 'Time and Materials'; 

    // Prestage Status fields
    public static final String DRAFT_STATUS = 'Draft'; 
    public static final String ROLLED_BACK_STATUS = 'Rolled back';
    public static final String FINAL_STATUS = 'Final';
    public static final String ERROR_STATUS = 'Error';

    public static Map <String, List<Draft_Revenue_Events__c>> aggregatePrestagesByMilestoneId(List<Draft_Revenue_Events__c> prestages) {
        Map <String, List<Draft_Revenue_Events__c>> toReturn = new Map <String, List<Draft_Revenue_Events__c>>();        

        for (Draft_Revenue_Events__c prestage : prestages) {
            String prestageKey = prestage.QSI_Milestone__c + '-' + prestage.CurrencyIsoCode;
            //if(toReturn.containsKey(prestage.QSI_Milestone__c)){
            //    toReturn.get(prestage.QSI_Milestone__c).add(prestage);
            //} else {
            //    toReturn.put(prestage.QSI_Milestone__c, new List <Draft_Revenue_Events__c> {prestage});
            //}
            if(toReturn.containsKey(prestageKey)){
                toReturn.get(prestageKey).add(prestage);
            } else {
                toReturn.put(prestageKey, new List <Draft_Revenue_Events__c> {prestage});
            }
        }

        return toReturn;
    }

    public static List <RevPro_Staging__c> convertToRevProStaging (Map <String, List<Draft_Revenue_Events__c>> prestagesByMilestoneId){
        List <RevPro_Staging__c> toReturn = new List<RevPro_Staging__c>();

        for(String key : prestagesByMilestoneId.keySet()) {
            if (prestagesByMilestoneId.get(key).size() == 0) {
                continue;
            }

            RevPro_Staging__c staging = new RevPro_Staging__c ();              
            staging.QSI_Milestone__c = prestagesByMilestoneId.get(key)[0].QSI_Milestone__c;
            staging.QSI_Project__c = prestagesByMilestoneId.get(key)[0].QSI_Project__c;
            staging.QSI_External_Id__c = prestagesByMilestoneId.get(key)[0].QSI_External_Id__c != null ? prestagesByMilestoneId.get(key)[0].QSI_External_Id__c : prestagesByMilestoneId.get(key)[0].Id;
            staging.CurrencyIsoCode = prestagesByMilestoneId.get(key)[0].CurrencyIsoCode;

            staging.QSI_ReleaseAmount__c = 0;

            for (Draft_Revenue_Events__c prestage : prestagesByMilestoneId.get(key)){
                // ==============================================================
                // = Here is where we are assigning the revpro staging id to
                // = the lookup field on the draft revenue event record
                // ==============================================================
                prestage.QSI_RevPro_Staging__r = new RevPro_Staging__c (QSI_External_Id__c = staging.QSI_External_Id__c);
                
                staging.QSI_ReleaseAmount__c += prestage.QSI_Release_Amount__c != null ? prestage.QSI_Release_Amount__c : 0; 
            }

            toReturn.add(staging);
        }

        return toReturn;
    }

    public static void rollBackPrestages (Set <Id> prestageIds) {
        List<Draft_Revenue_Events__c> prestages = [SELECT Id FROM Draft_Revenue_Events__c WHERE QSI_Status__c = :DRAFT_STATUS AND Id IN :prestageIds];

        for (Draft_Revenue_Events__c prestage :prestages){
            prestage.QSI_Status__c = ROLLED_BACK_STATUS;
        }             

        update prestages;
    }

    public static String getErrorMessages( List<Database.Error> errors, Integer maxLength ) {

        if( errors == null || errors.isEmpty() ) { return ''; }

        List<String> errorMessageStrings = new List<String>();
        String errorString = '';

        // add all the error messages to a List of Strings
        for( Integer j = 0; j < errors.size(); j++ ) {
            Database.Error err = errors[j];
            system.debug('QSI_Utils.getErrorMessages - err.getMessage(): '+err.getMessage());
            system.debug('QSI_Utils.getErrorMessages - err.getFields(): '+err.getFields());
            errorString += '[' + (j+1) + '] ' + err.getStatusCode() + ': ' + err.getMessage() + ': ' + err.getFields();
            errorMessageStrings.add( errorString );
        }

        return getErrorMessages( errorMessageStrings, maxLength );
    }
    
    public static String getErrorMessages( List<String> errors, Integer maxLength ) {

        if( errors == null || errors.isEmpty() ) { return ''; }

        // append all the errors together
        String errorMessageString = String.join( errors, ' ');

        // if max error length is at least n characters, check to substring the results
        // do nothing on null / <= n characters
        if( maxLength > 5 ) {
            if( errorMessageString.length() > maxLength ) {
                errorMessageString = errorMessageString.substring( 0, (maxLength - 3) ) + '...';
            }
        }

        return errorMessageString;
    }  

    /**
    * @description: Remove records from maps to update, if related prestage update was failed.
    * @author Yurii Pinchuk | 09-24-2021 
    * @param prestageUpdateResults 
    * @param assignmentIds 
    * @param milestoneIds 
    * @param miscellaneousAdjustmentIds 
    **/
    public static void handlePrestageUpdateResults(List<Draft_Revenue_Events__c> prestagesToUpdate, List<Database.SaveResult> srList, Map<Id, Decimal> assignmentIds, Map<Id, Decimal> milestoneIds, Map<Id, Decimal> miscellaneousAdjustmentIds ){
        List<Draft_Revenue_Events__c> oneMoreTry = new List<Draft_Revenue_Events__c>();

        for(Integer i = 0; i < prestagesToUpdate.size(); i++){
            Database.SaveResult sr = srList[i];

            if (!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('The following error has occurred.');                    
                    System.debug(err.getStatusCode() + ': ' + err.getMessage());
                    System.debug('Fields that affected this error: ' + err.getFields());
                }
                
                Draft_Revenue_Events__c dreWithError = prestagesToUpdate.get(i);
                dreWithError.QSI_Status__c = QSI_Utils.ERROR_STATUS; 
                dreWithError.QSI_Error_message__c = QSI_Utils.getErrorMessages(sr.getErrors(), 255);

                String sourceName = dreWithError.QSI_Source_Object__c;
                Id sourceId = dreWithError.QSI_SourceId__c;

                if(sourceName == SOURCE_ASSIGNMENT) {
                    assignmentIds.remove(sourceId);
                } 
                else if(sourceName == SOURCE_MILESTONE) {
                    milestoneIds.remove(sourceId);
                }
                else if(sourceName == SOURCE_MISC_ADJUSTMENT) {
                    miscellaneousAdjustmentIds.remove(sourceId);
                }

                oneMoreTry.add(dreWithError);
            }
        }  
        
        Database.update(oneMoreTry, false);
    }
}

/*
    Set<String> externalIds = new Set<String>();
    List<RevPro_Staging__c> stagesToUpdate = new List<RevPro_Staging__c>();
    List<RevPro_Staging__c> stagesToCreate = new List<RevPro_Staging__c>();

    List<Draft_Revenue_Events__c> prestages = [SELECT QSI_External_Id__c FROM Draft_Revenue_Events__c WHERE QSI_Status__c = 'Error'];

    for(Draft_Revenue_Events__c dre : prestages){
        externalIds.add(dre.QSI_External_Id__c);
    }

    List<RevPro_Staging__c> stages = [
        SELECT QSI_ReleaseAmount__c,
        (SELECT Id FROM Draft_Revenue_Events__r)
        FROM RevPro_Staging__c 
        WHERE QSI_External_Id__c IN :externalIds
    ];

    for(RevPro_Staging__c stage : stages){
        stage.QSI_External_Id__c = null;
        stagesToUpdate.add(stage);

        RevPro_Staging__c cloneStaging = stage.clone();

        cloneStaging.QSI_ProcessedToRevPro__c = false;
        cloneStaging.QSI_ReleaseAmount__c = stage.QSI_ReleaseAmount__c * -1;
        stagesToCreate.add(cloneStaging);
    }

    update stagesToUpdate;
    insert stagesToCreate;
*/
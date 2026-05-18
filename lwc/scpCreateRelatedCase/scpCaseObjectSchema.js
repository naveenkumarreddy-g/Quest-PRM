import CASE_OBJECT from '@salesforce/schema/Case';
import PARENTID_FIELD from '@salesforce/schema/Case.ParentId';
import ACCOUNTID_FIELD from '@salesforce/schema/Case.AccountId';
import CONTACTID_FIELD from '@salesforce/schema/Case.ContactId';
import ENDUSERACCCOUNTID_FIELD from '@salesforce/schema/Case.SCP_End_User_Account__c';
import RECORDTYPEID_FIELD from '@salesforce/schema/Case.RecordTypeId';
import RECORDTYPENAME_FIELD from '@salesforce/schema/Case.RecordType.Name';
import SUPPORTPRODUCTID_FIELD from '@salesforce/schema/Case.SCP_Support_Product__c';
import DESCRIPTION_FIELD from '@salesforce/schema/Case.Description';
import SUBJECT_FIELD from '@salesforce/schema/Case.Subject';
import SUPPORTPRODUCTVERSION_FIELD from '@salesforce/schema/Case.Support_Product_Version__c';
import SUPPORTPRODUCTSUBPRODUCT_FIELD from '@salesforce/schema/Case.SCP_Support_Product_Subproduct__c';
import SUPPORTPRODUCTMODULE_FIELD from '@salesforce/schema/Case.SCP_Support_Product_Module__c';

const Case = {
    _obj: CASE_OBJECT.objectApiName,
    _ref: {
        ParentId:                   PARENTID_FIELD,
        AccountId:                  ACCOUNTID_FIELD,
        ContactId:                  CONTACTID_FIELD,
        EndUserAccountId:           ENDUSERACCCOUNTID_FIELD,
        RecordTypeId:               RECORDTYPEID_FIELD,
        RecordTypeName:             RECORDTYPENAME_FIELD,
        SupportProductId:           SUPPORTPRODUCTID_FIELD,
        Description:                DESCRIPTION_FIELD,
        Subject:                    SUBJECT_FIELD,
        SupportProductModule:       SUPPORTPRODUCTMODULE_FIELD,
        SupportProductSubProduct:   SUPPORTPRODUCTSUBPRODUCT_FIELD,
        SupportProductVersion:      SUPPORTPRODUCTVERSION_FIELD
    },
    _fields: [
        PARENTID_FIELD,
        ACCOUNTID_FIELD,
        CONTACTID_FIELD,
        ENDUSERACCCOUNTID_FIELD,
        RECORDTYPEID_FIELD,
        RECORDTYPENAME_FIELD,
        SUPPORTPRODUCTID_FIELD,
        DESCRIPTION_FIELD,
        SUBJECT_FIELD,
        SUPPORTPRODUCTMODULE_FIELD,
        SUPPORTPRODUCTSUBPRODUCT_FIELD,
        SUPPORTPRODUCTVERSION_FIELD
    ],
    ParentId:                   PARENTID_FIELD.fieldApiName,
    AccountId:                  ACCOUNTID_FIELD.fieldApiName,
    ContactId:                  CONTACTID_FIELD.fieldApiName,
    EndUserAccountId:           ENDUSERACCCOUNTID_FIELD.fieldApiName,
    RecordTypeId:               RECORDTYPEID_FIELD.fieldApiName,
    RecordTypeName:             RECORDTYPENAME_FIELD.fieldApiName,
    SupportProductId:           SUPPORTPRODUCTID_FIELD.fieldApiName,
    Description:                DESCRIPTION_FIELD.fieldApiName,
    Subject:                    SUBJECT_FIELD.fieldApiName,
    SupportProductVersion:      SUPPORTPRODUCTVERSION_FIELD.fieldApiName,
    SupportProductSubProduct:   SUPPORTPRODUCTSUBPRODUCT_FIELD.fieldApiName,
    SupportProductModule:       SUPPORTPRODUCTMODULE_FIELD.fieldApiName
};

export default Case
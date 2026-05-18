@isTest
public class SBDFUtilTest {
    
    public static String dataFixCategory = 'Data_Fix_Category';
    public static String referenceObjectName = 'Reference_Object_Name';
    
    @testSetup
    static void setup(){
        SB_Data_Correction__c dtCorrection = new SB_Data_Correction__c(
        	Data_Fix_Category__c = dataFixCategory,
            Data_Fix_Retry_Count__c = 10,
            Reference_Object_Id__c = 'abc',
            Reference_Object_Name__c = referenceObjectName
        );
        insert dtCorrection;
    }
    
    @isTest
    public static void getAttributesTest(){
        SBDFUtil.getAttributes('test', 'test', 'test');
    }
    
    @isTest
    public static void getDateRangeForDataFixTest(){
        SBDFUtil.getDateRangeForDataFix();
    }
    
    @isTest
    public static void getDataCorrectionMapTest(){
        SBDFUtil.getDataCorrectionMap(new Set<String>{'abc'}, dataFixCategory, referenceObjectName);
    }
    
    @isTest
    public static void prepareDataCorrectionObjectTest(){
        SBDFUtil.prepareDataCorrectionObject(
        	SBDFUtil.getDataCorrectionMap(new Set<String>{'abc'}, dataFixCategory, referenceObjectName),
            new List<SB_Data_Correction__c>(),
            'abc', 'abc', 'abc'
        );
        SBDFUtil.prepareDataCorrectionObject(
        	SBDFUtil.getDataCorrectionMap(new Set<String>(), dataFixCategory, referenceObjectName),
            new List<SB_Data_Correction__c>(),
            'abc', 'abc', 'abc'
        );
    }
    
    @isTest
    public static void prepareEmailAttachmentTest(){
        SBDFUtil.prepareEmailAttachment('test', 'test');
    }

}
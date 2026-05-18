/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class formats and executes the SOQL query that returns a result set of locked records of both the
 * source and destination sObject input record sets.  It is also a container class that contains the named
 * components that are used to perform the SOQL query, such as the name of the RV child object relathipship
 * field that links to the SF parent object.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public class RVSFSyncSoql {
    private static Map<Schema.sObjectType, Set<String>> GLOBAL_SOQLQueriedFields = null;

    private static final String MaskQueryChildren = 'SELECT {0} FROM {1} WHERE Id IN : rvObjects FOR UPDATE';
    private static final String MaskQueryChildren2 = 'SELECT {0} FROM {1} WHERE {2} IN : rvObjects FOR UPDATE';
    private static final String MaskQueryParents = 'SELECT {0} FROM {1} WHERE Id IN :childObjectIds FOR UPDATE';
    private static final String MaskQueryParents2 = 'SELECT {0} FROM {1} WHERE Id IN :rvObjects FOR UPDATE';

    public String SObjectTypeSrcName { get; private set; }      // The sObject type that identifies the source record list
    public String SObjectTypeDstName { get; private set; }      // The sObject type that identifies the destination record list

    public String ChildReferenceFieldName { get; private set; } // The sObject child m-1 lookup/master-child field name
    
    public String ParentSObjectTypeName { get; private set; }   // The describe name of the parent sObjects
    public String ChildSObjectTypeName { get; private set; }    // The describe name of the child sObjects

    // This property contains both the source and destination record SOQL result sets
    // and references to whichever of these that are the RV and SF objects.
    public SOQLResultSets ResultSets { get; private set; }

    /***
     * Constructor
     ***/
    public RVSFSyncSoql() {
    }

    /***
     * Performs the prepared SOQL query and initializes the SOQLResultSets property that
     * contains the SOQL result sets for both the source and the destination records, all
     * of which will be locked.
     *
     * Initializes the SOQL result set that is related to the sObjectsBase input record set.
     * Determines whether sObjectsBase input record set is the parent
     * (the SFDC standard sObjects) or the child (the RV sObjects), generates the appropriate
     * SOQL statement and generates the record set that is related to the sObjectsBase
     * record set.
     ***/
    public void doQuery(List<sObject> rvObjects) {
        this.ResultSets = new SOQLResultSets();
        ObjectInfo objInfo = new ObjectInfo();

        //RVLog.debug('RVSFSyncSoql.doQuery.01', 'rvObjects: [' + rvObjects + ']');
        if (!(rvObjects == null || rvObjects.isEmpty())) {
            List<sObject> relatedSFObjects = getRelatedSFObjects(rvObjects);
            //RVLog.debug('RVSFSyncSoql.doQuery.01_2', 'relatedSFObjects: [' + relatedSFObjects + ']');
            initMetadataComponents(rvObjects.getSObjectType());
            initSOQLComponents(objInfo, rvObjects, relatedSFObjects);

            //RVLog.debug('RVSFSyncSoql.doQuery.02', 'objInfo: [' + objInfo + '] rvObjects: [' + rvObjects + ']');
            if (isChildObjectType(rvObjects)) { // Sanity check
                String queryStringForChildren = formatSOQLQueryString1(objInfo, this.ParentSObjectTypeName);
                String queryStringForParents = formatSOQLQueryString1(objInfo, this.ChildSObjectTypeName);

                //RVLog.debug('RVSFSyncSoql.doQuery.03', 'objInfo: [' + objInfo + '] queryStringForChildren: [' + queryStringForChildren + ']');
                //RVLog.debug('RVSFSyncSoql.doQuery.04', 'objInfo: [' + objInfo + '] queryStringForParents: [' + queryStringForParents + ']');

                if (queryStringForChildren != null) {
                    this.ResultSets.SrcObjects = Database.query(queryStringForChildren);
                    //RVLog.debug('RVSFSyncSoql.doQuery.05', 'objInfo: [' + objInfo + '] ResultSets.SrcObjects: [' + this.ResultSets.SrcObjects + ']  queryStringForChildren: [' + queryStringForChildren + ']');

                    this.ResultSets.RVObjects = this.ResultSets.SrcObjects;

                    //RVLog.debug('RVSFSyncSoql.doQuery.05', 'objInfo: [' + objInfo + '] ResultSets.SrcObjects: [' + this.ResultSets.SrcObjects + ']');
                    //RVLog.debug('RVSFSyncSoql.doQuery.06', 'objInfo: [' + objInfo + '] ResultSets.RVObjects: [' + this.ResultSets.RVObjects + ']');
                }

                Set<Id> childObjectIds = RVUtil.getIdSetByFieldName(this.ResultSets.SrcObjects, this.ChildReferenceFieldName);
                //RVLog.debug('RVSFSyncSoql.doQuery.07', 'objInfo: [' + objInfo + '] childObjectIds: [' + childObjectIds + ']');

                if (queryStringForParents != null) {
                    this.ResultSets.DstObjects = Database.query(queryStringForParents);
                    this.ResultSets.SFObjects = this.ResultSets.DstObjects;

                    //RVLog.debug('RVSFSyncSoql.doQuery.08', 'objInfo: [' + objInfo + '] ResultSets.DstObjects: [' + this.ResultSets.DstObjects + ']');
                    //RVLog.debug('RVSFSyncSoql.doQuery.09', 'objInfo: [' + objInfo + '] ResultSets.SFObjects: [' + this.ResultSets.SFObjects + ']');
                }
            } else {
                String queryStringForChildren = formatSOQLQueryString2(objInfo, this.ParentSObjectTypeName);
                String queryStringForParents = formatSOQLQueryString2(objInfo, this.ChildSObjectTypeName);

                //RVLog.debug('RVSFSyncSoql.doQuery.09', 'objInfo: [' + objInfo + '] queryStringForChildren: [' + queryStringForChildren + ']');
                //RVLog.debug('RVSFSyncSoql.doQuery.10', 'objInfo: [' + objInfo + '] queryStringForParents: [' + queryStringForParents + ']');

                if (queryStringForParents != null) {
                    this.ResultSets.SrcObjects = Database.query(queryStringForParents);
                    this.ResultSets.SFObjects = this.ResultSets.DstObjects;

                    //RVLog.debug('RVSFSyncSoql.doQuery.11', 'ResultSets.SrcObjects: [' + this.ResultSets.SrcObjects + ']');
                    //RVLog.debug('RVSFSyncSoql.doQuery.12', 'SFObjects.RVObjects: [' + this.ResultSets.SFObjects + ']');
                }

                if (queryStringForChildren != null) {
                    this.ResultSets.DstObjects = Database.query(queryStringForChildren);
                    this.ResultSets.RVObjects = this.ResultSets.SrcObjects;

                    //RVLog.debug('RVSFSyncSoql.doQuery.11', 'ResultSets.DstObjects: [' + this.ResultSets.DstObjects + ']');
                    //RVLog.debug('RVSFSyncSoql.doQuery.12', 'ResultSets.RVObjects: [' + this.ResultSets.RVObjects + ']');
                }
            }
            // Set the RV object input list to the RV objects result set.
            rvObjects = this.ResultSets.RVObjects;
        }
    }

    private void initMetadataComponents(Schema.SObjectType baseSObjectType) {
        if (baseSObjectType != null) {
            this.SObjectTypeSrcName = baseSObjectType.getDescribe().getName();
            this.SObjectTypeDstName = RVSFFieldMapping.getMappedObjectFor(this.SObjectTypeSrcName);

            //RVLog.debug('RVSFSyncSoql.3.1.01', 'this.SObjectTypeSrcName: [' + this.SObjectTypeSrcName + ']');
            //RVLog.debug('RVSFSyncSoql.3.1.02', 'this.SObjectTypeDstName: [' + this.SObjectTypeDstName + ']');

            if (String.isNotEmpty(this.SObjectTypeSrcName) && String.isNotEmpty(this.SObjectTypeDstName)) {
                // Make an instance of the sObject mapped to the baseSObjectType input parameter
                Type mappedToSObjectType = Type.forName(this.SObjectTypeDstName);
                sObject mappedToSObject = (sObject) mappedToSObjectType.newInstance();

                //RVLog.debug('RVSFSyncSoql.3.1.03', 'mappedToSObject: [' + mappedToSObject + ']');

                this.childReferenceFieldName = getChildReferenceFieldName(baseSObjectType, mappedToSObject.getSObjectType());
                //RVLog.debug('RVSFSyncSoql.3.1.04', 'childReferenceFieldName: [' + this.childReferenceFieldName + ']');
                if (this.childReferenceFieldName == null) {
                    // The baseSObjectType object is the parent object
                    this.ChildSObjectTypeName = this.SObjectTypeSrcName;
                    this.ParentSObjectTypeName = this.SObjectTypeDstName;
                    this.childReferenceFieldName = getChildReferenceFieldName(mappedToSObject.getSObjectType(), baseSObjectType);

                    //RVLog.debug('RVSFSyncSoql.3.1.05', 'ChildSObjectTypeName: [' + this.ChildSObjectTypeName + ']');
                    //RVLog.debug('RVSFSyncSoql.3.1.06', 'ChildSObjectTypeName: [' + this.ChildSObjectTypeName + ']');
                    //RVLog.debug('RVSFSyncSoql.3.1.07', 'ChildSObjectTypeName: [' + this.ChildSObjectTypeName + ']');
                } else {
                    // The baseSObjectType object is the child object
                    this.ChildSObjectTypeName = this.SObjectTypeDstName;
                    this.ParentSObjectTypeName = this.SObjectTypeSrcName;

                    //RVLog.debug('RVSFSyncSoql.3.1.08', 'ChildSObjectTypeName: [' + this.ChildSObjectTypeName + ']');
                    //RVLog.debug('RVSFSyncSoql.3.1.09', 'ParentSObjectTypeName: [' + this.ParentSObjectTypeName + ']');
                }
            }
        }
    }

    /***
     * This method initializes various components (instance properties of this class) that will be used
     * to construct SOQL queries, both for the source and the destination result sets.  The method also
     * determines and marks which sObject lists (source or destination) is the list of parent sObjects
     * and which is the list of child sObjects.
     ***/
    private void initSOQLComponents(ObjectInfo objInfo, List<sObject> srcObjects, List<sObject> dstObjects) {
        //RVLog.debug('RVSFSyncSoql.4.1.01', 'objInfo: [' + objInfo + ']');
        if (!(srcObjects == null || srcObjects.isEmpty() || objInfo == null)) {

            final String srcObjectsTypeName = srcObjects.getSObjectType().getDescribe().getName();
            //RVLog.debug('RVSFSyncSoql.4.1.02', 'srcObjectsTypeName: [' + srcObjectsTypeName + ']');

            objInfo.SrcSObjects = srcObjects;
            objInfo.DstSObjects = dstObjects;

            //RVLog.debug('RVSFSyncSoql.4.1.03', 'objInfo.SrcSObjects: [' + objInfo.SrcSObjects + ']');
            //RVLog.debug('RVSFSyncSoql.4.1.04', 'objInfo.DstSObjects: [' + objInfo.DstSObjects + ']');

            if (srcObjectsTypeName == this.ChildSObjectTypeName) {
                objInfo.ParentSObjects = objInfo.SrcSObjects;
                objInfo.ChildSObjects = objInfo.DstSObjects;
            } else {
                objInfo.ParentSObjects = objInfo.DstSObjects;
                objInfo.ChildSObjects = objInfo.SrcSObjects;
            }

            //RVLog.debug('RVSFSyncSoql.4.1.05', 'objInfo.ParentSObjects: [' + objInfo.ParentSObjects + ']');
            //RVLog.debug('RVSFSyncSoql.4.1.06', 'objInfo.ChildSObjects: [' + objInfo.ChildSObjects + ']');
        }
        //RVLog.debug('RVSFSyncSoql.4.1.10', 'objInfo: [' + objInfo + ']');
    }

    /***
     * Determines whether an sObject is the child RV object or the SF parent object
     ***/
    public Boolean isChildObjectType(String theSObjectTypeName) {
        return (this.ParentSObjectTypeName == theSObjectTypeName);
    }

    /***
     * Determines whether an sObject is the child RV object or the SF parent object
     ***/
    public Boolean isChildObjectType(sObject theSObject) {
        return (this.ParentSObjectTypeName == theSObject.getSObjectType().getDescribe().getName());
    }

    /***
     * Determines whether an sObject is the child RV object or the SF parent object
     ***/
    public Boolean isChildObjectType(List<sObject> theSObjectList) {
        //RVLog.debug('RVSFSyncSoql.7.1.01', 'theSObjectList: [' + theSObjectList + ']');
        //RVLog.debug('RVSFSyncSoql.7.1.02', 'ParentSObjectTypeName: [' + this.ParentSObjectTypeName + ']');
        return (this.ParentSObjectTypeName == theSObjectList.getSObjectType().getDescribe().getName());
    }

    /***
     * This method generates and returns a ResultSet of sObjects that are related to the sObjectsBase parameter Schema type.
     * If the sObjectsBase parameter type is the parent type then return all child records related to the parent records.
     * If the sObjectsBase parameter type is the child type then return all parent records related to the child records.
     *
     * IMPORTANT NOTE: This method must be called only after the initMetadataComponents() has completed.
     ***/
    private List<sObject> getRelatedSFObjects(List<sObject> sObjectsBase) {
        List<sObject> relatedsObjects = new List<sObject> ();

        //RVLog.debug('RVSFSyncSoql.08.01.01', 'sObjectsBase: [' + sObjectsBase + ']');

        if (sObjectsBase != null) {
            Map<String, String> currentlyMappedSObjectTypesTable = RVSFFieldMapping.getCurrentlyMappedSObjectTypesTable();
            //RVLog.debug('RVSFSyncSoql.08.01.02', 'currentlyMappedSObjectTypesTable: [' + currentlyMappedSObjectTypesTable + ']');

            final String sObjectTypeNameForBase = sObjectsBase.getSObjectType().getDescribe().getName();
            //RVLog.debug('RVSFSyncSoql.08.01.03', 'sObjectTypeNameForBase: [' + sObjectTypeNameForBase + ']');

            final String sObjectTypeNameForRelated = currentlyMappedSObjectTypesTable.get(sObjectTypeNameForBase);
            //RVLog.debug('RVSFSyncSoql.08.01.04', 'sObjectTypeNameForRelated: [' + sObjectTypeNameForRelated + ']');

            final String MaskQueryParentObjects = 'SELECT {0} FROM {1} WHERE Id IN :childObjIds';
            //RVLog.debug('RVSFSyncSoql.08.01.05', 'MaskQueryParentObjects: [' + MaskQueryParentObjects + ']');

            final String MaskQueryChildObjects = 'SELECT {0} FROM {1} WHERE {2} IN :sObjectsBase';
            //RVLog.debug('RVSFSyncSoql.08.01.06', 'MaskQueryChildObjects: [' + MaskQueryChildObjects + ']');

            if (String.isNotEmpty(sObjectTypeNameForRelated)) {
                // We need to construct an instance of the sObject that is related to the sObjectsBase parameter Schema type.
                // Once we have an instance we can determine which record type is the child/parent record type, either
                // the sObjectsBase parameter or the sObject Schema type associated with the sObjectsBase record type.
                Type t = Type.forName(sObjectTypeNameForRelated);
                sObject sObjectRelated = (sObject) t.newInstance();

                // Find sObject type mapped to the sObjectsBase paremeter type
                String sObjectTypeNameForParent;
                String sObjectTypeNameForChild;
                String childReferenceField = getChildReferenceFieldName(sObjectsBase.getSObjectType(), sObjectRelated.getSObjectType());

                //RVLog.debug('RVSFSyncSoql.08.01.10', 'Type.forName: [' + t + ']');
                //RVLog.debug('RVSFSyncSoql.08.01.11', 'sObjectRelated: [' + sObjectRelated + ']');
                //RVLog.debug('RVSFSyncSoql.08.01.12', 'sObjectTypeNameForParent: [' + sObjectTypeNameForParent + ']');
                //RVLog.debug('RVSFSyncSoql.08.01.13', 'sObjectTypeNameForChild: [' + sObjectTypeNameForChild + ']');
                //RVLog.debug('RVSFSyncSoql.08.01.14', 'childReferenceField: [' + childReferenceField + ']');

                if (childReferenceField == null) {
                    sObjectTypeNameForParent = sObjectsBase.getSObjectType().getDescribe().getName();
                    sObjectTypeNameForChild = sObjectTypeNameForRelated;
                    childReferenceField = getChildReferenceFieldName(sObjectRelated.getSObjectType(), sObjectsBase.getSObjectType());
                    //RVLog.debug('RVSFSyncSoql.08.02.01', 'sObjectTypeNameForParent: [' + sObjectTypeNameForParent + ']');
                    //RVLog.debug('RVSFSyncSoql.08.02.02', 'sObjectTypeNameForChild: [' + sObjectTypeNameForChild + ']');
                    //RVLog.debug('RVSFSyncSoql.08.02.03', 'childReferenceField: [' + childReferenceField + ']');
                } else if (childReferenceField != null) {
                    sObjectTypeNameForParent = sObjectTypeNameForRelated;
                    sObjectTypeNameForChild = sObjectsBase.getSObjectType().getDescribe().getName();
                    //RVLog.debug('RVSFSyncSoql.08.02.05', 'sObjectTypeNameForParent: [' + sObjectTypeNameForParent + ']');
                    //RVLog.debug('RVSFSyncSoql.08.02.06', 'sObjectTypeNameForChild: [' + sObjectTypeNameForChild + ']');
                }

                if (sObjectTypeNameForBase == sObjectTypeNameForParent) {
                    // The Schema type of the sObjectsBase parameter is the parent sObject type
                    final String queryFieldNameListString = RVSoqlUtil.getSOQLFieldListStringBySObject (sObjectTypeNameForChild);
                    final String theQuery = String.format(MaskQueryChildObjects, new String[]{
                        queryFieldNameListString, sObjectTypeNameForChild, childReferenceField
                    });
                    //RVLog.debug('RVSFSyncSoql.08.03.01', 'objInfo: [' + queryFieldNameListString + ']');
                    //RVLog.debug('RVSFSyncSoql.08.03.02', 'theQuery: [' + theQuery + ']');
                    relatedsObjects = Database.query(theQuery);
                } else {
                    // The Schema type of the sObjectsBase parameter is the child sObject type
                    Set<Id> childObjIds = RVUtil.getIdSetByFieldName(sObjectsBase, childReferenceField);
                    final String queryFieldNameListString = RVSoqlUtil.getSOQLFieldListStringBySObject (sObjectTypeNameForParent);
                    final String theQuery = String.format(MaskQueryParentObjects, new String[]{
                        queryFieldNameListString, sObjectTypeNameForParent
                    });
                    //RVLog.debug('RVSFSyncSoql.08.03.05', 'objInfo: [' + queryFieldNameListString + ']');
                    //RVLog.debug('RVSFSyncSoql.08.03.06', 'theQuery: [' + theQuery + ']');
                    relatedsObjects = Database.query(theQuery);
                }
            }
        }

        //RVLog.debug('RVSFSyncSoql.08.END', 'relatedsObjects: [' + relatedsObjects + ']');
        return relatedsObjects;
    }

    /***
     * This method uses components of this class to construct the SOQL query that understands the
     * relationship between the source and destination objects, which (source or dest) represents
     * the child objects and which represent the parent objects in the relationship.  The result
     * is either a SOQL query for the child objects or the SOQL query for the parent objects.
     ***/
    private String formatSOQLQueryString1(ObjectInfo objInfo, String objectTypeName) {
        String queryString = null;

        //RVLog.debug('RVSFSyncSoql.10.01', 'objInfo: [' + objInfo + '] objectTypeName: [' + objectTypeName + ']');
        if (!(objInfo == null || objectTypeName == null)) {
            if (isChildObjectType(objectTypeName)) {
                // Format SOQL query string for the children sObjects result set
                if (!(objInfo.ChildSObjects == null || objInfo.ChildSObjects.isEmpty())) {
                    queryString =
                        String.format(
                            MaskQueryChildren,
                            new String[]{
                                formatSOQLQueryFieldListString(objInfo.ChildSObjects),
                                this.ParentSObjectTypeName
                            });
                }
            } else {
                // Format SOQL query string for the parent sObject result set
                if (!(objInfo.ParentSObjects == null || objInfo.ParentSObjects.isEmpty())) {
                    queryString =
                        String.format(
                            MaskQueryParents,
                            new String[]{
                                formatSOQLQueryFieldListString(objInfo.ParentSObjects),
                                this.ChildSObjectTypeName
                            });
                }
            }
        }

        return queryString;
    }

    private String formatSOQLQueryString2(ObjectInfo objInfo, String objectTypeName) {
        String queryString = null;

        if (!(objInfo == null || objectTypeName == null)) {
            if (isChildObjectType(objectTypeName)) {
                // Format SOQL query string for the children sObjects result set
                if (!(objInfo.ChildSObjects == null || objInfo.ChildSObjects.isEmpty())) {
                    queryString =
                        String.format(
                            MaskQueryChildren2,
                            new String[]{
                                formatSOQLQueryFieldListString(objInfo.ChildSObjects),
                                this.ParentSObjectTypeName,
                                this.ChildReferenceFieldName
                            });
                }
            } else {
                // Format SOQL query string for the parent sObject result set
                if (!(objInfo.ParentSObjects == null || objInfo.ParentSObjects.isEmpty())) {
                    queryString =
                        String.format(
                            MaskQueryParents2,
                            new String[]{
                                formatSOQLQueryFieldListString(objInfo.ParentSObjects),
                                this.ChildSObjectTypeName
                            });
                }
            }
        }

        return queryString;
    }

    /***
     * Formats a string that contains the field names for a SOQL query.  The JSON serialize()
     * method returns a map of field names associated with an sObject that is the result of a
     * SOQL query.  The returned string then represents the fields that each sObject list record
     * contain as the result of the field list of a SOQL query.
     ***/
    private String formatSOQLQueryFieldListString(List<sObject> sObjects) {
        String fieldList = null;

        //RVLog.debug('RVSFSyncSoql.14.01', 'sObjects: [' + sObjects + ']');
        if (!(sObjects == null || sObjects.isEmpty())) {
            fieldList = RVSoqlUtil.getSOQLFieldListStringBySObject (sObjects.getSObjectType());
        }

        // Unexplained flaw: sometimes string ends up with two consecutive commas.  Replace with only one.
        fieldList = fieldList.replace(',,', ',');

        // Sometimes the field list string has a command after the last field.  Remove it.Remove
        fieldList = fieldList.removeEnd(',');

        //RVLog.debug('RVSFSyncSoql.14.10', 'fieldList: [' + fieldList + ']');
        return fieldList;
    }

    /***
     * Generates and returns a list of fields in an sObject that are the result of
     * a field list in a SOQL query.
     ***/
    public static Set<String> getSOQLQueryFieldSet(sObject theObject) {
        Set<String> soqlQueryFieldSet = new Set<String>();

        if (theObject != null) {
            if (GLOBAL_SOQLQueriedFields == null) {
                GLOBAL_SOQLQueriedFields = new Map<Schema.sObjectType, Set<String>>();
            }

            if (GLOBAL_SOQLQueriedFields.get(theObject.getSObjectType()) == null) {
                Map<String, Object> queriedObjFields = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(theObject));
                Map<String, Schema.SObjectField> lookupSchemaFieldByObject = RVDescribeUtil.getFieldMappingFor(theObject.getSObjectType());

                for (String fieldName : queriedObjFields.keySet()) {
                    Schema.SObjectField schemaFieldType = lookupSchemaFieldByObject.get(fieldName);
                    if (schemaFieldType != null) {  // This is a legal field name for the sObject schema
                        final String requiredFieldName = schemaFieldType.getDescribe().getName();
                        soqlQueryFieldSet.add(requiredFieldName);
                    }
                }

                GLOBAL_SOQLQueriedFields.put(theObject.getSObjectType(), soqlQueryFieldSet);

                // Ensure that other uncommon required fields are present
                Set<String> requiredFields = RVSFSyncSoqlReqFields.getRequiredFieldSetFor(theObject.getSObjectType().getDescribe().getName());
                if (!(requiredFields == null || requiredFields.isEmpty())) {
                    soqlQueryFieldSet.addAll(requiredFields);
                }
            }

            soqlQueryFieldSet = GLOBAL_SOQLQueriedFields.get(theObject.getSObjectType());
        }

        return soqlQueryFieldSet;
    }

    /***
     * Identifies and returns the name of the lookup or master-child field of a child sObject that references
     * the parent sObject, i.e., rvpe__SFAccount__c, rvpe__SFContact__c, etc.
     ***/
    public static String getChildReferenceFieldName(Schema.SObjectType sObjectType, Schema.SObjectType referencedObjType) {
        String childReferenceFieldName;
        Map<String, Schema.SObjectField> fieldMapping = RVDescribeUtil.getFieldMappingFor(sObjectType);
        for (Schema.SObjectField field : fieldMapping.values()) {
            Schema.DescribeFieldResult sdfr = field.getDescribe();
            if (sdfr.getType() == DisplayType.REFERENCE) {
                List<Schema.sObjectType> references = sdfr.getReferenceTo();
                for (Schema.sObjectType sst : references) {
                    if (sst == referencedObjType && sdfr.getName().startsWith(RVDefines.RVForSFPENamespace)) {
                        childReferenceFieldName = sdfr.getName();
                        break;
                    }
                }
            }
        }
        return childReferenceFieldName;
    }

    /***
     * Formats and returns an error message string including the name of the sObject and a
     * list of any and all required fields that are missing from the Schema definition
     * of the sObjectType.
     ***/
    private String formatMissingReqFieldsErrorString(Map<String, List<String>> missingObjFields) {
        String errorString;

        for (String sObjectName : missingObjFields.keySet()) {
            errorString =
                String.format(
                    System.Label.RVMaskErrMissingRequiredFields, new String[]{
                        sObjectName, String.join(missingObjFields.get(sObjectName), RVDefines.FieldDelimiter)
                    });
        }

        return errorString;
    }

    //
    // Internal Classes
    //

    /***
     * This class contains the locked record sets for both the source and destination synchronization.
     ***/
    public Class SOQLResultSets {
        public List<sObject> SrcObjects { get; private set; }   // The sObject result set whose record fields are to be copied to the destination
        public List<sObject> DstObjects { get; private set; }   // The sObject result set whose record fields are to be copied from the source

        public List<sObject> RVObjects { get; private set; }    // Reference to sObject result set of Reseller View objects
        public List<sObject> SFObjects { get; private set; }    // Reference to sObject result set of standard SFDC objects

        public Map<Id, sObject> LookupSFObjectById { get; set; }

        // Constructor
        public SOQLResultSets() {
            this.SrcObjects = new List<sObject>();
            this.SrcObjects = new List<sObject>();
            this.RVObjects = new List<sObject>();
            this.SFObjects = new List<sObject>();
        }
    }

    /***
     * This class will contain information derived from the original source list of objects.
     */
    public Class ObjectInfo {
        public List<sObject> ParentSObjects { get; private set; }     // The sObject list whose records are parent records
        public List<sObject> ChildSObjects { get; private set; }      // The sObject list whose records contain the child m-1 lookup/master-child relationship

        public List<sObject> SrcSObjects { get; private set; }        // The sObject list that identifies the source records
        public List<sObject> DstSObjects { get; private set; }        // The sObject list that identifies the destinations records
    }

    //
    // Custom exception
    //
    private class RVSFSOQLException extends Exception {
    }
}
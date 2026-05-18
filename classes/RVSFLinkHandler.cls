/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class provides an abstract base with minimal functionality for enforcing link integrity between
 * Reseller View objects and standard SFDC objects.  More fine-grained functionality may be added by
 * sub-classing from this class for each type of SFDC object.  Several abstract methods are called
 * giving subclasses controll over the more fine-grained details particular to each type of object.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public abstract with sharing class RVSFLinkHandler {
    protected RVSFSyncSoql rvsfSOQL { get; private set; }

    protected List<sObject> sfParentObjectsToCreate { get; private set; }
    protected List<sObject> rvChildObjectsToUpdate { get; private set; }

    private static final String MaskQueryMatchingNames = 'SELECT {0} FROM {1} WHERE Name IN : rvChildObjectNames';
    private static final String MaskQuerySFDCObjectsByExistingSFDCObjectId = 'SELECT {0} FROM {1} WHERE Id IN :sfExistingNonLinkedAccountIds';

    //
    // Abstract methods
    //

    // Called when handler needs to get existing SFDC objects by Reseller View 18-digit existing SFDC Object Id.
    public abstract String onEventGetRVAdminExistingSFDCObjectsFieldAPIName();

    // Called whenever the link-integrity enforcement needs to know whether we are creating new SFDC objects to link
    // to Reseller View objects.
    public abstract Boolean onEventGetCreateNewSFDCObjectToLink();

    // Called whenever the link-integrity enforcement needs to know whether we are linking existing SFDC objects to
    // to Reseller View objects by matching name.
    public abstract Boolean onEventLinkExistingSFDCObjectsByName();

    // Called whenever the link-integrity enforcement needs to know the name elements for an sObject.
    public abstract String onEventGetSObjectFullName(sObject theSObject);

    // Called whenever the link-integrity enforcement needs to fill name fields.
    public abstract void onEventFillSFObjectNameElements(sObject rvObject, sObject sfObject);

    // Called whenever the link-integrity enforcement needs to link the SF Object to the RV Object.
    public abstract void onEventLinkSFObjectToRVObject(sObject rvObject, sObject sfObject);

    // Called after the link-integrity enforcement has finished.
    // DO NOT perform a DML update for either List parameter; this will be done regardless of whether anything has changed.
    public abstract void onEventAfterLinkEnforcement(List<sObject> rvObjects, List<sObject> sfObjects);

    //
    // Constructor
    //
    public RVSFLinkHandler() {
    }

    /***
     * Process linkage enforcement on SF objects for any inserted or updated RV objects.
     */
    public void enforceIntegrity(List<sObject> rvObjects) {
        List<sObject> sfObjectsToCreate = new List<sObject>();

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.01 rvObjects: [' + rvObjects + ']');

        // Call method in customization class before the Reseller View to SFDC object link-enforcement.
        // Method will return true if anything in the rvObjects collection has changed.
        if (RVSFLinkCustomization.onEventBeforeObjectLinkEnforcement(rvObjects)) {
            RVDMLHandler.updateRecords(rvObjects);
        }

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.02_1 rvObjects: [' + rvObjects + ']');

        // Performs a SOQL query that returns two result sets in the RVSFSyncSoql instance:
        // 1. a result set of RV objects whose Ids are in the rvObjects parameter of this method and,
        // 2. a result set of SF objects linked to these RV objects, if any exist.
        RVSFSyncSoql rvsfSOQL = new RVSFSyncSoql();
        rvsfSOQL.doQuery(rvObjects);

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.02_2 rvsfSOQL.ResultSets.RVObjects: [' + rvsfSOQL.ResultSets.RVObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.02_3 rvsfSOQL.ResultSets.SFObjects: [' + rvsfSOQL.ResultSets.SFObjects + ']');

        // If there are no destination records related to the source records then the destination SOQL result set will
        // be null.  If there is even one destination record related to the source records then destination SOQL result
        // set will NOT be null.  In this context, the source records contain the child records (the RV objects) in this
        // relationship and the destination records contain the parent records (if there are any).

        // Build a lookup table of RV object names.
        Map<String, sObject> lookupRVObjectByName = buildRVObjectNameLookup(rvsfSOQL.ResultSets.RVObjects);

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.02_4 lookupRVObjectByName: [' + lookupRVObjectByName + ']');

        // Build a table of SF objects by Ids for a SOQL query to retrieve SFDC objects that are currently linked
        // to RV objects for an RV object lookup by Id.
        Map<Id, sObject> lookupSFObjectById =
            rvsfSOQL.ResultSets.SFObjects == null ?
                new Map<Id, sObject>() :
                new Map<Id, sObject>(rvsfSOQL.ResultSets.SFObjects);

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.02_5 lookupSFObjectById: [' + lookupSFObjectById + ']');

        // Add any SF objects to this lookup mapping for any RV objects whose "Existing SFDC Object Id" field has an Id value.
        addSFObjectsByRVExistingSFDCObjectId(lookupSFObjectById, rvsfSOQL);

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.02_6 lookupSFObjectById: [' + lookupSFObjectById + ']');

        // Build a lookup table of standard SFDC objects only if custom settings are set for linking by matching name.
        Map<String, sObject> lookupSFObjectsByName = new Map<String, sObject>();
        if (RVSFLinkAndSyncCustomSettingUtil.getLinkExistingSFDCAccountsByName() || // Custom setting on?
            RVSFLinkAndSyncCustomSettingUtil.getLinkExistingSFDCContactsByName()) { // Custom setting on?

            lookupSFObjectsByName = fetchSFObjectsWithMatchingNamesFromDatabase(
                lookupRVObjectByName, rvsfSOQL.ChildSObjectTypeName);

            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.02_7 lookupSFObjectsByName: [' + lookupSFObjectsByName + ']');
        }

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.03_1 lookupRVObjectByName: [' + lookupRVObjectByName + ']');

        // This list preserves the "logical" association of an RV object to a newly create SF object that has not yet
        // been inserted into the database and, therefore, has no Id value with which to establish a physical link.
        List<ObjectAssociation> rvToNewSFObjectAssoc = new List<ObjectAssociation>();

        // This list holds IntraObjectTransfer instances, each of which contains references to a source and a destination
        // object between which fields must be transferred and a Boolean that determines whether to also perform an intra-
        // object field transfer (for example, from Account Billing to Shipping address).
        List<ObjectFieldTransfer> objectFieldTransfers = new List<ObjectFieldTransfer>();

        for (sObject theRVObject : rvsfSOQL.ResultSets.RVObjects) {
            // Try to locate the parent object by Id (if the parent-object link is not broken)
            sObject theSFObject = lookupSFObjectById.get((Id) theRVObject.get(rvsfSOQL.ChildReferenceFieldName));
            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.04 theSFObject: [' + theSFObject + ']');

            //
            // Here is where we link RV objects to SF objects and determine how we will transfer fields from RV to SF
            // objects and whether to perform intra-object field transfers.
            //
            if (processResellerViewExistingSFDCObjectId(rvsfSOQL, lookupSFObjectById, objectFieldTransfers)) {
                //
                // Use Case 1: Link RV object to Existing SF Object via "Existing SFDC Object Id" field.
                //
                // We do not have to do anything here; it is all handled in the processResellerViewExistingSFDCObjectId()
                // method, which returns a Boolean that indicates whether this use case applied, in which case we do
                // not want to do any other linking.
                //
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.05_1 objectFieldTransfers: [' + lookupSFObjectById + '] lookupSFObjectById: [' + objectFieldTransfers + ']');
            } else if (theSFObject == null) {
                if (onEventGetCreateNewSFDCObjectToLink()) { // Custom setting on for creating new SF objects to link?
                    //
                    // Use Case 2: Create new SF object to link to RV object
                    //
                    // For this use case we will create a new SF object to hook up to the RV object. In this scenario
                    // we want to transfer fields from the RV object to the SF object and from/to fields within the
                    // SF object. However, this needs to happen elsewhere because, in order to avoid DML limits we
                    // do not want to insert the new SF object here in a loop.
                    //

                    // No SF object orphan found.  Create and link a new SF object and link to RV object.
                    theSFObject = createNewSFObject(theRVObject, rvsfSOQL.ChildSObjectTypeName);
                    sfObjectsToCreate.add(theSFObject);

                    // Preserve the "logical" association of the RV object and this newly create SF object.
                    rvToNewSFObjectAssoc.add(new ObjectAssociation (theRVObject, theSFObject));

                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.06_1 theRVObject: [' + theRVObject + ']');
                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.06_2 theSFObject: [' + theSFObject + ']');
                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.06_3 sfObjectsToCreate: [' + sfObjectsToCreate + ']');

                } else if (onEventLinkExistingSFDCObjectsByName()) { // Custom setting on for linking by matching name?
                    //
                    // Use Case 3: Link RV object to SF object with matching name, if one exists
                    //
                    // For this use case we will look for an existing SF object with the exact name as the RV object,
                    // if one exists, and link that SF object to the RV object. If two or more SF objects with matching
                   // names exist then we will hook up first SF object in the list of name matches. In this scenario
                    // we want to transfer fields from the RV object to the SF object and from/to fields within the
                    // SF object.
                    //

                    String rvObjectLookupName = getSObjectFullName(theRVObject);
                    theSFObject = lookupSFObjectsByName.get(rvObjectLookupName);
                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.07_2 theSFObject: [' + theSFObject + ']');
                    if (theSFObject != null) {
                        lookupSFObjectById.put(theSFObject.Id, theSFObject);

                        theRVObject.put(rvsfSOQL.ChildReferenceFieldName, theSFObject.get(RVDEfines.FIELD_ID));
                        rvsfSOQL.ResultSets.SFObjects.add(theSFObject);

                        // The addition of this ObjectFieldTransfer instance determines whether to transfer field
                        // values only from the source RV object to the destination SF object or to include an
                        // intra object field transfer (i.e., from an Account Billing to Shipping address).
                        objectFieldTransfers.add(
                            new ObjectFieldTransfer(
                                rvsfSOQL.ResultSets.SFObjects,  // Adds the linked SF object to this list for later update
                                theRVObject,                    // The source object
                                theSFObject,                    // The destination object
                                true));                         // Include intra-object field transfer?

                        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.07_3 theSFObject: [' + theSFObject + ']');
                    }
                }
            } else if (theSFObject != null) {    // We have found an SF object that is linked to the RV object
                //
                // Use Case 4: SF object already linked to RV object
                //
                // For this use case we have found an SF object that is already hooked up to the RV object. In this
                // scenario we want to transfer fields from the RV object to the SF object but we DO NOT want to
                // transfer from/to fields within the SF object.
                //
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.08_1 theSFObject: [' + theSFObject + ']');
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.08_2 theRVObject: [' + theRVObject + ']');
                if (theRVObject.get(rvsfSOQL.ChildReferenceFieldName) == null) {
                    // Found an SF object orphan.  Link it back in.
                    theRVObject.put(rvsfSOQL.ChildReferenceFieldName, theSFObject.get(RVDEfines.FIELD_ID));
                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.08_3 theRVObject: [' + theRVObject + ']');

                    // The addition of this ObjectFieldTransfer instance determines whether to transfer field
                    // values only from the source RV object to the destination SF object or to include an
                    // intra object field transfer (i.e., from an Account Billing to Shipping address).
                    objectFieldTransfers.add(
                        new ObjectFieldTransfer(
                            rvsfSOQL.ResultSets.SFObjects,  // Adds the linked SF object to this list for later update
                            theRVObject,                    // The source object
                            theSFObject,                    // The destination object
                            false));                        // Include intra-object field transfer?

                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.08_4 theSFObject: [' + theSFObject + ']');
                }
            }
        }

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.12_1 sfObjectsToCreate: [' + sfObjectsToCreate + ']');

        //
        // Insert new SF objects that will linked to RV objects
        //
        RVDMLHandler.insertRecords(sfObjectsToCreate);

        //
        // Now that the new SF objects have been inserted and all have Id values, use the "logical" associations
        // between RV objects and these new SF objects contained in the objectRVToSFAssociations parameter to establish
        // a physical link between logically linked pairs of objects.
        //
        processPostSFObjectInsertLinkage(rvsfSOQL, rvToNewSFObjectAssoc);

        //
        // Update lookup table of SF Objects by Id
        //
        lookupSFObjectById.putAll(rvsfSOQL.ResultSets.SFObjects);

        //
        // Update RV objects so any new links to SF objects will be saved.
        //
        RVDMLHandler.updateRecords(rvsfSOQL.ResultSets.RVObjects);

        //
        // Now that the new SF objects have been added, we need to configure how the newly created SF objects will
        // transfer mapped fields, an RV to SF object and intra-object field transfer.
        //
        processConfigureNewSFObjectFieldTransfers(rvsfSOQL, sfObjectsToCreate, objectFieldTransfers);

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.12_3 rvsfSOQL.ResultSets.RVObjects: [' + rvsfSOQL.ResultSets.RVObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.12_4 rvsfSOQL.ResultSets.SFObjects: [' + rvsfSOQL.ResultSets.SFObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.12_5 lookupSFObjectById: [' + lookupSFObjectById + ']');

        //
        // Enforce reverse linkage from SF Objects to RV Objects
        // This is an optional feature.  If the customer wants to link in the reverse direction, from SFDC objects to
        // Reseller View objects then we expect to find certain custom fields in the SFDC objects.  We will look for
        // those fields in the SFDC object and, if they are found, do the reverse link.
        //
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.14_1 rvsfSOQL.ResultSets.RVObjects: [' + rvsfSOQL.ResultSets.RVObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.14_2 lookupSFObjectById: [' + lookupSFObjectById + ']');
        for (sObject theRVObject : rvsfSOQL.ResultSets.RVObjects) {
            Id sfObjectId = (Id) theRVObject.get(rvsfSOQL.ChildReferenceFieldName);
            sObject theSFObject = lookupSFObjectById.get(sfObjectId);
            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.14_3 theSFObject: [' + theSFObject + ']');
            if (theSFObject != null) {
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.14_4 theSFObject: [' + theSFObject + '] theRVObject: [' + theRVObject + ']');
                // Called whenever the link-integrity enforcement needs to link the SF Object to the RV Object.
                onEventLinkSFObjectToRVObject (theRVObject, theSFObject);
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.14_5 theRVObject: [' + theRVObject + '] theSFObject: [' + theSFObject + ']');
            }
        }

        // Invokes method in Apex customization class (if it exists in the SFDC environment) to allow further
        // customization after SF objects have been added to the database.
        // Fires the RVSFLinkCustomization.onEventAfterCreateSFObject() event.
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.15_2 rvsfSOQL.ResultSets.RVObjects: [' + rvsfSOQL.ResultSets.RVObjects + ']');
        processPostSFObjectCreateCustomizations (rvsfSOQL.ResultSets.RVObjects, rvsfSOQL.ResultSets.SFObjects, rvsfSOQL.ChildReferenceFieldName);
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.15_3 rvsfSOQL.ResultSets.RVObjects: [' + rvsfSOQL.ResultSets.RVObjects + ']');

        // This performs an object-to-object field synchronization between source the objects and their related
        // destination objects.
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.17_1 rvsfSOQL.ResultSets.RVObjects: [' + rvsfSOQL.ResultSets.RVObjects + ']');

        //
        // Here is where we actually perforem all mapped field transfers.
        //
        transferMappedFields(objectFieldTransfers);

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.17_2 rvsfSOQL.ResultSets.RVObjects: [' + rvsfSOQL.ResultSets.RVObjects + ']');

        // Called whenever the link-integrity enforcement needs to establish lateral links or some special customization.
        onEventAfterLinkEnforcement(rvsfSOQL.ResultSets.RVObjects, rvsfSOQL.ResultSets.SFObjects);

        // Called after the Reseller View to SFDC object link-enforcement proceedure is finished
        RVSFLinkCustomization.onEventAfterObjectLinkEnforcement(rvsfSOQL.ResultSets.RVObjects, rvsfSOQL.ResultSets.SFObjects);

        RVDMLHandler.updateRecords(rvsfSOQL.ResultSets.RVObjects);
        RVDMLHandler.updateRecords(rvsfSOQL.ResultSets.SFObjects);

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.16_1 rvsfSOQL.ResultSets.RVObjects: [' + rvsfSOQL.ResultSets.RVObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.16_2 rvsfSOQL.ResultSets.SFObjects: [' + rvsfSOQL.ResultSets.SFObjects + ']');
    }

    // This method configure how the RV to SF and intra-object field transfers will happen.
    // For the newly created SF objects we want to perform an intra-object field transfer.
    private void processConfigureNewSFObjectFieldTransfers(
        RVSFSyncSoql rvsfSOQL,
        List<sObject> newSFObjects,
        List<ObjectFieldTransfer> objectFieldTransfers) {

        if (!(rvsfSOQL == null || newSFObjects == null || newSFObjects.isEmpty() || objectFieldTransfers == null)) {
            Map<Id, sObject> lookupNewSFObjectById = new Map<Id, sObject> (newSFObjects);
            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.EXP_1_1 objectFieldTransfers: [' + objectFieldTransfers + ']');
            for (sObject theRVObject : rvsfSOQL.ResultSets.RVObjects) {
                sObject theSFObject = lookupNewSFObjectById.get((Id)theRVObject.get(rvsfSOQL.ChildReferenceFieldName));
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.EXP_1_2 theSFObject: [' + theSFObject + ']');
                if (theSFObject != null) {
                    // The addition of this ObjectFieldTransfer instance determines whether to transfer field
                    // values only from the source RV object to the destination SF object or to include an
                    // intra object field transfer (i.e., from an Account Billing to Shipping address).
                    objectFieldTransfers.add(
                        new ObjectFieldTransfer(
                            rvsfSOQL.ResultSets.SFObjects,  // Adds the linked SF object to this list for later update
                            theRVObject,                    // The source object
                            theSFObject,                    // The destination object
                            true));                         // Include intra-object field transfer?
                }
            }
            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.enforceIntegrity.EXP_1_3 objectFieldTransfers: [' + objectFieldTransfers + ']');
        }
    }

    // This method should only be called after all new SF objects have been inserted into the database. Uses the "logical" associations
    // defined in the objectRVToSFAssociations parameter to establish a physical link between logically linked pairs of objects.
    private void processPostSFObjectInsertLinkage(RVSFSyncSoql rvsfSOQL, List<ObjectAssociation> objectRVToSFAssociations) {
        if (!(rvsfSOQL == null || objectRVToSFAssociations == null || objectRVToSFAssociations.isEmpty())) {
            // Build a mapping lookup table of RV objects by Id
            Map<Id, sObject> lookupRVObjectById = new Map<Id, sObject> (rvsfSOQL.ResultSets.RVObjects);

            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectInsertLinkage.01 lookupRVObjectById: [' + lookupRVObjectById.Values() + ']');

            for (ObjectAssociation logicalAssociation : objectRVToSFAssociations) {
                sObject theRVObject = lookupRVObjectById.get(logicalAssociation.ObjectA.Id); // RV object Id

                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectInsertLinkage.02 theRVObject: [' + theRVObject + ']');

                if (theRVObject != null) {
                    theRVObject.put(rvsfSOQL.ChildReferenceFieldName, logicalAssociation.ObjectB.get(RVDEfines.FIELD_ID));
                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectInsertLinkage.03 Lookup Value: [' + theRVObject.get(rvsfSOQL.ChildReferenceFieldName) + ']');
                }
            }
        }
    }

    //
    // Called to find and hook up the Reseller View 18-digit Id with the existing standard SFDC object it references.
    // If updating then add any related sObjects to the lookup table of related objects by Id for any object that are
    // related by the 18-digit Id value coming in from Reseller View.
    //
    // Return true if any RV objects had to be updated.
    //
    private Boolean processResellerViewExistingSFDCObjectId(
        RVSFSyncSoql rvsfSOQL, Map<Id, sObject> lookupSFObjectById, List<ObjectFieldTransfer> objectFieldTransfers) {
        Boolean isDirty = false;

        // At this point the lookupSFObjectById Map will have entries for any existing SF objects whose Id values are in
        // the "Existing SFDC Object Id" field.  If this mapping is empty then there is no point in proceeding because
        // there are no existing SF objects whose Id values match the "Existing SFDC Object Id" fields of the RV objects
        // in the rvsfSOQL.ResultSets.RVObjects result set.

        if (!(rvsfSOQL.ResultSets.RVObjects == null || rvsfSOQL.ResultSets.RVObjects.isEmpty() ||
            lookupSFObjectById == null || lookupSFObjectById.isEmpty())) {

            for (sObject rvObject : rvsfSOQL.ResultSets.RVObjects) {
                // The Existing SFDC Object Id field could be different from the default if specified in a static
                // custom setting. The onEventGetRVAdminExistingSFDCObjectsFieldAPIName() abstract method will fetch
                // this value, if an alternate field name is used; otherwise, will return the default field name
                // of Existing_SFDC_Object_Id__c.
                final String rvAdminExistingSFDCObjectsFieldAPIName = onEventGetRVAdminExistingSFDCObjectsFieldAPIName();
                final String the18DigitRVIdValue = (String) rvObject.get(rvAdminExistingSFDCObjectsFieldAPIName);

                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processResellerViewExistingSFDCObjectId.02_1 rvAdminExistingSFDCObjectsFieldAPIName: [' + rvAdminExistingSFDCObjectsFieldAPIName + ']');
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processResellerViewExistingSFDCObjectId.02_2 the18DigitRVIdValue: [' + the18DigitRVIdValue + ']');

                if (!String.isEmpty(the18DigitRVIdValue)) {
                    // The RV Object is being re-directed to point to a different existing SFDC Object if the18DigitRVIdValue
                    // is different from the RV Object's SFDC object lookup field value. In this case we need to set the
                    // RV Object's SFDC object lookup field to the alternate existing SFDC object, whose Id value is the
                    // value of the18DigitRVIdValue.
                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processResellerViewExistingSFDCObjectId.03_1 the18DigitRVIdValue: [' + the18DigitRVIdValue + ']');

                    // Shrink the Id values to compare to the SFDC short Id length (15 characters) in case we are
                    // passed a 15-character Id value somehow. We only need to first 15 characters anyway.
                    final Id compareRVObjectLookupId =
                        (Id) rvObject.get(rvsfSOQL.ChildReferenceFieldName) == null ? null :
                            ((String) rvObject.get(rvsfSOQL.ChildReferenceFieldName)).left(RVDefines.FIELD_IdLengthShort);

                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processResellerViewExistingSFDCObjectId.03_2 compareRVObjectLookupId: [' + compareRVObjectLookupId + ']');

                    final Id compareRVExistingSFDCObjectId =
                        (String) rvObject.get(rvAdminExistingSFDCObjectsFieldAPIName) == null ? null :
                            ((String) rvObject.get(rvAdminExistingSFDCObjectsFieldAPIName)).left(RVDefines.FIELD_IdLengthShort);

                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processResellerViewExistingSFDCObjectId.03_3 compareRVExistingSFDCObjectId: [' + compareRVExistingSFDCObjectId + ']');

                    if (compareRVObjectLookupId != compareRVExistingSFDCObjectId) {
                        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processResellerViewExistingSFDCObjectId.04_1 compareRVExistingSFDCObjectId: [' + the18DigitRVIdValue + ']');

                        sObject sfObject = lookupSFObjectById.get((Id) rvObject.get(rvAdminExistingSFDCObjectsFieldAPIName));
                        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processResellerViewExistingSFDCObjectId.04_2 sfObject: [' + sfObject + ']');

                        if (sfObject != null) {
                            // We have an existing SF object whose Id value matches the "Existing SFDC Object Id" field
                            // value of the RV object

                            // Assign the18DigitRVIdValue to the RV Object's SFDC object lookup field will now point
                            // the RV Object to the alternate exiting SFDC object.
                            rvObject.put(rvsfSOQL.ChildReferenceFieldName, the18DigitRVIdValue);

                            // The addition of this ObjectFieldTransfer instance determines whether to transfer field
                            // values only from the source RV object to the destination SF object or to include an
                            // intra object field transfer (i.e., from an Account Billing to Shipping address).
                            objectFieldTransfers.add(
                                new ObjectFieldTransfer(
                                    rvsfSOQL.ResultSets.SFObjects,  // Adds the linked SF object to this list for later update
                                    rvObject,                       // The source object
                                    sfObject,                       // The destination object
                                    true));                         // Include intra-object field transfer?

                            isDirty = true;

                            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processResellerViewExistingSFDCObjectId.04_3 objectFieldTransfers: [' + objectFieldTransfers + ']');
                        }
                    }
                }
            }
        }

        return isDirty;
    }

    /***
     * Clones the list of RV objects and returns a writable copy of the list.
     */
    private List<SObject> getWritableObjectList(List<SObject> rvObjects) {
        List<SObject> writableObjectList = new List<SObject>();

        if (!(rvObjects == null || rvObjects.isEmpty())) {
            writableObjectList = rvObjects.deepClone(true);
        }

        return writableObjectList;
    }

    /***
     * Invokes method in Apex customization class (if it exists in the SFDC environment) to allow further
     * customization after SF objects have been added to the database.
     */
    private void processPostSFObjectCreateCustomizations(List<sObject> rvObjects, List<sObject> newSFObjects, String childReferenceFieldName) {
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectCreateCustomizations.01 rvObjects: [' + rvObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectCreateCustomizations.02 newSFObjects: [' + newSFObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectCreateCustomizations.03 childReferenceFieldName: [' + childReferenceFieldName + ']');
        if (!(rvObjects == null || newSFObjects == null)) {
            Map<Id, sObject> lookupSFObjectMap = new Map<Id, sObject>(newSFObjects);
            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectCreateCustomizations.04 lookupSFObjectMap: [' + lookupSFObjectMap + ']');
            for (sObject rvObject : rvObjects) {
                sObject sfObject = lookupSFObjectMap.get((Id) rvObject.get(childReferenceFieldName));
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectCreateCustomizations.04 sfObject: [' + sfObject + ']');
                if (sfObject != null) {
                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectCreateCustomizations.05 sfObject: [' + sfObject + ']');
                    RVSFLinkCustomization.onEventAfterCreateSFObject(rvObject, sfObject);
                    System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.processPostSFObjectCreateCustomizations.06 rvObject: [' + rvObject + '] sfObject: [' + sfObject + ']');
                }
            }
        }
    }

    /***
     * Put the first and last fields and values if they exist.
     ***/
    private void putSObjectFirstAndNames(sObject theRVObject, sObject theSFObject) {
        if (!(theRVObject == null || theSFObject == null)) {
            // Called whenever the link-integrity enforcement needs to fill name fields.
            onEventFillSFObjectNameElements (theRVObject, theSFObject);
        }
    }

    /***
     * Create an instance of an sObject
     ***/
    private sObject getNewSObject(String sObjectTypeName) {
        Type newSObjectType = Type.forName(sObjectTypeName);
        return (sObject) newSObjectType.newInstance();
    }

    /***
     * Create an SF object and load with required fields.  Uses the Name field(s) from
     * the related RV object.
     ***/
    private sObject createNewSFObject(sObject theRVObject, String ChildSObjectTypeName) {
        final String sfObjectTypeName = ChildSObjectTypeName;
        final String theRVObjectFullName = getSObjectFullName(theRVObject);
        sObject newSFObject = getNewSObject(sfObjectTypeName);

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.createNewSFObject.BEG theRVObject: [' + theRVObject + '] ChildSObjectTypeName: [' + ChildSObjectTypeName + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.createNewSFObject.01_1 sfObjectTypeName: [' + sfObjectTypeName + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.createNewSFObject.01_2 theRVObjectFullName: [' + theRVObjectFullName + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.createNewSFObject.01_3 newSFObject: [' + newSFObject + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.createNewSFObject.01_4 newSFObject: [' + newSFObject + ']');

        // Make sure the Names are intact (first and last also, if present)
        putSObjectFirstAndNames(theRVObject, newSFObject);

        // Set the record type Id only if a record type Id is returned.
        if (RVSFLinkAndSyncCustomSettingUtil.getRecordTypeIdBySObjectType(sfObjectTypeName) != null) {
            newSFObject.put('RecordTypeId', RVSFLinkAndSyncCustomSettingUtil.getRecordTypeIdBySObjectType(sfObjectTypeName));
        }

        // Set the owner for the new record
        newSFObject.put('OwnerId', UserInfo.getUserId());

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.createNewSFObject.01_5 newSFObject: [' + newSFObject + ']');

        // Enforce any non-conditional required fields from the RVSFDCSyncRequiredFields__c custom setting
        RVSFSyncSoqlReqFields.enforceRequiredFieldValuesByObjectType(newSFObject);

        // Enforce any conditional required fields from the RVSFDCSyncConditionalRequiredFields__c custom settings
        RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues(theRVObject, newSFObject);

        // Allow further customization via Apex customization class
        RVSFLinkCustomization.onEventBeforeCreateSFObject(theRVObject, newSFObject);

        return newSFObject;
    }

    /***
     * This performs an object-to-object field synchronization between source the objects and their related destination
     * objects. Fields mapped between the source and destination objects will be copied from the source to the
     * destination objects.
     */
    private void transferMappedFields(List<ObjectFieldTransfer> objFieldTransfers) {
        if (!(objFieldTransfers == null || objFieldTransfers.isEmpty())) {
            for (ObjectFieldTransfer objFieldTransfer : objFieldTransfers) {
                // This transfers fields mapped between RV and SF objects
                transferMappedFields(objFieldTransfer.ObjectSrc, objFieldTransfer.ObjectDst);

                // This transfers fields mapped within the SF objects
                if (objFieldTransfer.IntraObjectTransfer) {
                    transferMappedFields(objFieldTransfer.ObjectDst, objFieldTransfer.ObjectDst);
                }

                // Enforce any non-conditional required fields from the RVSFDCSyncRequiredFields__c custom setting
                RVSFSyncSoqlReqFields.enforceRequiredFieldValuesByObjectType(objFieldTransfer.ObjectDst);

                // Enforce any conditional required fields from the RVSFDCSyncConditionalRequiredFields__c custom settings
                RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues(objFieldTransfer.ObjectSrc, objFieldTransfer.ObjectDst);
            }
        }
    }

    /***
     * This performs an object-to-object field synchronization between the source object and its related destination
     * object. Fields mapped between the source and destination object will be copied from the source to
     * the destination object.
     */
    private void transferMappedFields(sObject srcObject, sObject dstObject) {
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.transferMappedFields_2.01_1 srcObject: [' + srcObject + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.transferMappedFields_2.01_2 dstObject: [' + dstObject + ']');
        if (RVSFLinkAndSyncCustomSettingUtil.getCopyMappedFields()) {
            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.transferMappedFields_2.01_3 SOI Copy Mapped Object Fields custom setting is [true].');
            if (!(srcObject == null || dstObject == null)) {
                // Perform an object-to-object field copy from the Reseller View object to the new standard SFDC object.
                RVSFFieldMapping.transferMappedFields(srcObject, dstObject);
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.transferMappedFields_2.01_4 dstObject: [' + dstObject + ']');
            }
        }
    }

    /***
     * Fetch a result set of SF objects from the database whose names are an exact match with
     * the source RV object records.
     ***/
    private Map<String, sObject> fetchSFObjectsWithMatchingNamesFromDatabase(Map<String, sObject> lookupRVObjectByName, String sfParentObjectTypeName) {
        Map<String, sObject> sfMatchingNameLookup = new Map<String, sObject>();

        if (!(lookupRVObjectByName == null || lookupRVObjectByName.isEmpty())) {
            final String requiredFieldListStr = RVSoqlUtil.getSOQLFieldListStringBySObject (sfParentObjectTypeName);

            final String theNameMatchingQuery = String.format(MaskQueryMatchingNames, new String[] {
                requiredFieldListStr, sfParentObjectTypeName
            });

            Set<String> rvChildObjectNames = lookupRVObjectByName.keySet();
            List<sObject> resultSet = Database.query(theNameMatchingQuery);

            for (sObject sfObject : resultSet) {
                String fullName = getSObjectFullName(sfObject);
                sfMatchingNameLookup.put(fullName, (sObject) sfObject);
            }
        }

        return sfMatchingNameLookup;
    }

    /***
     * Build a table of RV object names for a SOQL query to retrieve any stray SF objects with
     * the same name that may have been previously unlinked.
     ***/
    private Map<String, sObject> buildRVObjectNameLookup(List<sObject> rvObjects) {
        Map<String, sObject> lookupTable = new Map<String, sObject>();

        if (!(rvObjects == null || rvObjects.isEmpty())) {
            for (sObject rvObject : rvObjects) {
                lookupTable.put(getSObjectFullName(rvObject), rvObject);
            }
        }

        return lookupTable;
    }

    /***
     * Get the full name of the sObject.
     ***/
    private String getSObjectFullName(sObject theSObject) {
        // Called whenever the link-integrity enforcement needs to know the name elements for an sObject.
        return onEventGetSObjectFullName(theSObject);
    }

    /***
     * Add any existing SF objects to this lookup mapping for any RV objects whose "Existing SFDC Object Id" field has
     * an Id value.
     */
    private void addSFObjectsByRVExistingSFDCObjectId(Map<Id, sObject> lookupSFObjectById, RVSFSyncSoql rvsfSOQL) {
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.01_1 rvsfSOQL: [' + rvsfSOQL + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.01_2 lookupSFObjectById: [' + lookupSFObjectById + ']');

        if (!(lookupSFObjectById == null && rvsfSOQL == null)) {
            final String sfParentObjectTypeName = rvsfSOQL.ChildSObjectTypeName;
            final String rvExistingSFDCObjectId = onEventGetRVAdminExistingSFDCObjectsFieldAPIName();
            final String requiredFieldListStr = RVSoqlUtil.getSOQLFieldListStringBySObject (sfParentObjectTypeName);
            final List<Id> sfExistingNonLinkedAccountIds = RVUtil.getIdListByFieldName(rvsfSOQL.ResultSets.RVObjects, rvExistingSFDCObjectId);

            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.02_1 rvExistingSFDCObjectId: [' + rvExistingSFDCObjectId + ']');
            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.02_2 requiredFieldListStr: [' + requiredFieldListStr + ']');
            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.02_3 sfExistingNonLinkedAccountIds: [' + sfExistingNonLinkedAccountIds + ']');

            final String theQuery = String.format(MaskQuerySFDCObjectsByExistingSFDCObjectId, new String[] {
                requiredFieldListStr, sfParentObjectTypeName, rvExistingSFDCObjectId
            });

            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.03_1 theQuery: [' + theQuery + ']');

            List<sObject> resultSet = Database.query(theQuery);

            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.03_2 resultSet: [' + resultSet + ']');

            for (sObject sfObject : resultSet) {
                lookupSFObjectById.put(sfObject.Id, sfObject);
                System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.03_3 sfObject: [' + sfObject + ']');
            }

            System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.03_4 lookupSFObjectById: [' + lookupSFObjectById + ']');
        }

        System.debug(LoggingLevel.DEBUG, 'RVSFLinkHandler.addSFObjectsByRVExistingSFDCObjectId.END lookupSFObjectById: [' + lookupSFObjectById + ']');
    }

    //
    // Inner Support Classes
    //

    /***
     * This inner class holds two sObjects: object A and object B, both of which represent a logical association between
     * two objects. This is necessary for collections of RV objects that need to be linked to collections of SF objects
     * where the SF objects have created but have not yet been inserted into the database and, therefore, have no Id
     * values with which to create a physical link. This class serves as a placeholder for the two logically associated
     * objects until they can be linked pysically.
     */
    private class ObjectAssociation {
        public sObject ObjectA { get; set; }
        public sObject ObjectB { get; set; }

        public ObjectAssociation(sObject ObjectA, sObject ObjectB) {
            this.ObjectA = ObjectA;
            this.ObjectB = ObjectB;
        }
    }

    /***
     * This inner class holds a source and a destination sObject that represent which objects need to transfer
     * field values. The IntraObjectTransfer property determines whether an "intra-object" field is required.
     */
    private Class ObjectFieldTransfer {
        public sObject ObjectSrc { get; set; }
        public sObject ObjectDst { get; set; }
        public Boolean IntraObjectTransfer { get; set; }

        // Constructor
        public ObjectFieldTransfer(List<sObject> sfObjUpdates, sObject objectSrc, sObject objectDst, Boolean intraObjectTransfer) {
            this.ObjectSrc = objectSrc;
            this.ObjectDst = objectDst;
            this.IntraObjectTransfer = intraObjectTransfer;

            // This adds the SFDC object to the list of sObjects that can be updated
            if (sfObjUpdates != null) {
                sfObjUpdates.add(ObjectDst);
            }
        }
    }
}
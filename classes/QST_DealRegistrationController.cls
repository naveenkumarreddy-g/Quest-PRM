/**
 * @description       : Deal Registration Controller - Partner Portal
 * @author            : Bhanuprakashreddy_ETG
 * @last modified on  : 05-10-2026
 */
public with sharing class QST_DealRegistrationController {

    // ─────────────────────────────────────────────────────────────────────
    // WRAPPER CLASSES
    // ─────────────────────────────────────────────────────────────────────
    public class OptionWrapper {
        @AuraEnabled public String label;
        @AuraEnabled public String value;

        public OptionWrapper(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    public class DependencyWrapper {
        @AuraEnabled public List<OptionWrapper>              solutionAreas;
        @AuraEnabled public Map<String, List<OptionWrapper>> productsBySolutionArea;

        public DependencyWrapper() {
            this.solutionAreas          = new List<OptionWrapper>();
            this.productsBySolutionArea = new Map<String, List<OptionWrapper>>();
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // ACTOR TYPE DETECTION
    // ─────────────────────────────────────────────────────────────────────
    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getCurrentUserActorInfo() {
        try {
            User currentUser = [
                SELECT Id, AccountId, Account.Name, Account.Type
                FROM   User
                WHERE  Id = :UserInfo.getUserId()
                LIMIT  1
            ];

            String actorType   = 'Partner';
            String accountName = '';
            String accountId   = '';

            if (currentUser.AccountId != null) {
                accountId   = currentUser.AccountId;
                accountName = currentUser.Account.Name;
                if (currentUser.Account.Type == 'Distributor') {
                    actorType = 'Distributor';
                }
            }

            String buttonLabel = (actorType == 'Distributor')
                ? 'Register on Behalf'
                : 'Register a Deal';

            return new Map<String, Object>{
                'actorType'   => actorType,
                'accountId'   => accountId,
                'accountName' => accountName,
                'userId'      => currentUser.Id,
                'buttonLabel' => buttonLabel
            };
        } catch (Exception e) {
            throw new AuraHandledException(
                'Unable to determine user actor type: ' + e.getMessage()
            );
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // COUNTRIES
    // ─────────────────────────────────────────────────────────────────────
    @AuraEnabled(cacheable=true)
    public static List<Country__c> getCountries() {
        return [SELECT Id, Name, Country_Code__c FROM Country__c ORDER BY Name ASC];
    }

    // ─────────────────────────────────────────────────────────────────────
    // STATES BY COUNTRY
    // ─────────────────────────────────────────────────────────────────────
    @AuraEnabled(cacheable=true)
    public static List<State__c> getStatesByCountry(String countryId) {
        if (!isValidSalesforceId(countryId)) {
            return new List<State__c>();
        }
        return [
            SELECT Id, Name
            FROM   State__c
            WHERE  Country__c = :countryId
            ORDER BY Name ASC
        ];
    }

    // ─────────────────────────────────────────────────────────────────────
    // SOLUTION AREAS — from Product_Hierarchy__c.Solution_Area__c picklist
    // ─────────────────────────────────────────────────────────────────────
    @AuraEnabled(cacheable=true)
    public static List<OptionWrapper> getAllSolutionAreas() {
        List<OptionWrapper> result = new List<OptionWrapper>();
        Schema.DescribeFieldResult fieldDescribe =
            Product_Hierarchy__c.Solution_Area__c.getDescribe();
        for (Schema.PicklistEntry entry : fieldDescribe.getPicklistValues()) {
            if (entry.isActive()) {
                result.add(new OptionWrapper(entry.getLabel(), entry.getValue()));
            }
        }
        return result;
    }

    // ─────────────────────────────────────────────────────────────────────
    // SOLUTION AREA + PRODUCT DEPENDENCY
    // Reads Solution_Area__c picklist and Level2__c dependent picklist
    // from Product_Hierarchy__c in one call. Decodes the validFor bitmask
    // so the LWC can do instant client-side filtering.
    // ─────────────────────────────────────────────────────────────────────
    @AuraEnabled(cacheable=true)
    public static DependencyWrapper getSolutionAreaProductDependency() {
        DependencyWrapper wrapper = new DependencyWrapper();

        // ── 1. Solution Area picklist entries ─────────────────────────────
        Schema.DescribeFieldResult saDescribe =
            Product_Hierarchy__c.Solution_Area__c.getDescribe();
        List<Schema.PicklistEntry> saEntries = saDescribe.getPicklistValues();

        // Build index → SA value map for bitmask resolution.
        // Index must track ALL entries (active + inactive) to match validFor.
        Map<Integer, String> indexToSAValue = new Map<Integer, String>();
        Integer saIndex = 0;
        for (Schema.PicklistEntry entry : saEntries) {
            if (entry.isActive()) {
                wrapper.solutionAreas.add(
                    new OptionWrapper(entry.getLabel(), entry.getValue())
                );
            }
            indexToSAValue.put(saIndex, entry.getValue());
            saIndex++;
        }

        // ── 2. Level2__c (Product) entries with validFor bitmask ─────────
        Schema.DescribeFieldResult prodDescribe =
            Product_Hierarchy__c.Level2__c.getDescribe();

        // Apex Schema.PicklistEntry does not expose validFor directly,
        // so we serialise to JSON and parse the raw structure.
        String       prodJson = JSON.serialize(prodDescribe.getPicklistValues());
        List<Object> prodRaw  = (List<Object>) JSON.deserializeUntyped(prodJson);

        for (Object prodObj : prodRaw) {
            Map<String, Object> prodEntry = (Map<String, Object>) prodObj;
            Boolean isActive = (Boolean) prodEntry.get('active');
            if (!isActive) continue;

            String prodLabel       = (String) prodEntry.get('label');
            String prodValue       = (String) prodEntry.get('value');
            String validForBase64  = (String) prodEntry.get('validFor');

            if (String.isBlank(validForBase64)) continue;

            List<Integer> activeIndices = decodeBitmask(validForBase64);

            for (Integer idx : activeIndices) {
                String saValue = indexToSAValue.get(idx);
                if (saValue == null) continue;

                if (!wrapper.productsBySolutionArea.containsKey(saValue)) {
                    wrapper.productsBySolutionArea.put(saValue, new List<OptionWrapper>());
                }
                wrapper.productsBySolutionArea.get(saValue).add(
                    new OptionWrapper(prodLabel, prodValue)
                );
            }
        }

        return wrapper;
    }

    // ─────────────────────────────────────────────────────────────────────
    // APPROVED RESELLERS (Distributor actor only)
    // ─────────────────────────────────────────────────────────────────────
    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getApprovedResellers(
        String countryId,
        String solutionArea
    ) {
        List<Map<String, String>> result = new List<Map<String, String>>();
        if (!isValidSalesforceId(countryId)) return result;
        try {
            List<Account> resellers = [
                SELECT Id, Name, Partner_Type__c
                FROM   Account
                WHERE  Partner_Type__c  = 'Reseller'
                AND    Country__c       = :countryId
                AND    Solution_Area__c INCLUDES (:solutionArea)
                AND    IsPartner        = true
                ORDER BY Name ASC
                LIMIT  200
            ];
            for (Account a : resellers) {
                result.add(new Map<String, String>{
                    'value' => a.Id,
                    'label' => a.Name
                });
            }
        } catch (Exception e) {
            System.debug('getApprovedResellers error: ' + e.getMessage());
        }
        return result;
    }

    // ─────────────────────────────────────────────────────────────────────
    // CREATE LEAD
    // ─────────────────────────────────────────────────────────────────────
    @AuraEnabled
    public static String createLead(String leadDataJson) {
        try {
            Map<String, Object> data =
                (Map<String, Object>) JSON.deserializeUntyped(leadDataJson);
            system.debug('Data entered from deal form' +data);
            Id prmRecordTypeId = getPRMRecordTypeId();

            Lead newLead = new Lead();
                    System.debug(
    'RecordTypeId => ' + newLead.RecordTypeId
);
System.debug(
    'Geo Served => [' + newLead.QST_PRM_Geo_Served__c + ']'
);
            newLead.RecordTypeId = prmRecordTypeId;
    
            newLead.QST_PRM_Geo_Served__c      = getString(data, 'geoServed');
            system.debug('the geoserved is:'+newLead.QST_PRM_Geo_Served__c);
            newLead.FirstName = getString(data, 'firstName');
            newLead.LastName  = getString(data, 'lastName');
            newLead.Email     = getString(data, 'email');
            newLead.Phone     = getString(data, 'phone');

            newLead.Company            = getString(data, 'company');
            newLead.Street__c          = getString(data, 'street');
            newLead.City__c            = getString(data, 'city');
            newLead.Zip_Postal_Code__c = getString(data, 'postalCode');
            newLead.Website            = getString(data, 'website');

            String countryId = getString(data, 'countryId');
            String stateId   = getString(data, 'stateId');
            if (isValidSalesforceId(countryId)) newLead.Country__c = countryId;
            if (isValidSalesforceId(stateId))   newLead.State__c   = stateId;

            newLead.Industry__c = getString(data, 'industry');

            Object solutionAreasObj = data.get('solutionAreas');
            if (solutionAreasObj != null) {
                List<Object> areas      = (List<Object>) solutionAreasObj;
                List<String> finalAreas = new List<String>();
                for (Object obj : areas) finalAreas.add(String.valueOf(obj));
                newLead.Solution_Area__c = String.join(finalAreas, ';');
            }

            Object productsObj = data.get('products');
            if (productsObj != null) {
                List<Object> products      = (List<Object>) productsObj;
                List<String> finalProducts = new List<String>();
                for (Object obj : products) finalProducts.add(String.valueOf(obj));
                newLead.Partner_Product__c = String.join(finalProducts, ';');
            }

            newLead.QST_PRM_Partner_Motions__c = getString(data, 'partnerMotion');
            // newLead.QST_PRM_Geo_Served__c      = getString(data, 'geoServed');
            newLead.QST_PRM_Deal_Type__c       = getString(data, 'dealType');

            String dealValueStr = getString(data, 'dealValue');
            if (String.isNotBlank(dealValueStr)) {
                try {
                    newLead.QST_PRM_Deal_value__c = Decimal.valueOf(dealValueStr);
                } catch (Exception ex) {
                    System.debug('Deal value parse error: ' + ex.getMessage());
                }
            }

            newLead.Opportunity_Close_Date__c = parseDate(data, 'closeDate');
            newLead.Project_Description__c    = getString(data, 'projectDescription');

            String mainCompetitor = getString(data, 'mainCompetitor');
            if (String.isNotBlank(mainCompetitor)) {
                newLead.Main_Com__c = mainCompetitor;
            }

            newLead.Public_Open_RFP_or_Invitation_to_Bid__c = getString(data, 'isOpenRFP');

            String transactionType = getString(data, 'transactionType');
            if (String.isNotBlank(transactionType)) {
                newLead.QST_PRM_Transaction_Type__c = transactionType;
            }

            Object isMarketplaceVal = data.get('isMarketplace');
            if (isMarketplaceVal != null) {
                newLead.QST_PRM_Is_Marketplace__c =
                    Boolean.valueOf(String.valueOf(isMarketplaceVal));
            }

            Object isAzureCoSellVal = data.get('isAzureCoSell');
            if (isAzureCoSellVal != null) {
                newLead.QST_PRM_Is_Azure_CoSell__c =
                    Boolean.valueOf(String.valueOf(isAzureCoSellVal));
            }

            newLead.Deal_Reg_Notes__c            = getString(data, 'additionalNotes');
            newLead.Partner_Role__c              = getString(data, 'partnerRole');
            newLead.Deal_Reg_Form_Distributor__c = getString(data, 'distributor');
            newLead.Deal_Reg_Form_Reseller__c    = getString(data, 'resellerName');

            String resellerOfRecordId = getString(data, 'resellerOfRecordId');
            if (isValidSalesforceId(resellerOfRecordId)) {
                // newLead.Reseller_of_Record__c = resellerOfRecordId;
            }

            newLead.Status            = 'New';
            newLead.LeadSource        = 'Deal Registration';
            newLead.QST_Is_PRMDeal__c = true;

            insert newLead;
            return newLead.Id;

        } catch (DmlException dmlEx) {
            throw new AuraHandledException(
                'Failed to create deal registration: ' + dmlEx.getDmlMessage(0)
            );
        } catch (Exception e) {
            throw new AuraHandledException('An error occurred: ' + e.getMessage());
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // PRIVATE HELPERS
    // ─────────────────────────────────────────────────────────────────────

    /**
     * Decodes a Salesforce base64 validFor bitmask into a list of
     * zero-based bit positions (controlling field indices).
     */
    private static List<Integer> decodeBitmask(String base64Str) {
        List<Integer> indices = new List<Integer>();
        try {
            Blob   decoded = EncodingUtil.base64Decode(base64Str);
            String hexStr  = EncodingUtil.convertToHex(decoded);

            Integer bitPosition = 0;
            for (Integer charIdx = 0; charIdx < hexStr.length(); charIdx += 2) {
                String  hexByte = hexStr.substring(charIdx, charIdx + 2).toUpperCase();
                Integer byteVal = 0;

                for (Integer ci = 0; ci < hexByte.length(); ci++) {
                    Integer charCode = hexByte.charAt(ci);
                    Integer nibble;
                    if      (charCode >= 48 && charCode <= 57)  nibble = charCode - 48;       // '0'–'9'
                    else if (charCode >= 65 && charCode <= 70)  nibble = charCode - 55;       // 'A'–'F'
                    else                                        nibble = 0;
                    byteVal = (byteVal << 4) | nibble;
                }

                for (Integer bit = 7; bit >= 0; bit--) {
                    if ((byteVal & (1 << bit)) != 0) {
                        indices.add(bitPosition);
                    }
                    bitPosition++;
                }
            }
        } catch (Exception e) {
            System.debug('decodeBitmask error: ' + e.getMessage());
        }
        return indices;
    }

    private static Boolean isValidSalesforceId(String val) {
        if (String.isBlank(val)) return false;
        return (val.length() == 15 || val.length() == 18) && val.isAlphanumeric();
    }

    private static Id getPRMRecordTypeId() {
        try {
            RecordType rt = [
                SELECT Id,DeveloperName  FROM RecordType
                WHERE  SObjectType   = 'Lead'
                AND    DeveloperName = 'Deal_Registration_Lead_Record_Type'
                LIMIT  1
            ];
            return rt.Id;
        } catch (Exception e) {
            try {
                RecordType rt = [
                    SELECT Id FROM RecordType
                    WHERE  SObjectType = 'Lead'
                    AND    IsActive    = true
                    LIMIT  1
                ];
                return rt.Id;
            } catch (Exception e2) {
                return null;
            }
        }
    }

    private static String getString(Map<String, Object> data, String key) {
        Object val = data.get(key);
        return val != null ? String.valueOf(val).trim() : '';
    }

    private static Date parseDate(Map<String, Object> data, String key) {
        Object val = data.get(key);
        if (val == null || String.valueOf(val).trim() == '') return null;
        try { return Date.valueOf(String.valueOf(val)); }
        catch (Exception e) { return null; }
    }
}
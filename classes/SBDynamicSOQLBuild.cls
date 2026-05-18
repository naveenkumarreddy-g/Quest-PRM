public without sharing class SBDynamicSOQLBuild {
    public class FieldMeta {
        @AuraEnabled public String sObjectApiName;
        @AuraEnabled public List<String> queryFields;
        @AuraEnabled public List<String> createableFields;
        @AuraEnabled public List<String> updateableFields;

        public Set<String> queryFieldSet = new Set<String>();
        public Set<String> createableFieldSet = new Set<String>();
        public Set<String> updateableFieldSet = new Set<String>();
    }

    /**
     * Describe fields for any sObject.
     *
     * @param sObjectApiName e.g. 'SBQQ__QuoteLine__c'
     * @param includeFieldNames if non-null/non-empty, only include these fields (still filtered by FLS/field type)
     * @param excludeFieldNames if non-null/non-empty, exclude these fields
     */
    public static FieldMeta describeFields(
        String sObjectApiName,
        Set<String> includeFieldNames,
        Set<String> excludeFieldNames
    ) {
        if (String.isBlank(sObjectApiName)) {
            throw new AuraHandledException('sObjectApiName is required.');
        }

        Schema.SObjectType sType = Schema.getGlobalDescribe().get(sObjectApiName);
        if (sType == null) {
            throw new AuraHandledException('Unknown sObject: ' + sObjectApiName);
        }

        FieldMeta fm = new FieldMeta();
        fm.sObjectApiName = sObjectApiName;

        Map<String, Schema.SObjectField> fieldsMap = sType.getDescribe().fields.getMap();

        for (String api : fieldsMap.keySet()) {
            if (includeFieldNames != null && !includeFieldNames.isEmpty() && !includeFieldNames.contains(api)) {
                continue;
            }
            if (excludeFieldNames != null && excludeFieldNames.contains(api)) {
                continue;
            }

            Schema.DescribeFieldResult d = fieldsMap.get(api).getDescribe();

            // Skip compound-ish types that are often not selectable directly in dynamic SOQL
            Schema.DisplayType t = d.getType();
            if (t == Schema.DisplayType.Address || t == Schema.DisplayType.Location) {
                continue;
            }

            if (d.isAccessible())  fm.queryFieldSet.add(api);
            if (d.isCreateable())  fm.createableFieldSet.add(api);
            if (d.isUpdateable())  fm.updateableFieldSet.add(api);
        }

        fm.queryFields = new List<String>(fm.queryFieldSet);
        fm.createableFields = new List<String>(fm.createableFieldSet);
        fm.updateableFields = new List<String>(fm.updateableFieldSet);

        fm.queryFields.sort();
        fm.createableFields.sort();
        fm.updateableFields.sort();

        return fm;
    }

    /**
     * Build a SELECT query string for any sObject.
     *
     * @param sObjectApiName e.g. 'SBQQ__QuoteLine__c'
     * @param whereClause optional. Example: 'SBQQ__Quote__c = :quoteId'
     * @param orderByClause optional. Example: 'CreatedDate ASC'
     * @param limitSize optional.
     * @param requiredFields fields you always want in SELECT regardless of FLS set (will still be included if accessible is false? see note below)
     *
     * Note: We ONLY include fields that are accessible in describeFields().
     * If you add requiredFields that are not accessible, they will be ignored to avoid runtime SOQL errors.
     */
    public static String buildSelectSoql(
        String sObjectApiName,
        Set<String> requiredFields,
        String whereClause,
        String orderByClause,
        Integer limitSize
    ) {
        FieldMeta fm = describeFields(sObjectApiName, null, null);

        Set<String> selectFields = new Set<String>();
        selectFields.addAll(fm.queryFieldSet);

        if (requiredFields != null) {
            for (String f : requiredFields) {
            	selectFields.add(f.toLowerCase());
            }
        }

        if (selectFields.isEmpty()) {
            throw new AuraHandledException('No accessible fields to query for ' + sObjectApiName);
        }
		selectFields.remove('Id');
        selectFields.remove('id');
        List<String> ordered = new List<String>(selectFields);
        ordered.sort();

        String soql = 'SELECT ' + String.join(ordered, ',') +
                      ' FROM ' + sObjectApiName;

        if (!String.isBlank(whereClause)) {
            soql += ' WHERE ' + whereClause;
        }
        if (!String.isBlank(orderByClause)) {
            soql += ' ORDER BY ' + orderByClause;
        }
        if (limitSize != null && limitSize > 0) {
            soql += ' LIMIT ' + limitSize;
        }
        return soql;
    }

    /**
     * Convenience: returns both field meta + SOQL.
     */
    public class BuildResult {
        @AuraEnabled public String soql;
        @AuraEnabled public FieldMeta meta;
    }

    public static BuildResult build(
        String sObjectApiName,
        Set<String> requiredFields,
        String whereClause,
        String orderByClause,
        Integer limitSize,
        Set<String> excludeFieldNames
    ) {
        BuildResult br = new BuildResult();
        br.meta = describeFields(sObjectApiName, null, excludeFieldNames);
        br.soql = buildSelectSoql(sObjectApiName, requiredFields, whereClause, orderByClause, limitSize);
        return br;
    }
}
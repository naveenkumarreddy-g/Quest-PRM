/**
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 * Class Name      : SBMultiYearQuoteDocumentLinesController
 * Author          : ETG
 * Created Date    : Feb 24, 2026
 * Last Modified By: ETG
 * Last Modified On: Feb 24, 2026
 * Description     : This class implements for multiyear line table in quote document
 *  
 * Change History  :
 *  Date          │   Author     │   Change
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 *  Feb 24, 2026  │ ETG   │ Initial version
 * ――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――――
 */

global with sharing class SBMultiYearQuoteDocumentLinesController {
    global Id quoteId { get; set; }
    global List<SectionWrapper> sections { get; set; }
	global Map<String, Integer> widthsByCol { get; set; }
	global Map<String, String> alignmentbyCol { get; set; }
    global List<Map<String, String>> pricingSummary { get; set; }

    global SBMultiYearQuoteDocumentLinesController() {
        quoteId = (Id) ApexPages.currentPage().getParameters().get('qid');
		widthsByCol = getWidthByCol();
        alignmentbyCol = getAlignmentbyCol();
        sections = buildSections(quoteId);
        pricingSummary = getFinalPricingSummary(sections);
    }

    global class SectionWrapper {
        @AuraEnabled global String title { get; set; }
        @AuraEnabled global String totalAmount { get; set; }
        @AuraEnabled global List<String> tableColumns { get; set; }
        @AuraEnabled global List<String> tableColumnsDisplay { get; set; }
        @AuraEnabled global List<DataRow> rows { get; set; }

        global SectionWrapper() {
            tableColumnsDisplay = new List<String>();
            tableColumns = new List<String>();
            rows = new List<DataRow>();
        }
    }

    global class DataRow {
        @AuraEnabled global Map<String, ColumnData> columnData { get; set; }
        @AuraEnabled global List<String> descriptions { get; set; }
        @AuraEnabled global Boolean isRendered { get; set; }

        global DataRow() {
            columnData = new Map<String, ColumnData>();
            descriptions = new List<String>();
            isRendered = false;
        }
    }

    global class ColumnData {
        @AuraEnabled global String value { get; set; }
        @AuraEnabled global String columnType { get; set; }
        @AuraEnabled global String alignment { get; set; }
        @AuraEnabled global Integer widthPct { get; set; }
        @AuraEnabled global Decimal currencyValue { get; set; }
    }

	public static Map<String, Integer> getWidthByCol(){
		return new Map<String, Integer>{
			'Part Number' => 18,
			'Type' => 12,
			'Required By' => 12,
			'Quantity' => 10,
			'Unit Price' => 13,
			'Net Price' => 10,
			'Extended Net Price' => 13,
			'Maintenance Duration (Months)' => 12
		};
	}

    public static Map<String, String> getAlignmentbyCol(){
        return new Map<String, String>{
			'Part Number' => 'left',
			'Type' => 'left',
			'Required By' => 'left',
			'Quantity' => 'center',
			'Unit Price' => 'center',
			'Discount (%)' => 'center',
			'Net Price' => 'center',
			'Extended Net Price' => 'center',
			'Maintenance Duration (Months)' => 'center'
		};
    }

	public static String getSectionNameFromLabel(String label){
		return String.isNotBlank(label) ? label : 'One-Time';
	}

    public static List<SectionWrapper> buildSections(Id qId) {
        List<SBQQ__QuoteLine__c> allQuoteLines = [
            SELECT Id, SBQQ__Number__c,QuoteDoc_Line_Number__c,SBQQ__ProductCode__c,QuoteDoc_LineType__c,Parent_Part_Number__c,Term_Prod_Description__c,
                SaaS_Sub_Prod_Description__c,QuoteDoc_Quantity__c,QuoteDoc_ListPrice__c,QuoteDoc_Discount__c,QuoteDoc_NetPrice__c,
                QuoteDoc_NetTotal__c,QuoteDoc_MaintDuration__c,SBQQ__SegmentIndex__c,SBQQ__SegmentLabel__c,SBQQ__SegmentKey__c, PackComp_Net_Total__c,
                SBQQ__RequiredBy__c,SBQQ__ChargeType__c,SBQQ__Bundle__c,PackComp_List_Total__c,SBQQ__OriginalPrice__c,Renewal_Show_Comp_lines__c,
                Non_Maintenance_Swapped_To_Line__c,Non_CompMaintSwappedTo__c,Net_Total_Override__c,SBQQ__Renewal__c,SBQQ__Existing__c,
                SBQQ__PriorQuantity__c,SBQQ__NetPrice__c,SBQQ__EffectiveQuantity__c,SBQQ__NetTotal__c,SBQQ__Quote__r.is_Renewal_Show_Comp__c,
                SBQQ__Quote__r.Hide_Components_from_PDF__c, SBQQ__Quote__r.Show_Components_in_PDF__c, SBQQ__ListTotal__c, SBQQ__StartDate__c, SBQQ__EndDate__c, 
                SBQQ__Quote__r.Show_Component_Pricing__c, SBQQ__Quote__r.CurrencyIsoCode, Billing_Frequency__c, Quote_Line_Type__c, Round_Off_Term_Duration__c, 
            	SBQQ__Quote__r.Round_Off_Term_Duration__c 
            FROM SBQQ__QuoteLine__c
            WHERE SBQQ__Quote__c = :qId 
            ORDER BY SBQQ__Number__c, SBQQ__SegmentIndex__c
        ];
		return buildSectionsFromQuoteLines(allQuoteLines);
    }
    
    public static List<SectionWrapper> buildSectionsFromQuoteLines(List<SBQQ__QuoteLine__c> allQuoteLines){
        
        String currencyIsoCode = !allQuoteLines.isEmpty() ? allQuoteLines.get(0).SBQQ__Quote__r.CurrencyIsoCode : '';

        Set<String> qlIdsToHide = new Set<String>();
        for(SBQQ__QuoteLine__c ql: allQuoteLines){
            if(ql.SBQQ__Quote__r.is_Renewal_Show_Comp__c == true && ql.Renewal_Show_Comp_lines__c == true){
                //Template Section: "Line Columns - Renewal Lines"
                //We need to show on quote doc
            }else if(ql.SBQQ__Quote__r.Hide_Components_from_PDF__c == true && ql.Non_CompMaintSwappedTo__c == true){
                //Template Section: "Line Columns - Pack Headers"
                //We need to show on quote doc
            }else if(ql.SBQQ__Quote__r.Show_Components_in_PDF__c == true && ql.Non_Maintenance_Swapped_To_Line__c == true){
                //Template Section: "Line Columns"
                //We need to show on quote doc
            }else{
                qlIdsToHide.add(ql.Id);
            }
        }

        List<SectionWrapper> result = new List<SectionWrapper>();

        //Ordered columns
        List<String> cols = new List<String>{
            'Part Number', 'Type', 'Required By', 'Quantity', 'Unit Price', //'Discount (%)',
            'Net Price', 'Extended Net Price', 'Maintenance Duration (Months)'
        };

        //Build hierarchy maps
        Map<Id, SBQQ__QuoteLine__c> byId = new Map<Id, SBQQ__QuoteLine__c>();
        for (SBQQ__QuoteLine__c ql : allQuoteLines) byId.put(ql.Id, ql);

        Map<Id, List<SBQQ__QuoteLine__c>> childrenByParentId = new Map<Id, List<SBQQ__QuoteLine__c>>();
        List<SBQQ__QuoteLine__c> topLevel = new List<SBQQ__QuoteLine__c>();

        for (SBQQ__QuoteLine__c ql : allQuoteLines) {
            if (ql.SBQQ__RequiredBy__c == null) {
                topLevel.add(ql);
            } else {
                if (!childrenByParentId.containsKey(ql.SBQQ__RequiredBy__c)) {
                    childrenByParentId.put(ql.SBQQ__RequiredBy__c, new List<SBQQ__QuoteLine__c>());
                }
                childrenByParentId.get(ql.SBQQ__RequiredBy__c).add(ql);
            }
        }

        Set<String> sectionLabels = new Set<String>();
        for (SBQQ__QuoteLine__c ql : allQuoteLines) {
            sectionLabels.add(getSegmentLabel(ql)); // blank string if null
        }
        List<String> sortedLabels = new List<String>(sectionLabels);
        sortedLabels.sort();

        Map<Id, Set<String>> descendantLabelsById = new Map<Id, Set<String>>();
        for (SBQQ__QuoteLine__c root : topLevel) {
            computeDescendantLabels(root.Id, childrenByParentId, byId, descendantLabelsById);
        }

        for (String sectionLabel : sortedLabels) {

            SectionWrapper s1 = new SectionWrapper();
            s1.title = getSectionNameFromLabel(sectionLabel);
            s1.tableColumns.addAll(cols);
            s1.tableColumnsDisplay.addAll(cols);

            Decimal sectionTotal = 0;

            for (SBQQ__QuoteLine__c root : topLevel) {
                RenderNodeSectionResponse resp = renderNodeForSection(
                    root,
                    sectionLabel,
                    s1,
                    cols,
                    childrenByParentId,
                    descendantLabelsById,
                    qlIdsToHide
                );
            }
            
            List<DataRow> finalRows = new List<DataRow>();
            if(s1.rows != null && !s1.rows.isEmpty()){
                for(DataRow row: s1.rows){
                    if(row.isRendered){
                        finalRows.add(row);
                    }
                }
            }
			s1.rows = finalRows;
            if(s1.rows != null && !s1.rows.isEmpty()){
                for(DataRow row: s1.rows){
                    if(row.columnData != null && row.columnData.containsKey('Extended Net Price')){
                        sectionTotal += row.columnData.get('Extended Net Price').currencyValue;
                    }
                }
                s1.totalAmount = getSymbol(currencyIsoCode) + ' ' + formatCurrency(sectionTotal);
                result.add(s1);
            }
        }

        return result;
    }

    public static List<Map<String, String>> getFinalPricingSummary(List<SectionWrapper> sections){
        List<Map<String, String>> resp = new List<Map<String, String>>();
        for(SectionWrapper sec: sections){
            resp.add(new Map<String, String>{
                'title' => sec.title,
                'amount' => sec.totalAmount
            });
        }
        return resp;
    }

    public static String getSegmentLabel(SBQQ__QuoteLine__c ql) {
        String segmentLabel = String.isNotBlank(ql.SBQQ__SegmentLabel__c) ? ql.SBQQ__SegmentLabel__c : 'Year  1';
        /*if((String.isNotBlank(ql.Quote_Line_Type__c) && ql.Quote_Line_Type__c == 'Forward Maintenance')){
            segmentLabel = 'Year  1';
        }*/
        if(String.isNotBlank(ql.Quote_Line_Type__c) && (new List<String>{'Professional Services', 'Back Maintenance'}).contains(ql.Quote_Line_Type__c)){
            segmentLabel = '';
        }
        return segmentLabel;
    }

    public static Boolean isSegmented(SBQQ__QuoteLine__c ql) {
        return (ql.SBQQ__SegmentIndex__c != null);
    }

    public static Boolean hasOwnPricing(SBQQ__QuoteLine__c ql) {
        // If any of these are non-zero, treat as priced.
        if (ql.SBQQ__OriginalPrice__c != null && ql.SBQQ__OriginalPrice__c != 0 && (ql.PackComp_List_Total__c == null || ql.PackComp_List_Total__c == 0)) return true;
        return false;
    }

    /**
    * Dummy bundle wrapper definition:
    * Bundle header (SBQQ__Bundle__c = true)
    * Not segmented itself
    * Has no "own pricing"
    *
    * SBQQ__Bundle__c indicates the line represents a bundle/package that includes other line items. :contentReference[oaicite:1]{index=1}
    */
    public static Boolean isDummyBundleWrapper(SBQQ__QuoteLine__c ql) {
        return (ql.SBQQ__Bundle__c == true) && !isSegmented(ql) && !hasOwnPricing(ql);
    }

    public static Set<String> computeDescendantLabels(
        Id nodeId,
        Map<Id, List<SBQQ__QuoteLine__c>> childrenByParentId,
        Map<Id, SBQQ__QuoteLine__c> byId,
        Map<Id, Set<String>> descendantLabelsById
    ) {
        if (descendantLabelsById.containsKey(nodeId)) return descendantLabelsById.get(nodeId);

        Set<String> labels = new Set<String>();

        List<SBQQ__QuoteLine__c> kids = childrenByParentId.get(nodeId);
        if (kids != null) {
            for (SBQQ__QuoteLine__c child : kids) {
                labels.add(getSegmentLabel(child));
                Set<String> childLabels = computeDescendantLabels(child.Id, childrenByParentId, byId, descendantLabelsById);
                labels.addAll(childLabels);
            }
        }

        descendantLabelsById.put(nodeId, labels);
        return labels;
    }

    public static Boolean shouldReplicateWrapperIntoSection(
        SBQQ__QuoteLine__c ql,
        String sectionLabel,
        Map<Id, Set<String>> descendantLabelsById
    ) {
        if (String.isBlank(sectionLabel)) return false;
        if (!isDummyBundleWrapper(ql)) return false;

        Set<String> descLabels = descendantLabelsById.get(ql.Id);
        if (descLabels == null) return false;

        return descLabels.contains(sectionLabel);
    }

    /**
    * Main recursive renderer.
    * Returns the total (sum of QuoteDoc_NetTotal__c) contributed by rows actually rendered in this section.
    *
    * Behavior:
    * - If line belongs to this section -> render it.
    * - Else if it's a dummy bundle wrapper and has descendants in this section -> render (clone) it into this section.
    * - In One-Time section, hide dummy wrappers that only exist to group segmented descendants.
    * - Always traverse children, so segmented descendants can render even if parent doesn't.
    */

    public class RenderNodeSectionResponse{
        public Decimal sectionTotal{set; get;}
        public Boolean isRendered{set; get;}
        public RenderNodeSectionResponse(){
            this.sectionTotal = 0;
            this.isRendered = true;
        }
    }

    public static RenderNodeSectionResponse renderNodeForSection(
        SBQQ__QuoteLine__c ql,
        String sectionLabel,
        SectionWrapper section,
        List<String> cols,
        Map<Id, List<SBQQ__QuoteLine__c>> childrenByParentId,
        Map<Id, Set<String>> descendantLabelsById,
        Set<String> qlIdsToHide
    ) {
        RenderNodeSectionResponse response = new RenderNodeSectionResponse();
        Decimal total = 0;
        String currencyCode = getSymbol(ql.SBQQ__Quote__r.CurrencyIsoCode);

        String localLabel = getSegmentLabel(ql);
        Boolean inThisSection = (localLabel == sectionLabel);

        Boolean replicateWrapper = shouldReplicateWrapperIntoSection(ql, sectionLabel, descendantLabelsById);

        // Hide dummy wrappers from One-Time section (unless they have pricing, which would make them non-dummy anyway)
        Boolean hideDummyInOneTime = String.isBlank(sectionLabel) && isDummyBundleWrapper(ql)
            && descendantLabelsById.containsKey(ql.Id) && !descendantLabelsById.get(ql.Id).contains(localLabel);

        Boolean renderThisRow = (inThisSection || replicateWrapper) && !hideDummyInOneTime;

        DataRow row = new DataRow();
        String quoteDocMaintTerm = ql.QuoteDoc_MaintDuration__c != null ? String.valueOf(ql.QuoteDoc_MaintDuration__c == ql.QuoteDoc_MaintDuration__c.setScale(0) ? Math.round(ql.QuoteDoc_MaintDuration__c) : ql.QuoteDoc_MaintDuration__c) : '';
        //We hide the not to be rendered rows later
        //if (renderThisRow) {
            List<String> descriptions = new List<String>();
            if (String.isNotBlank(ql.Term_Prod_Description__c)) {
                descriptions.addAll(normalizeForXmlFo(ql.Term_Prod_Description__c));
            }
            if (String.isNotBlank(ql.SaaS_Sub_Prod_Description__c)) {
                descriptions.addAll(normalizeForXmlFo(ql.SaaS_Sub_Prod_Description__c));
            }
        	/*if((String.isNotBlank(ql.Quote_Line_Type__c) && ql.Quote_Line_Type__c == 'Forward Maintenance') && 
              ql.SBQQ__StartDate__c != null && ql.SBQQ__EndDate__c != null){
                descriptions.add('Start Date: '+DateTime.newInstance(ql.SBQQ__StartDate__c, Time.newInstance(0,0,0,0)).format('dd MMM yyyy')+' End Date: '+DateTime.newInstance(ql.SBQQ__EndDate__c, Time.newInstance(0,0,0,0)).format('dd MMM yyyy'));
            }*/
            if(!qlIdsToHide.contains(ql.Id)){
                row = makeRow(
                    row,
                    new Map<String, Object>{
                        'Part Number' => ql.SBQQ__ProductCode__c,
                        'Type' => ql.QuoteDoc_LineType__c,
                        'Required By' => ql.Parent_Part_Number__c,
                        'Quantity' => ql.QuoteDoc_Quantity__c,
                        'Unit Price' => ql.QuoteDoc_ListPrice__c,
                        //'Discount (%)' => (ql.QuoteDoc_Discount__c != null ? ql.QuoteDoc_Discount__c + ' %' : ''),
                        'Net Price' => ql.QuoteDoc_NetPrice__c,
                        'Extended Net Price' => ql.QuoteDoc_NetTotal__c,
                        'Maintenance Duration (Months)' => quoteDocMaintTerm
                    },
                    descriptions,
                    cols,
                    currencyCode
                );
                section.rows.add(row);
            }
        //}
        Boolean showPackPricing = false;
        Boolean isPackSKUHeader = false;
        List<SBQQ__QuoteLine__c> kids = childrenByParentId.get(ql.Id);
        Map<String, Map<String, Date>> segmentKeyToDateValues = new Map<String, Map<String, Date>>();
        if (kids != null) {
            isPackSKUHeader = ql.PackComp_Net_Total__c != null && ql.QuoteDoc_NetTotal__c != null && ql.PackComp_Net_Total__c.setScale(2) == ql.QuoteDoc_NetTotal__c.setScale(2);
            //Means this is a pack header SKU, so this one's total will be this segment's child total
            Decimal currentNodeTotal = isPackSKUHeader || !renderThisRow ? 0 : (ql.QuoteDoc_NetTotal__c != null ? ql.QuoteDoc_NetTotal__c : 0);
            Decimal childListTotal = 0;
            for (SBQQ__QuoteLine__c child : kids) {
                RenderNodeSectionResponse childResp = renderNodeForSection(child, sectionLabel, section, cols, childrenByParentId, descendantLabelsById, qlIdsToHide);
                if(childResp.isRendered){
                    if(!renderThisRow && isPackSKUHeader){
                        renderThisRow = true;
                    }
                    //We need to update the Maintenance Duration based on child terms
                    if((isPackSKUHeader || replicateWrapper) && childrenByParentId.get(child.Id) == null){
                        Date minChildStartDate = segmentKeyToDateValues.containsKey(child.SBQQ__SegmentKey__c) ? segmentKeyToDateValues.get(child.SBQQ__SegmentKey__c).get('StartDate') : null;
        				Date maxChildEndDate = segmentKeyToDateValues.containsKey(child.SBQQ__SegmentKey__c) ? segmentKeyToDateValues.get(child.SBQQ__SegmentKey__c).get('EndDate') : null;
                        if(!segmentKeyToDateValues.containsKey(child.SBQQ__SegmentKey__c)){
                            segmentKeyToDateValues.put(child.SBQQ__SegmentKey__c, new Map<String, Date>());
                        }
                        minChildStartDate = minChildStartDate == null || (child.SBQQ__StartDate__c != null && minChildStartDate > child.SBQQ__StartDate__c) ? child.SBQQ__StartDate__c : minChildStartDate;
                        maxChildEndDate = maxChildEndDate == null || (child.SBQQ__EndDate__c != null && maxChildEndDate < child.SBQQ__EndDate__c) ? child.SBQQ__EndDate__c : maxChildEndDate;
                        segmentKeyToDateValues.get(child.SBQQ__SegmentKey__c).put('StartDate', minChildStartDate);
                        segmentKeyToDateValues.get(child.SBQQ__SegmentKey__c).put('EndDate', maxChildEndDate);
                    }
                    if(isPackSKUHeader){
                        //If pack SKU header, then only take children with no sub children into total count, because children with children will again get counted later
                        if(childrenByParentId.get(child.Id) == null){
                            if(child.QuoteDoc_NetTotal__c == null){
                                currentNodeTotal += packSumLineTotal(child);
                                showPackPricing = true;
                            }
                            childListTotal += (child.SBQQ__ListTotal__c != null ? child.SBQQ__ListTotal__c : 0);
                        }
                    }else{
                        currentNodeTotal += childResp.sectiontotal;
                    }
                }
            }
            //update main pack row with new total values
            if(isPackSKUHeader && renderThisRow){
                makeRow(
                    row,
                    new Map<String, Object>{
                        'Part Number' => ql.SBQQ__ProductCode__c,
                        'Type' => ql.QuoteDoc_LineType__c,
                        'Required By' => ql.Parent_Part_Number__c,
                        'Quantity' => ql.QuoteDoc_Quantity__c,
                        'Unit Price' => showPackPricing ? childListTotal/(ql.QuoteDoc_Quantity__c != null && ql.QuoteDoc_Quantity__c > 0 ? ql.QuoteDoc_Quantity__c : 1) : null,
                        //'Discount (%)' => (ql.QuoteDoc_Discount__c != null ? ql.QuoteDoc_Discount__c + ' %' : ''),
                        'Net Price' => showPackPricing ? currentNodeTotal/(ql.QuoteDoc_Quantity__c != null && ql.QuoteDoc_Quantity__c > 0 ? ql.QuoteDoc_Quantity__c : 1) : null,
                        'Extended Net Price' => showPackPricing ? currentNodeTotal : null,
                        'Maintenance Duration (Months)' => quoteDocMaintTerm
                    },
                    null,
                    cols,
                    currencyCode
                );                
            }
            total += currentNodeTotal;
        }else if(renderThisRow){
            total += (ql.QuoteDoc_NetTotal__c != null ? ql.QuoteDoc_NetTotal__c : 0);
        }
        if(!segmentKeyToDateValues.keySet().isEmpty()){
            Decimal maxTerm = 0;
            for(Map<String, Date> dates: segmentKeyToDateValues.values()){
                Date minChildStartDate = dates.get('StartDate');
                Date maxChildEndDate = dates.get('EndDate');
                if(minChildStartDate != null && maxChildEndDate != null){
                    Decimal finalMaintTerm = (Decimal.valueOf(minChildStartDate.daysBetween(maxChildEndDate)) / 365)*12;
                    finalMaintTerm = (ql.Round_Off_Term_Duration__c || ql.SBQQ__Quote__r.Round_Off_Term_Duration__c || finalMaintTerm == finalMaintTerm.setScale(0)) ? Decimal.valueOf(Math.round(finalMaintTerm)) : finalMaintTerm.setScale(2);
                    if(finalMaintTerm > maxTerm){
                        maxTerm = finalMaintTerm;
                    }
                }
            }
            if(maxTerm > 0 && row.columnData != null && row.columnData.containsKey('Maintenance Duration (Months)')){
                row.columnData.get('Maintenance Duration (Months)').value = String.valueOf(maxTerm);
            }
        }
        row.isRendered = !showPackPricing && isPackSKUHeader ? false : renderThisRow;
        response.isRendered = renderThisRow;
        response.sectionTotal = total;
        return response;
    }

    public static Boolean hasAnyNonBlankLabel(Set<String> labels) {
        if (labels == null) return false;
        for (String s : labels) {
            if (String.isNotBlank(s)) return true;
        }
        return false;
    }

    public static DataRow makeRow(DataRow existingRow, Map<String, Object> cellValues, List<String> descriptions, List<String> cols,
    String currencyCode) {
        DataRow r = existingRow != null ? existingRow : new DataRow();
        r.columnData = new Map<String, ColumnData>();
        if (descriptions != null) r.descriptions.addAll(descriptions);
		Map<String, Integer> widthByCol = getWidthByCol();
        Map<String, String> alignmentbyCol = getAlignmentbyCol();
        for (String key : cellValues.keySet()) {
            Object v = cellValues.get(key);
            ColumnData cd = new ColumnData();
            cd.widthPct = widthByCol.containsKey(key) ? widthByCol.get(key) : 20;
            cd.currencyValue = 0;
            if (v instanceof Decimal || v instanceof Integer || v instanceof Long || v instanceof Double) {
                if (key == 'Unit Price' || key == 'Net Price' || key == 'Extended Net Price') {
                    cd.columnType = 'currency';
                    cd.currencyValue = (Decimal) (v instanceof Decimal ? v : Decimal.valueOf(String.valueOf(v)));
                    cd.value = currencyCode + ' ' + formatCurrency(cd.currencyValue);
                } else {
                    cd.columnType = 'number';
                    cd.value = String.valueOf(v);
                }
            } else if (v instanceof Date) {
                cd.columnType = 'date';
                cd.value = ((Date) v).format();
            } else {
                cd.columnType = 'text';
                cd.value = String.valueOf(v);
            }
            cd.alignment = alignmentbyCol.containsKey(key) ? alignmentbyCol.get(key) : 'left';

            r.columnData.put(key, cd);
        }

		for (String col : cols) {
            if (!r.columnData.containsKey(col)) {
                ColumnData blank = new ColumnData();
                blank.value = '';
                blank.columnType = 'text';
                blank.alignment = 'left';
                blank.widthPct = 10;
                r.columnData.put(col, blank);
            }
        }

        return r;
    }

    public static String formatCurrency(Decimal d) {
        if (d == null) return '';
        Decimal rounded = d.setScale(2);
        List<String> args = new String[]{'0','number','###,###,##0.00'};
		String s = String.format(rounded.format(), args);
        if (s.contains('.')) {
            Integer decimals = s.substringAfter('.').length();
            if (decimals == 1) {
                s += '0';
            }
        }
        return s;
    }

    public static List<String> normalizeForXmlFo(String raw) {
        if (String.isBlank(raw)) return new List<String>{''};
        String s = raw;
        s = s.replaceAll('(?i)<br\\s*/?>', '\n');
        s = s.replaceAll('(?i)</p\\s*>', '\n');
        s = s.replaceAll('(?is)<[^>]*>', '');
        s = s.unescapeHtml4();
        s = s.replaceAll('[^\\u0009\\u000A\\u000D\\u0020-\\uD7FF\\uE000-\\uFFFD]', '');
        s = s.escapeXml();
        return new List<String>{s};
    }

    //From QCP script
    public static Decimal packSumLineTotal(SBQQ__QuoteLine__c line) {
        Boolean hasOverride = line.Net_Total_Override__c != null && line.Net_Total_Override__c > -1;

        if (hasOverride) {
            Boolean renewalSpecialCase =
                line.SBQQ__Renewal__c == true &&
                line.SBQQ__Existing__c == false &&
                line.SBQQ__PriorQuantity__c == null;

            if (renewalSpecialCase) return 0;

            Decimal netPrice = (line.SBQQ__NetPrice__c == null ? 0 : line.SBQQ__NetPrice__c);
            Decimal effQty   = (line.SBQQ__EffectiveQuantity__c == null ? 0 : line.SBQQ__EffectiveQuantity__c);
            return netPrice * effQty;
        }

        return (line.SBQQ__NetTotal__c == null ? 0 : line.SBQQ__NetTotal__c);
    }

    public static String getSymbol(String isoCode) {
        if (String.isBlank(isoCode)) {
            return '';
        }

        Map<String, String> isoToSymbol = new Map<String, String>{
            'HKD' => 'HK$',
            'CHF' => 'CHF',
            'AUD' => 'A$',
            'MYR' => 'RM',
            'NZD' => 'NZ$',
            'SEK' => 'kr',
            'EUR' => '€',
            'USD' => '$',
            'CNY' => '¥',
            'NOK' => 'kr',
            'TWD' => 'NT$',
            'DKK' => 'kr',
            'SGD' => 'S$',
            'CAD' => 'C$',
            'GBP' => '£',
            'JPY' => '¥',
            'MXN' => 'MX$',
            'BRL' => 'R$',
            'ZAR' => 'R'
        };

        isoCode = isoCode.trim().toUpperCase();

        if (isoToSymbol.containsKey(isoCode)) {
            return isoToSymbol.get(isoCode);
        }

        return isoCode;
    }
}
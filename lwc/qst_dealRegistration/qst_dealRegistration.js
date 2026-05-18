/**
 * @description  : Deal Registration LWC - JS Controller
 * @author       : QST Dev Team
 * @last modified: 05-15-2026
 *
 * CHANGES:
 *  - Deal Type (QST_PRM_Deal_Type__c) now wired dynamically from CRM (was hardcoded).
 *  - Partner Role (Partner_Role__c) now wired dynamically from CRM (was hardcoded).
 *  - Geo Served fix: store picklist API *values* explicitly; guard against any
 *    label-vs-value mismatch that caused "restricted value" DML errors.
 */
import { LightningElement, track, wire, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import LEAD_OBJECT from '@salesforce/schema/Lead';
import INDUSTRY_FIELD        from '@salesforce/schema/Lead.Industry__c';
import PARTNER_MOTION_FIELD  from '@salesforce/schema/Lead.QST_PRM_Partner_Motions__c';
import GEO_SERVED_FIELD      from '@salesforce/schema/Lead.QST_PRM_Geo_Served__c';
import DISTRIBUTOR_FIELD     from '@salesforce/schema/Lead.Deal_Reg_Form_Distributor__c';
import TRANSACTION_TYPE_FIELD from '@salesforce/schema/Lead.QST_PRM_Transaction_Type__c';
import OPEN_RFP_FIELD        from '@salesforce/schema/Lead.Public_Open_RFP_or_Invitation_to_Bid__c';
// NEW: dynamic picklist fields
import DEAL_TYPE_FIELD       from '@salesforce/schema/Lead.QST_PRM_Deal_Type__c';
import PARTNER_ROLE_FIELD    from '@salesforce/schema/Lead.Partner_Role__c';

import createLead                       from '@salesforce/apex/QST_DealRegistrationController.createLead';
import getCountries                     from '@salesforce/apex/QST_DealRegistrationController.getCountries';
import getStatesByCountry               from '@salesforce/apex/QST_DealRegistrationController.getStatesByCountry';
import getCurrentUserActorInfo          from '@salesforce/apex/QST_DealRegistrationController.getCurrentUserActorInfo';
import getApprovedResellers             from '@salesforce/apex/QST_DealRegistrationController.getApprovedResellers';
import getSolutionAreaProductDependency from '@salesforce/apex/QST_DealRegistrationController.getSolutionAreaProductDependency';

export default class Qst_dealRegistration extends LightningElement {

    @api isGuestUser = false;

    // ── Modal ─────────────────────────────────────────────────────────────
    @track isModalOpen = false;

    // ── Actor ─────────────────────────────────────────────────────────────
    @track actorType        = null;
    @track actorAccountId   = '';
    @track actorAccountName = '';
    @track isActorLoaded    = false;
    @track actorLoadError   = false;
    @track triggerButtonLabel = '';

    // ── Step wizard ───────────────────────────────────────────────────────
    @track currentStep = 1;
    totalSteps = 3;

    // ── Lead picklist wire metadata ───────────────────────────────────────
    @track _recordTypeId = null;
    _industryMeta = null;

    // ── Solution Areas + Products ─────────────────────────────────────────
    @track solutionAreas        = [];
    @track hierarchyProducts    = [];
    @track isSolutionAreaLoading = true;
    @track _solutionAreaLoadError = false;
    @track isProductsLoading    = false;
    @track _productsLoadError   = false;
    _productDependencyMap       = {};
    _productToSAMap             = {};
    _allProducts                = [];

    // ── Filter state ──────────────────────────────────────────────────────
    @track solutionAreaFilter = '';
    @track productFilter      = '';

    // ── Picklist collections ──────────────────────────────────────────────
    @track industries            = [];
    @track partnerMotionOptions  = [];
    @track geoServedOptions      = [];
    @track transactionTypeOptions = [];
    @track openRFPOptions        = [];
    @track distributors          = [];
    @track approvedResellers     = [];
    @track isResellerListLoading = false;

    // NEW: dynamic picklist collections
    @track dealTypeOptions      = [];
    @track partnerRoleOptions   = [];

    // ── Error flags ───────────────────────────────────────────────────────
    @track _partnerMotionLoadError   = false;
    @track _geoServedLoadError       = false;
    @track _transactionTypeLoadError = false;
    @track _openRFPLoadError         = false;
    @track _distributorLoadError     = false;
    // NEW error flags
    @track _dealTypeLoadError        = false;
    @track _partnerRoleLoadError     = false;

    // ── Form state ────────────────────────────────────────────────────────
    @track formData = {
        firstName: '', lastName: '', email: '', phone: '',
        company: '', address: '', country: '', state: '', city: '',
        postalCode: '', website: '', industry: '',
        solutionAreas: [],
        products: [],
        partnerMotion: [],
        geoServed: [],
        dealType: '',
        isOpenRFP: '',
        partnerRole: 'Reseller',
        distributor: '',
        resellerName: '',
        resellerOfRecordId: '',
        dealValue: '',
        closeDate: '',
        projectDescription: '',
        mainCompetitor: '',
        transactionType: '',
        isAzureCoSell: false,
        additionalNotes: ''
    };

    @track fieldErrors  = {};
    @track isSuccess    = false;
    @track isLoading    = false;
    @track hasError     = false;
    @track errorMessage = '';
    @track createdLeadId = '';

    // ── Geography ─────────────────────────────────────────────────────────
    @track countries      = [];
    @track filteredStates = [];
    @track isStateDisabled = true;

    renderedCallback() {
        const selects = this.template.querySelectorAll('select[data-field]');
        selects.forEach(sel => {
            const field = sel.dataset.field;
            if (field && this.formData[field] !== undefined) {
                sel.value = this.formData[field];
            }
        });
    }

    // ─────────────────────────────────────────────────────────────────────
    // WIRE — Object Info (gets record type ID)
    // ─────────────────────────────────────────────────────────────────────
    @wire(getObjectInfo, { objectApiName: LEAD_OBJECT })
    wiredObjectInfo({ data, error }) {
        if (data) {
            const rti   = data.recordTypeInfos;
            const found = Object.keys(rti).find(
                id => rti[id].name === 'PRM Deal Registration'
            );
            this._recordTypeId = found || data.defaultRecordTypeId;
            this._buildIndustries();
        }
        if (error) console.error('getObjectInfo error:', JSON.stringify(error));
    }

    // ─────────────────────────────────────────────────────────────────────
    // WIRE — Picklists (all keyed on $_recordTypeId)
    // ─────────────────────────────────────────────────────────────────────
    @wire(getPicklistValues, { recordTypeId: '$_recordTypeId', fieldApiName: INDUSTRY_FIELD })
    wiredIndustry({ data, error }) {
        if (data) { this._industryMeta = data; this._buildIndustries(); }
        if (error) console.error('Industry picklist error:', JSON.stringify(error));
    }

    @wire(getPicklistValues, { recordTypeId: '$_recordTypeId', fieldApiName: PARTNER_MOTION_FIELD })
    wiredPartnerMotion({ data, error }) {
        if (data) {
            this._partnerMotionLoadError = false;
            this.partnerMotionOptions = data.values.map(v => ({
                value: v.value, label: v.label, checked: false
            }));
        }
        if (error) {
            console.error('Partner motion error', error);
            this._partnerMotionLoadError = true;
        }
    }

    /**
     * GEO SERVED — multi-select picklist.
     * FIX: store v.value (the API value) explicitly so the ';'-joined
     * string written to QST_PRM_Geo_Served__c contains only valid entries.
     * Some LWC wires can surface v.label as v.value for certain orgs;
     * using both label and value here and always writing .value at
     * handleGeoServedChange time is the safest pattern.
     */
    @wire(getPicklistValues, { recordTypeId: '$_recordTypeId', fieldApiName: GEO_SERVED_FIELD })
    wiredGeoServed({ data, error }) {
        if (data) {
            this._geoServedLoadError = false;
            this.geoServedOptions = data.values.map(v => ({
                value: v.value,   // ← always the Salesforce API value
                label: v.label,
                checked: false
            }));
        }
        if (error) {
            console.error('GeoServed picklist error', error);
            this._geoServedLoadError = true;
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$_recordTypeId', fieldApiName: DISTRIBUTOR_FIELD })
    wiredDistributors({ data, error }) {
        if (data) {
            this._distributorLoadError = false;
            this.distributors = data.values.map(v => ({ label: v.label, value: v.value }));
        }
        if (error) {
            console.error('Distributor picklist error:', JSON.stringify(error));
            this._distributorLoadError = true;
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$_recordTypeId', fieldApiName: TRANSACTION_TYPE_FIELD })
    wiredTransactionType({ data, error }) {
        if (data) {
            this._transactionTypeLoadError = false;
            this.transactionTypeOptions = data.values.map(v => ({ value: v.value, label: v.label }));
        }
        if (error) {
            console.error('TransactionType picklist error:', JSON.stringify(error));
            this._transactionTypeLoadError = true;
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$_recordTypeId', fieldApiName: OPEN_RFP_FIELD })
    wiredOpenRFP({ data, error }) {
        if (data) {
            this._openRFPLoadError = false;
            this.openRFPOptions = data.values.map(v => ({ value: v.value, label: v.label }));
        }
        if (error) {
            console.error('OpenRFP picklist error:', JSON.stringify(error));
            this._openRFPLoadError = true;
        }
    }

    /**
     * NEW — Deal Type wired dynamically from QST_PRM_Deal_Type__c
     */
    @wire(getPicklistValues, { recordTypeId: '$_recordTypeId', fieldApiName: DEAL_TYPE_FIELD })
    wiredDealType({ data, error }) {
        if (data) {
            this._dealTypeLoadError = false;
            this.dealTypeOptions = data.values.map(v => ({ value: v.value, label: v.label }));
        }
        if (error) {
            console.error('DealType picklist error:', JSON.stringify(error));
            this._dealTypeLoadError = true;
        }
    }

    /**
     * NEW — Partner Role wired dynamically from Partner_Role__c
     */
    @wire(getPicklistValues, { recordTypeId: '$_recordTypeId', fieldApiName: PARTNER_ROLE_FIELD })
    wiredPartnerRole({ data, error }) {
        if (data) {
            this._partnerRoleLoadError = false;
            this.partnerRoleOptions = data.values.map(v => ({ value: v.value, label: v.label }));
            // Set default to first available value if current default not in list
            if (this.partnerRoleOptions.length && !this.isDistributor) {
                const hasDefault = this.partnerRoleOptions.some(
                    o => o.value === this.formData.partnerRole
                );
                if (!hasDefault) {
                    this.formData = {
                        ...this.formData,
                        partnerRole: this.partnerRoleOptions[0].value
                    };
                }
            }
        }
        if (error) {
            console.error('PartnerRole picklist error:', JSON.stringify(error));
            this._partnerRoleLoadError = true;
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // LIFECYCLE
    // ─────────────────────────────────────────────────────────────────────
    connectedCallback() {
        this.loadActorInfo();
        this.loadCountries();
        this.loadDependencyData();
    }

    // ─────────────────────────────────────────────────────────────────────
    // ACTOR INFO
    // ─────────────────────────────────────────────────────────────────────
    async loadActorInfo() {
        try {
            const info = await getCurrentUserActorInfo();
            this.actorType        = info.actorType;
            this.actorAccountId   = info.accountId   || '';
            this.actorAccountName = info.accountName || '';
            this.triggerButtonLabel = info.buttonLabel ||
                (this.actorType === 'Distributor' ? 'Register on Behalf' : 'Register a Deal');
            this.isActorLoaded  = true;
            this.actorLoadError = false;
            if (this.actorType === 'Distributor') {
                this.formData = { ...this.formData, partnerRole: 'Distributor' };
            }
        } catch (e) {
            console.error('loadActorInfo error:', e);
            this.actorLoadError = true;
            this.isActorLoaded  = true;
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // GEOGRAPHY
    // ─────────────────────────────────────────────────────────────────────
    async loadCountries() {
        try {
            const result = await getCountries();
            this.countries = result.map(c => ({
                value: c.Id, label: c.Name, code: c.Country_Code__c
            }));
        } catch (e) {
            console.error('Country load error:', e);
            this.countries = [];
        }
    }

    async loadStates(countryId) {
        try {
            const result = await getStatesByCountry({ countryId });
            this.filteredStates = result.map(s => ({ value: s.Id, label: s.Name }));
            this.isStateDisabled = this.filteredStates.length === 0;
        } catch (e) {
            this.filteredStates  = [];
            this.isStateDisabled = true;
        }
    }

    async loadApprovedResellers() {
        if (!this.isDistributor) return;
        const { country, solutionAreas } = this.formData;
        if (!country || !solutionAreas || !solutionAreas.length) return;
        this.isResellerListLoading = true;
        this.approvedResellers     = [];
        try {
            this.approvedResellers = await getApprovedResellers({
                countryId:    country,
                solutionArea: solutionAreas[0]
            });
        } catch (e) {
            console.error('loadApprovedResellers error:', e);
        } finally {
            this.isResellerListLoading = false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // SOLUTION AREA + PRODUCT DEPENDENCY
    // ─────────────────────────────────────────────────────────────────────
    async loadDependencyData() {
        this.isSolutionAreaLoading  = true;
        this._solutionAreaLoadError = false;
        try {
            const wrapper        = await getSolutionAreaProductDependency();
            this.solutionAreas   = wrapper.solutionAreas || [];
            this._productDependencyMap = wrapper.productsBySolutionArea || {};

            this._productToSAMap = {};
            const allProductsSeen = new Set();
            const allProducts     = [];

            Object.keys(this._productDependencyMap).forEach(saValue => {
                (this._productDependencyMap[saValue] || []).forEach(prod => {
                    if (!this._productToSAMap[prod.value]) {
                        this._productToSAMap[prod.value] = [];
                    }
                    if (!this._productToSAMap[prod.value].includes(saValue)) {
                        this._productToSAMap[prod.value].push(saValue);
                    }
                    if (!allProductsSeen.has(prod.value)) {
                        allProductsSeen.add(prod.value);
                        allProducts.push({ label: prod.label, value: prod.value });
                    }
                });
            });

            this._allProducts    = allProducts;
            this.hierarchyProducts = [];
        } catch (e) {
            console.error('loadDependencyData error:', e);
            this._solutionAreaLoadError = true;
            this.solutionAreas          = [];
            this._productDependencyMap  = {};
            this._productToSAMap        = {};
            this._allProducts           = [];
            this.hierarchyProducts      = [];
        } finally {
            this.isSolutionAreaLoading = false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // PRODUCTS — client-side filtering by selected Solution Areas
    // ─────────────────────────────────────────────────────────────────────
    loadProductsByHierarchy(selectedSAs) {
        if (!selectedSAs || selectedSAs.length === 0) {
            this.hierarchyProducts = [];
            this.formData = { ...this.formData, products: [] };
            return;
        }
        const seen   = new Set();
        const merged = [];
        selectedSAs.forEach(sa => {
            (this._productDependencyMap[sa] || []).forEach(prod => {
                if (!seen.has(prod.value)) {
                    seen.add(prod.value);
                    merged.push({ label: prod.label, value: prod.value });
                }
            });
        });
        this.hierarchyProducts = merged;
        const validSet = new Set(merged.map(p => p.value));
        this.formData = {
            ...this.formData,
            products: (this.formData.products || []).filter(p => validSet.has(p))
        };
    }

    // ─────────────────────────────────────────────────────────────────────
    // PICKLIST BUILDER
    // ─────────────────────────────────────────────────────────────────────
    _buildIndustries() {
        if (!this._industryMeta || !this._recordTypeId) return;
        this.industries = this._industryMeta.values.map(v => ({
            value: v.value, label: v.label
        }));
    }

    // ─────────────────────────────────────────────────────────────────────
    // COMPUTED GETTERS — actor
    // ─────────────────────────────────────────────────────────────────────
    get isDistributor() { return this.actorType === 'Distributor'; }
    get isPartner()     { return this.actorType === 'Partner'; }
    get actorTypeLabel() {
        if (!this.actorType) return '...';
        return this.isDistributor ? '🏢 Distributor' : '🤝 Partner';
    }
    get actorBadgeCls() {
        return `header-badge actor-badge${this.isDistributor ? ' actor-distributor' : ' actor-partner'}`;
    }
    get modalHeaderTitle() {
        return this.isDistributor ? 'Register on Behalf' : 'Register a Deal';
    }
    get modalHeaderSubtitle() {
        return this.isDistributor
            ? 'Register a deal on behalf of a reseller partner'
            : 'Qualify for deeper discounts and rebates by registering your potential deal';
    }

    // ─────────────────────────────────────────────────────────────────────
    // COMPUTED GETTERS — step / form
    // ─────────────────────────────────────────────────────────────────────
    get showForm()    { return this.isActorLoaded && !this.actorLoadError && !this.isSuccess; }
    get isStep1()     { return this.currentStep === 1; }
    get isStep2()     { return this.currentStep === 2; }
    get isStep3()     { return this.currentStep === 3; }
    get isFirstStep() { return this.currentStep === 1; }
    get isLastStep()  { return this.currentStep === this.totalSteps; }

    get progressStyle() {
        const pct = ((this.currentStep - 1) / (this.totalSteps - 1)) * 100;
        return `width: ${pct}%`;
    }

    get steps() {
        const labels = ['Contact & Company', 'Opportunity', 'Review & Submit'];
        return labels.map((label, idx) => {
            const id     = idx + 1;
            const done   = this.currentStep > id;
            const active = this.currentStep === id;
            return {
                id, num: id, label, done,
                cls: `progress-step${active ? ' active' : ''}${done ? ' done' : ''}`
            };
        });
    }

    // Today as YYYY-MM-DD
    get todayISO() {
        const d  = new Date();
        const mm = String(d.getMonth() + 1).padStart(2, '0');
        const dd = String(d.getDate()).padStart(2, '0');
        return `${d.getFullYear()}-${mm}-${dd}`;
    }

    // ─────────────────────────────────────────────────────────────────────
    // COMPUTED GETTERS — Solution Areas
    // ─────────────────────────────────────────────────────────────────────
    get hasSolutionAreas()          { return this.solutionAreas && this.solutionAreas.length > 0; }
    get isSolutionAreaError()       { return this._solutionAreaLoadError; }
    get hasSelectedSolutionAreas()  { return this.formData.solutionAreas && this.formData.solutionAreas.length > 0; }
    get selectedSolutionAreaCount() { return this.formData.solutionAreas ? this.formData.solutionAreas.length : 0; }

    get filteredSolutionAreas() {
        const filter   = (this.solutionAreaFilter || '').toLowerCase().trim();
        const selected = new Set(this.formData.solutionAreas || []);
        return this.solutionAreas
            .filter(sa => !filter || sa.label.toLowerCase().includes(filter))
            .map(sa => {
                const isSelected = selected.has(sa.value);
                return {
                    ...sa,
                    selected: isSelected,
                    rowCls: `optd-item${isSelected ? ' optd-item--selected' : ''}`,
                    boxCls: `optd-checkbox${isSelected ? ' optd-checkbox--checked' : ''}`
                };
            });
    }
    get hasFilteredSolutionAreas() {
        return this.filteredSolutionAreas && this.filteredSolutionAreas.length > 0;
    }

    // ─────────────────────────────────────────────────────────────────────
    // COMPUTED GETTERS — Products
    // ─────────────────────────────────────────────────────────────────────
    get filteredProductsOptionD() {
        const filter        = (this.productFilter || '').toLowerCase().trim();
        const selectedProds = new Set(this.formData.products || []);
        return this.hierarchyProducts
            .filter(p => !filter || p.label.toLowerCase().includes(filter))
            .map(p => {
                const isSelected = selectedProds.has(p.value);
                return {
                    ...p,
                    selected: isSelected,
                    rowCls: `optd-item${isSelected ? ' optd-item--selected' : ''}`,
                    boxCls: `optd-checkbox${isSelected ? ' optd-checkbox--checked' : ''}`
                };
            });
    }
    get hasFilteredProducts()  { return this.filteredProductsOptionD && this.filteredProductsOptionD.length > 0; }
    get hasSelectedProducts()  { return this.formData.products && this.formData.products.length > 0; }
    get selectedProductCount() { return this.formData.products ? this.formData.products.length : 0; }

    // ─────────────────────────────────────────────────────────────────────
    // COMPUTED GETTERS — picklist loading/error states
    // ─────────────────────────────────────────────────────────────────────
    get hasIndustries()             { return this.industries && this.industries.length > 0; }
    get hasPartnerMotionOptions()   { return this.partnerMotionOptions && this.partnerMotionOptions.length > 0; }
    get isPartnerMotionLoading()    { return !this.hasPartnerMotionOptions && !this._partnerMotionLoadError; }
    get hasGeoServedOptions()       { return this.geoServedOptions && this.geoServedOptions.length > 0; }
    get isGeoServedLoading()        { return !this.hasGeoServedOptions && !this._geoServedLoadError; }
    get hasDistributors()           { return this.distributors && this.distributors.length > 0; }
    get hasTransactionTypeOptions() { return this.transactionTypeOptions && this.transactionTypeOptions.length > 0; }
    get isTransactionTypeLoading()  { return !this.hasTransactionTypeOptions && !this._transactionTypeLoadError; }
    get hasOpenRFPOptions()         { return this.openRFPOptions && this.openRFPOptions.length > 0; }
    get isOpenRFPLoading()          { return !this.hasOpenRFPOptions && !this._openRFPLoadError; }
    // NEW
    get hasDealTypeOptions()        { return this.dealTypeOptions && this.dealTypeOptions.length > 0; }
    get isDealTypeLoading()         { return !this.hasDealTypeOptions && !this._dealTypeLoadError; }
    get hasPartnerRoleOptions()     { return this.partnerRoleOptions && this.partnerRoleOptions.length > 0; }
    get isPartnerRoleLoading()      { return !this.hasPartnerRoleOptions && !this._partnerRoleLoadError; }

    // ─────────────────────────────────────────────────────────────────────
    // COMPUTED GETTERS — field visibility
    // ─────────────────────────────────────────────────────────────────────
    get showDistributorField()      { return this.isPartner && this.formData.partnerRole === 'Reseller'; }
    get showResellerNameField()     { return this.isPartner && this.formData.partnerRole === 'Distributor'; }
    get showResellerOfRecordField() { return this.isDistributor; }
    get showDistributorDropdown()   { return this.isPartner && this.formData.partnerRole === 'Reseller'; }

    // ─────────────────────────────────────────────────────────────────────
    // COMPUTED GETTERS — Review / Summary display values
    // ─────────────────────────────────────────────────────────────────────
    get partnerMotionDisplay() {
        const sel = this.partnerMotionOptions.filter(o => o.checked).map(o => o.label);
        return sel.length ? sel.join(', ') : '—';
    }
    get geoServedDisplay() {
        const sel = this.geoServedOptions.filter(o => o.checked).map(o => o.label);
        return sel.length ? sel.join(', ') : '—';
    }
    get partnerRoleDisplay()           { return this.isDistributor ? 'Distributor' : (this.formData.partnerRole || '—'); }
    get selectedProductsDisplay()      { return this.formData.products?.length ? this.formData.products.join(', ') : '—'; }
    get selectedSolutionAreasDisplay() { return this.formData.solutionAreas?.length ? this.formData.solutionAreas.join(', ') : '—'; }
    get selectedCountryLabel() {
        const c = this.countries.find(x => x.value === this.formData.country);
        return c ? c.label : '';
    }
    get selectedResellerLabel() {
        const r = this.approvedResellers.find(x => x.value === this.formData.resellerOfRecordId);
        return r ? r.label : (this.formData.resellerOfRecordId || '—');
    }
    get resellerCountryHint()  { return this.selectedCountryLabel || '(select country in Step 1)'; }
    get resellerSolutionHint() {
        return this.formData.solutionAreas?.length
            ? this.formData.solutionAreas.join(', ')
            : '(select solution area in Step 2)';
    }
    get distributorDisplay() {
        if (!this.formData.distributor) return '—';
        const found = this.distributors.find(d => d.value === this.formData.distributor);
        return found ? found.label : this.formData.distributor;
    }
    get dealValueDisplay() {
        if (!this.formData.dealValue) return '—';
        return `$${parseFloat(this.formData.dealValue).toLocaleString('en-US', {
            minimumFractionDigits: 2, maximumFractionDigits: 2
        })}`;
    }
    get transactionTypeDisplay() { return this.formData.transactionType || '—'; }
    get isAzureCoSellDisplay()   { return this.formData.isAzureCoSell ? 'Yes' : 'No'; }

    // ─────────────────────────────────────────────────────────────────────
    // CSS CLASS GETTERS
    // ─────────────────────────────────────────────────────────────────────
    get firstNameCls()    { return `form-input${this.fieldErrors.firstName      ? ' input-error' : ''}`; }
    get lastNameCls()     { return `form-input${this.fieldErrors.lastName       ? ' input-error' : ''}`; }
    get emailCls()        { return `form-input${this.fieldErrors.email          ? ' input-error' : ''}`; }
    get phoneCls()        { return `form-input${this.fieldErrors.phone          ? ' input-error' : ''}`; }
    get companyCls()      { return `form-input${this.fieldErrors.company        ? ' input-error' : ''}`; }
    get addressCls()      { return `form-input${this.fieldErrors.address        ? ' input-error' : ''}`; }
    get countryCls()      { return `form-select${this.fieldErrors.country       ? ' input-error' : ''}`; }
    get cityCls()         { return `form-input${this.fieldErrors.city           ? ' input-error' : ''}`; }
    get postalCodeCls()   { return `form-input${this.fieldErrors.postalCode     ? ' input-error' : ''}`; }
    get websiteCls()      { return `form-input${this.fieldErrors.website        ? ' input-error' : ''}`; }
    get industryCls()     { return `form-select${this.fieldErrors.industry      ? ' input-error' : ''}`; }
    get dealTypeCls()     { return `form-select${this.fieldErrors.dealType      ? ' input-error' : ''}`; }
    get distributorCls()  { return `form-select${this.fieldErrors.distributor   ? ' input-error' : ''}`; }
    get closeDateCls()    { return `form-input${this.fieldErrors.closeDate      ? ' input-error' : ''}`; }
    get transactionTypeCls()   { return `form-select${this.fieldErrors.transactionType   ? ' input-error' : ''}`; }
    get openRFPCls()           { return `form-select${this.fieldErrors.isOpenRFP         ? ' input-error' : ''}`; }
    get resellerOfRecordCls()  { return `form-select${this.fieldErrors.resellerOfRecordId ? ' input-error' : ''}`; }
    get resellerNameCls()      { return `form-input${this.fieldErrors.resellerName        ? ' input-error' : ''}`; }

    get dealValueCls() {
        return `form-input${this.fieldErrors.dealValue ? ' input-error' : ''}`;
    }
    get dealValuePrefixCls() {
        return this.fieldErrors.dealValue ? 'input-prefix input-prefix--error' : 'input-prefix';
    }
    get partnerMotionGroupCls() {
        return `checkbox-group${this.fieldErrors.partnerMotion ? ' checkbox-group--error' : ''}`;
    }

    // ─────────────────────────────────────────────────────────────────────
    // MODAL HANDLERS
    // ─────────────────────────────────────────────────────────────────────
    handleOpenModal() {
        if (this.actorLoadError) {
            this.dispatchEvent(new ShowToastEvent({
                title:   'Error',
                message: 'Unable to load your account type. Please refresh and try again.',
                variant: 'error'
            }));
            return;
        }
        this.isModalOpen = true;
        document.body.style.overflow          = 'hidden';
        document.documentElement.style.overflow = 'hidden';
    }

    handleCloseModal() {
        this.isModalOpen = false;
        document.body.style.overflow          = '';
        document.documentElement.style.overflow = '';
        this.handleReset();
    }

    handleBackdropClick(event) {
        if (event.target === event.currentTarget) this.handleCloseModal();
    }
    stopPropagation(event) { event.stopPropagation(); }

    // ─────────────────────────────────────────────────────────────────────
    // FIELD CHANGE HANDLERS
    // ─────────────────────────────────────────────────────────────────────
    handleChange(event) {
        const field = event.target.dataset.field;
        const value = event.target.type === 'checkbox'
            ? event.target.checked
            : event.target.value;
        this.formData = { ...this.formData, [field]: value };
        if (this.fieldErrors[field]) this._clearFieldError(field);
    }

    handleCheckboxChange(event) {
        const field = event.target.dataset.field;
        this.formData = { ...this.formData, [field]: event.target.checked };
    }

    handleTransactionTypeChange(event) {
        this.formData = { ...this.formData, transactionType: event.target.value };
        this._clearFieldError('transactionType');
    }

    handleOpenRFPChange(event) {
        this.formData = { ...this.formData, isOpenRFP: event.target.value };
        this._clearFieldError('isOpenRFP');
    }

    async handleCountryChange(event) {
        const countryId = event.target.value;
        this.formData = { ...this.formData, country: countryId, state: '', resellerOfRecordId: '' };
        this._clearFieldError('country');
        if (countryId) {
            await this.loadStates(countryId);
            if (this.isDistributor && this.formData.solutionAreas.length) {
                await this.loadApprovedResellers();
            }
        } else {
            this.filteredStates  = [];
            this.isStateDisabled = true;
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // SOLUTION AREA handlers
    // ─────────────────────────────────────────────────────────────────────
    handleSolutionAreaFilterChange(event) { this.solutionAreaFilter = event.target.value; }
    clearSolutionAreaFilter()             { this.solutionAreaFilter = ''; }

    async handleSolutionAreaCheckClick(event) {
        const clicked = event.currentTarget.dataset.value;
        const current = new Set(this.formData.solutionAreas || []);
        if (current.has(clicked)) { current.delete(clicked); } else { current.add(clicked); }
        const newSAs = Array.from(current);
        this.formData = { ...this.formData, solutionAreas: newSAs, resellerOfRecordId: '' };
        this.productFilter = '';
        this._clearFieldError('solutionAreas');
        this._clearFieldError('products');
        this.loadProductsByHierarchy(newSAs);
        if (this.isDistributor && this.formData.country && newSAs.length) {
            await this.loadApprovedResellers();
        }
    }

    async clearAllSolutionAreas() {
        this.formData = { ...this.formData, solutionAreas: [], products: [], resellerOfRecordId: '' };
        this.productFilter     = '';
        this.hierarchyProducts = [];
        this._clearFieldError('solutionAreas');
        this._clearFieldError('products');
    }

    // ─────────────────────────────────────────────────────────────────────
    // PRODUCT handlers
    // ─────────────────────────────────────────────────────────────────────
    handleProductFilterChange(event) { this.productFilter = event.target.value; }
    clearProductFilter()             { this.productFilter = ''; }

    handleProductCheckClick(event) {
        const clicked = event.currentTarget.dataset.value;
        const current = new Set(this.formData.products || []);
        if (current.has(clicked)) { current.delete(clicked); } else { current.add(clicked); }
        this.formData = { ...this.formData, products: Array.from(current) };
        this._clearFieldError('products');
    }

    clearAllProducts() {
        this.formData = { ...this.formData, products: [] };
        this._clearFieldError('products');
    }

    validateProductsPerSolutionArea() {
        const selectedSAs        = this.formData.solutionAreas || [];
        const selectedProductSet = new Set(this.formData.products || []);
        for (const sa of selectedSAs) {
            const relatedProducts = this._productDependencyMap[sa] || [];
            if (!relatedProducts.some(p => selectedProductSet.has(p.value))) return false;
        }
        return true;
    }

    // ─────────────────────────────────────────────────────────────────────
    // PARTNER MOTION checkboxes
    // ─────────────────────────────────────────────────────────────────────
    handleMotionChange(event) {
        const val       = event.target.dataset.motion;
        const isChecked = event.target.checked;
        this.partnerMotionOptions = this.partnerMotionOptions.map(o =>
            o.value === val ? { ...o, checked: isChecked } : o
        );
        this.formData = {
            ...this.formData,
            partnerMotion: this.partnerMotionOptions.filter(o => o.checked).map(o => o.value)
        };
        this._clearFieldError('partnerMotion');
    }

    // ─────────────────────────────────────────────────────────────────────
    // GEO SERVED checkboxes
    // FIX: explicitly read data-geo (the API value stored on the element)
    // and cross-reference it against geoServedOptions to guarantee we only
    // ever store the Salesforce picklist API value, never an accidental label.
    // ─────────────────────────────────────────────────────────────────────
    handleGeoServedChange(event) {
        const rawVal    = event.target.dataset.geo;   // set as data-geo={geo.value} in template
        const isChecked = event.target.checked;

        // Validate that rawVal is actually a known picklist API value
        const matchedOption = this.geoServedOptions.find(o => o.value === rawVal);
        if (!matchedOption) {
            console.error('Geo Served: unrecognised value', rawVal);
            return;
        }

        this.geoServedOptions = this.geoServedOptions.map(o =>
            o.value === rawVal ? { ...o, checked: isChecked } : o
        );

        // Build the array from the options list (not from the event) to stay
        // 100 % in sync with picklist API values
        this.formData = {
            ...this.formData,
            geoServed: this.geoServedOptions
                .filter(o => o.checked)
                .map(o => o.value)   // ← always the Salesforce API value
        };
        this._clearFieldError('geoServed');
    }

    // ─────────────────────────────────────────────────────────────────────
    // PARTNER ROLE
    // ─────────────────────────────────────────────────────────────────────
    handlePartnerRoleChange(event) {
        this.formData = {
            ...this.formData,
            partnerRole:  event.target.value,
            distributor:  '',
            resellerName: ''
        };
        this._clearFieldError('distributor');
        this._clearFieldError('resellerName');
    }

    // ─────────────────────────────────────────────────────────────────────
    // STEP NAVIGATION
    // ─────────────────────────────────────────────────────────────────────
    handleStepClick(event) {
        const clicked = parseInt(event.currentTarget.dataset.step, 10);
        if (clicked < this.currentStep) this.currentStep = clicked;
    }

    handleNext() {
        if (this.validateCurrentStep()) {
            this.currentStep += 1;
            this._scrollToTop();
        }
    }

    handlePrev() {
        if (this.currentStep > 1) {
            this.currentStep -= 1;
            this._scrollToTop();
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // SUBMIT
    // ─────────────────────────────────────────────────────────────────────
    async handleSubmit() {
        if (!this.validateCurrentStep()) return;
        this.isLoading = true;
        this.hasError  = false;

        try {
            const leadData = {
                actorType:           this.actorType,
                submittingAccountId: this.actorAccountId,
                firstName:           this.formData.firstName,
                lastName:            this.formData.lastName,
                email:               this.formData.email,
                phone:               this.formData.phone,
                company:             this.formData.company,
                street:              this.formData.address,
                countryId:           this.formData.country,
                stateId:             this.formData.state,
                city:                this.formData.city,
                postalCode:          this.formData.postalCode,
                website:             this.formData.website,
                industry:            this.formData.industry,
                solutionAreas:       this.formData.solutionAreas,
                products:            this.formData.products,
                partnerMotion:       this.formData.partnerMotion.join(';'),
                // FIX: join the validated API-value array with ';'
                geoServed:           this.formData.geoServed.join(';'),
                dealType:            this.formData.dealType,
                isOpenRFP:           this.formData.isOpenRFP,
                partnerRole:         this.isDistributor ? 'Distributor' : this.formData.partnerRole,
                distributor:         this.formData.distributor   || '',
                resellerName:        this.formData.resellerName  || '',
                resellerOfRecordId:  this.formData.resellerOfRecordId,
                dealValue:           this.formData.dealValue,
                closeDate:           this.formData.closeDate,
                projectDescription:  this.formData.projectDescription,
                mainCompetitor:      this.formData.mainCompetitor  || '',
                transactionType:     this.formData.transactionType || '',
                isAzureCoSell:       this.formData.isAzureCoSell,
                additionalNotes:     this.formData.additionalNotes
            };

            const leadId = await createLead({ leadDataJson: JSON.stringify(leadData) });
            this.createdLeadId = leadId;

            this.dispatchEvent(new ShowToastEvent({
                title:   'Success',
                message: 'Deal registered successfully. Pending review within 24 hours.',
                variant: 'success'
            }));
            this.isSuccess = true;

            // eslint-disable-next-line @lwc/lwc/no-async-operation
            setTimeout(() => {
                this.isModalOpen = false;
                this.isSuccess   = false;
                document.body.style.overflow          = '';
                document.documentElement.style.overflow = '';
                this.handleReset();
                window.location.reload();
            }, 3000);

        } catch (error) {
            console.error('handleSubmit error:', error);
            this.hasError     = true;
            this.errorMessage = error?.body?.message || 'An error occurred while submitting the form.';
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error', message: this.errorMessage, variant: 'error'
            }));
        } finally {
            this.isLoading = false;
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // RESET
    // ─────────────────────────────────────────────────────────────────────
    handleReset() {
        this.currentStep = 1;
        const defaultRole = this.isDistributor
            ? 'Distributor'
            : (this.partnerRoleOptions[0]?.value || 'Reseller');

        this.formData = {
            firstName: '', lastName: '', email: '', phone: '',
            company: '', address: '', country: '', state: '', city: '',
            postalCode: '', website: '', industry: '',
            solutionAreas: [], products: [], partnerMotion: [], geoServed: [],
            dealType: '', isOpenRFP: '',
            partnerRole: defaultRole,
            distributor: '', resellerName: '', resellerOfRecordId: '',
            dealValue: '', closeDate: '',
            projectDescription: '', mainCompetitor: '',
            transactionType: '', isAzureCoSell: false,
            additionalNotes: ''
        };
        this.solutionAreaFilter   = '';
        this.productFilter        = '';
        this.hierarchyProducts    = [];
        this._productsLoadError   = false;
        this.partnerMotionOptions = this.partnerMotionOptions.map(o => ({ ...o, checked: false }));
        this.geoServedOptions     = this.geoServedOptions.map(o => ({ ...o, checked: false }));
        this.fieldErrors          = {};
        this.hasError             = false;
        this.errorMessage         = '';
        this.filteredStates       = [];
        this.approvedResellers    = [];
        this.isStateDisabled      = true;
        this.isSuccess            = false;
    }

    // ─────────────────────────────────────────────────────────────────────
    // PRIVATE HELPERS
    // ─────────────────────────────────────────────────────────────────────
    _clearFieldError(field) {
        if (this.fieldErrors[field]) {
            const e = { ...this.fieldErrors };
            delete e[field];
            this.fieldErrors = e;
        }
    }

    _getScrollContainer() {
        return this.template.querySelector('.modal-container');
    }

    _scrollToTop() {
        const container = this._getScrollContainer();
        if (container) container.scrollTop = 0;
    }

    _scrollToFirstError(errors) {
        const stepFieldOrder = {
            1: ['firstName', 'lastName', 'email', 'phone',
                'company', 'address', 'website', 'country', 'city',
                'postalCode', 'industry'],
            2: ['solutionAreas', 'products', 'partnerMotion', 'dealType',
                'distributor', 'resellerName', 'resellerOfRecordId',
                'dealValue', 'closeDate', 'transactionType']
        };

        const order = stepFieldOrder[this.currentStep] || [];
        let targetEl = null;

        for (const key of order) {
            if (errors[key]) {
                targetEl = this.template.querySelector(`[data-field-wrap="${key}"]`);
                if (targetEl) break;
            }
        }

        if (!targetEl) {
            targetEl = this.template.querySelector(
                '.checkbox-group--error, .input-error, .field-error'
            );
        }

        if (!targetEl) return;
        targetEl.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }

    // ─────────────────────────────────────────────────────────────────────
    // SECURITY — XSS + SQL Injection patterns
    // ─────────────────────────────────────────────────────────────────────
    _XSS_PATTERNS = [
        /<script[\s\S]*?>[\s\S]*?<\/script>/gi,
        /<script/gi,
        /<\/script>/gi,
        /on\w+\s*=/gi,
        /javascript:/gi,
        /vbscript:/gi,
        /data:text\/html/gi,
        /<iframe/gi,
        /<object/gi,
        /<embed/gi,
        /<link/gi,
        /expression\s*\(/gi,
        /@import/gi,
        /<!--/g,
        /-->/g,
        /\x00/g
    ];

    _SQL_PATTERNS = [
        /\bSELECT\s+[\s\S]+?\s+FROM\s+/gi,
        /\bUNION\s+ALL?\s*SELECT\b/gi,
        /\bINSERT\s+INTO\b/gi,
        /\bDELETE\s+FROM\b/gi,
        /\bUPDATE\s+\w+\s+SET\b/gi,
        /\bDROP\s+(TABLE|DATABASE)\b/gi,
        /\bALTER\s+TABLE\b/gi,
        /\bTRUNCATE\s+TABLE\b/gi,
        /\bEXEC(\s+|\()|\bEXECUTE\b/gi,
        /\bMERGE\s+INTO\b/gi,
        /['"`]\s*(OR|AND)\s+[\s\S]+?(=|LIKE|>|<|IN|BETWEEN)/gi,
        /\b(OR|AND)\s+\d+\s*=\s*\d+/gi,
        /\b(OR|AND)\s+['"`].+?['"`]/gi,
        /\b(OR|AND)\s+\w+\s*(=|LIKE|>|<)\s*['"`]?\w+/gi,
        /--/g,
        /#\s*$/gm,
        /\/\*[\s\S]*?\*\//g,
        /;\s*(SELECT|INSERT|DELETE|UPDATE|DROP|ALTER|TRUNCATE|EXEC)/gi,
        /\bINFORMATION_SCHEMA\b/gi,
        /\bSYSOBJECTS\b/gi,
        /\bSYSCOLUMNS\b/gi,
        /\bXP_CMDSHELL\b/gi,
        /\bSLEEP\s*\(/gi,
        /\bWAITFOR\s+DELAY\b/gi,
        /\bBENCHMARK\s*\(/gi,
        /\bCHAR\s*\(/gi,
        /\bNCHAR\s*\(/gi,
        /\bCAST\s*\(/gi,
        /\bCONVERT\s*\(/gi,
        /\bIS\s+NULL\b/gi,
        /\bIS\s+NOT\s+NULL\b/gi,
        /\bLIKE\s+['"`]?%/gi
    ];

    _FIELD_TYPES = {
        NAME: {
            pattern: /^[a-zA-Z0-9\s\-'".,:;&()]+$/,
            maxLength: 255,
            errorMessage: 'Name contains invalid characters.'
        },
        TEXT: {
            pattern: /^[a-zA-Z0-9\s\-'".,:;!?()&@#$%+=/\[\]{}*<>_\\|~`^]+$/,
            maxLength: 255,
            errorMessage: 'Field contains invalid characters.'
        },
        LONG_TEXT: {
            pattern: /^[a-zA-Z0-9\s\-'".,:;!?()&@#$%+=/\[\]{}*_\\|~`^\n\r]+$/,
            maxLength: 32000,
            errorMessage: 'Description contains invalid characters.'
        },
        EMAIL: {
            pattern: /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/,
            maxLength: 255,
            errorMessage: 'Please enter a valid email address (e.g., user@example.com).'
        },
        URL: {
            pattern: /^(https?:\/\/)([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}(:\d+)?(\/[^\s]*)?$/,
            maxLength: 1000,
            errorMessage: 'Please enter a valid URL starting with http:// or https://'
        },
        PHONE: {
            pattern: /^[0-9\s\-+().ext]+$/,
            maxLength: 13,
            errorMessage: 'Phone number contains invalid characters. Allowed: numbers, spaces, hyphens, parentheses, plus sign, period, and "ext".'
        },
        POSTAL_CODE: {
            pattern: /^[a-zA-Z0-9\s\-]+$/,
            maxLength: 20,
            errorMessage: 'Postal code contains invalid characters. Allowed: letters, numbers, spaces, and hyphens.'
        },
        NUMBER: {
            pattern: /^\d*\.?\d+$/,
            maxLength: 18,
            errorMessage: 'Please enter a valid positive number.'
        }
    };

    _sanitizeCheck(value, fieldType) {
        if (!value || !value.toString().trim()) return null;

        const str  = value.toString();
        const type = this._FIELD_TYPES[fieldType];

        for (const pattern of this._XSS_PATTERNS) {
            pattern.lastIndex = 0;
            if (pattern.test(str)) {
                return 'Input contains potentially unsafe content and cannot be accepted.';
            }
        }

        for (const pattern of this._SQL_PATTERNS) {
            pattern.lastIndex = 0;
            if (pattern.test(str)) {
                return 'Input contains potentially unsafe content and cannot be accepted.';
            }
        }

        if (!type) return null;

        if (str.length > type.maxLength) {
            return `Input exceeds maximum length of ${type.maxLength} characters.`;
        }

        if (!type.pattern.test(str)) {
            return type.errorMessage;
        }

        return null;
    }

    validateCurrentStep() {
        const errors = {};
        const fd     = this.formData;

        if (this.currentStep === 1) {

            if (!fd.firstName?.trim()) {
                errors.firstName = 'First name is required';
            } else {
                const err = this._sanitizeCheck(fd.firstName, 'NAME');
                if (err) errors.firstName = err;
            }

            if (!fd.lastName?.trim()) {
                errors.lastName = 'Last name is required';
            } else {
                const err = this._sanitizeCheck(fd.lastName, 'NAME');
                if (err) errors.lastName = err;
            }

            if (!fd.email?.trim()) {
                errors.email = 'Email is required';
            } else {
                const err = this._sanitizeCheck(fd.email, 'EMAIL');
                if (err) errors.email = err;
            }

            if (!fd.phone?.trim()) {
                errors.phone = 'Phone is required';
            } else {
                const err = this._sanitizeCheck(fd.phone, 'PHONE');
                if (err) errors.phone = err;
            }

            if (!fd.company?.trim()) {
                errors.company = 'Company name is required';
            } else {
                const err = this._sanitizeCheck(fd.company, 'NAME');
                if (err) errors.company = err;
            }

            if (!fd.address?.trim()) {
                errors.address = 'Address is required';
            } else {
                const err = this._sanitizeCheck(fd.address, 'TEXT');
                if (err) errors.address = err;
            }

            if (!fd.country) errors.country = 'Country is required';

            if (!fd.city?.trim()) {
                errors.city = 'City is required';
            } else {
                const err = this._sanitizeCheck(fd.city, 'NAME');
                if (err) errors.city = err;
            }

            if (!fd.postalCode?.trim()) {
                errors.postalCode = 'Postal code is required';
            } else {
                const err = this._sanitizeCheck(fd.postalCode, 'POSTAL_CODE');
                if (err) errors.postalCode = err;
            }

            if (fd.website?.trim()) {
                const err = this._sanitizeCheck(fd.website, 'URL');
                if (err) errors.website = err;
            }

            if (!fd.industry) errors.industry = 'Industry is required';

        } else if (this.currentStep === 2) {

            if (!fd.solutionAreas?.length)
                errors.solutionAreas = 'Select at least one solution area';

            if (!fd.products?.length) {
                errors.products = 'Select at least one product';
            } else if (!this.validateProductsPerSolutionArea()) {
                errors.products = 'Please select at least one product for each selected Solution Area';
            }

            if (!this.partnerMotionOptions.some(o => o.checked))
                errors.partnerMotion = 'Select at least one partner motion';

            if (!fd.dealType)
                errors.dealType = 'Deal type is required';

            if (this.isPartner && fd.partnerRole === 'Reseller' && !fd.distributor)
                errors.distributor = 'Distributor is required';

            if (this.isPartner && fd.partnerRole === 'Distributor') {
                if (!fd.resellerName?.trim()) {
                    errors.resellerName = 'Reseller name is required';
                } else {
                    const err = this._sanitizeCheck(fd.resellerName, 'NAME');
                    if (err) errors.resellerName = err;
                }
            }

            if (this.isDistributor && !fd.resellerOfRecordId)
                errors.resellerOfRecordId = 'Reseller of Record is required';

            if (!fd.dealValue) {
                errors.dealValue = 'Deal value is required';
            } else if (parseFloat(fd.dealValue) <= 0) {
                errors.dealValue = 'Deal value must be greater than zero';
            } else {
                const err = this._sanitizeCheck(fd.dealValue, 'NUMBER');
                if (err) errors.dealValue = err;
            }

            if (!fd.closeDate) {
                errors.closeDate = 'Expected close date is required';
            } else if (fd.closeDate < this.todayISO) {
                errors.closeDate = 'Close date cannot be in the past';
            }

            if (!fd.transactionType)
                errors.transactionType = 'Transaction type is required';

            if (fd.mainCompetitor?.trim()) {
                const err = this._sanitizeCheck(fd.mainCompetitor, 'TEXT');
                if (err) errors.mainCompetitor = err;
            }

            if (fd.projectDescription?.trim()) {
                const err = this._sanitizeCheck(fd.projectDescription, 'LONG_TEXT');
                if (err) errors.projectDescription = err;
            }

            if (fd.additionalNotes?.trim()) {
                const err = this._sanitizeCheck(fd.additionalNotes, 'LONG_TEXT');
                if (err) errors.additionalNotes = err;
            }
        }

        this.fieldErrors = errors;
        const hasErrors  = Object.keys(errors).length > 0;

        if (hasErrors) {
            // eslint-disable-next-line @lwc/lwc/no-async-operation
            setTimeout(() => this._scrollToFirstError(errors), 0);
            return false;
        }

        this.hasError     = false;
        this.errorMessage = '';
        return true;
    }
}
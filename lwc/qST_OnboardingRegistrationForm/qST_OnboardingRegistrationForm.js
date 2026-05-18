import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

import submitLead from '@salesforce/apex/QST_OnboardingParterRegistrationLongForm.submitLead';
import getLeadPicklistValues from '@salesforce/apex/QST_OnboardingParterRegistrationLongForm.getLeadPicklistValues';
import getParentAccountOptions from '@salesforce/apex/QST_OnboardingParterRegistrationLongForm.getParentAccountOptions';
import getCountries from '@salesforce/apex/QST_OnboardingParterRegistrationLongForm.getCountries';
import getStatesByCountry from '@salesforce/apex/QST_OnboardingParterRegistrationLongForm.getStatesByCountry';

const UNSAFE_INPUT_PATTERN =
    /(<script\b[^>]*>|<\/script>|<[^>]+>|javascript:|onerror\s*=|onload\s*=|\b(select|insert|update|delete|drop|truncate|alter|exec|execute|union)\b|--|;)/i;

export default class QST_OnboardingRegistrationForm extends NavigationMixin(LightningElement) {
    @track section2Open = true;
    @track section3Open = true;
    @track isSubmitting = false;

    @track solutionDropdownOpen = false;
    @track motionDropdownOpen = false;
    @track geoDropdownOpen = false;

    @track parentOrganizationOptions = [];
    @track solutionAreaPicklistOptions = [];
    @track motionOfInterestPicklistOptions = [];
    @track geoServedPicklistOptions = [];
    @track heardAboutUsOptions = [];

    @track countries = [];
    @track filteredStates = [];
    @track isStateDisabled = true;

    _selectedCountryId = '';

    @track formData = {
        applicationStatus: 'Pending',
        companyName: '',
        accountWebsite: '',
        accountPhone: '',
        accountFax: '',
        annualRevenue: '',
        numberOfEmployees: '',
        preferredDistributor: '',
        isDistributor: '',
        solutionAreaOfInterest: [],
        motionOfInterest: [],
        geoServed: [],
        heardAboutUs: '',
        firstName: '',
        lastName: '',
        salutation: '',
        email: '',
        jobTitle: '',
        country: '',
        street: '',
        city: '',
        state: '',
        postalCode: '',
        phone: '',
        countryId: '',
        stateId: ''
    };

    @wire(CurrentPageReference)
    wiredPageRef(pageRef) {
        if (!pageRef?.state) return;

        const state = pageRef.state;

        this.formData = {
            ...this.formData,
            email: state.email ? decodeURIComponent(state.email) : this.formData.email,
            companyName: state.accountName ? decodeURIComponent(state.accountName) : this.formData.companyName,
            accountWebsite: state.website ? decodeURIComponent(state.website) : this.formData.accountWebsite,
            accountPhone: state.accountPhone ? decodeURIComponent(state.accountPhone) : this.formData.accountPhone,
            numberOfEmployees: state.numberOfEmployees ? decodeURIComponent(state.numberOfEmployees) : this.formData.numberOfEmployees
        };
    }

    @wire(getParentAccountOptions)
    wiredParentAccounts({ data, error }) {
        if (data) {
            this.parentOrganizationOptions = data;
        } else if (error) {
            this.showToast('Error', 'Unable to load parent organizations.', 'error');
        }
    }

    @wire(getLeadPicklistValues)
    wiredPicklistValues({ data, error }) {
        if (data) {
            this.solutionAreaPicklistOptions = data.solutionAreaOptions || [];
            this.motionOfInterestPicklistOptions = data.motionOfInterestOptions || [];
            this.geoServedPicklistOptions = data.geoServedOptions || [];
            this.heardAboutUsOptions = data.heardAboutUsOptions || [];
        } else if (error) {
            this.showToast('Error', 'Unable to load picklist values.', 'error');
        }
    }

    connectedCallback() {
        this.loadCountries();
    }

    async loadCountries() {
        try {
            const result = await getCountries();
            this.countries = (result || []).map(c => ({
                value: c.Id,
                label: c.Name,
                code: c.Country_Code__c
            }));
        } catch (e) {
            console.error('Country load error:', e);
            this.countries = [];
        }
    }

    async loadStates(countryId) {
        try {
            const result = await getStatesByCountry({ countryId });
            this.filteredStates = (result || []).map(s => ({
                value: s.Id,
                label: s.Name
            }));
            this.isStateDisabled = this.filteredStates.length === 0;
        } catch (e) {
            console.error('State load error:', e);
            this.filteredStates = [];
            this.isStateDisabled = true;
        }
    }

    async handleCountryChange(event) {
        const countryId = event.target.value;
        const selectedCountry = this.countries.find(c => c.value === countryId);

        this._selectedCountryId = countryId;
        this.filteredStates = [];
        this.isStateDisabled = true;

        this.formData = {
            ...this.formData,
            countryId,
            country: selectedCountry ? selectedCountry.label : '',
            stateId: '',
            state: ''
        };

        if (countryId) {
            await this.loadStates(countryId);
        }
    }

    handleStateChange(event) {
        const stateId = event.target.value;
        const selectedState = this.filteredStates.find(s => s.value === stateId);

        this.formData = {
            ...this.formData,
            stateId,
            state: selectedState ? selectedState.label : ''
        };
    }

    yesNoOptions = [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' }
    ];

    salutationOptions = [
        { label: 'Mr.', value: 'Mr.' },
        { label: 'Ms.', value: 'Ms.' },
        { label: 'Mrs.', value: 'Mrs.' },
        { label: 'Dr.', value: 'Dr.' }
    ];

    get showPreferredDistributor() {
        return this.formData.isDistributor === 'No';
    }

    get requiredFieldsStatus() {
        return [
            this.formData.companyName,
            this.formData.solutionAreaOfInterest,
            this.formData.firstName,
            this.formData.lastName,
            this.formData.email
        ];
    }

    get completedFieldCount() {
        return this.requiredFieldsStatus.filter(v => this.hasValue(v)).length;
    }

    get totalFieldCount() {
        return this.requiredFieldsStatus.length;
    }

    get progressPercent() {
        return this.totalFieldCount === 0
            ? 0
            : Math.round((this.completedFieldCount / this.totalFieldCount) * 100);
    }

    get progressText() {
        return this.progressPercent + '% Complete';
    }

    get progressStyle() {
        return 'width: ' + this.progressPercent + '%';
    }

    get isCompanySectionCompleted() {
        return this.hasValue(this.formData.companyName) &&
            this.hasValue(this.formData.solutionAreaOfInterest);
    }

    get isContactSectionCompleted() {
        return this.hasValue(this.formData.firstName) &&
            this.hasValue(this.formData.lastName) &&
            this.hasValue(this.formData.email);
    }

    get section2StatusText() {
        return this.isCompanySectionCompleted ? 'Completed' : 'Pending';
    }

    get section3StatusText() {
        return this.isContactSectionCompleted ? 'Completed' : 'Pending';
    }

    get section2BadgeClass() {
        return this.isCompanySectionCompleted
            ? 'section-badge completed-badge completed'
            : 'section-badge completed-badge pending';
    }

    get section3BadgeClass() {
        return this.isContactSectionCompleted
            ? 'section-badge completed-badge completed'
            : 'section-badge completed-badge pending';
    }

    get solutionAreaOptions() {
        const selected = this.formData.solutionAreaOfInterest || [];
        return this.solutionAreaPicklistOptions.map(opt => ({
            ...opt,
            checked: selected.includes(opt.value)
        }));
    }

    get motionOfInterestOptions() {
        const selected = this.formData.motionOfInterest || [];
        return this.motionOfInterestPicklistOptions.map(opt => ({
            ...opt,
            checked: selected.includes(opt.value)
        }));
    }

    get geoServedOptions() {
        const selected = this.formData.geoServed || [];
        return this.geoServedPicklistOptions.map(opt => ({
            ...opt,
            checked: selected.includes(opt.value)
        }));
    }

    get solutionAreaPlaceholder() {
        return this.formData.solutionAreaOfInterest.length
            ? `${this.formData.solutionAreaOfInterest.length} selected`
            : 'Select Solution Area';
    }

    get motionOfInterestPlaceholder() {
        return this.formData.motionOfInterest.length
            ? `${this.formData.motionOfInterest.length} selected`
            : 'Select Motion of Interest';
    }

    get geoServedPlaceholder() {
        return this.formData.geoServed.length
            ? `${this.formData.geoServed.length} selected`
            : 'Select Geo Served';
    }

    get solutionChevronClass() {
        return 'multi-chevron' + (this.solutionDropdownOpen ? ' multi-chevron-open' : '');
    }

    get motionChevronClass() {
        return 'multi-chevron' + (this.motionDropdownOpen ? ' multi-chevron-open' : '');
    }

    get geoChevronClass() {
        return 'multi-chevron' + (this.geoDropdownOpen ? ' multi-chevron-open' : '');
    }

    get section2Class() {
        return this.section2Open ? 'section-card section-open' : 'section-card';
    }

    get section3Class() {
        return this.section3Open ? 'section-card section-open' : 'section-card';
    }

    get section2DotClass() {
        return this.isCompanySectionCompleted ? 'section-dot dot-active' : 'section-dot';
    }

    get section3DotClass() {
        return this.isContactSectionCompleted ? 'section-dot dot-active' : 'section-dot';
    }

    get section2ChevronClass() {
        return this.section2Open ? 'section-chevron chevron-open' : 'section-chevron';
    }

    get section3ChevronClass() {
        return this.section3Open ? 'section-chevron chevron-open' : 'section-chevron';
    }

    toggleSection2() {
        this.section2Open = !this.section2Open;
    }

    toggleSection3() {
        this.section3Open = !this.section3Open;
    }

    toggleSolutionDropdown(event) {
        event.stopPropagation();
        this.solutionDropdownOpen = !this.solutionDropdownOpen;
        this.motionDropdownOpen = false;
        this.geoDropdownOpen = false;
    }

    toggleMotionDropdown(event) {
        event.stopPropagation();
        this.motionDropdownOpen = !this.motionDropdownOpen;
        this.solutionDropdownOpen = false;
        this.geoDropdownOpen = false;
    }

    toggleGeoDropdown(event) {
        event.stopPropagation();
        this.geoDropdownOpen = !this.geoDropdownOpen;
        this.solutionDropdownOpen = false;
        this.motionDropdownOpen = false;
    }

    handleInput(event) {
        const field = event.target.dataset.field;

        if (!field || field === 'email') {
            return;
        }

        let value = event.target.value;

        if (this.isPhoneLikeField(field)) {
            value = this.sanitizePhoneValue(value);
            event.target.value = value;
        }

        if (this.isNumberLikeField(field)) {
            value = this.sanitizeNumberValue(value);
            event.target.value = value;
        }

        if (this.isUnsafeText(value)) {
            event.target.value = this.formData[field] || '';
            this.showToast(
                'Invalid Input',
                'Script, HTML, or SQL-like input is not allowed.',
                'error'
            );
            return;
        }

        this.formData = {
            ...this.formData,
            [field]: value
        };
    }

    handleIsDistributorChange(event) {
        const value = event.target.value;

        this.formData = {
            ...this.formData,
            isDistributor: value,
            preferredDistributor: value === 'No' ? this.formData.preferredDistributor : ''
        };
    }

    handleSolutionChange(event) {
        this.updateMultiSelectValue('solutionAreaOfInterest', event);
    }

    handleMotionChange(event) {
        this.updateMultiSelectValue('motionOfInterest', event);
    }

    handleGeoChange(event) {
        this.updateMultiSelectValue('geoServed', event);
    }

    updateMultiSelectValue(field, event) {
        const value = event.target.value;
        let selected = [...(this.formData[field] || [])];

        if (event.target.checked) {
            if (!selected.includes(value)) {
                selected.push(value);
            }
        } else {
            selected = selected.filter(item => item !== value);
        }

        this.formData = {
            ...this.formData,
            [field]: selected
        };
    }

    async handleSubmit() {
        if (!this.validateForm()) {
            this.showToast(
                'Missing Required Fields',
                'Please complete Company Name, Solution Area of Interest, First Name, Last Name, and Email.',
                'error'
            );
            return;
        }

        if (!this.validatePhoneFields()) {
            this.showToast(
                'Invalid Phone/Fax',
                'Phone and Fax fields should contain only numbers, spaces, +, -, and parentheses.',
                'error'
            );
            return;
        }

        if (!this.validateUnsafeInputsBeforeSubmit()) {
            this.showToast(
                'Invalid Input',
                'Please remove script, HTML, or SQL-like input before submitting.',
                'error'
            );
            return;
        }

        this.isSubmitting = true;

        try {
            const result = await submitLead({
                requestDataJson: JSON.stringify(this.formData)
            });

            if (result?.success) {
                this.resetFormData();
                this.showToast('Success', result.message, 'success');
            } else {
                this.showToast('Error', result?.message || 'Unable to submit application.', 'error');
            }
        } catch (error) {
            this.showToast(
                'Error',
                error?.body?.message || 'Unexpected error while submitting application.',
                'error'
            );
        } finally {
            this.isSubmitting = false;
        }
    }

    validateForm() {
        return this.requiredFieldsStatus.every(v => this.hasValue(v));
    }

    hasValue(value) {
        if (Array.isArray(value)) {
            return value.length > 0;
        }

        return value !== null &&
            value !== undefined &&
            String(value).trim() !== '';
    }

    isPhoneLikeField(field) {
        return ['accountPhone', 'accountFax', 'phone'].includes(field);
    }

    sanitizePhoneValue(value) {
        return value ? String(value).replace(/[^0-9+\-\s()]/g, '') : '';
    }

    isValidPhoneValue(value) {
        if (!value) return true;
        return /^[0-9+\-\s()]+$/.test(String(value));
    }

    validatePhoneFields() {
        return ['accountPhone', 'accountFax', 'phone'].every(field =>
            this.isValidPhoneValue(this.formData[field])
        );
    }

    isNumberLikeField(field) {
        return ['annualRevenue', 'numberOfEmployees'].includes(field);
    }

    sanitizeNumberValue(value) {
        return value ? String(value).replace(/[^0-9.]/g, '') : '';
    }

    isUnsafeText(value) {
        if (value === null || value === undefined) {
            return false;
        }

        return UNSAFE_INPUT_PATTERN.test(String(value));
    }

    validateUnsafeInputsBeforeSubmit() {
        const fieldsToValidate = [
            'companyName',
            'accountWebsite',
            'accountPhone',
            'accountFax',
            'preferredDistributor',
            'heardAboutUs',
            'firstName',
            'lastName',
            'salutation',
            'jobTitle',
            'country',
            'street',
            'city',
            'state',
            'postalCode',
            'phone'
        ];

        return fieldsToValidate.every(field => !this.isUnsafeText(this.formData[field]));
    }

    resetFormData() {
        this.formData = {
            applicationStatus: 'Pending',
            companyName: '',
            accountWebsite: '',
            accountPhone: '',
            accountFax: '',
            annualRevenue: '',
            numberOfEmployees: '',
            preferredDistributor: '',
            isDistributor: '',
            solutionAreaOfInterest: [],
            motionOfInterest: [],
            geoServed: [],
            heardAboutUs: '',
            firstName: '',
            lastName: '',
            salutation: '',
            email: '',
            jobTitle: '',
            country: '',
            street: '',
            city: '',
            state: '',
            postalCode: '',
            phone: '',
            countryId: '',
            stateId: ''
        };

        this.filteredStates = [];
        this.isStateDisabled = true;
        this._selectedCountryId = '';

        this.solutionDropdownOpen = false;
        this.motionDropdownOpen = false;
        this.geoDropdownOpen = false;
    }

    handleBackNavigation() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'PartnerOnboarding__c'
            }
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant
        }));
    }
}
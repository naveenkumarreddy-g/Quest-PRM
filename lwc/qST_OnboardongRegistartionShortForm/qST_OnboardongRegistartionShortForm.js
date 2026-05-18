import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import submitDomainMatchLead from '@salesforce/apex/QST_OnboardingPartnerRegistrationForm.submitDomainMatchLead';
import getMatchedAccounts from '@salesforce/apex/QST_OnboardingPartnerRegistrationForm.getMatchedAccounts';
import getCountries from '@salesforce/apex/QST_OnboardingPartnerRegistrationForm.getCountries';
import getStatesByCountry from '@salesforce/apex/QST_OnboardingPartnerRegistrationForm.getStatesByCountry';

export default class QST_DomainMatchOnboarding extends NavigationMixin(LightningElement) {

    @track sectionAccountOpen = false;
    @track sectionContactOpen = false;
    @track isSubmitting = false;

    @track accountData = {
        accountName: '',
        numberOfEmployees: '',
        phone: '',
        website: '',
        description: '',
        websiteUrl: ''
    };

    @track countries = [];
    @track filteredStates = [];
    @track isStateDisabled = true;

    _selectedCountryId = '';

    @track formData = {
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

    @track matchedAccounts = [];
    @track selectedAccountId = '';

    @wire(CurrentPageReference)
    wiredPageRef(pageRef) {

        if (!pageRef || !pageRef.state) return;

        const state = pageRef.state;

        let emailValue = '';

        if (state.email) {
            try {
                emailValue = decodeURIComponent(
                    decodeURIComponent(state.email)
                ).trim().toLowerCase();

            } catch (e) {

                emailValue = decodeURIComponent(
                    state.email
                ).trim().toLowerCase();
            }
        }

        this.formData = {
            ...this.formData,
            email: emailValue
        };

        if (emailValue) {
            this.loadMatchedAccounts(emailValue);
        }
    }

    salutationOptions = [
        { label: 'Mr.', value: 'Mr.' },
        { label: 'Ms.', value: 'Ms.' },
        { label: 'Mrs.', value: 'Mrs.' },
        { label: 'Dr.', value: 'Dr.' }
    ];

    connectedCallback() {
        this.loadCountries();
    }

    async loadCountries() {

        try {

            const result = await getCountries();

            this.countries = result.map(c => ({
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

            this.filteredStates = result.map(s => ({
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

        const selectedCountry = this.countries.find(
            c => c.value === countryId
        );

        this._selectedCountryId = countryId;

        this.filteredStates = [];
        this.isStateDisabled = true;

        this.formData = {
            ...this.formData,
            countryId: countryId,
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

        const selectedState = this.filteredStates.find(
            s => s.value === stateId
        );

        this.formData = {
            ...this.formData,
            stateId: stateId,
            state: selectedState ? selectedState.label : ''
        };
    }

    get showAccountInfo() {
        return !!this.selectedAccountId;
    }

    get contactRequiredFields() {

        return [
            this.formData.firstName,
            this.formData.lastName,
            this.formData.email
        ];
    }

    get completedFieldCount() {

        return this.contactRequiredFields.filter((value) => {

            return value !== null &&
                value !== undefined &&
                String(value).trim() !== '';

        }).length;
    }

    get totalFieldCount() {
        return this.contactRequiredFields.length;
    }

    get progressPercent() {
        return Math.round(
            (this.completedFieldCount / this.totalFieldCount) * 100
        );
    }

    get progressText() {
        return this.progressPercent + '% Complete';
    }

    get progressStyle() {
        return 'width: ' + this.progressPercent + '%';
    }

    get completedSections() {

        let count = 1;

        if (this.isContactSectionCompleted) {
            count++;
        }

        return count;
    }

    get totalSections() {
        return 2;
    }

    get isContactSectionCompleted() {

        return this.contactRequiredFields.every((value) => {

            return value !== null &&
                value !== undefined &&
                String(value).trim() !== '';

        });
    }

    get sectionAccountClass() {
        return 'section-card' +
            (this.sectionAccountOpen ? ' section-open' : '');
    }

    get sectionContactClass() {

        const completeClass = this.isContactSectionCompleted
            ? ' section-complete'
            : '';

        return 'section-card' +
            (this.sectionContactOpen ? ' section-open' : '') +
            completeClass;
    }

    get sectionAccountDotClass() {
        return 'section-dot dot-active';
    }

    get sectionContactDotClass() {

        return 'section-dot' +
            (this.isContactSectionCompleted ? ' dot-complete' : '');
    }

    get sectionAccountChevronClass() {

        return 'section-chevron' +
            (this.sectionAccountOpen ? ' chevron-open' : '');
    }

    get sectionContactChevronClass() {

        return 'section-chevron' +
            (this.sectionContactOpen ? ' chevron-open' : '');
    }

    get accountBadgeClass() {
        return 'section-badge badge-matched';
    }

    get contactCompletedBadgeClass() {

        return 'section-badge ' +
            (this.isContactSectionCompleted
                ? 'badge-completed'
                : 'badge-pending');
    }

    toggleAccountSection() {
        this.sectionAccountOpen = !this.sectionAccountOpen;
    }

    toggleContactSection() {
        this.sectionContactOpen = !this.sectionContactOpen;
    }

    handleInput(event) {

        const field = event.target.dataset.field;

        if (!field) return;

        this.formData = {
            ...this.formData,
            [field]: event.target.value
        };
    }

    async loadMatchedAccounts(email) {

        try {

            const accounts = await getMatchedAccounts({
                email: email
            });

            this.matchedAccounts = accounts;

        } catch (error) {

            console.error(
                'Error loading matched accounts:',
                JSON.stringify(error)
            );
        }
    }

    handleAccountChange(event) {

        this.selectedAccountId = event.target.value;

        const selectedAccount = this.matchedAccounts.find(
            account => account.Id === this.selectedAccountId
        );

        if (selectedAccount) {

            this.accountData = {
                accountName: selectedAccount.Name,
                numberOfEmployees: selectedAccount.NumberOfEmployees,
                phone: selectedAccount.Phone,
                website: selectedAccount.Website,
                description: selectedAccount.Description || '—',
                websiteUrl: this.formatWebsiteUrl(
                    selectedAccount.Website
                )
            };
        }
    }

    formatWebsiteUrl(website) {

        if (!website) return '#';

        return website.startsWith('http')
            ? website
            : `https://${website}`;
    }

    async handleSubmit() {

        if (!this.validateForm()) {
            return;
        }

        this.isSubmitting = true;

        const requestData = {
            firstName: this.formData.firstName,
            lastName: this.formData.lastName,
            salutation: this.formData.salutation,
            email: this.formData.email,
            jobTitle: this.formData.jobTitle,
            country: this.formData.country,
            street: this.formData.street,
            city: this.formData.city,
            state: this.formData.state,
            postalCode: this.formData.postalCode,
            phone: this.formData.phone,
            selectedAccountId: this.selectedAccountId,
            stateId: this.formData.stateId,
            countryId: this.formData.countryId
        };

        try {

            const result = await submitDomainMatchLead({
                requestDataJson: JSON.stringify(requestData)
            });

            if (result?.success) {

                const existingEmail = this.formData.email;

                this.resetForm(existingEmail);

                this.showToast(
                    'Success',
                    result?.message ||
                    'Application submitted successfully.',
                    'success'
                );

            } else {

                this.showToast(
                    'Error',
                    result?.message ||
                    'Unable to submit application.',
                    'error'
                );
            }

        } catch (error) {

            this.showToast(
                'Error',
                error?.body?.message ||
                'Unexpected error while submitting application.',
                'error'
            );

        } finally {

            this.isSubmitting = false;
        }
    }

    resetForm(existingEmail) {

        this.formData = {
            firstName: '',
            lastName: '',
            salutation: '',
            email: existingEmail,
            jobTitle: '',
            country: '',
            countryId: '',
            street: '',
            city: '',
            state: '',
            stateId: '',
            postalCode: '',
            phone: ''
        };

        this.selectedAccountId = '';

        this.accountData = {
            accountName: '',
            numberOfEmployees: '',
            phone: '',
            website: '',
            description: '',
            websiteUrl: ''
        };

        this.filteredStates = [];
        this.isStateDisabled = true;
        this._selectedCountryId = '';

        this.sectionAccountOpen = false;
        this.sectionContactOpen = false;
    }

    validateForm() {

        const requiredFields = [
            'firstName',
            'lastName',
            'email'
        ];

        const missingFields = requiredFields.filter((field) => {
            return !this.formData[field];
        });

        if (missingFields.length > 0) {

            this.showToast(
                'Missing Required Fields',
                'Please fill all required fields.',
                'error'
            );

            return false;
        }

        if (!this.selectedAccountId) {

            this.showToast(
                'Missing Company',
                'Please select a company.',
                'error'
            );

            return false;
        }

        return true;
    }

    showToast(title, message, variant) {

        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

    handleBackNavigation() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'PartnerOnboarding__c'
            }
        });
    }
}
import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import validateEmailForRegistration from '@salesforce/apex/QST_EmailValidationCheck.validateEmailForRegistration';

const STATE = {
    EMAIL_INPUT: 'EMAIL_INPUT',
    ALREADY_APPLIED: 'ALREADY_APPLIED',
    ERROR: 'ERROR'
};

const SCENARIO = {
    NEW_PARTNER: 'NEW_PARTNER',
    EXISTING_COMPANY: 'EXISTING_COMPANY',
    EXISTING_CONTACT: 'EXISTING_CONTACT'
};

// Strict email validation
const EMAIL_REGEX = /^[A-Za-z0-9](?:[A-Za-z0-9._-]*[A-Za-z0-9])?@[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?\.[A-Za-z]{2,}$/;

export default class QST_EmailValidationPage extends NavigationMixin(LightningElement) {

    @track email = '';
    @track currentState = STATE.EMAIL_INPUT;
    @track isLoading = false;
    @track inputErrorMessage = '';

    get showEmailStep() {
        return this.currentState === STATE.EMAIL_INPUT;
    }

    get showAlreadyApplied() {
        return this.currentState === STATE.ALREADY_APPLIED;
    }

    get showError() {
        return this.currentState === STATE.ERROR;
    }

    get hasInputError() {
        return !!this.inputErrorMessage;
    }

    get emailDomain() {
        const idx = this.email.lastIndexOf('@');
        return idx !== -1 ? this.email.substring(idx + 1) : '';
    }

    handleEmailChange(event) {
        this.email = event.target.value.trim();

        if (this.inputErrorMessage) {
            this.inputErrorMessage = '';
        }
    }

    handleKeyDown(event) {
        if (event.key === 'Enter') {
            this.handleCheckEmail();
        }
    }

    async handleCheckEmail() {
        if (!this.validateEmail()) {
            return;
        }

        this.isLoading = true;
        this.inputErrorMessage = '';

        try {
            const result = await validateEmailForRegistration({
                email: this.email
            });

            if (!result || !result.registrationType) {
                this.currentState = STATE.ERROR;
                return;
            }

            if (result.registrationType === SCENARIO.EXISTING_CONTACT) {
                this.currentState = STATE.ALREADY_APPLIED;
                return;
            }

            if (result.registrationType === SCENARIO.EXISTING_COMPANY) {
                this.navigateToExistingPartnerOnboarding(result);
                return;
            }

            if (result.registrationType === SCENARIO.NEW_PARTNER) {
                this.navigateToNewPartnerOnboarding();
                return;
            }

            this.currentState = STATE.ERROR;

        } catch (error) {
            console.error('Email validation error:', error);
            this.currentState = STATE.ERROR;
        } finally {
            this.isLoading = false;
        }
    }

    navigateToNewPartnerOnboarding() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'Partner_Registration__c'
            },
            state: {
                email: encodeURIComponent(this.email)
            }
        });
    }

    navigateToExistingPartnerOnboarding(result) {
        const accountData = result.accountData || {};

        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'Existing_Partner_Onboarding__c'
            },
            state: {
                email: encodeURIComponent(this.email),
                accountId: accountData.accountId || '',
                accountName: encodeURIComponent(accountData.accountName || ''),
                website: encodeURIComponent(accountData.website || '')
            }
        });
    }

    handleTryDifferentEmail() {
        this.email = '';
        this.inputErrorMessage = '';
        this.currentState = STATE.EMAIL_INPUT;
    }

    validateEmail() {
        if (!this.email) {
            this.inputErrorMessage = 'Please enter your work email address.';
            return false;
        }

        if (!EMAIL_REGEX.test(this.email)) {
            this.inputErrorMessage = 'Please enter a valid work email address.';
            return false;
        }

        return true;
    }
}
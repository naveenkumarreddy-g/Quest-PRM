import { LightningElement, wire, track } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import Id from '@salesforce/user/Id';
import IS_GUEST from '@salesforce/user/isGuest';
import NAME_FIELD from '@salesforce/schema/User.Name';
import CONTACT_NAME_FIELD from '@salesforce/schema/User.Contact.Name';

// Static data — replace with @wire / apex when ready
const PARTNER_TIER   = 'Build · Sell Partner';
const RENEWAL_DATE   = 'September 15, 2026';

export default class Qst_welcomeBanner extends LightningElement {

    @track contactName = '';

    isGuest = IS_GUEST;

    userId = Id;

    /* ── Fetch current user record ── */
    @wire(getRecord, {
        recordId: '$userId',
        fields: [NAME_FIELD, CONTACT_NAME_FIELD]
    })
    wiredUser({ data, error }) {
        if (data) {
            // Prefer Contact Name; fall back to User Name
            const contactName = getFieldValue(data, CONTACT_NAME_FIELD);
            const userName    = getFieldValue(data, NAME_FIELD);
            this.contactName  = contactName || userName || '';
        } else if (error) {
            console.error('qst_welcomeBanner – user fetch error:', error);
        }
    }

    /* ── Computed label ── */
    get greeting() {
        return this.contactName
            ? `Welcome back, ${this.contactName}`
            : 'Welcome back';
    }

    /* ── Static (replace later) ── */
    get partnerTier()   { return PARTNER_TIER;   }
    get renewalDate()   { return `Your next renewal: ${RENEWAL_DATE}`; }

    /* ── Visibility guard ── */
    get shouldRender()  { return !this.isGuest; }
}
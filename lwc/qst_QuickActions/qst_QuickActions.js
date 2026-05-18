import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class QstQuickActions extends NavigationMixin(LightningElement) {

    // Button 1
    @api button1Label = 'Register a Deal';
    @api button1Url = '';

    // Button 2
    @api button2Label = 'Submit MDF Request';
    @api button2Url = '';

    // Button 3
    @api button3Label = 'Contact Support';
    @api button3SubLabel = 'Cases & AI Assistant';
    @api button3Url = '';

    /**
     * MAIN NAVIGATION HANDLER
     */
    handleNavigation(url) {
        if (!url || url.trim() === '' || url === '#') {
            return;
        }

        const trimmed = url.trim();

        // ✅ External URLs
        if (
            trimmed.startsWith('http://') ||
            trimmed.startsWith('https://')
        ) {
            window.open(trimmed, '_blank');
            return;
        }

        // ✅ Email / Phone
        if (
            trimmed.startsWith('mailto:') ||
            trimmed.startsWith('tel:')
        ) {
            window.location.href = trimmed;
            return;
        }

        // ✅ Internal Experience Cloud Page (BEST PRACTICE)
        // If user gives: deal-registration-flow
        if (!trimmed.startsWith('/')) {
            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: trimmed
                }
            });
            return;
        }

        // ✅ Internal URL path (/s/page or anything starting with /)
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: trimmed
            }
        });
    }

    // Button Click Handlers
    handleClick1() {
        this.handleNavigation(this.button1Url);
    }

    handleClick2() {
        this.handleNavigation(this.button2Url);
    }

    handleClick3() {
        this.handleNavigation(this.button3Url);
    }

    // Visibility
    get showButton1() {
        return !!this.button1Label;
    }

    get showButton2() {
        return !!this.button2Label;
    }

    get showButton3() {
        return !!this.button3Label;
    }
}
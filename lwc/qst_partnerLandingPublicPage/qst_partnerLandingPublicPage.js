import { LightningElement, api } from 'lwc';

export default class Qst_partnerLandingPublicPage extends LightningElement {

    /**
     * Banner image URL — set this from Experience Builder
     * or pass in a CMS / Asset Library URL directly.
     * Defaults to empty string so no broken image appears.
     */
    @api bannerImageUrl = '/QuestPRM/file-asset/Quest_logo_white?v=1';

    /**
     * Create / Win / Expand lifecycle cards data.
     */
    lifecycleCards = [
        { label: 'Create', sub: 'Solution-ready resources' },
        { label: 'Win',    sub: 'Co-sell and marketplace motion' },
        { label: 'Expand', sub: 'Support-led customer value' }
    ];

    /**
     * CTA Handlers — update the navigation URLs to match your
     * Experience Cloud site pages or Community URLs.
     */
    handleJoinPartner() {
        window.location.href = '/partner-registration';
    }

    handleLogin() {
        window.location.href = '/login';
    }
}
import { LightningElement, track } from 'lwc';
import { loadScript, loadStyle } from 'lightning/platformResourceLoader';
import { CurrentPageReference } from 'lightning/navigation';
import { wire } from 'lwc';
import LEAFLET from '@salesforce/resourceUrl/LeafletJS';

import getPartnerAccount from '@salesforce/apex/Quest_HandlePartnerLocatorPage.getPartnerAccount';

// ─────────────────────────────────────────────────────────────────────────────
// Same Static Resource path as Quest_Partner_Locator
// ZIP layout: dist/leaflet.js, dist/leaflet.css, dist/images/...
// ─────────────────────────────────────────────────────────────────────────────
const LEAFLET_BASE = LEAFLET + '/dist';

// Nominatim geocoding — same as Partner Locator, no API key required
// CSP: Add https://nominatim.openstreetmap.org to Trusted Sites (connect-src)
const NOMINATIM_URL = 'https://nominatim.openstreetmap.org/search';

// Maps tier names → badge CSS classes (identical to Partner Locator)
const TIER_CLASS_MAP = {
    'Platinum +':    'tier-badge tier-platinum-plus',
    'Platinum':      'tier-badge tier-platinum',
    'Gold +':        'tier-badge tier-gold-plus',
    'Gold':          'tier-badge tier-gold',
    'Silver +':      'tier-badge tier-silver-plus',
    'Silver':        'tier-badge tier-silver',
    'Distributor':   'tier-badge tier-distributor',
    'Distributor +': 'tier-badge tier-distributor',
};

export default class Quest_Partner_Directory extends LightningElement {

    /* ── Data ── */
    @track partnerAccount = null;
    accountId;
    video = false;
    videoUrl;

    /* ── UI State ── */
    isGeocoding = false;

    /* ── Map internals — identical pattern to Quest_Partner_Locator ── */
    _map           = null;
    _marker        = null;
    _leafletLoaded = false;
    _leafletReady  = false;
    _mapContainer  = null;
    _pendingAccount = null;
    _geocodeCache  = {};

    /* ── Computed from partnerAccount ── */
    get partnerInitials() {
        if (!this.partnerAccount) return '??';
        const words = (this.partnerAccount.Name || '').split(' ').filter(Boolean);
        return words.length >= 2
            ? (words[0][0] + words[1][0]).toUpperCase()
            : (this.partnerAccount.Name || '??').substring(0, 2).toUpperCase();
    }

    get tierBadgeClass() {
        if (!this.partnerAccount) return 'tier-badge tier-default';
        const tierKey = (this.partnerAccount.Partner_Tier__c || '').trim();
        return TIER_CLASS_MAP[tierKey] || 'tier-badge tier-default';
    }

    get solutionTags() {
        if (!this.partnerAccount || !this.partnerAccount.Solutions__c) return [];
        return this.partnerAccount.Solutions__c
            .split(';')
            .map(s => s.trim())
            .filter(Boolean);
    }

    get servicesTags() {
        if (!this.partnerAccount || !this.partnerAccount.Services__c) return [];
        return this.partnerAccount.Services__c
            .split(';')
            .map(s => s.trim())
            .filter(Boolean);
    }

    /* ════════════════════════════════════════════
       WIRE: current page reference → account id
       ════════════════════════════════════════════ */
    @wire(CurrentPageReference)
    currentPageReference;

    /* ════════════════════════════════════════════
       LIFECYCLE
       ════════════════════════════════════════════ */
    connectedCallback() {
        console.log('[PartnerDirectory] connectedCallback');
        console.log('[PartnerDirectory] LEAFLET_BASE:', LEAFLET_BASE);

        this.accountId = this.currentPageReference
            ? this.currentPageReference.attributes.recordId
            : null;

        console.log('[PartnerDirectory] accountId:', this.accountId);

        getPartnerAccount({ accountId: this.accountId })
            .then(result => {
                console.log('[PartnerDirectory] getPartnerAccount returned:', result.Name);
                this.partnerAccount = result;

                if (result.Partner_Detail_Video__c) {
                    this.videoUrl = result.Partner_Detail_Video__c;
                    this.video = true;
                } else {
                    this.video = false;
                }

                // Attempt to pin the map. If Leaflet isn't ready yet, store as pending.
                if (this._leafletReady && this._map) {
                    this._geocodeAndPin(result);
                } else {
                    this._pendingAccount = result;
                }
            })
            .catch(error => {
                this.partnerAccount = null;
                console.error('[PartnerDirectory] getPartnerAccount error:', error);
            });
    }

    renderedCallback() {
        // Grab the map container once it's in the DOM
        if (!this._mapContainer) {
            this._mapContainer = this.template.querySelector('.pd-map-container');
            console.log('[PartnerDirectory] renderedCallback container:', this._mapContainer);
        }

        if (!this._mapContainer) return;

        // Load Leaflet only once — same pattern as Partner Locator
        if (!this._leafletLoaded) {
            console.log('[PartnerDirectory] Loading Leaflet resources');
            this._leafletLoaded = true;

            Promise.all([
                loadStyle(this,  LEAFLET_BASE + '/leaflet.css'),
                loadScript(this, LEAFLET_BASE + '/leaflet.js')
            ])
            .then(() => {
                console.log('[PartnerDirectory] Leaflet loaded. window.L:', !!window.L);
                this._leafletReady = true;
                setTimeout(() => this._initMap(), 500);
            })
            .catch(error => {
                console.error('[PartnerDirectory] Leaflet load error:', error);
            });
        }
    }

    /* ════════════════════════════════════════════
       MAP INITIALISATION — identical to Partner Locator pattern
       ════════════════════════════════════════════ */
    _initMap() {
        console.log('[PartnerDirectory] _initMap called');

        if (!this._leafletReady || !window.L) {
            console.warn('[PartnerDirectory] _initMap aborted — Leaflet not ready');
            return;
        }

        const container = this._mapContainer;
        if (!container) {
            console.warn('[PartnerDirectory] _initMap aborted — container not found');
            return;
        }

        if (this._map) {
            console.log('[PartnerDirectory] Map already initialised');
            return;
        }

        container.style.height    = '100%';
        container.style.minHeight = '420px';

        // Fix Leaflet icon paths → Static Resource (same ZIP layout as Locator)
        window.L.Icon.Default.mergeOptions({
            iconRetinaUrl: LEAFLET_BASE + '/images/marker-icon-2x.png',
            iconUrl:       LEAFLET_BASE + '/images/marker-icon.png',
            shadowUrl:     LEAFLET_BASE + '/images/marker-shadow.png',
        });

        console.log('[PartnerDirectory] Initialising Leaflet map');
        this._map = window.L.map(container, {
            center:             [20, 0],
            zoom:               2,
            zoomControl:        true,
            attributionControl: true
        });

        window.L.tileLayer(
            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            {
                attribution: '© OpenStreetMap contributors',
                maxZoom: 18
            }
        ).addTo(this._map);

        console.log('[PartnerDirectory] Tile layer added');

        // eslint-disable-next-line @lwc/lwc/no-async-operation
        setTimeout(() => {
            if (this._map) {
                this._map.invalidateSize();
                console.log('[PartnerDirectory] invalidateSize() called');
            }
        }, 100);

        // Flush pending account if data arrived before Leaflet was ready
        if (this._pendingAccount) {
            console.log('[PartnerDirectory] Flushing pending account to map');
            this._geocodeAndPin(this._pendingAccount);
            this._pendingAccount = null;
        }
    }

    /* ════════════════════════════════════════════
       GEOCODE + PIN — uses same Nominatim approach
       ════════════════════════════════════════════ */
    _geocodeAndPin(acc) {
        if (!this._map) {
            console.warn('[PartnerDirectory] Map not ready, storing as pending');
            this._pendingAccount = acc;
            return;
        }

        const address = [
            acc.BillingStreet,
            acc.BillingCity,
            acc.BillingState,
            acc.BillingPostalCode,
            acc.BillingCountry
        ].filter(Boolean).join(', ');

        if (!address) {
            console.warn('[PartnerDirectory] No address data on account:', acc.Name);
            return;
        }

        // Use cache if available
        if (this._geocodeCache[address]) {
            const { lat, lng } = this._geocodeCache[address];
            this._placeMarker(acc, lat, lng);
            return;
        }

        console.log('[PartnerDirectory] Geocoding:', address);
        this.isGeocoding = true;

        const params = new URLSearchParams({
            q:      address,
            format: 'json',
            limit:  '1'
        });

        fetch(`${NOMINATIM_URL}?${params}`, {
            headers: {
                'Accept-Language': 'en',
                'User-Agent': 'QuestPartnerDirectory/1.0'
            }
        })
        .then(res => res.json())
        .then(data => {
            if (data && data.length > 0) {
                const lat = parseFloat(data[0].lat);
                const lng = parseFloat(data[0].lon);
                console.log('[PartnerDirectory] Geocoded', acc.Name, '→', lat, lng);
                this._geocodeCache[address] = { lat, lng };
                this._placeMarker(acc, lat, lng);
            } else {
                console.warn('[PartnerDirectory] No geocode result for:', address);
            }
        })
        .catch(err => {
            console.error('[PartnerDirectory] Geocode error for:', address, err);
            console.error('[PartnerDirectory] Ensure https://nominatim.openstreetmap.org is in CSP Trusted Sites');
        })
        .finally(() => {
            this.isGeocoding = false;
        });
    }

    _placeMarker(acc, lat, lng) {
        if (!this._map) return;

        // Remove existing marker if any
        if (this._marker) {
            this._map.removeLayer(this._marker);
            this._marker = null;
        }

        console.log('[PartnerDirectory] Placing marker for', acc.Name, 'at', lat, lng);

        // Custom circular pin — same style as Partner Locator
        const icon = window.L.divIcon({
            className: '',
            html: `<div style="
                width: 18px;
                height: 18px;
                background: #016a9c;
                border: 2.5px solid #ffffff;
                border-radius: 50%;
                box-shadow: 0 2px 8px rgba(0,0,0,0.45);
                cursor: default;
            "></div>`,
            iconSize:    [18, 18],
            iconAnchor:  [9, 9],
            popupAnchor: [0, -14]
        });

        const city    = acc.BillingCity    || '';
        const state   = acc.BillingState   || '';
        const country = acc.BillingCountry || '';
        const loc     = [city, state, country].filter(Boolean).join(', ');
        const tier    = acc.Partner_Tier__c || '';

        this._marker = window.L.marker([lat, lng], { icon, title: acc.Name });

        this._marker.bindPopup(`
            <div style="
                font-family: 'Open Sans', sans-serif;
                min-width: 180px;
                padding: 6px 4px 4px;
                line-height: 1.4;
            ">
                <div style="font-size:13px;font-weight:700;color:#0d1f2d;margin-bottom:5px;">
                    ${acc.Name || ''}
                </div>
                <div style="font-size:12px;color:#6b7a8d;margin-bottom:4px;">${loc}</div>
                <div style="font-size:11px;font-weight:600;color:#016a9c;">${tier}</div>
            </div>`, { maxWidth: 240 }
        );

        this._marker.addTo(this._map);

        // Zoom to the partner's location
        this._map.setView([lat, lng], 12);
        console.log('[PartnerDirectory] Map zoomed to partner location');
    }

    /* ════════════════════════════════════════════
       CONTACT MODAL
       ════════════════════════════════════════════ */
    showModal() {
        const modal   = this.template.querySelector('.pd-modal-wrap');
        const overlay = this.template.querySelector('.pd-overlay');
        if (modal)   modal.classList.add('pd-modal-active');
        if (overlay) overlay.classList.add('pd-overlay-active');
    }

    hideModal() {
        const modal   = this.template.querySelector('.pd-modal-wrap');
        const overlay = this.template.querySelector('.pd-overlay');
        if (modal)   modal.classList.remove('pd-modal-active');
        if (overlay) overlay.classList.remove('pd-overlay-active');
    }

    /* ════════════════════════════════════════════
       VIDEO MODAL
       ════════════════════════════════════════════ */
    showVideoModal() {
        const modal   = this.template.querySelector('.pd-video-modal-wrap');
        const overlay = this.template.querySelector('.pd-video-overlay');
        if (modal)   modal.classList.add('pd-modal-active');
        if (overlay) overlay.classList.add('pd-overlay-active');
        document.body.style.overflow = 'hidden';
    }

    hideVideoModal() {
        const modal   = this.template.querySelector('.pd-video-modal-wrap');
        const overlay = this.template.querySelector('.pd-video-overlay');
        if (modal)   modal.classList.remove('pd-modal-active');
        if (overlay) overlay.classList.remove('pd-overlay-active');
        document.body.style.overflow = 'auto';
    }

    /* ════════════════════════════════════════════
       FORM HANDLER (placeholder — wire up as needed)
       ════════════════════════════════════════════ */
    handleChange(event) {
        console.log('[PartnerDirectory] handleChange:', event.target.name, event.target.value);
    }
}
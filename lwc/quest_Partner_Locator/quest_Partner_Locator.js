import { LightningElement, track } from 'lwc';
import { loadScript, loadStyle } from 'lightning/platformResourceLoader';
import LEAFLET from '@salesforce/resourceUrl/LeafletJS';

// ─────────────────────────────────────────────────────────────────────────────
// Your ZIP structure: dist/leaflet.js, dist/leaflet.css, dist/images/...
// Static Resource name: LeafletJS
// Correct base path  : LeafletJS/dist
// DO NOT add Leaflet via Head Markup CDN tags — use ONLY this Static Resource.
// ─────────────────────────────────────────────────────────────────────────────
const LEAFLET_BASE = LEAFLET + '/dist';

import getAllPartnerAccounts from '@salesforce/apex/Quest_HandlePartnerLocatorPage.getPartnerAccounts';
import getFilteredAccounts from '@salesforce/apex/Quest_HandlePartnerLocatorPage.getFilteredAccounts';
import getPartnerAcountsBasedOnTypeAndCountry from '@salesforce/apex/Quest_HandlePartnerLocatorPage.getPartnerAcountsBasedOnTypeAndCountry';
import getNumberofAccountCatagories from '@salesforce/apex/Quest_HandlePartnerLocatorPage.getNumberofAccountCatagories';
import getCountryPicklistValues from '@salesforce/apex/Quest_HandlePartnerLocatorPage.getCountryPicklistValues';

// ── NEW: import to fetch Partner Motions from Lead ──────────────────────────
import getPartnerMotions from '@salesforce/apex/Quest_HandlePartnerLocatorPage.getPartnerMotions';

import Partner_Tier from '@salesforce/label/c.Partner_Site_Partner_locator_Partner_Tier';
import Partner_Select_Region from "@salesforce/label/c.Partner_Site_Partner_locator_Select_Location_Region";
import Partner_Locator_PartnerDetails from "@salesforce/label/c.Partner_Site_Partner_Locator_Partner_Details";
import Company_Name from '@salesforce/label/c.Partner_Site_Partner_locator_Company_Name';
import Sort_By from '@salesforce/label/c.Partner_Site_Partner_locator_Sort_By_Partner_Tier';
import Partners from '@salesforce/label/c.Partner_Site_Partner_locator_Partners';
import Region from '@salesforce/label/c.Partner_Site_Partner_Locator_Regions';
import Solution from '@salesforce/label/c.Partner_Site_Partner_Locator_Solution';
import Services from '@salesforce/label/c.Partner_Site_Partner_Detail_Services';

// Nominatim geocoding — free, no API key needed
// CSP: Add https://nominatim.openstreetmap.org to Trusted Sites (connect-src)
const NOMINATIM_URL = 'https://nominatim.openstreetmap.org/search';

// Nominatim rate limit: 1 request per second
const GEOCODE_DELAY_MS = 1100;

export default class Quest_Partner_Locator extends LightningElement {

    /* ── Data ── */
    @track partnerAccounts = [];
    @track filters         = [];
    @track countries       = [];
    @track numberofAccountCatagories = null;
    @track solutionCounts = {};
    @track serviceCounts  = {};
    @track regionCounts   = {};
    @track tierCounts     = {};
    _mapContainer = null;

    // ── NEW: map of partnerAccountId → Partner Motions label ────────────────
    _partnerMotionsMap = {};

    /* ── UI State ── */
    totalPartners        = 0;
    searchVariable       = '';
    activeSortLink       = 'partner-tier';
    pageSize             = 8;
    currentPage          = 1;
    totalPages           = 1;
    prevbtnActive        = false;
    nxtbtnActive         = true;
    noRecordsFound       = false;
    showMoreSolutions    = false;
    showMoreServices     = false;
    isGeocoding          = false;
    highlightedAccountId = null;

    /* ── Dynamic chips ── */
    @track dynamicChips    = [];
    @track activeChipValues = [];

    /* ── Map internals ── */
    _map             = null;
    _markers         = [];
    _leafletLoaded   = false;
    _leafletReady    = false;
    _pendingAccounts = null;
    _geocodeCache    = {};
    _geocodeQueue    = [];
    _geocodeRunning  = false;

    /* ── Labels ── */
    labels = {
        Partner_Tier:                   Partner_Tier,
        Partner_Select_Region:          Partner_Select_Region,
        Partner_Locator_PartnerDetails: Partner_Locator_PartnerDetails,
        Company_Name:                   Company_Name,
        Sort_By:                        Sort_By,
        Partners:                       Partners,
        Region:                         Region,
        Solution:                       Solution,
        Services:                       Services
    };

    /* ════════════════════════════════════════════
       GETTERS
       ════════════════════════════════════════════ */

    get hasDynamicChips() {
        return this.dynamicChips.length > 0;
    }

    get allFilterChips() {
        return this.dynamicChips.map(chip => ({
            ...chip,
            cssClass: this.activeChipValues.includes(chip.value) ? 'chip-active' : 'chip'
        }));
    }

    get paginatedAccounts() {
        const start = (this.currentPage - 1) * this.pageSize;
        const slice = this.partnerAccounts.slice(start, start + this.pageSize);
        return slice.map(acc => this._enrichAccount(acc));
    }

    get recordRange() {
        if (!this.partnerAccounts.length) return '0';
        const start = (this.currentPage - 1) * this.pageSize + 1;
        const end   = Math.min(this.currentPage * this.pageSize, this.partnerAccounts.length);
        return `${start}–${end}`;
    }

    /* ════════════════════════════════════════════
       LIFECYCLE
       ════════════════════════════════════════════ */

    connectedCallback() {
        console.log('[PartnerLocator] connectedCallback fired');
        console.log('[PartnerLocator] LEAFLET static resource URL:', LEAFLET);
        console.log('[PartnerLocator] LEAFLET_BASE path:', LEAFLET_BASE);
        this.fetchCountries();

        // ── NEW: fetch partner motions first, then load accounts ────────────
        this._fetchPartnerMotions();

        this.getFilteredAccountFromCRM(
            this.filters, this.activeSortLink,
            '', '', this.searchVariable
        );
    }

    renderedCallback() {
        if (!this._mapContainer) {
            this._mapContainer =
                this.template.querySelector('.partner-map-container');

            console.log(
                '[PartnerLocator] renderedCallback container:',
                this._mapContainer
            );
        }

        // wait until container exists
        if (!this._mapContainer) {
            return;
        }

        // load leaflet only once
        if (!this._leafletLoaded) {

            console.log('[PartnerLocator] Loading Leaflet resources');

            this._leafletLoaded = true;

            Promise.all([
                loadStyle(this, LEAFLET_BASE + '/leaflet.css'),
                loadScript(this, LEAFLET_BASE + '/leaflet.js')
            ])
            .then(() => {

                console.log('[PartnerLocator] Leaflet loaded');

                this._leafletReady = true;

                setTimeout(() => {
                    this._initMap();
                }, 500);

            })
            .catch(error => {
                console.error(
                    '[PartnerLocator] Leaflet load error',
                    error
                );
            });
        }
    }

    /* ════════════════════════════════════════════
       NEW: FETCH PARTNER MOTIONS FROM LEAD
       ════════════════════════════════════════════ */

    _fetchPartnerMotions() {
        console.log('[PartnerLocator] _fetchPartnerMotions called');
        getPartnerMotions()
            .then(result => {
                console.log('[PartnerLocator] getPartnerMotions returned', result ? result.length : 0, 'records');
                const motionsMap = {};
                if (result) {
                    result.forEach(lead => {
                        // partnerAccountId is a lookup relation field on Lead → Account
                        const accountId = lead.partnerAccountId;
                        const motions   = lead.QST_PRM_Partner_Motions__c;
                        if (accountId && motions) {
                            // Build a readable label: semicolon-separated → " · " separated
                            motionsMap[accountId] = motions
                                .split(';')
                                .map(m => m.trim())
                                .filter(Boolean)
                                .join(' · ');
                        }
                    });
                }
                this._partnerMotionsMap = motionsMap;
                console.log('[PartnerLocator] _partnerMotionsMap built with', Object.keys(motionsMap).length, 'entries');
            })
            .catch(error => {
                console.error('[PartnerLocator] getPartnerMotions error:', error);
            });
    }

    /* ════════════════════════════════════════════
       LEAFLET LOADING — via Salesforce Static Resource
       ════════════════════════════════════════════ */

    _loadLeafletFromStaticResource() {
        console.log('[PartnerLocator] _loadLeafletFromStaticResource start');
        console.log('[PartnerLocator] Loading CSS:', LEAFLET_BASE + '/leaflet.css');
        console.log('[PartnerLocator] Loading JS :', LEAFLET_BASE + '/leaflet.js');

        Promise.all([
            loadStyle(this,  LEAFLET_BASE + '/leaflet.css'),
            loadScript(this, LEAFLET_BASE + '/leaflet.js')
        ])
        .then(() => {
            console.log('[PartnerLocator] Leaflet CSS + JS loaded successfully from Static Resource');
            console.log('[PartnerLocator] window.L available:', !!window.L);
            this._leafletReady = true;
            this._initMap();
        })
        .catch(error => {
            console.error('[PartnerLocator] FAILED to load Leaflet from Static Resource:', error);
            console.error('[PartnerLocator] Troubleshooting checklist:');
            console.error('  1. Static Resource name must be exactly "LeafletJS" (case-sensitive)');
            console.error('  2. ZIP must contain dist/leaflet.js and dist/leaflet.css at the root');
            console.error('  3. Remove any <link>/<script> Leaflet CDN tags from Head Markup in Experience Builder');
            console.error('  4. Static Resource cache control should be "Public"');
        });
    }

    /* ════════════════════════════════════════════
       MAP INITIALISATION
       ════════════════════════════════════════════ */

    _initMap() {
        console.log('[PartnerLocator] _initMap called');
        console.log('[PartnerLocator] _leafletReady:', this._leafletReady, '| window.L:', !!window.L);

        if (!this._leafletReady || !window.L) {
            console.warn('[PartnerLocator] _initMap aborted — Leaflet not ready yet');
            return;
        }

        const container = this._mapContainer;
        console.log('[PartnerLocator] Map container element:', container);
        console.log('[PartnerLocator] Container dimensions:', container ? `${container.offsetWidth}x${container.offsetHeight}` : 'N/A');

        if (!container) {
            console.warn('[PartnerLocator] _initMap aborted — #partner-map container not found in DOM');
            return;
        }
        if (this._map) {
            console.log('[PartnerLocator] _initMap skipped — map already initialised');
            return;
        }

        container.style.height    = '100%';
        container.style.minHeight = '500px';

        console.log('[PartnerLocator] Setting Leaflet icon paths to:', LEAFLET_BASE + '/images/');
        window.L.Icon.Default.mergeOptions({
            iconRetinaUrl: LEAFLET_BASE + '/images/marker-icon-2x.png',
            iconUrl:       LEAFLET_BASE + '/images/marker-icon.png',
            shadowUrl:     LEAFLET_BASE + '/images/marker-shadow.png',
        });

        console.log('[PartnerLocator] Initialising Leaflet map on container');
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

        console.log('[PartnerLocator] Map tile layer added (OpenStreetMap)');

        // eslint-disable-next-line @lwc/lwc/no-async-operation
        setTimeout(() => {
            if (this._map) {
                this._map.invalidateSize();
                console.log('[PartnerLocator] invalidateSize() called — map should now fill container');
            }
        }, 100);

        if (this._pendingAccounts) {
            console.log('[PartnerLocator] Flushing pendingAccounts to map:', this._pendingAccounts.length, 'accounts');
            this._updateMapPins(this._pendingAccounts);
            this._pendingAccounts = null;
        }
    }

    /* ════════════════════════════════════════════
       MAP PINS + AUTO ZOOM
       ════════════════════════════════════════════ */

    _updateMapPins(accounts) {
        console.log('[PartnerLocator] _updateMapPins called with', accounts ? accounts.length : 0, 'accounts');

        if (!this._map) {
            console.warn('[PartnerLocator] Map not ready — storing accounts as pending');
            this._pendingAccounts = accounts;
            return;
        }

        console.log('[PartnerLocator] Clearing', this._markers.length, 'existing markers');
        this._markers.forEach(m => this._map.removeLayer(m));
        this._markers = [];

        if (!accounts || accounts.length === 0) {
            console.warn('[PartnerLocator] No accounts to pin on map');
            return;
        }

        this._geocodeQueue = [...accounts];
        this.isGeocoding   = true;
        const latLngs      = [];
        console.log('[PartnerLocator] Starting geocode queue for', this._geocodeQueue.length, 'accounts');
        this._processGeocodeQueue(latLngs);
    }

    _processGeocodeQueue(latLngs) {
        if (this._geocodeQueue.length === 0) {
            console.log('[PartnerLocator] Geocode queue complete —', latLngs.length, 'pins placed');
            this.isGeocoding = false;
            this._fitMapBounds(latLngs);
            return;
        }

        const acc     = this._geocodeQueue.shift();
        const address = this._buildAddress(acc);

        if (!address) {
            console.warn('[PartnerLocator] Skipping account with no address:', acc.Name);
            setTimeout(() => this._processGeocodeQueue(latLngs), 0);
            return;
        }

        if (this._geocodeCache[address]) {
            console.log('[PartnerLocator] Cache hit for:', address);
            const { lat, lng } = this._geocodeCache[address];
            const marker = this._createMarker(acc, lat, lng);
            if (marker) {
                latLngs.push([lat, lng]);
                this._markers.push(marker);
            }
            setTimeout(() => this._processGeocodeQueue(latLngs), 0);
            return;
        }

        console.log('[PartnerLocator] Geocoding:', address, '| Queue remaining:', this._geocodeQueue.length);

        const params = new URLSearchParams({
            q:      address,
            format: 'json',
            limit:  '1'
        });

        fetch(`${NOMINATIM_URL}?${params}`, {
            headers: {
                'Accept-Language': 'en',
                'User-Agent': 'QuestPartnerLocator/1.0'
            }
        })
        .then(res => res.json())
        .then(data => {
            if (data && data.length > 0) {
                const lat = parseFloat(data[0].lat);
                const lng = parseFloat(data[0].lon);
                console.log('[PartnerLocator] Geocoded', acc.Name, '→', lat, lng);
                this._geocodeCache[address] = { lat, lng };
                const marker = this._createMarker(acc, lat, lng);
                if (marker) {
                    latLngs.push([lat, lng]);
                    this._markers.push(marker);
                }
            } else {
                console.warn('[PartnerLocator] No geocode result for:', address);
            }
        })
        .catch(err => {
            console.error('[PartnerLocator] Geocode fetch failed for:', address, err);
            console.error('[PartnerLocator] Make sure https://nominatim.openstreetmap.org is in CSP Trusted Sites (connect-src)');
        })
        .finally(() => {
            setTimeout(() => this._processGeocodeQueue(latLngs), GEOCODE_DELAY_MS);
        });
    }

    _createMarker(acc, lat, lng) {
        if (!this._map) {
            console.warn('[PartnerLocator] _createMarker: map not available');
            return null;
        }

        console.log('[PartnerLocator] Creating marker for', acc.Name, 'at', lat, lng);

        const icon = window.L.divIcon({
            className: '',
            html: `<div style="
                width: 16px;
                height: 16px;
                background: #016a9c;
                border: 2.5px solid #ffffff;
                border-radius: 50%;
                box-shadow: 0 2px 6px rgba(0,0,0,0.4);
                cursor: pointer;
            "></div>`,
            iconSize:    [16, 16],
            iconAnchor:  [8, 8],
            popupAnchor: [0, -12]
        });

        const marker = window.L.marker([lat, lng], { icon, title: acc.Name });

        const city    = acc.BillingCity    || '';
        const state   = acc.BillingState   || '';
        const country = acc.BillingCountry || '';
        const loc     = [city, state, country].filter(Boolean).join(', ');
        const tier    = acc.Partner_Tier__c || '';

        marker.bindPopup(`
            <div style="
                font-family: 'Open Sans', sans-serif;
                min-width: 170px;
                padding: 6px 4px 4px;
                line-height: 1.4;
            ">
                <div style="font-size:13px;font-weight:700;color:#0d1f2d;margin-bottom:5px;">
                    ${acc.Name || ''}
                </div>
                <div style="font-size:12px;color:#6b7a8d;margin-bottom:4px;">${loc}</div>
                <div style="font-size:11px;font-weight:600;color:#016a9c;">${tier}</div>
            </div>`, { maxWidth: 230 }
        );

        marker.on('click', () => {
            console.log('[PartnerLocator] Marker clicked for account:', acc.Id, acc.Name);
            this._highlightCard(acc.Id);
        });

        marker.addTo(this._map);
        return marker;
    }

    _buildAddress(acc) {
        return [
            acc.BillingStreet,
            acc.BillingCity,
            acc.BillingState,
            acc.BillingPostalCode,
            acc.BillingCountry
        ].filter(Boolean).join(', ');
    }

    _fitMapBounds(latLngs) {
        console.log('[PartnerLocator] _fitMapBounds called with', latLngs.length, 'points');
        if (!this._map || latLngs.length === 0) return;

        if (latLngs.length === 1) {
            this._map.setView(latLngs[0], 12);
        } else {
            const bounds = window.L.latLngBounds(latLngs);
            this._map.fitBounds(bounds, { padding: [40, 40], maxZoom: 14 });
        }
    }

    /* ════════════════════════════════════════════
       CARD HIGHLIGHT (triggered by map pin click)
       ════════════════════════════════════════════ */

    _highlightCard(accountId) {
        console.log('[PartnerLocator] _highlightCard:', accountId);
        this.highlightedAccountId = accountId;

        // eslint-disable-next-line @lwc/lwc/no-async-operation
        setTimeout(() => {
            const card = this.template.querySelector(`[data-id="${accountId}"]`);
            if (card) {
                card.scrollIntoView({ behavior: 'smooth', block: 'center' });
                console.log('[PartnerLocator] Scrolled to card:', accountId);
            } else {
                console.warn('[PartnerLocator] Card not found in DOM for id:', accountId, '(may be on a different page)');
            }
        }, 80);
    }

    /* ════════════════════════════════════════════
       SEARCH
       ════════════════════════════════════════════ */

    handleSearch(event) {
        this.searchVariable = event.target.value;
        console.log('[PartnerLocator] handleSearch — value:', this.searchVariable);
    }

    handleSubmitSearch() {
        console.log('[PartnerLocator] handleSubmitSearch — query:', this.searchVariable);
        this.currentPage = 1;
        this.getFilteredAccountFromCRM(
            this.filters, this.activeSortLink,
            '', '', this.searchVariable
        );
    }

    /* ════════════════════════════════════════════
       CHIP CLICK
       ════════════════════════════════════════════ */

    handleChipClick(event) {
        event.preventDefault();
        const value     = event.currentTarget.dataset.value;
        const filterKey = event.currentTarget.dataset.key;
        console.log('[PartnerLocator] handleChipClick — value:', value, '| filterKey:', filterKey);

        if (this.activeChipValues.includes(value)) {
            this.activeChipValues = this.activeChipValues.filter(v => v !== value);
            console.log('[PartnerLocator] Chip deactivated:', value);
        } else {
            this.activeChipValues = [...this.activeChipValues, value];
            console.log('[PartnerLocator] Chip activated:', value);
            if (!this.filters.find(f => f.key === filterKey && f.value === value)) {
                this.filters = [...this.filters, { key: filterKey, value }];
            }
        }

        this.currentPage   = 1;
        this.getFilteredAccountFromCRM(
            this.filters, this.activeSortLink,
            '', '', this.searchVariable
        );
    }

    /* ════════════════════════════════════════════
       MULTI-SELECT FILTERS
       ════════════════════════════════════════════ */

    handleMultiFilters(event) {
        event.preventDefault();
        const inputValue = event.target.dataset.value;
        const inputKey   = event.target.dataset.key;
        console.log('[PartnerLocator] handleMultiFilters — key:', inputKey, '| value:', inputValue);
        if (!this.filters.find(f => f.value === inputValue && f.key === inputKey)) {
            this.filters = [...this.filters, { key: inputKey, value: inputValue }];
        }
        this.currentPage   = 1;
        this.getFilteredAccountFromCRM(
            this.filters, this.activeSortLink,
            '', '', this.searchVariable
        );
    }

    /* ════════════════════════════════════════════
       SINGLE-VALUE FILTERS
       ════════════════════════════════════════════ */

    handleRegionFilters(event) {
        event.preventDefault();
        console.log('[PartnerLocator] handleRegionFilters:', event.target.dataset.value);
        this._upsertSingleFilter('Region', event.target.dataset.value, event.target.dataset.key);
    }

    handleFilters(event) {
        event.preventDefault();
        console.log('[PartnerLocator] handleFilters:', event.target.dataset.value);
        this._upsertSingleFilter('Partner Tier', event.target.dataset.value, event.target.dataset.key);
    }

    _upsertSingleFilter(filterKey, value, key) {
        console.log('[PartnerLocator] _upsertSingleFilter — filterKey:', filterKey, '| value:', value);
        const idx = this.filters.findIndex(f => f.key === filterKey);
        if (idx !== -1) {
            const updated = [...this.filters];
            updated[idx] = { key, value };
            this.filters = updated;
        } else {
            this.filters = [...this.filters, { key, value }];
        }
        this.currentPage   = 1;
        this.getFilteredAccountFromCRM(
            this.filters, this.activeSortLink,
            '', '', this.searchVariable
        );
    }

    /* ════════════════════════════════════════════
       PAGINATION
       ════════════════════════════════════════════ */

    prevPage() {
        if (this.currentPage > 1) this.currentPage--;
        console.log('[PartnerLocator] prevPage → page:', this.currentPage);
        this._updatePaginationButtons();
    }

    nextPage() {
        this.totalPages = Math.ceil(this.partnerAccounts.length / this.pageSize);
        if (this.currentPage < this.totalPages) this.currentPage++;
        console.log('[PartnerLocator] nextPage → page:', this.currentPage, 'of', this.totalPages);
        this._updatePaginationButtons();
    }

    _updatePaginationButtons() {
        this.totalPages    = Math.ceil(this.partnerAccounts.length / this.pageSize);
        this.prevbtnActive = this.currentPage > 1;
        this.nxtbtnActive  = this.currentPage < this.totalPages;
        console.log('[PartnerLocator] Pagination: page', this.currentPage, '/', this.totalPages, '| prev:', this.prevbtnActive, '| next:', this.nxtbtnActive);
    }

    /* ════════════════════════════════════════════
       PARTNER DETAILS NAVIGATION
       ════════════════════════════════════════════ */

    handlePartnerDetailsPage(event) {
        event.preventDefault();
        const accountId = event.currentTarget.dataset.id;
        console.log('[PartnerLocator] Navigating to partner detail:', accountId);
        window.location.href = `/QuestPRM/s/account/${accountId}`;
    }

    /* ════════════════════════════════════════════
       SHOW MORE / LESS
       ════════════════════════════════════════════ */

    handleShowMoreSolutions(event) { event.preventDefault(); this.showMoreSolutions = true; }
    handleShowLessSolutions(event) { event.preventDefault(); this.showMoreSolutions = false; }
    handleShowMoreServices(event)  { event.preventDefault(); this.showMoreServices = true; }
    handleShowLessServices(event)  { event.preventDefault(); this.showMoreServices = false; }

    /* ════════════════════════════════════════════
       APEX: FETCH FILTERED ACCOUNTS
       ════════════════════════════════════════════ */

    getFilteredAccountFromCRM(filters, sortVariable, partnerType, selectedCountry, inputParameter) {
        console.log('[PartnerLocator] getFilteredAccountFromCRM called');
        console.log('[PartnerLocator]  → filters:', JSON.stringify(filters));
        console.log('[PartnerLocator]  → sortVariable:', sortVariable);
        console.log('[PartnerLocator]  → inputParameter:', inputParameter);

        getNumberofAccountCatagories()
            .then(result => {
                console.log('[PartnerLocator] getNumberofAccountCatagories success:', JSON.stringify(result));
                this.numberofAccountCatagories = result;
                this._mapCategoryCounts(result);
            })
            .catch(error => console.error('[PartnerLocator] getNumberofAccountCatagories error:', error));

        const filterMap = {};
        filters.forEach(filter => {
            if (!filterMap[filter.key]) filterMap[filter.key] = [];
            filterMap[filter.key].push(filter.value);
        });
        console.log('[PartnerLocator]  → filterMap:', JSON.stringify(filterMap));

        getFilteredAccounts({ filterMap, sortVariable, partnerType, selectedCountry, inputParameter })
            .then(result => {
                console.log('[PartnerLocator] getFilteredAccounts returned', result.length, 'accounts');
                this.partnerAccounts      = result;
                this.totalPartners        = result.length;
                this.noRecordsFound       = result.length === 0;
                this.highlightedAccountId = null;
                this._updatePaginationButtons();

                this._updateMapPins(result);

                const hasInput = inputParameter || filters.length > 0;
                if (hasInput) {
                    this._buildDynamicChips(result);
                }
                if (!hasInput && filters.length === 0) {
                    this.dynamicChips     = [];
                    this.activeChipValues = [];
                }
            })
            .catch(error => {
                console.error('[PartnerLocator] getFilteredAccounts error:', error);
                this.partnerAccounts = [];
                this.noRecordsFound  = true;
            });
    }

    /* ════════════════════════════════════════════
       APEX: FETCH COUNTRIES
       ════════════════════════════════════════════ */

    fetchCountries() {
        console.log('[PartnerLocator] fetchCountries called');
        getCountryPicklistValues()
            .then(result => {
                console.log('[PartnerLocator] fetchCountries returned', Object.keys(result).length, 'countries');
                this.countries = Object.keys(result).map(key => ({
                    label: key,
                    value: result[key]
                }));
            })
            .catch(error => console.error('[PartnerLocator] fetchCountries error:', error));
    }

    /* ════════════════════════════════════════════
       PRIVATE HELPERS
       ════════════════════════════════════════════ */

    _buildDynamicChips(accounts) {
        console.log('[PartnerLocator] _buildDynamicChips from', accounts.length, 'accounts');
        const solutionSet = new Set();
        const serviceSet  = new Set();
        const regionSet   = new Set();
        const tierSet     = new Set();

        accounts.forEach(acc => {

            if (acc.Solutions__c) {
                acc.Solutions__c.split(';').forEach(s => {
                    const t = s.trim();
                    if (t) solutionSet.add(t);
                });
            }

            if (acc.Services__c) {
                acc.Services__c.split(';').forEach(s => {
                    const t = s.trim();
                    if (t) serviceSet.add(t);
                });
            }

            if (acc.Region__c) {
                regionSet.add(acc.Region__c.trim());
            }

            if (acc.Partner_Tier__c) {
                tierSet.add(acc.Partner_Tier__c.trim());
            }
        });

        const chips = [];
        let id = 0;

        [...solutionSet].slice(0, 5).forEach(val => {
            chips.push({
                id: `chip-sol-${id++}`,
                label: val,
                value: val,
                filterKey: 'Solution',
                cssClass: this.activeChipValues.includes(val) ? 'chip-active' : 'chip'
            });
        });

        [...serviceSet].slice(0, 5).forEach(val => {
            chips.push({
                id: `chip-ser-${id++}`,
                label: val,
                value: val,
                filterKey: 'Services',
                cssClass: this.activeChipValues.includes(val) ? 'chip-active' : 'chip'
            });
        });

        [...regionSet].slice(0, 3).forEach(val => {
            chips.push({
                id: `chip-reg-${id++}`,
                label: val,
                value: val,
                filterKey: 'Region',
                cssClass: this.activeChipValues.includes(val) ? 'chip-active' : 'chip'
            });
        });

        [...tierSet].slice(0, 3).forEach(val => {
            chips.push({
                id: `chip-tier-${id++}`,
                label: val,
                value: val,
                filterKey: 'Partner Tier',
                cssClass: this.activeChipValues.includes(val) ? 'chip-active' : 'chip'
            });
        });

        console.log('[PartnerLocator] _buildDynamicChips built', chips.length, 'chips');
        this.dynamicChips = chips;
    }

    // ── UPDATED: removed tier badge; added partnerMotionsLabel from Lead ────
    _enrichAccount(acc) {
        const words    = (acc.Name || '').split(' ').filter(Boolean);
        const initials = words.length >= 2
            ? (words[0][0] + words[1][0]).toUpperCase()
            : (acc.Name || '??').substring(0, 2).toUpperCase();

        const solutionTags = acc.Solutions__c
            ? acc.Solutions__c.split(';').map(s => s.trim()).filter(Boolean).slice(0, 3)
            : [];

        const isHighlighted = this.highlightedAccountId === acc.Id;
        const cardClass     = `partner-card${isHighlighted ? ' card-highlighted' : ''}`;

        // ── Partner Motions: look up by Account Id in the motions map ────────
        const partnerMotionsLabel = this._partnerMotionsMap[acc.Id] || '';
        const hasPartnerMotions   = !!partnerMotionsLabel;

        return { ...acc, initials, solutionTags, cardClass, partnerMotionsLabel, hasPartnerMotions };
    }

    _mapCategoryCounts(result) {
        this.solutionCounts = result.Solutions   || {};
        this.serviceCounts  = result.Services    || {};
        this.regionCounts   = result.Region      || {};
        this.tierCounts     = result.PartnerTier || {};
        console.log('[PartnerLocator] _mapCategoryCounts — solutions:', Object.keys(this.solutionCounts).length, '| services:', Object.keys(this.serviceCounts).length, '| regions:', Object.keys(this.regionCounts).length, '| tiers:', Object.keys(this.tierCounts).length);
    }
}
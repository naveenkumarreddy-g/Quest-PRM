global class SSContext {

    //move these values to a label or custom settings
    global static final String DEFAULT_STORE_FRONT = 'DefaultStore';
    global static final String DEFAULT_PORTAL_USER = 'Default Store';
    global static final String DEFAULT_USER_LOCALE = 'en_US';
    global static final String DEFAULT_USER_CURRENCY = 'USD';

    global String storefront;
    global String portalUserName;
    global String userLocale;
    global String userCurrency;

    /**
     * Default Constructor to set the ECommerce Storefront Context.
     * Needed for all CC APIs
     */
    global SSContext() {
        this.storefront = DEFAULT_STORE_FRONT;
        this.portalUserName = DEFAULT_PORTAL_USER;
        this.userLocale = DEFAULT_USER_LOCALE;
        this.userCurrency = DEFAULT_USER_CURRENCY;
    }

    /**
     * Constructor to set the ECommerce Storefront Context based on the
     * current user logged in. Needed for all CC APIs
     *
     * @param  storefront        Name of the CC Storefront
     * @param  portalUserName    Name of the current user logged in
     * @param  userLocale        Locale associated with the current user
     * @param  userCurrency      Default currency for the current user context
     *
     * @return
     */
    global SSContext(String storefront, String portalUserName, String userLocale, String userCurrency) {
        this.storefront = storefront;
        this.portalUserName = portalUserName;
        this.userLocale = userLocale;
        this.userCurrency = userCurrency;
    }


    /**
     * Method to return CC Context for a given Portal user
     *
     * @param  storefront        Name of the CC Storefront
     * @param  portalUserName    Name of the user for retrieving the CC Context
     * @param  userLocale        Locale associated with the current user
     *
     * @return ccContext
     */
    global ccrz.ccContext getCCContextForUser(String storefront, String portalUserName, String userLocale) {
        System.debug('SSContext:portalUserName' + portalUserName);
        System.debug('SSContext:storefront' + storefront);
        System.debug('SSContext:userLocale' + userLocale);
        ccrz.ccContext ctx = new ccrz.ccContext();
        ctx.storefront = storefront;
        List<User> users = [SELECT Id, Name FROM User WHERE Username = :portalUserName];
        User user = null;
        if (users != null && users.size() > 0) {
            user = users[0];
        } else {
            throw new SSCartException(SSCartException.EXCEPTION_INVALID_USER_CONTEXT + this.portalUserName);
        }
        ctx.portalUserId = user.Id;
        ctx.userLocale = userLocale;
        ccrz.cc_CallContext.initContext(ctx);
        return ctx;
    }

    /**
     * Method to return CC Context for a the current logged in Portal user
     *
     * @param  storefront        Name of the CC Storefront
     * @param  userLocale        Locale associated with the current user
     *
     * @return ccContext
     */
    global ccrz.ccContext getCCContextForCurrentUser(String storefront, String userLocale) {
        ccrz.ccContext ctx = new ccrz.ccContext();
        ctx.storefront = storefront;
        ctx.portalUserId = UserInfo.getUserId();
        ctx.userLocale = userLocale;
        ccrz.cc_CallContext.initContext(ctx);
        return ctx;
    }

    /**
     * Method to return the CC API Version. Used in all APIs
     *
     * @return Map   Returns a Map with the API version details
     */
    global Map<String, Object> getCCApiVersion() {
        Map<String, Object> ccMap = new Map<String, Object>();
        ccMap.put(ccrz.ccApi.API_VERSION, 8); //Version to be put in label?
        return ccMap;
    }
}
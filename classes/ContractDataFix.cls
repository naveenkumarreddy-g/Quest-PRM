public class ContractDataFix {
    
    public String currentRecordId {get;set;}
    
    //ADD HERE - to add additional sections search for "ADD HERE" code
    public static string NOASSET = 'Missing Primary Asset';
    public static string STANDALONE = 'Standalone Subscriptions';
    public static string SAAS = 'SAAS Subscriptions';
    public static string PACK = 'Pack Subscriptions';
    public static string COMPONENT = 'Component Subscriptions';
        
    public enum subTypeEnum { STANDALONE, HEADER, COMPONENT }
    
    public string contractNum { get; set; }
    public map<string, aSection> sections { get; set; }
    public list<aSection> sectionValues {
        get {
            if(sections != null && sections.size() > 0) {
                return sections.values();
            } 
            else
            {
                return null;
            }
        }  
        
        set; }
    public boolean showNoSubscriptionsMsg { 
        get { 
            for (string k : sections.keyset())
            {
                //If any of our sub lists have record then don't show the "there are no subs" message
                if (sections.get(k).subMap != null && sections.get(k).subMap.size() > 0) return false;
            }
            return true;
        }
    }
    public map<id, myCount> subChildCountMap { get; set; }

    public ContractDataFix(ApexPages.StandardController controller) 
    {
        currentRecordId  = ApexPages.CurrentPage().getparameters().get('id');
        
        //ADD HERE - section headers       
        sections = new map<string, aSection>{NOASSET => new aSection(NOASSET),
                                             STANDALONE => new aSection(STANDALONE), 
                                             SAAS => new aSection(SAAS), 
                                             PACK => new aSection(PACK), 
                                             COMPONENT => new aSection(COMPONENT)};
        
        //Get all non-terminated subscriptions
        for (sbqq__subscription__c s : [SELECT Id, SBQQ__ContractNumber__c, sbqq__terminateddate__c, createddate, createdby.alias, lastmodifieddate, lastmodifiedby.alias, Name, SBQQ__Contract__c,
                                        SBQQ__OptionLevel__c, SBQQ__OptionType__c, SBQQ__ProductName__c, sbqq__requiredbyproduct__r.productcode, SBQQ__ProductOption__r.name, 
                                        sbqq__productoption__r.sbqq__configuredsku__r.productcode, sbqq__productoption__r.sbqq__optionalsku__r.productcode,  SBQQ__RequiredById__c,
                                        SBQQ__RootId__c, primary_asset__c, primary_asset__r.productcode, primary_asset__r.name, primary_asset__r.sbqq__requiredbyasset__c, 
                                        primary_asset__r.sbqq__requiredbyasset__r.name, primary_asset__r.sbqq__requiredbyasset__r.productcode, sbqq__product__r.type,
                                        SBQQ__StartDate__c, SBQQ__EndDate__c
                                        FROM SBQQ__Subscription__c WHERE SBQQ__Contract__c = :currentRecordId and sbqq__terminateddate__c = null 
                                        order by primary_asset__r.sbqq__requiredbyasset__r.name, primary_asset__c,  sbqq__productname__c])
        {
            contractNum = s.SBQQ__ContractNumber__c;
            
            string assetProdCode = s.primary_asset__r.productcode;
            system.debug('ContractDataFix new : working on ' + s.name + ', ' + assetProdCode);
            
            //ADD HERE - logic to group subs into sections
            
            //pack header subs
            if (assetProdCode != null && (assetProdCode.contains('-PK') || assetProdCode.contains('-CK') || assetProdCode.contains('-TK')))
            {
                system.debug('ContractDataFix new : is pack header');
                
                aSection sect = sections.get(PACK);
                sect.showSection = true;
                sect.showParentAssetColumns = true;
                string key = s.Primary_Asset__c;    //subscription list grouped by pack header asset
                
                if (sect.subMap != null && !sect.subMap.containsKey(key))
                    sect.subMap.put(key, new List<mySubscription>());   
                sect.subMap.get(key).add(new mySubscription(s, subTypeEnum.HEADER));
            }
            
            //Components - the sort on required by asset name should ensure headers are inserted first before children
            else if (assetProdCode != null && s.primary_asset__r.sbqq__requiredbyasset__c != null)
            {
                system.debug('ContractDataFix component : is component');
                
                //See if we have a header already
                aSection header = sections.get(PACK);
                string key = s.primary_asset__r.sbqq__requiredbyasset__c;   //subscriptions grouped by pack header asset (so component asset's required by asset)
                
                system.debug('ContractDataFix component : key = ' + key);
                
                if (header.subMap != null && header.subMap.size() > 0 && header.subMap.containskey(key))
                {
                    header.showSection = true;
                    header.showParentAssetColumns = true;

                    header.subMap.get(key).add(new mySubscription(s, subTypeEnum.COMPONENT));
                    system.debug('ContractDataFix component : adding under header');
                }
                
                //Pack header not there, insert as component
                else
                {
                    aSection comp = sections.get(COMPONENT);
                    comp.showSection = true;
                    comp.showParentAssetColumns = true;
                    key = s.primary_asset__r.sbqq__requiredbyasset__c;  //subscriptions grouped by pack header asset (so component asset's required by asset)
                    
                    system.debug('ContractDataFix component : header doesnt exist, key = ' + key);
                    
                    if (comp.subMap != null && !comp.subMap.containskey(key))
                        comp.subMap.put(key, new List<mySubscription>());
                    comp.subMap.get(key).add(new mySubscription(s, subTypeEnum.COMPONENT));
                    
                    system.debug('ContractDataFix component : added as component');
                }                    
            }
            
            //Standalone
            else
            {
                system.debug('ContractDataFix new : is standalone');
                
                //Add to either the SAAS or Standalone or Missing Primary Asset collection
                aSection alone;
                if (s.SBQQ__ProductName__c.contains('-SAAS')) alone = sections.get(SAAS);       // DO SAAS first, never has an asset so it will get stuck in NOASSET
                else if (assetProdCode == null || assetProdCode == '') alone = sections.get(NOASSET);
                else alone = sections.get(STANDALONE);
                    
                alone.showSection = true;
                alone.showParentAssetColumns = false;
                                                                   
                string key = currentRecordId;   //Subscriptions grouped by contract id, not by product
                
                system.debug('ContractDataFix new : standalone type is ' + alone.name);
                
                if (alone.subMap != null && !alone.subMap.containsKey(key))
                    alone.subMap.put(key, new List<mySubscription>());  //standalone ones aren't grouped by asset, just use contract id
                alone.subMap.get(key).add(new mySubscription(s, subTypeEnum.STANDALONE));
            }
        }

        findIssuesAndInfo();
    }

    private void findIssuesAndInfo()
    {
        if (sections == null || sections.size() == 0) return;

        //mark issues and provide "fix it" links
        for (string k : sections.keyset())
        {
            sectionIssues(k);
        }
    }

    private void sectionIssues(string key)
    {
        subChildCountMap = new map<id, myCount>();

        if (sections == null || sections.size() == 0) return;
        
        //ADD HERE - validating subscriptions by group
        /*        
            public static string NOASSET = 'Missing Primary Asset'; --> no links allowed, fix these first
            public static string STANDALONE = 'Standalone Subscriptions';  --> standalone
            public static string SAAS = 'SAAS Subscriptions';               --> standalone
            public static string PACK = 'Pack Subscriptions';               --> headers & components
            public static string COMPONENT = 'Component Subscriptions';     --> components
        */
        
        //Check for issues 
        if (sections.containskey(key) && sections.get(key) != null && sections.get(key).subMap != null && sections.get(key).submap.size() > 0)
        {
            //Line level, need to go through each line
            aSection section = sections.get(key);

            system.debug('sectionIssues : key = ' + key);
            
            for (id k : section.submap.keyset())
            {
                boolean incorrectOptionLevelType = false;
                boolean missingProductOption = false;
                boolean incorrectFieldValues = false;
                boolean multipleDates = false;
                boolean incorrectParentProduct = false;
                boolean noAssetNeeded = false;
                integer headerCount = 0;
                integer childCount = 0;
                set<date> endDateSet = new set<date>();
                subChildCountMap.put(k, new myCount());  
                
                boolean skipLinks = false;  //certain errors have to be fixed manually before we can provide links to auto fix
                
                for (mySubscription s : section.submap.get(k))
                {
                    //All sections check the basics.  for ones missing primary asset we'll have to fix that first so that these other things can be set appropriately    
                    if (key != NOASSET)
                    {
                        if (key == PACK || key == COMPONENT)
                        {
                            if (s.subType == subtypeEnum.HEADER)
                            {
                                system.debug('sectionIssues : header');

                                headerCount ++;
                                if (s.requiredbyid != s.primaryasset || s.rootid != s.primaryasset || s.optionLevel == null || s.optionType == null) incorrectfieldvalues = true;    
                                if  (s.optionLevel != 1 || s.optionType != 'Related Product')
                                {
                                    //Incorrect option level / type in the pack section indicates pack components that need to be with the header
                                    incorrectOptionLevelType = true;
                                    skipLinks = true;
                                }
                                if (s.parentProduct != s.primaryAssetSKU) 
                                {
                                    //mismatch parent product & asset on pack - should both be the PK
                                    incorrectParentProduct = true;
                                    skipLinks = true;
                                }
                                
                                system.debug('sectionIssues : header : incorrectfieldvalues = ' + incorrectfieldvalues);
                                system.debug('sectionIssues : header : incorrectOptionLevelType = ' + incorrectOptionLevelType);
                                system.debug('sectionIssues : header : incorrectParentProduct = ' + incorrectParentProduct);
                                system.debug('sectionIssues : header : skipLinks = ' + skipLinks);
                                
                            }
                            else
                            {
                                childCount ++;
                                subChildCountMap.get(k).childSubAssetNames.add(s.primaryAssetname);
                                if (s.optionLevel != 2 || s.optionType != 'Component')
                                {
                                    //Incorrect option level / type in the pack section indicates pack components that need to be with the header
                                    incorrectOptionLevelType = true;
                                    skipLinks = true;
                                }
                                if (s.parentProduct == s.primaryAssetSKU || s.parentProduct == s.subscriptionSKU || s.parentProduct == s.parentAssetSKU) 
                                {
                                    //parent product on component skus isn't the PS or the PB or the PK
                                    incorrectParentProduct = true;
                                    skipLinks = true;
                                }

                                system.debug('sectionIssues : component : incorrectOptionLevelType = ' + incorrectOptionLevelType);
                                system.debug('sectionIssues : component : incorrectParentProduct = ' + incorrectParentProduct);
                                system.debug('sectionIssues : component : skipLinks = ' + skipLinks);
                            }
                        }
                        else if (key == SAAS)
                        {
                            if (s.optionLevel != null || s.optionType != null) incorrectOptionLevelType = true;    
                            if (s.primaryAsset != null) noAssetNeeded = true;
                            
                            system.debug('sectionIssues : saas : incorrectOptionLevelType = ' + incorrectOptionLevelType);
                            system.debug('sectionIssues : saas : noAssetNeeded = ' + noAssetNeeded);
                        }
                        else
                        {
                            //variations of standalone lines.  these comparisons come from Chetan's instructions on how to set fields
                            if (s.requiredbyid != s.primaryasset || s.rootid != s.primaryasset || s.optionLevel == null || s.optionType == null) incorrectfieldvalues = true;    
                            if (s.optionLevel != 1 || s.optionType != 'Related Product') 
                            {
                                //Incorrect option level / type in the standalone section indicates pack components that need to be with the header
                                incorrectOptionLevelType = true;
                                skipLinks = true;
                            }
                            if (s.productoption == null || s.productoption == '') missingProductOption = true;
                            if (s.parentProduct != s.primaryAssetSKU) 
                            {
                                //mismatch parent product & asset on standalone indicates that these may actually be part of a pack.
                                incorrectParentProduct = true;
                                skipLinks = true;
                            }

                            system.debug('sectionIssues : standalone : incorrectfieldvalues = ' + incorrectfieldvalues);
                            system.debug('sectionIssues : standalone : incorrectOptionLevelType = ' + incorrectOptionLevelType);
                            system.debug('sectionIssues : standalone : missingProductOption = ' + missingProductOption);
                            system.debug('sectionIssues : standalone : incorrectParentProduct = ' + incorrectParentProduct);
                            system.debug('sectionIssues : standalone : skipLinks = ' + skipLinks);
                        }
                    }
                    else
                    {
                        skipLinks = true;

                        system.debug('sectionIssues : no asset : skipLinks = ' + skipLinks);
                    }
                    
                    endDateSet.add(s.enddate);
                }
                    
                if (key == PACK)
                {
                    system.debug('sectionIssues : pack : headerCount = ' + headerCount);
                    system.debug('sectionIssues : pack : childCount = ' + childCount);
                    
                    if (headerCount == 0) addIssue(section, k, 'No header subscription exist');
                    if (headerCount > 1) addIssue(section, k, 'Multiple subscriptions with this pack header asset, should only have 1');
                    if (childCount == 0) addIssue(section, k, 'No child subscriptions exist');
                    
                    //if (headerCount > 1) addLink(section, k, 'If this looks like a pack where child subs asset is the PK asset not the PB asset: ', 'Convert Child Sub Assets', 'FixComponentAsset');
                    
                    subChildCountMap.get(k).subscriptionCount = childCount;
                }
                
                if (endDateSet != null && endDateSet.size() > 1) 
                {
                    addIssue(section, k, 'Multiple End Dates');
                    List<date> endDateList = new List<date>(endDateSet);
                    endDateList.sort();
                    
                    skipLinks = true;   //when multiple end dates are present they need to fix this first.

                    system.debug('sectionIssues : multiple end dates : skipLinks = ' + skipLinks);
                }

                //Warnings                
                if (missingProductOption) addIssue(section, k, 'Product Option is missing');
                if (incorrectOptionLevelType) addIssue(section, k, 'Incorrect Option Level/Type:  1 indicates a standalone line or pack header, 2 indicates a pack component');
                if (incorrectFieldValues) addIssue(section, k, 'CPQ fields are not set correctly');     //Combining
                
                if (key == PACK || key == COMPONENT)
                {
                    if (incorrectParentProduct) addIssue(section, k, 'Parent Product appears to be incorrect on Header/Component line');
                }
                else
                {
                    if (incorrectParentProduct) addIssue(section, k, 'Parent Product should match Asset Product on Standalone lines');
                }
                
                //Section level
                if (key == NOASSET) issueWithLink(section, k, 'Missing Primary Asset', skipLinks, '', '');
                if (key == COMPONENT) issueWithLink(section, k, 'Missing pack header subscription', skipLinks, 'Fix Missing Subscription', 'MissingKSSub');
                if (key == SAAS && noAssetNeeded) issueWithLink(section, k, 'SAAS should have no Primary Asset', skipLinks, 'Fix SAAS Subscription', 'FixSaasSub');
                
                //Links
                if (!skipLinks  && (missingProductOption || incorrectFieldValues)) addLink(section, k, '', 'Fix Incorrect Field Values', 'FixStandaloneLines');
                
            }
            
            //Get the asset to child asset count - packs only
            if (key == PACK) checkChildSubAssetCount();
        }
    }
    
    private void issueWithLink(aSection sect, id key, string msg, boolean skipLinks, string linkText, string linkAction)
    {
        addIssue(sect, key, msg);
        if (!skipLinks && linkText != null && linkText != '')
        {
            addLink(sect, key, '', linkText, linkAction);
        }
    }
    
    private void addIssue(aSection sect, id key, string msg)
    {
        //Issues stored in map by section id, then list of issues.  section id could be pack header id for pack groupings or contract id for standalone.
        if (!sect.issuesMap.containskey(key)) sect.issuesMap.put(key, new list<string>());
        sect.issuesMap.get(key).add(msg);
        
        system.debug('addIssue : key = ' + key);        
        system.debug('addIssue : msg = ' + msg);        
    }    
 
    private void addLink(aSection sect, id key, string preText, string linkText, string linkAction)
    {
        if (linkText != null && linkText != '')
        {
            if (sect.linksMap.size() == 0 || !sect.linksMap.containskey(key))
                sect.linksMap.put(key, new list<aLink>());
            sect.linksMap.get(key).add(new aLink(preText, linkText, linkAction));
        }
    }    
    
    private void checkChildSubAssetCount()
    {
        //Get header assets with child assets in a sub-query
        List<asset> headerAssets = [select id, name, productcode, 
                                    (select id, name from SBQQ__ChildAssets__r)
                                    from asset 
                                    where id in :subChildCountMap.keyset()];     
        for (asset a : headerAssets)
        {
            subChildCountMap.get(a.id).assetName = a.name;
            if (a.sbqq__childAssets__r != null && a.sbqq__childassets__r.size() > 0)  subChildCountMap.get(a.id).childAssetCount = a.sbqq__childassets__r.size();
            
            system.debug('checkChildSubAssetCount header asset ' + subChildCountMap.get(a.id));
        }
        
        //Get the child assets with most recent subscription in a sub-query
        List<asset> childAssets = [select id, name, productcode, sbqq__requiredbyasset__c, 
                                   (select id, name, sbqq__enddate__c from Related_Subscriptions__r where sbqq__enddate__c != null order by sbqq__enddate__c limit 1)
                                   from asset 
                                   where sbqq__requiredbyasset__c in :subChildCountMap.keyset()];     
        for (asset a : childAssets)
        {
            subChildCountMap.get(a.SBQQ__RequiredByAsset__c).childAssetNamesAndDatesMap.put(a.name, null);
            if (a.related_subscriptions__r != null && a.related_subscriptions__r.size() > 0)
                subChildCountMap.get(a.SBQQ__RequiredByAsset__c).childAssetNamesAndDatesMap.put(a.name, a.related_subscriptions__r[0].sbqq__enddate__c);
            
            system.debug('checkChildSubAssetCount child asset ' + subChildCountMap.get(a.SBQQ__RequiredByAsset__c));
        }
        
        aSection packs = sections.get(PACK);
        
        //Compare & build message
        for (id k : subChildCountMap.keyset())
        {
            myCount c = subChildCountMap.get(k);
            
            system.debug('checkChildSubAssetCount working on ' + k);
            
            string line1 = 'Pack asset ' + c.assetname + ' has ' + c.subscriptionCount + ' child subscriptions:  ' + string.join(c.childSubAssetNames, ', ');
            string line2 = 'Pack Asset ' + c.assetname + ' has ' + c.childAssetCount + ' child assets: ';
            
            boolean first = true;
            for (string sub : c.childAssetNamesAndDatesMap.keyset())
            {
                datetime d = c.childAssetNamesAndDatesMap.get(sub);
                string dString = d != null ? d.format('MM/dd/yyyy') : 'No Subscriptions';
                if (!first) line2 += ', ';
                line2 += sub + ' (' + dString + ')';
                first = false;
            }

            if (!packs.infoMap.containskey(k)) packs.infoMap.put(k, new list<string>());
            packs.infoMap.get(k).add(line1);
            packs.infoMap.get(k).add(line2);
        }
    }
   
    // *** LINK HANDLER ***
    public string linkKey { get; set; }
    public string linkSection { get; set; }
    public string linkAction { get; set; }
    public PageReference myLinkClick()
    {
        system.debug('link click ' + linkSection + ' | ' + linkKey + ' | ' + linkAction);

        ApexPages.getMessages().clear();
        if (sections == null || sections.size() == 0) ApexPages.addMessages(new applicationException('Sections collection is empty'));
        else if (linkSection == null || linkSection == '') ApexPages.addMessages(new applicationException('linkSection parameter is missing'));
        else if (linkKey == null || linkKey == '') ApexPages.addMessages(new applicationException('linkKey parameter is missing'));
        else if (linkAction == null || linkAction == '') ApexPages.addMessages(new applicationException('linkAction parameter is missing'));
        else if (!sections.containskey(linkSection)) ApexPages.addMessages(new applicationException('Sections collection does not contain ' + linkSection));
        else if (sections.get(linkSection).subMap == null || !sections.get(linkSection).submap.containskey(linkKey)) ApexPages.addMessages(new applicationException('Section ' + linkSection + ' collection subMap does not contain ' + linkKey));
        else if (sections.get(linkSection).submap.get(linkKey) == null || sections.get(linkSection).submap.get(linkKey).size() == 0) ApexPages.addMessages(new applicationException('Section ' + linkSection + ' collection subMap is empty'));
        
        system.debug('link click sections key set ' + sections.keyset());
        if (sections.get(linkSection).submap != null)
            system.debug('link click sections subMap keyset ' + sections.get(linksection).subMap.keyset());
        else
            system.debug('link click sections subMap is null');
        
        if (linkAction == 'MissingKSSub')
        {
            system.debug('link click messages in missing ks sub');
            
            //To clone for missing KS sub just need the id of the first child sub in the list
            aSection sect = sections.get(linkSection);
            string psId = sect.subMap.get(linkKey)[0].recordId;
            
            try {
                sbqq__subscription__c sub = [select id, primary_asset__r.sbqq__requiredbyasset__r.name from sbqq__subscription__c where id = :psId];
                string assetName = sub.primary_asset__r.sbqq__requiredbyasset__r.name;
                id ksId = ClonePSSubscriptionToMakeKS_PBAsset(psid);
                FixPSSubscriptionsUnderKS_PBAsset(ksId, true);
                FixAssets_PKandChildren(assetName, true);
            } catch (Exception ex)
            {
                ApexPages.addMessages(new applicationException('Unknown error:  ' + ex.getMessage()));
            }
        }
        else if (linkAction == 'FixStandaloneLines')
        {
            try {
                id conId = currentRecordId;
                ContractDataFix.FixStandaloneSubscriptions(conId, true);
                ContractDataFix.FixAssets_Standalone(conId);
            } catch (Exception ex)
            {
                ApexPages.addMessages(new applicationException('Unknown error:  ' + ex.getMessage()));
            }
        }
        else if (linkAction == 'FixComponentAsset')
        {
            aSection sect = sections.get(linkSection);
            
            string ksId = '';
            for (mySubscription s : sect.submap.get(linkKey))
            {
                if (s.subscriptionSKU.contains('-KS')) ksId = s.recordid;
            }
            if (ksId != null &&ksId != '')
            {
                try {
                    convertChildPKAssetToPBAsset(ksId);
                } catch (Exception ex)
                {
                    ApexPages.addMessages(new applicationException('Unknown error:  ' + ex.getMessage()));
                }
            }
        }
        else if (linkAction == 'FixSaasSub')
        {
            aSection sect = sections.get(linkSection);
            set<id> saasIdSet = new set<id>();
            
            for (mySubscription s : sect.submap.get(linkKey))
            {
                saasIdSet.add(s.recordid);    
            }
            
            //ignore saas pack headers for now
            List<sbqq__subscription__c> toUpd = [select id, SBQQ__ProductName__c, sbqq__requiredbyid__c, sbqq__rootid__c, sbqq__optionlevel__c, sbqq__optiontype__c, sbqq__productoption__c, primary_asset__c
                                                 from sbqq__subscription__c 
                                                 where id in :saasIdSet
                                                 and (not SBQQ__ProductName__c like '%-SK%')];
            for(sbqq__subscription__c sub : toUpd)
            {
                sub.sbqq__optionlevel__c = null;
                sub.sbqq__optiontype__c = null;
                sub.sbqq__productoption__c = null;
                sub.sbqq__rootid__c = sub.id;
                sub.sbqq__requiredbyid__c = null;
                sub.primary_asset__c = null;
            }
            update toUpd;
            
        }
        else
        {
            system.debug('link click messages invalid link action ' + linkAction);
            
            ApexPages.addMessages(new applicationException(linkAction + ' is not a valid action'));             
        }

        system.debug('link click messages done');

        return null;
    }
    
    public void doNothing() {
        
    }
    
    public class mySubscription
    {
        public id recordId { get; set; }
        public datetime terminatedDate { get; set; }
        public datetime createdDate { get; set; }
        public string createdBy { get; set; }
        public datetime modifiedDate { get; set; }
        public string modifiedBy { get; set; }
        public string subscriptionName { get; set; }
        public decimal optionLevel { get; set; }
        public string optionType { get; set; }
        public string subscriptionSKU { get; set; }
        public string parentProduct { get; set; }
        public string productOption { get; set; }
        public string configuredSKU { get; set; }
        public string optionalSKU { get; set; }
        public id requiredById { get; set; }
        public id rootId { get; set; }
        public id primaryAsset { get; set; }
        public string primaryAssetSKU { get; set; }
        public string primaryAssetName { get; set; }
        public id parentAsset { get; set; }
        public string parentAssetName { get; set; }
        public string parentAssetSKU { get; set; }
        public date startDate { get; set; }
        public date endDate { get; set; }
        public subTypeEnum subType { get; set; }
        
        public mySubscription()
        {
            recordId = null;
            terminatedDate = null;
            createdDate = null;
            createdBy = '';
            modifiedDate = null;
            modifiedBy = '';
            subscriptionName = '';
            optionLevel = 0;
            optionType = '';
            subscriptionSKU = '';
            parentProduct = '';
            productOption = '';
            configuredSKU = '';
            optionalSKU = '';
            requiredById = null;
            rootId = null;
            primaryAsset = null;
            primaryAssetSKU = '';
            primaryAssetName = '';
            parentAsset = null;
            parentAssetName = '';
            parentAssetSKU = '';
            startDate = null;
            endDate = null;
            subType = null;
        }
        public mySubscription(sbqq__subscription__c theSub, subTypeEnum t)
        {
            recordId = theSub.Id;
            terminatedDate = theSub.sbqq__terminateddate__c;
            createdDate = theSub.createddate;
            createdBy = theSub.createdby.alias;
            modifiedDate = theSub.lastmodifieddate;
            modifiedBy = theSub.lastmodifiedby.alias;
            subscriptionName = theSub.Name;
            optionLevel = theSub.SBQQ__OptionLevel__c;
            optionType = theSub.SBQQ__OptionType__c;
            subscriptionSKU = theSub.SBQQ__ProductName__c;
            parentProduct = theSub.sbqq__requiredbyproduct__r.productcode;
            productOption = theSub.SBQQ__ProductOption__r.name;
            configuredSKU = theSub.sbqq__productoption__r.sbqq__configuredsku__r.productcode;
            optionalSKU = theSub.sbqq__productoption__r.sbqq__optionalsku__r.productcode;
            requiredById = theSub.SBQQ__RequiredById__c;
            rootId = theSub.SBQQ__RootId__c;
            primaryAsset = theSub.primary_asset__c;
            primaryAssetSKU = theSub.primary_asset__r.productcode;
            primaryAssetName = theSub.primary_asset__r.name;
            parentAsset = theSub.primary_asset__r.sbqq__requiredbyasset__c;
            parentAssetName = theSub.primary_asset__r.sbqq__requiredbyasset__r.name;
            parentAssetSKU = theSub.primary_asset__r.sbqq__requiredbyasset__r.productcode;
            startDate = theSub.sbqq__startdate__c;
            endDate = theSub.sbqq__enddate__c;
            subtype = t;
        }
    }
    public class myCount
    {
        public id assetId = null;
        public string assetName = '';
        public integer subscriptionCount = 0;
        public integer childAssetCount = 0;
        public list<string> childSubAssetNames = new list<string>();
        public map<string, date> childAssetNamesAndDatesMap = new map<string, date>();
    }
    
    public class aSection
    {
        public boolean showSection { get; set; }
        public string name { get; set; }
        
        public map<id, List<mySubscription>> subMap { get; set; }
        public set<Id> subMapKeys {
            get {
                if(subMap != null && subMap.size() > 0) 
                    return subMap.keyset();
                else
                    return null;
            }  
            set; }
        public list<string> subMapStringKeys {
            get {
                if(subMap != null && subMap.size() > 0) 
                    return (list<string>)new List<id>(subMap.keyset());
                else
                    return null;
            }  
            set; }
        
        public map<id, List<string>> issuesMap { get; set; }
        public map<id, List<string>> infoMap { get; set; }
        public map<id, list<alink>> linksMap { get; set; }

        public string subMapKeyString {
            get {
                if (subMap == null && submap.size() == 0) return '';
                return String.join((List<string>)new List<Id>(subMap.keyset()), ';');
            }
        }
        public string issuesMapKeyString {
            get {
                if (issuesMap == null && issuesMap.size() == 0) return '';
                return String.join((List<string>)new List<Id>(issuesMap.keyset()), ';');
            }
        }
        public string infoMapKeyString {
            get {
                if (infoMap == null && infoMap.size() == 0) return '';
                return String.join((List<string>)new List<Id>(infoMap.keyset()), ';');
            }
        }
        public string linksMapKeyString {
            get {
                if (linksMap == null && linksMap.size() == 0) return '';
                return String.join((List<string>)new List<Id>(linksMap.keyset()), ';');
            }
        }

        public boolean showParentAssetColumns { get; set; }
        
        public aSection(string s)
        {
            showSection = false;
            name = s;
            subMap = new map<id, list<mySubscription>>();
            issuesMap = new map<id, List<string>>();
            infoMap = new map<id, List<string>>();
            linksMap = new map<id, list<alink>>();
            showParentAssetColumns = true;
        }
    }
    
    public class aLink
    {
        public string preText { get; set; }
        public string value { get; set; }
        public string action { get; set; }
        
        public aLink(string p, string v, string a)
        {
            preText = p;
            value = v;
            action = a;
        }
    }
    
    public static void FixManuallyClonedKSSubscription(id ksId)
    {    
        
        // ***************************************************************
        //       MANUALLY CLONED KS SUBSCRIPTION - fix the remaining fields after fixing the UI fields
        // ***************************************************************
        
        //Id of the KS subscription manually cloned through the UI, all UI fields set / cleared
        
        if (ksId == null) throw new SBException('ksId is null');    
        
        sbqq__subscription__c ksSub = [SELECT Id, sbqq__productid__c, Name, SBQQ__OptionLevel__c, SBQQ__OptionType__c, SBQQ__ProductName__c, SBQQ__ProductOption__c, 
                                       sbqq__productoption__r.sbqq__configuredsku__r.productcode, sbqq__productoption__r.sbqq__optionalsku__r.productcode, 
                                       SBQQ__RequiredById__c,SBQQ__RootId__c, primary_asset__c, primary_asset__r.productcode, primary_asset__r.product2id,
                                       primary_asset__r.name, primary_asset__r.sbqq__requiredbyasset__c, primary_asset__r.sbqq__requiredbyasset__r.productcode
                                       FROM SBQQ__Subscription__c WHERE id = :ksId limit 1];
        
        if (ksSub == null) throw new SBException('Cannot find KS subscription with id ' + ksId);    
        
        ksSub.sbqq__requiredById__c = ksSub.primary_asset__c;
        ksSub.sbqq__rootId__c = ksSub.primary_Asset__c;
        ksSub.sbqq__optionLevel__c = 1;
        ksSub.sbqq__optionType__c = 'Related Product';
        ksSub.integration_id__c = null;
        
        ksSub.sbqq__listprice__c = null;
        ksSub.sbqq__netprice__c = null;
        ksSub.sbqq__customerprice__c = null;
        ksSub.SBQQ__RenewalPrice__c = null; //LDW added
        
        try {
            //Asset is already the PK, subscription is the KS, need that renewal product option id
            sbqq__productoption__c ksOpt = [select id, sbqq__configuredsku__c, sbqq__optionalsku__c from sbqq__productoption__c
                                            where sbqq__configuredsku__c = :ksSub.primary_asset__r.product2id
                                            and sbqq__optionalsku__c = :ksSub.sbqq__productid__c
                                            and is_renewal_feature__c = true limit 1];
            ksSub.sbqq__productOption__c = ksOpt.id;
        } catch (Exception ex)
        {
        }
        
        update ksSub;
        
    }
    
    public static id ClonePSSubscriptionToMakeKS_PBAsset(id psId)
    {    
        // ***************************************************************
        //       Clone PS to make KS - when the PS asset is the PB
        // ***************************************************************
        
        //Id of the PS subscription to clone
        if (psId == null) throw new SBException('psId is null'); 
        
        //Build the "select *..." query
        String subFields = OpptyQuoteCloneWithNewAccount.getCreatableFieldNames('sbqq__subscription__c');
        subFields += ', primary_asset__r.SBQQ__RequiredByAsset__c, primary_asset__r.sbqq__requiredbyasset__r.product2id, primary_Asset__r.sbqq__requiredbyasset__r.productcode ';
        List<String> fillers = new String[]{subFields, 'id = :psId'};
            String sql = String.format('SELECT {0} from sbqq__subscription__c where {1} limit 1', fillers);
        sbqq__subscription__c psSub = database.query(sql);
        
        if (psSub == null) throw new SBException('cannot find PS subscription with id ' + psId);
        if (psSub.primary_asset__c == null) throw new SBException('this code only works if the PB asset has a primary asset');
        if (psSub.primary_asset__r.sbqq__requiredbyasset__c == null) throw new SBException('PB asset needs to have a Required By Asset');
        if (psSub.primary_asset__r.sbqq__requiredbyasset__r.product2id == null) throw new SBException('PB asset Required By Asset doesnt have a product');
        
        //Clone, do not preserve original dates
        sbqq__subscription__c ksSub = psSub.clone(false, true, false); 
        
        //Clear out these fields
        ksSub.sbqq__listprice__c = null;
        ksSub.sbqq__netprice__c = null;
        ksSub.sbqq__customerprice__c = null;
        ksSub.SBQQ__RenewalPrice__c = null; //LDW added
        ksSub.entitlement_id__c = null;
        ksSub.sbqq__quoteline__c = null;
        ksSub.sbqq__orderproduct__c = null;
        ksSub.integration_id__c = null;
        
        //Get the PK's renewal product option (the PB asset's parent asset is the PK), to determne the KS SKU
        string sku = psSub.primary_Asset__r.sbqq__requiredbyasset__r.productcode;
        List<sbqq__productoption__c> ksOptList = [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                                                  sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                                                  from sbqq__productoption__c
                                                  where sbqq__configuredsku__c = :psSub.primary_asset__r.sbqq__requiredbyasset__r.product2id
                                                  and is_renewal_feature__c = true
                                                  and SBQQ__Required__c = true];
        
        if (ksOptList == null || ksOptList.size() == 0) 
        {
            //Try without required flag on product option
            ksOptList = [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                         sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                         from sbqq__productoption__c
                         where sbqq__configuredsku__c = :psSub.primary_asset__r.sbqq__requiredbyasset__r.product2id
                         and is_renewal_feature__c = true];
        }
        
        if (ksOptList == null || ksOptList.size() == 0) throw new SBException('ksOptList is null');
        
        if (ksOptList.size() > 1) 
        {
            //Try with product code search & replace - PK to KS
            sku = sku.replace('-PK', '-KS');
            ksOptList = [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                         sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                         from sbqq__productoption__c
                         where sbqq__configuredsku__c = :psSub.primary_asset__r.sbqq__requiredbyasset__r.product2id
                         and is_renewal_feature__c = true
                         and SBQQ__Required__c = true
                         and sbqq__optionalsku__r.productcode = :sku];  //Search for a particular SKU
            
            if (ksOptList == null || ksOptList.size() == 0) 
            {
                //Try without required flag on product option
                ksOptList = [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                             sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                             from sbqq__productoption__c
                             where sbqq__configuredsku__c = :psSub.primary_asset__r.sbqq__requiredbyasset__r.product2id
                             and is_renewal_feature__c = true
                             and sbqq__optionalsku__r.productcode = :sku ]; //Search for a particular SKU
            }            
        }
        
        if (ksOptList == null || ksOptList.size() == 0) throw new SBException('ksOptList is null');
        if (ksOptList.size() > 1) throw new SBException('ksOptList found 2 matches');
        
        sbqq__productoption__c ksOpt = ksOptList[0];
        
        system.debug('*** ldw found product option ' + ksOpt.sbqq__configuredsku__r.name + ' ' + ksOpt.sbqq__optionalsku__r.name);
        
        ksSub.sbqq__product__c = ksOpt.sbqq__optionalsku__c;
        ksSub.sbqq__requiredbyproduct__c = psSub.primary_asset__r.sbqq__requiredbyasset__r.product2id;
        ksSub.primary_asset__c = psSub.primary_asset__r.SBQQ__RequiredByAsset__c;
        
        ksSub.sbqq__requiredById__c = ksSub.primary_asset__c;
        ksSub.sbqq__rootId__c = ksSub.primary_Asset__c;
        ksSub.sbqq__optionLevel__c = 1;
        ksSub.sbqq__optionType__c = 'Related Product';
        ksSub.sbqq__productOption__c = ksOpt.id;
        ksSub.integration_id__c = null;
        
        insert ksSub;
        system.debug('*** ldw new KS subscription is ' + ksSub.id);
        
        return ksSub.id;
    }
    
    
    public static id ClonePSSubscriptionToMakeKS_PKAsset(id psId)
    { 
        
        // ***************************************************************
        //       Clone PS to make KS - when the PS asset is the PK
        // ***************************************************************
        
        //Id of the subscription to clone
        if (psId == null) throw new SBException('psId is null'); 
        
        //Build the "select *..." query
        String subFields = OpptyQuoteCloneWithNewAccount.getCreatableFieldNames('sbqq__subscription__c');
        subFields += ', primary_asset__r.SBQQ__RequiredByAsset__c, primary_asset__r.product2id ';
        List<String> fillers = new String[]{subFields, 'id = :psId'};
            String sql = String.format('SELECT {0} from sbqq__subscription__c where {1} limit 1', fillers);
        sbqq__subscription__c psSub = database.query(sql);
        
        if (psSub == null) throw new SBException('cannot find PS subscription with id ' + psId);
        if (psSub.primary_asset__c == null) throw new SBException('this code only works if the PB asset has a primary asset');
        if (psSub.primary_asset__r.product2id == null) throw new SBException('PB Primary Asset doesnt have a product');
        
        //Clone, do not preserve original dates
        sbqq__subscription__c ksSub = psSub.clone(false, true, false); 
        
        //Clear out these fields
        ksSub.sbqq__listprice__c = null;
        ksSub.sbqq__netprice__c = null;
        ksSub.sbqq__customerprice__c = null;
        ksSub.SBQQ__RenewalPrice__c = null; //LDW added
        ksSub.entitlement_id__c = null;
        ksSub.sbqq__quoteline__c = null;
        ksSub.sbqq__orderproduct__c = null;
        ksSub.integration_id__c = null;
        
        //Get the PK's renewal product option (the asset is the PK), to determine the KS SKU
        sbqq__productoption__c ksOpt = [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                                        sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                                        from sbqq__productoption__c
                                        where sbqq__configuredsku__c = :psSub.primary_asset__r.product2id
                                        and is_renewal_feature__c = true limit 1];
        
        if (ksOpt == null) throw new SBException('cannot find PS subscription with id ' + psId);
        if (ksOpt.sbqq__optionalsku__c == null) throw new SBException('cannot find PS subscription with id ' + psId);
        
        system.debug('*** ldw found product option ' + ksOpt.sbqq__configuredsku__r.name + ' ' + ksOpt.sbqq__optionalsku__r.name);
        ksSub.sbqq__product__c = ksOpt.sbqq__optionalsku__c;
        ksSub.sbqq__requiredbyproduct__c = psSub.primary_asset__r.product2id;
        ksSub.primary_asset__c = psSub.primary_asset__c;
        
        ksSub.sbqq__requiredById__c = ksSub.primary_asset__c;
        ksSub.sbqq__rootId__c = ksSub.primary_Asset__c;
        ksSub.sbqq__optionLevel__c = 1;
        ksSub.sbqq__optionType__c = 'Related Product';
        ksSub.sbqq__productoption__c = ksOpt.id;
        
        insert ksSub;
        system.debug('*** ldw new KS subscription is ' + ksSub.id);
        
        return ksSub.id;
    }
    
    
    public static void FixPSSubscriptionsUnderKS_PBAsset(id ksId, boolean ignoreProductOptionError)
    {
        // ***************************************************************
        //       Fix the PS under the KS - if the PS Asset is still the PB (grouping by PB asset's parent asset)
        // ***************************************************************
        
        //Id of the KS subscription
        if (ksId == null) throw new SBException('ksId is null'); 
        
        //Get the KS subscription
        sbqq__subscription__c ksSub = [SELECT Id, sbqq__contractNumber__c, SBQQ__Product__c, Name, SBQQ__OptionLevel__c, SBQQ__OptionType__c, SBQQ__ProductName__c, SBQQ__ProductOption__c, 
                                       sbqq__productoption__r.sbqq__configuredsku__r.productcode, sbqq__productoption__r.sbqq__optionalsku__r.productcode, 
                                       SBQQ__RequiredById__c,SBQQ__RootId__c, primary_asset__c, primary_asset__r.productcode, primary_asset__r.product2id,
                                       primary_asset__r.name, primary_asset__r.sbqq__requiredbyasset__c, primary_asset__r.sbqq__requiredbyasset__r.productcode, sbqq__productid__c
                                       FROM SBQQ__Subscription__c WHERE id = :ksId limit 1];
        
        system.debug('*** ldw found ks subscription ' + ksSub.name + ' ' + ksSUb.id);
        
        if (ksSub == null) throw new SBException('cannot find KS subscription with id ' + ksId);
        if (ksSub.primary_asset__c == null) throw new SBException('KS primary asset cannot be null');
        if (ksSub.sbqq__contractnumber__c == null) throw new SBException('KS contract number cannot be null');
        
        //Get the subscriptions, their PB assets have the same parent asset (the PK asset on the KS subscription)
        List<sbqq__subscription__c> subIdList = [SELECT Id, SBQQ__Product__c, Name, SBQQ__OptionLevel__c, SBQQ__OptionType__c, SBQQ__ProductName__c, SBQQ__ProductOption__c, 
                                                 sbqq__productoption__r.sbqq__configuredsku__r.productcode, sbqq__productoption__r.sbqq__optionalsku__r.productcode, 
                                                 SBQQ__RequiredById__c,SBQQ__RootId__c, primary_asset__c, primary_asset__r.productcode, primary_asset__r.product2id,
                                                 primary_asset__r.name, primary_asset__r.sbqq__requiredbyasset__c, primary_asset__r.sbqq__requiredbyasset__r.productcode
                                                 from sbqq__subscription__c 
                                                 where primary_asset__r.sbqq__requiredbyasset__c = :ksSub.primary_asset__c 
                                                 and sbqq__contractnumber__c = :ksSub.sbqq__contractnumber__c
                                                 and sbqq__terminateddate__c = null];
        
        if (subIdList == null || subIdList.size() == 0) throw new SBException('No PS subscriptions found');
        
        //Get the PS product to query for their options - NOTE:  We want the KS to PS here, not the PB to PS
        map<id,id> psToPbMap = new map<id,id>();
        for(sbqq__subscription__c s : subIdList)
        {
            if (s.SBQQ__Product__c == null || ksSub.sbqq__product__c == null) throw new SBException('subscription product or ks product is null: ' + s.SBQQ__Product__c + ' ' + ksSub.sbqq__product__c);
            
            system.debug('*** ldw adding product ' + s.SBQQ__Product__c + ' ' + s.sbqq__productname__c + ' from ' + s.name);
            psToPbMap.put(s.SBQQ__Product__c, ksSub.sbqq__product__c);      // This is wrong:  s.primary_asset__r.product2id);  
        }
        
        //Get the renewal options (the PB option...hopefully there's only 1)
        map<id, id> psToPbOptIdMap = new map<id, id>();
        for (sbqq__productoption__c o : [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                                         sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                                         from sbqq__productoption__c
                                         where sbqq__configuredsku__c in :psToPbMap.values()
                                         and sbqq__optionalsku__c in :psToPbMap.keyset()]) //this feature is null
        {
            system.debug('*** ldw adding product option ' + o.id + ' ' + o.sbqq__optionalsku__c + ' ' + o.sbqq__optionalsku__r.name + ' ' + o.sbqq__configuredsku__r.name);
            psToPbOptIdmap.put(o.sbqq__optionalsku__c, o.id);
        }
        
        if (!ignoreProductOptionError && (psToPbOptIdmap == null || psToPbOptIdmap.size() == 0)) throw new SBException('product options set is null');
        if (ksSub.primary_asset__c == null) throw new SBException('ksSub primary asset is null');
        
        //Update the subscriptions
        for (sbqq__subscription__c s : subIdList)
        {
            s.sbqq__requiredbyid__c = ksid;
            s.sbqq__rootid__c = ksSub.id;   //cory said this is the ks sub not the ks asset:  ksSub.primary_asset__c;       
            s.sbqq__optionlevel__c = 2;
            s.sbqq__optiontype__c = 'Component';
            s.sbqq__productoption__c = psToPbOptIdMap.containskey(s.sbqq__product__c) ? psToPbOptIdMap.get(s.SBQQ__Product__c) : null;
            s.SBQQ__RequiredByProduct__c = ksSub.sbqq__productid__c;    //The parent product of a PS sub is the KS product, not the PB
            
            //s.audit_comments__c = s.primary_asset__c; //store here in case cory says the next line is wrong
            //s.primary_asset__c = ksSub.primary_asset__c;
        }
        update subIdList;
    }
    
    
    
    public static void FixPSSubscriptionsUnderKS_PKAsset(id ksId, boolean ignoreProductOptionError)
    {
        // ***************************************************************
        //       Fix the PS under the KS - if the PS Asset is already updated to the PK (grouping by PB asset's parent asset)
        // ***************************************************************
        
        //Id of the KS subscription
        if (ksId == null) throw new SBException('ksId is null'); 
        
        //Get the KS subscription
        sbqq__subscription__c ksSub = [SELECT Id, sbqq__contractNumber__c, SBQQ__Product__c, Name, SBQQ__OptionLevel__c, SBQQ__OptionType__c, SBQQ__ProductName__c, SBQQ__ProductOption__c, 
                                       sbqq__productoption__r.sbqq__configuredsku__r.productcode, sbqq__productoption__r.sbqq__optionalsku__r.productcode, 
                                       SBQQ__RequiredById__c,SBQQ__RootId__c, primary_asset__c, primary_asset__r.productcode, primary_asset__r.product2id,
                                       primary_asset__r.name, primary_asset__r.sbqq__requiredbyasset__c, primary_asset__r.sbqq__requiredbyasset__r.productcode, sbqq__productid__c
                                       FROM SBQQ__Subscription__c WHERE id = :ksId limit 1];
        
        if (ksSub == null) throw new SBException('ksSub is null');
        if (ksSub.primary_asset__c == null) throw new SBException('ksSub.primary_asset__c is null');
        if (ksSub.sbqq__contractnumber__c == null) throw new SBException('ksSub.sbqq__contractnumber__c is null');
        
        system.debug('*** ldw found ks subscription ' + ksSub.name + ' ' + ksSUb.id);
        
        //Get the list of PS subscriptions - have the same parent asset (the PK)
        List<sbqq__subscription__c> subIdList = [SELECT Id, SBQQ__Product__c, Name, SBQQ__OptionLevel__c, SBQQ__OptionType__c, SBQQ__ProductName__c, SBQQ__ProductOption__c, 
                                                 sbqq__productoption__r.sbqq__configuredsku__r.productcode, sbqq__productoption__r.sbqq__optionalsku__r.productcode, 
                                                 SBQQ__RequiredById__c,SBQQ__RootId__c, primary_asset__c, primary_asset__r.productcode, primary_asset__r.product2id,
                                                 primary_asset__r.name, primary_asset__r.sbqq__requiredbyasset__c, primary_asset__r.sbqq__requiredbyasset__r.productcode
                                                 from sbqq__subscription__c 
                                                 where primary_asset__c = :ksSub.primary_asset__c
                                                 and sbqq__contractnumber__c = :ksSub.sbqq__contractnumber__c
                                                 and id != :ksSub.id
                                                 and sbqq__terminateddate__c = null];
        
        if (subIdList == null || subIdList.size() == 0) throw new SBException('subIdList is null');
        
        //Get the PS products to query for their options - NOTE:  We want the KS to PS here, not the PB to PS
        map<id,id> psToPbMap = new map<id,id>();    
        for(sbqq__subscription__c s : subIdList)
        {
            if (s.SBQQ__Product__c == null || ksSub.sbqq__product__c == null) throw new SBException('product is null ' + s.SBQQ__Product__c + ' ' + ksSub.sbqq__product__c);
            
            system.debug('*** ldw adding product ' + s.SBQQ__Product__c + ' ' + s.sbqq__productname__c + ' from ' + s.name);
            psToPbMap.put(s.SBQQ__Product__c, ksSub.sbqq__product__c);      
        }
        
        
        //Get their renewal options (the PB option...hopefully there's only 1)
        map<id, id> psToPbOptIdMap = new map<id, id>();
        for (sbqq__productoption__c o : [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                                         sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                                         from sbqq__productoption__c
                                         where sbqq__configuredsku__c in :psToPbMap.values()
                                         and sbqq__optionalsku__c in :psToPbMap.keyset()])  //this feature is null
        {
            system.debug('*** ldw adding product option ' + o.id + ' ' + o.sbqq__optionalsku__c + ' ' + o.sbqq__optionalsku__r.name + ' ' + o.sbqq__configuredsku__r.name);
            psToPbOptIdmap.put(o.sbqq__optionalsku__c, o.id);   //PS, renewal option w/ KS product as configured SKU
        }
        
        if (!ignoreProductOptionError && (psToPbOptIdmap == null || psToPbOptIdmap.size() == 0)) throw new SBException('psToPbOptIdmap is null');
        if (kssub.primary_asset__r.name == null) throw new SBException('kssub.primary_asset__r.name is null ');
        
        //Get the child assets
        map<string, id> pbProductToAssetMap = new map<string, id>();
        for (asset a : [select id, name, productcode from asset where sbqq__requiredbyasset__r.name = :kssub.primary_asset__r.name])
        {
            system.debug('*** ldw adding asset ' + a.productcode + ' ' + a.name + ' ' + a.id);
            pbProductToAssetMap.put(a.productcode, a.id);
        }
        
        if (pbProductToAssetMap == null || pbProductToAssetMap.size() == 0) throw new SBException('pbProductToAssetMap is null');
        
        for (sbqq__subscription__c s : subIdList)
        {
            system.debug('*** ldw working on subscription ' + s.SBQQ__Product__c + ' ' + s.SBQQ__ProductName__c);
            
            s.sbqq__requiredbyid__c = ksid;
            s.sbqq__rootid__c = ksSub.id;   //cory said this is the ks sub not the ks asset:  ksSub.primary_asset__c;       
            s.sbqq__optionlevel__c = 2;
            s.sbqq__optiontype__c = 'Component';
            s.sbqq__productoption__c = psToPbOptIdMap.containskey(s.SBQQ__Product__c) ? psToPbOptIdMap.get(s.SBQQ__Product__c) : null;
            //s.primary_asset__c = ksSub.primary_asset__c;  <-- supposed to be the PB asset but I'm debugging the ids for now
            s.SBQQ__RequiredByProduct__c = ksSub.sbqq__productid__c;    //The parent product of a PS sub is the KS product, not the PB
        }
        update subIdList;
    }
    
    
    
    public static void FixStandaloneSubscriptions(id conId, boolean ignoreProductOptionError)
    {
        // ***************************************************************
        //       Fix the PS - standalone products
        // ***************************************************************
        
        //Id of the contract
        
        if (conId == null) throw new SBException('contract id is null');
        
        //Get the subscriptions
        List<sbqq__subscription__c> subIdList = [SELECT Id, SBQQ__Product__c, Name, SBQQ__OptionLevel__c, SBQQ__OptionType__c, SBQQ__ProductName__c, SBQQ__ProductOption__c, 
                                                 sbqq__productoption__r.sbqq__configuredsku__r.productcode, sbqq__productoption__r.sbqq__optionalsku__r.productcode, 
                                                 SBQQ__RequiredById__c,SBQQ__RootId__c, primary_asset__c, primary_asset__r.productcode, primary_asset__r.product2id,
                                                 primary_asset__r.name, primary_asset__r.sbqq__requiredbyasset__c, primary_asset__r.sbqq__requiredbyasset__r.productcode
                                                 from sbqq__subscription__c 
                                                 where SBQQ__Contract__c = :conId
                                                 and (not sbqq__productname__c like '%-KS%')
                                                 and primary_asset__r.sbqq__requiredbyasset__c = null 
                                                 and primary_asset__c != null
                                                 and sbqq__terminateddate__c = null];
        
        if (subIdList == null || subIdList.size() == 0) throw new SBException('subscription list is null');
        
        //Get the PS products to query for their options
        map<id,id> psToPbMap = new map<id,id>();
        for(sbqq__subscription__c s : subIdList)
        {
            if (s.sbqq__product__c == null) throw new SBException('product is null ' + s);
            if (s.primary_asset__c == null) throw new SBException('primary asset is null '+ s);
            if (s.primary_asset__r.product2id == null) throw new SBException('primary asset product is null '+ s);
            
            system.debug('*** ldw adding product ' + s.sbqq__productname__c + ' ' + s.primary_asset__r.productcode + ' from ' + s.name);
            psToPbMap.put(s.SBQQ__Product__c, s.primary_asset__r.product2id);   //PS, PB
        }
        
        if (psToPbMap == null || psToPbMap.size() == 0) throw new SBException('psToPbMap is null');
        
        //Get the renewal options (the PB option...hopefully there's only 1)
        map<id, id> psToPbOptIdMap = new map<id, id>();
        for (sbqq__productoption__c o : [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                                         sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                                         from sbqq__productoption__c
                                         where sbqq__configuredsku__c in :psToPbMap.values()
                                         and sbqq__optionalsku__c in :psToPbMap.keyset()
                                         and is_renewal_feature__c = true])
        {
            system.debug('*** ldw adding product option ' + o.id + ' ' + o.sbqq__optionalsku__c + ' ' + o.sbqq__optionalsku__r.name + ' ' + o.sbqq__configuredsku__r.name);
            psToPbOptIdmap.put(o.sbqq__optionalsku__c, o.id);
        }
        
        if (!ignoreProductOptionError && (psToPbOptIdmap == null || psToPbOptIdmap.size() == 0)) throw new SBException('psToPbOptIdmap is null');
        
        //Update the subscriptions
        for (sbqq__subscription__c s : subIdList)
        {
            s.sbqq__requiredbyid__c = s.primary_asset__c;
            s.sbqq__rootid__c = s.primary_asset__c;
            s.sbqq__optionlevel__c = 1;
            s.sbqq__optiontype__c = 'Related Product';
            s.sbqq__productoption__c = psToPbOptIdMap.containskey(s.sbqq__product__c) ? psToPbOptIdMap.get(s.SBQQ__Product__c) : null;
            s.SBQQ__RequiredByProduct__c = s.primary_asset__r.product2id;   //The parent product of a standalone sub is the PB product
        }
        update subIdList;
    }
    
    
    
    public static void FixAssets_PKandChildren(string assetName, boolean ignoreProductOptionError)
    {
        // ***************************************************************
        //       Fix the ASSETS
        // ***************************************************************
        
        //Id of the PK asset
        if (assetName == null) throw new SBException('assetName is missing');
        
        //Get the pk asset
        asset pkAsset = [SELECT Id, name, product2id, productcode FROM asset WHERE name = :assetName limit 1];
        
        if (pkAsset == null) throw new SBException('cannot find pk asset with name ' + assetName);
        
        system.debug('*** ldw found pk asset ' + pkAsset.name + ' ' + pkAsset.productcode);
        
        //Get the child PB assets, their required by asset is the one above
        List<asset> assetList = [SELECT Id, name, product2id, productcode, RootAssetId, SBQQ__OptionLevel__c, SBQQ__OptionType__c, 
                                 SBQQ__ProductOption__c, SBQQ__RequiredByAsset__c, SBQQ__RequiredById__c, 
                                 SBQQ__RequiredByProduct__c, SBQQ__RootAsset__c, SBQQ__RootId__c 
                                 FROM Asset
                                 where sbqq__requiredbyasset__r.name = :assetName];
        
        if (assetList == null || assetList.size() == 0) throw new SBException('assetList is null');
        
        //Get the PB products to query for their options
        map<id,id> psToPbMap = new map<id,id>();
        for(asset a : assetList)
        {
            if (a.product2id == null || pkAsset.product2id == null) throw new SBException('product is null ' + a.product2id + ' ' + pkAsset.product2id);
            
            system.debug('*** ldw adding product ' + a.productcode + ' from ' + a.name);
            psToPbMap.put(a.product2id, pkAsset.product2id);    //pb, pk
        }
        
        //Get the renewal options (the PB option...hopefully there's only 1)
        map<id, id> psToPbOptIdMap = new map<id, id>();
        for (sbqq__productoption__c o : [select id, sbqq__configuredsku__c, sbqq__optionalsku__c, 
                                         sbqq__optionalsku__r.name, sbqq__configuredsku__r.name
                                         from sbqq__productoption__c
                                         where sbqq__configuredsku__c in :psToPbMap.values()
                                         and sbqq__optionalsku__c in :psToPbMap.keyset()])  //feature is blank
        {
            system.debug('*** ldw adding product option ' + o.id + ' ' + o.sbqq__optionalsku__c + ' ' + o.sbqq__optionalsku__r.name + ' ' + o.sbqq__configuredsku__r.name);
            psToPbOptIdmap.put(o.sbqq__optionalsku__c, o.id);
        }
        
        if (!ignoreProductOptionError && (psToPbOptIdmap == null || psToPbOptIdmap.size() == 0)) throw new SBException('psToPbOptIdmap is null');
        
        //Update the assets
        for (asset a : assetList)
        {
            a.sbqq__optionlevel__c = 1;
            a.sbqq__optiontype__c = 'Component';
            a.sbqq__productoption__c = psToPbOptIdMap.containsKey(a.product2id) ? psToPbOptIdMap.get(a.product2id) : null;
            
            a.sbqq__requiredbyid__c = null;
            a.sbqq__requiredbyproduct__c = pkAsset.product2id;
            a.sbqq__rootasset__c = pkAsset.id;
            a.sbqq__rootid__c = pkAsset.id;
        }
        update assetlist;
    }
    
    
    public static void FixAssets_Standalone(id conId)
    {    
        // ***************************************************************
        //       Fix the ASSETS - STANDALONE
        // ***************************************************************
        
        //Id of the contract
        if (conId == null) throw new SBException('conId is missing');
        
        //Get the child PB assets, their required by asset is the one above
        List<asset> assetList = [SELECT Id, name, product2id, productcode, RootAssetId, SBQQ__OptionLevel__c, SBQQ__OptionType__c, 
                                 SBQQ__ProductOption__c, SBQQ__RequiredByAsset__c, SBQQ__RequiredById__c, 
                                 SBQQ__RequiredByProduct__c, SBQQ__RootAsset__c, SBQQ__RootId__c 
                                 FROM Asset
                                 where (not productcode like '%-PK%')
                                 and sbqq__requiredbyasset__r.name = null
                                 and id in (select primary_asset__c 
                                            from sbqq__subscription__c 
                                            where sbqq__contract__c =:conId)];
        
        if (assetList == null || assetList.size() == 0) throw new SBException('assetList is null');
        
        //Update the assets
        for(asset a : assetList)
        {
            system.debug('*** ldw adding product ' + a.productcode + ' from ' + a.name + ', required by ' + a.sbqq__requiredbyasset__c);
            
            a.sbqq__optionlevel__c = null;
            a.sbqq__optiontype__c = null;
            a.sbqq__productoption__c = null;
            
            a.sbqq__requiredbyid__c = null;
            a.sbqq__requiredbyproduct__c = a.product2id;
            a.sbqq__rootasset__c = null;
            a.sbqq__rootid__c = a.id;
        }
        update assetlist;
        
    }
    
    public static void HowManyChildAssets(id ksId, boolean includeNames)
    {
        sbqq__subscription__c sub = [select id, sbqq__contract__c, primary_asset__r.name from sbqq__subscription__c where id = :ksId];
        string assetName = sub.primary_asset__r.name;
        string childrenNames = '';
        List<sbqq__subscription__c> childSubs = [select id, primary_asset__r.name from sbqq__subscription__c 
                                                 where primary_asset__r.sbqq__requiredbyasset__r.name = :assetName
                                                 and sbqq__contract__c = :sub.sbqq__contract__c];
        if (childSubs != null || childSubs.size() > 0)
        {
            childrenNames = assetName + ' sub has ' + childSubs.size() + ' children subs: ';
            
            for (sbqq__subscription__c s : childSubs)
            {
                if (includeNames) childrenNames += s.primary_asset__r.name + ', ';
            }
        }
        else
        {
            childrenNames = assetName + ' sub has no children subs: ';
        }
        childrenNames += '\r\n\r\n';
        List<asset> children = [select id, name, productcode from asset where sbqq__requiredbyasset__r.name = :assetName];
        if (children == null || children.size() == 0) throw new sbexception(assetname + ' has no child assets');
        childrenNames += 'Should have ' + children.size() + ' child assets: ';
        for (asset a : children)
        {
            if (includeNames) childrenNames += a.name + ', ';
        }
        throw new sbexception(childrenNames);
    }
    
    public static void updatePrimaryAssetFromQuoteLine(string contractId, boolean overwritePrimaryAsset)
    {
        // ***************************************************************
        //       Update asset on subscriptions from last year's quote line's renewed subscription
        // ***************************************************************
        
        //Id of the contract
        if (contractId == null) throw new SBException('contractId is missing');
        
        //Get the subscriptions
        List<sbqq__subscription__c> toUpd = new list<sbqq__subscription__c>();
        for (sbqq__subscription__c s :  [SELECT Id, name, SBQQ__ProductName__c, SBQQ__QuoteLine__r.Renewed_Asset__c, 
                                         sbqq__quoteline__r.SBQQ__RenewedSubscription__r.primary_asset__c, sbqq__quoteline__r.SBQQ__RenewedSubscription__r.primary_asset__r.name,
                                         primary_asset__c, primary_asset__r.productcode, primary_asset__r.name, 
                                         primary_asset__r.sbqq__requiredbyasset__c, primary_asset__r.sbqq__requiredbyasset__r.name, primary_asset__r.sbqq__requiredbyasset__r.productcode
                                         FROM SBQQ__Subscription__c WHERE SBQQ__Contract__c =: contractId])
        {
            //Update only blank subs unless the override flag is set, 
            if ((s.primary_asset__c == null || overwritePrimaryAsset) && 
                s.sbqq__quoteline__r.SBQQ__RenewedSubscription__r.primary_asset__c != null)
            {
                system.debug('*** ldw found ' + s.sbqq__quoteline__r.SBQQ__RenewedSubscription__r.primary_asset__c + ' for sub ' + s.name + '(' + s.sbqq__productname__c + ')');
                s.primary_asset__c = s.sbqq__quoteline__r.SBQQ__RenewedSubscription__r.primary_asset__c;
                toUpd.add(s);
            }
            else
            {
                system.debug('*** ldw no quote line or quote line asset, or sub already has an asset');
            }
        }
        if (toUpd != null && toUpd.size() > 0)
        {
            update toUpd;
        }
    }
    
    public static void convertChildPKAssetToPBAsset(string ksId)
    {
        //Convert PK asset to PB asset
        
        //Id of the KS Subscription
        if (ksId == null) throw new SBException('ksId is missing');
        
        //Get the KS Sub
        sbqq__subscription__c ksSub = [select id, primary_asset__r.name, SBQQ__Contract__c from sbqq__subscription__c where id = :ksId];
        string assetName = ksSub.primary_asset__r.name;
        system.debug('*** ldw ks sub primary asset ' + assetname);
        
        //Get the PK's child assets
        map<string, id> childAssetMap = new map<string, id>();
        for (asset a : [select id, name, productcode from asset where sbqq__requiredbyasset__r.name = :assetName])
        {
            system.debug('*** ldw adding child asset ' + a.productcode + ' ' + a.name);
            childAssetMap.put(a.productcode, a.id);    
        }
        if (childAssetMap == null || childAssetMap.size() == 0)
        {
            system.debug('*** ldw no child assets');
            throw new SBException('KS Sub has no child assets');
        }
        
        //Get the child subs
        List<sbqq__subscription__c> toUpd = [select id, SBQQ__ProductName__c, primary_asset__c from sbqq__subscription__c
                                             where SBQQ__Contract__c = :ksSub.SBQQ__Contract__c
                                             and primary_asset__c = :ksSub.primary_asset__c
                                             and id != :ksId];   
        system.debug('*** ldw toUpd.size ' + toUpd.size());
        
        //Update - do a simple search & replace on the SUB sku (PS) to the asset SKU (PB) to try and find the match
        integer iUpdated = 0;
        for (sbqq__subscription__c s : toUpd)
        {
            string sKey = s.sbqq__productname__c;
            sKey = sKey.replace('-PS', '-PB');
            
            if (childAssetMap.containskey(sKey))
            {
                s.primary_asset__c = childAssetMap.get(sKey);
                system.debug('*** ldw setting ' + s.sbqq__productname__c + ' (' + sKey + ') to asset id ' + s.primary_asset__c);
                iUpdated ++;
            }
            else
            {
                system.debug('*** ldw no child asset found for ' + s.sbqq__productname__c + '(' + sKey + ')');
            }
        }
        if (iUpdated > 0)
            update toUpd;  
    }
    
    public static void findAndCloneMissingChildSubs_PART1(string ksId, boolean debugOnly)
    {
        //Compares pack asset's child assets to subscription on the contract to see if there are others missing.  We typically only want to clone last year's sub
        // but not subs from several years back...those are typically obsolete.  So run this first in debug only so you can see in the log what it's going to clone
        // before the actual inset.
        
        
        //Id of the KS Subscription
        if (ksId == null) throw new SBException('ksId is missing');
        
        //Get the KS Subscription        
        sbqq__subscription__c ksSub = [select id, primary_asset__r.name, SBQQ__Contract__c from sbqq__subscription__c where id = :ksId];
        string assetName = ksSub.primary_asset__r.name;
        system.debug('*** ldw ks sub primary asset ' + assetname);
        
        //Get children subscriptions
        map<id, sbqq__subscription__c> ksSubList = new map<id, sbqq__subscription__c>([select id, sbqq__productname__c from sbqq__subscription__c
                                                                                       where sbqq__contract__c = :ksSub.sbqq__contract__c
                                                                                       and primary_asset__r.sbqq__requiredbyasset__r.name = :assetname]);
        
        String subFields = OpptyQuoteCloneWithNewAccount.getCreatableFieldNames('sbqq__subscription__c');
        string sql = 'select id, name, productcode, (select ' + subFields + 
            ' from related_subscriptions__r order by sbqq__enddate__c desc limit 1) ' +
            ' from asset where sbqq__requiredbyasset__r.name = :assetName';
        system.debug('*** ldw sql ' + sql);
        
        //Get children assets
        List<asset> childAssets = database.query(sql);
        system.debug('*** ldw child assets ' + childAssets.size());
        
        list<sbqq__subscription__c> toIns = new list<sbqq__subscription__c>();
        for (asset a : childAssets)
        {
            if (a.related_subscriptions__r != null && a.related_subscriptions__r.size() == 1)
            {
                sbqq__subscription__c oldS = a.related_subscriptions__r[0];
                if (ksSubList.containskey(oldS.id))
                {
                    system.debug('*** ldw contract already includes sub for ' + oldS.sbqq__productname__c + ' ' + oldS.sbqq__startdate__c + ' ' + oldS.sbqq__enddate__c);
                }
                else
                {
                    //Clone the subscription, updating the contract pointer, clearing out quote line & order line references, advance date by one year.
                    //  Primary Asset doesn't always stick so put it in the pricing comments field, they need to run part 2 to set the primary asset.
                    sbqq__subscription__c newS = oldS.clone(false, true);
                    newS.sbqq__contract__c = ksSub.sbqq__contract__c;
                    newS.sbqq__quoteline__c = null;
                    newS.sbqq__orderproduct__c = null;
                    newS.sbqq__subscriptionstartdate__c = oldS.sbqq__endDate__c.addDays(1);
                    newS.integration_id__c = null;
                    newS.Pricing_Comments__c = 'Primary Asset: ' + a.id;
                    system.debug('*** ldw cloning for asset ' + a.name + ':  ' + newS.sbqq__productname__c + ' ' + newS.sbqq__subscriptionstartdate__c);
                    toIns.add(newS);
                }
            }
            else
            {
                system.debug('*** ldw asset ' + a.name + ' ' + a.productcode + ' has no related subscriptions');
            }
        }
        
        //If we're not inserting, exit
        if (debugOnly) return;
        
        //Insert the cloned subscriptions
        if (toIns != null && toIns.size() > 0)
        {
            insert toIns;    
        }
    }
    
    public static void findAndCloneMissingChildSubs_PART2(string ksId)
    {
        //Id of the KS Subscription
        if (ksId == null) throw new SBException('ksId is missing');
        
        //Get the KS Subscription
        sbqq__subscription__c ksSub = [select id, primary_asset__r.name, SBQQ__Contract__c from sbqq__subscription__c where id = :ksId];
        string assetName = ksSub.primary_asset__r.name;
        system.debug('*** ldw ks sub primary asset ' + assetname);
        
        //Get the children subscriptions
        List<sbqq__subscription__c> toIns = [select id, sbqq__productname__c, pricing_comments__c from sbqq__subscription__c
                                             where sbqq__contract__c = :ksSub.sbqq__contract__c
                                             and primary_asset__r.name = :assetname
                                             and pricing_comments__c like 'Primary Asset:%'];
        
        //Copy the child asset in the pricing comments to the primary asset field
        for (sbqq__subscription__c s : toIns)
        {
            string assetId = s.pricing_comments__c;
            assetId = assetId.replace('Primary Asset: ', '');
            s.primary_asset__c = assetId;
        }
        
        update toIns;
    }    
    
    public static void clonePriorYearSubscriptions_PART1(string contractId, List<string> assetNameList)
    {
        //Clone subscriptions for this past year, from prior year subscriptions.  These aren't necessarily pack related
        
        //Id of the contract
        if (contractId == null) throw new SBException('contractId is missing');
        if (assetNameList == null || assetNameList.size() == 0) throw new SBException('assetNameList is empty');
        
        String subFields = OpptyQuoteCloneWithNewAccount.getCreatableFieldNames('sbqq__subscription__c');
        string sql = 'select id, name, productcode, (select ' + subFields + 
            ' from related_subscriptions__r order by sbqq__enddate__c desc limit 1) ' +
            ' from asset where name in :assetNameList';
        system.debug('*** ldw sql ' + sql);
        
        //Get the assets to clone with most recent subscription
        List<asset> theAssets = database.query(sql);
        system.debug('*** ldw theAssets ' + theAssets.size());
        
        list<sbqq__subscription__c> toIns = new list<sbqq__subscription__c>();
        for (asset a : theAssets)
        {
            if (a.related_subscriptions__r != null && a.related_subscriptions__r.size() == 1)
            {
                sbqq__subscription__c oldS = a.related_subscriptions__r[0];
                
                sbqq__subscription__c newS = oldS.clone(false, true);
                newS.sbqq__contract__c = contractId;
                newS.sbqq__quoteline__c = null;
                newS.sbqq__orderproduct__c = null;
                newS.sbqq__subscriptionstartdate__c = oldS.sbqq__endDate__c.addDays(1);
                newS.integration_id__c = null;
                newS.Pricing_Comments__c = 'Primary Asset: ' + a.id;
                system.debug('*** ldw cloning:  ' + newS.sbqq__productname__c + ' ' + newS.sbqq__subscriptionstartdate__c);
                toIns.add(newS);
            }
            else
            {
                system.debug('*** ldw asset ' + a.name + ' ' + a.productcode + ' has no related subscriptions');
            }
        }
        if (toIns != null && toIns.size() > 0)
        {
            insert toIns;    
        }   
    }
    
    public static void clonePriorYearSubscriptions_PART2(string contractId, List<string> assetNameList)
    {
        //Id of the contract
        if (contractId == null) throw new SBException('contractId is missing');
        if (assetNameList == null || assetNameList.size() == 0) throw new SBException('assetNameList is empty');
        
        //Get the children subscriptions
        List<sbqq__subscription__c> toIns = [select id, sbqq__productname__c, pricing_comments__c from sbqq__subscription__c
                                             where sbqq__contract__c = :contractId
                                             and primary_asset__r.name in :assetnameList
                                             and pricing_comments__c like 'Primary Asset:%'];
        
        //Copy the child asset in the pricing comments to the primary asset field
        for (sbqq__subscription__c s : toIns)
        {
            string assetId = s.pricing_comments__c;
            assetId = assetId.replace('Primary Asset: ', '');
            s.primary_asset__c = assetId;
        }
        
        update toIns;
    } 
    
    public static void fixParentProduct_PackComponents(string ksId)
    {
        //Primary Product on KS child subs is the KS product
        
        //Id of the ksId
        if (ksId == null) throw new SBException('ksId is missing');
        
        //Get the KS Sub        
        sbqq__subscription__c ksSub = [SELECT Id, sbqq__productid__c, sbqq__productname__c, Name
                                       FROM SBQQ__Subscription__c WHERE id = :ksId limit 1];
        
        if (ksSub == null) throw new SBException('Cannot find KS subscription with id ' + ksId);    
        
        //Get the child subs
        List<sbqq__subscription__c> toUpd = new list<sbqq__subscription__c>();
        for (sbqq__subscription__c s : [select id, name, sbqq__requiredbyproduct__c, sbqq__requiredbyproduct__r.productcode
                                        from sbqq__subscription__c where sbqq__requiredbyid__c = :ksSub.id])
        {
            if (s.sbqq__requiredbyproduct__c != ksSub.sbqq__productid__c)
            {
                system.debug('updating ' + s.name + ' from parent product ' + s.sbqq__requiredbyproduct__r.productcode + ' to ' + ksSub.sbqq__productname__c);
                s.sbqq__requiredbyproduct__c = ksSub.sbqq__productid__c;
                toUpd.add(s);
            }        
            else
            {
                system.debug(s.name + ' parent product ' + s.sbqq__requiredbyproduct__r.productcode + ' is already ' + ksSub.sbqq__productname__c);
            }
        }
        if (toUpd != null && toUpd.size() > 0)
            update toUpd;    
    }
    
    public static void fixParentProduct_Standalone(string conId)
    {
        //Primary Product on standalone subs is the PB asset product
        
        //Id of the contract
        if (conId == null) throw new SBException('conId is missing');
        
        //Get the standalone subs
        List<sbqq__subscription__c> toUpd = new list<sbqq__subscription__c>();
        for (sbqq__subscription__c s : [select id, name, sbqq__requiredbyproduct__c, sbqq__requiredbyproduct__r.productcode,
                                        primary_asset__r.productcode, primary_asset__r.product2id
                                        from sbqq__subscription__c where sbqq__contract__c = :conId
                                        and primary_asset__r.sbqq__requiredbyasset__c = null])
        {
            if (s.sbqq__requiredbyproduct__c != s.primary_asset__r.product2id)
            {
                system.debug('updating ' + s.name + ' from parent product ' + s.sbqq__requiredbyproduct__r.productcode + ' to ' + s.primary_asset__r.productcode);
                s.sbqq__requiredbyproduct__c = s.primary_asset__r.product2id;
                toUpd.add(s);
            }        
            else
            {
                system.debug(s.name + ' parent product ' + s.sbqq__requiredbyproduct__r.productcode + ' is already ' + s.primary_asset__r.productcode);
            }
        }
        if (toUpd != null && toUpd.size() > 0)
            update toUpd;
    }
    
    public static void disconnectAssetsFromPack(list<string> assetNameList, string yourInitials, string jiraTicket)
    {
        //string list of asset names (not IDs)
        if (assetNameList == null || assetNameList.size() == 0) throw new SBException('assetNameList is missing');
        
        //List<string> assetList = new List<string>{'1-21E5LAQ'};
        List<asset> toUpd = [select id, name, parentid, parent_asset__c, sbqq__requiredbyasset__c, sbqq__requiredbyasset__r.name, 
                             Audit_Comments__c, sbqq__rootasset__c, sbqq__rootid__c
                             from asset where name in :assetNameList];
        for (asset a : toUpd)
        {
            system.debug('working on asset ' + a.name);
            a.parentid = null;
            a.parent_asset__c = null;
            a.sbqq__requiredbyasset__c = null;
            a.sbqq__requiredbyproduct__c = null;
            a.sbqq__requiredbyid__c = null;
            a.Audit_Comments__c = yourInitials + ' disconnected from pack ' + a.sbqq__requiredbyasset__r.name + ' per ticket ' + jiraTicket + '; ' + a.audit_comments__c;
            a.sbqq__rootasset__c = null;
            a.sbqq__rootid__c = a.id;
        }
        update toUpd;
        
    }
    
    public static void fixProductAttributes(id contractId, id quoteId, id orderId)
    {
        if (contractId != null)
        {
            list<sbqq__subscription__c> toUpd = [SELECT Id, SBQQ__ContractNumber__c, SBQQ__ProductName__c,  
                                                 SBQQ__ProductSubscriptionType__c, SBQQ__SubscriptionPricing__c, SBQQ__SubscriptionType__c, 
                                                 sbqq__product__r.SBQQ__SubscriptionPricing__c, sbqq__product__r.SBQQ__SubscriptionType__c
                                                 FROM SBQQ__Subscription__c WHERE SBQQ__Contract__c = :contractId];
            for (sbqq__subscription__c s : toUpd)
            {
                s.sbqq__productsubscriptiontype__c = s.sbqq__product__r.SBQQ__SubscriptionType__c;
                s.SBQQ__SubscriptionPricing__c = s.sbqq__product__r.SBQQ__SubscriptionPricing__c;
                s.SBQQ__SubscriptionType__c = s.sbqq__product__r.SBQQ__SubscriptionType__c;
            }        
            update toUpd;  
        }
        
        if (quoteId != null)
        {
            list<sbqq__quoteline__c> quoteToUpdate = [SELECT Id, Name, SBQQ__ProductCode__c, SBQQ__ProductSubscriptionType__c,
                                                      SBQQ__SubscriptionPricing__c, SBQQ__SubscriptionType__c, 
                                                      sbqq__product__r.SBQQ__SubscriptionPricing__c, sbqq__product__r.SBQQ__SubscriptionType__c 
                                                      FROM SBQQ__QuoteLine__c 
                                                      WHERE SBQQ__Quote__c = :quoteId];            
            for (sbqq__quoteline__c s : quoteToUpdate)
            {
                s.sbqq__productsubscriptiontype__c = s.sbqq__product__r.SBQQ__SubscriptionType__c;
                s.SBQQ__SubscriptionPricing__c = s.sbqq__product__r.SBQQ__SubscriptionPricing__c;
                s.SBQQ__SubscriptionType__c = s.sbqq__product__r.SBQQ__SubscriptionType__c;
            }        
            update quoteToUpdate;              
        }
        
        if (orderId != null)
        {
            //For orders we only redo specific ones so whoever is running this first needs to inactivate the products they want to update and set them to re-contract.
            list<orderitem> lineToUpdate = [SELECT Id, OrderItemNumber, Product_code__c, SBQQ__Activated__c, SBQQ__Contracted__c, 
                                            SBQQ__ProductSubscriptionType__c, SBQQ__SubscriptionPricing__c, SBQQ__SubscriptionType__c, 
                                            Product2.SBQQ__SubscriptionPricing__c, Product2.SBQQ__SubscriptionType__c 
                                            FROM orderitem 
                                            WHERE orderid = :orderId
                                            and sbqq__activated__c = false and sbqq__contracted__c = false];
            
            for (orderitem s : lineToUpdate)
            {
                s.sbqq__productsubscriptiontype__c = s.Product2.SBQQ__SubscriptionType__c;
                s.SBQQ__SubscriptionPricing__c = s.Product2.SBQQ__SubscriptionPricing__c;
                s.SBQQ__SubscriptionType__c = s.Product2.SBQQ__SubscriptionType__c;
                s.sbqq__activated__c = true;
            }        
            update lineToUpdate;             
        }
    }
    
    public static void tryBatchRenewal(string contractId)
    {
        String query='SELECT Id, SBQQ__RenewalQuoted__c, SBQQ__RenewalForecast__c, Renewal_Automation_Enabled__c, ' +
            ' EndDate FROM Contract WHERE Id= \'' + contractId + '\'';
        RenewalAutomation renewal = new RenewalAutomation();
        RenewalAutomationBatch batchable = new RenewalAutomationBatch(query, true);
        database.executebatch(batchable, 200);        
    }
}
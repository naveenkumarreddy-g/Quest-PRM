public class QuoteDiscountScheduleViewController {
	
	public Id quoteId {get; set;}
	public SBQQ__Quote__c quote {get; set;}
	public Map<Id, SBQQ__QuoteLine__c> quoteLines {get; set;}

	public Map<Id, Id> psSkuMap {get; set;}
	public Set<Id> licSkus {get; set;}
    public Set<String> scheduledQuoteLines {get; set;}

	public Boolean show {get; set;}
    public Boolean showConsView {get;set;}
	public Boolean showPercentageSaved {get; set;}
	public Boolean showDecimals {get; set;}
    public Boolean showSavingsPerline{get;set;}

	public List<DiscountScheduleView> discountSchedules {get; set;}
    public List<NewDiscountScheduleView> discountscheduleViews {get; set;}
    public List<ConsolidatedScheduleView> consolidatedScheduleViews {get; set;}
    public Map<string,Decimal> countryUpliftMap {get;set;}

	static final Integer SCHEDULE_YEARS = 4;
    
	/**
	 * Constructor
	 */
    public QuoteDiscountScheduleViewController() {

		this.quoteId = (Id)ApexPages.currentPage().getParameters().get('qid');
		this.discountSchedules = new List<DiscountScheduleView>();
		this.discountscheduleViews = new List<NewDiscountScheduleView>();
        this.consolidatedScheduleViews = new List<ConsolidatedScheduleView>();
        this.countryUpliftMap = new Map<string,Decimal>();
        scheduledQuoteLines = new set<string>();
		this.show = false; 
		this.showDecimals = false;
        this.showSavingsPerline=false; this.showConsView=false;
		

		if (this.quoteId != null) {
			this.loadQuoteDetails(this.quoteId);
			// load discount schedules
			this.loadDiscountSchedule();
            //Load Renewal schedules
			this.loadRenewalSchedule();
            for(DiscountScheduleView dsv : discountSchedules){
				system.debug('GK::view:All:'+'Line#:'+dsv.quoteLineName+'::'+ dsv);
             	system.debug('GK::view:All:tierOptions::'+dsv.productName+'::'+ dsv.tierOptions);   
            }
		}
    }       
    public void addNewDiscountScheduleView(SBQQ__QuoteLine__c qteLine){
        decimal beforeUpliftedPrice=0;        
        system.debug('GK::qteLine::'+ qteLine.SBQQ__Quote__r.SBQQ__Type__c+','+qteLine.SBQQ__NetTotal__c+','+qteLine.Renewal_Interval__c+','+qteLine);        
           
        	addDiscountViewValues('1 Year',qteLine.SBQQ__NetTotal__c,qteLine,qteLine.SBQQ__NetTotal__c);            
           
          if(qteLine.SBQQ__Quote__r.SBQQ__Type__c ==  'Quote'){    
               decimal renewalPrice = (qteLine.Renewal_Price__c != null? qteLine.Renewal_Price__c :0) * qteLine.SBQQ__EffectiveQuantity__c; 
               addDiscountViewValues('2 Years',qteLine.SBQQ__NetTotal__c+renewalPrice,qteLine,qteLine.SBQQ__NetTotal__c); 
               Decimal PriorTotal =  qteLine.SBQQ__NetTotal__c+renewalPrice;
               Decimal priorPrice = renewalPrice;
               for(integer itrCount =3; itrCount <= SCHEDULE_YEARS; itrCount++)
        		{
                    Decimal upliftedPrice = calcUplift(qteLine,priorPrice);
                    PriorTotal += upliftedPrice;
                    String iterYear = itrCount + ' Year'+(itrCount>1? 's':'');
                    addDiscountViewValues(iterYear,PriorTotal,qteLine,qteLine.SBQQ__NetTotal__c);
                 	priorPrice = upliftedPrice;
                }
            }
            else if(qteLine.SBQQ__Quote__r.SBQQ__Type__c ==  'Renewal' || qteLine.SBQQ__Quote__r.SBQQ__Type__c ==  'Amendment') //&& (qteLine.Renewal_Interval__c == 'First Time' || qteLine.Renewal_Interval__c == 'Recurring'))
            {    
               Decimal PriorTotal =  qteLine.SBQQ__NetTotal__c;
               Decimal priorPrice = 0;
               for(integer itrCount =2; itrCount <= SCHEDULE_YEARS; itrCount++)
        		{
                    Decimal upliftedPrice = calcUplift(qteLine,priorPrice);
                    PriorTotal += upliftedPrice;
                    String iterYear = itrCount + ' Year'+(itrCount>1? 's':'');
                    addDiscountViewValues(iterYear,PriorTotal,qteLine,qteLine.SBQQ__NetTotal__c);
                 	priorPrice = upliftedPrice;
                }
            }  
            else{}        
    }
 
   public void addDiscountViewValues(string iterationYear, Decimal totalRenewalPrice, SBQQ__QuoteLine__c quoteLine, decimal netPrice){
        NewDiscountScheduleView newDiscView = new NewDiscountScheduleView ();
        newDiscView.iterationYear=iterationYear;
        newDiscView.quoteLineName=quoteLine.Name;
        newDiscView.quoteLineNumber= (quoteLine.QuoteDoc_Line_Number__c != null ? String.valueOf(quoteLine.QuoteDoc_Line_Number__c.round(System.RoundingMode.DOWN)):'');
       	newDiscView.productCode=quoteLine.SBQQ__ProductCode__c;
        newDiscView.totalRenewalPrice=totalRenewalPrice.setScale(2);
		decimal	totalPPMPrice =  CalctotalPPMPrice(iterationYear, quoteLine.Name, totalRenewalPrice,netPrice).setScale(2);       
        newDiscView.totalPPMPrice=  totalPPMPrice;
        	Decimal totSavings = totalRenewalPrice-totalPPMPrice;
        newDiscView.totalSavingsDiff=totSavings.setScale(2);
        system.debug('GK::newDiscView:: '+newDiscView);
        discountscheduleViews.add(newDiscView);
    }
   public decimal calcUplift(SBQQ__QuoteLine__c ql,decimal beforeUpliftedPrice){
        decimal upliftpercent=0;
        decimal qty = 0;
        if(ql.Uplift_Percentage__c > 0)
            upliftpercent=ql.Uplift_Percentage__c;
        else if(this.countryUpliftMap.containsKey(ql.SBQQ__Quote__r.SBQQ__BillingCountry__c))
            upliftpercent= this.countryUpliftMap.get(ql.SBQQ__Quote__r.SBQQ__BillingCountry__c);       
        else
            upliftpercent=7;
        
        decimal upliftedPrice=0;
        if(beforeUpliftedPrice > 0)
        {
            upliftedPrice = beforeUpliftedPrice*(1+ (upliftpercent/100));
        }
        else{
            if(ql.Renewal_Pricing_Method__c == 'Net Price')	upliftedPrice = (ql.SBQQ__NetPrice__c*(1+ (upliftpercent/100)))* ql.SBQQ__Quantity__c;//ql.SBQQ__EffectiveQuantity__c;
            if(ql.Renewal_Pricing_Method__c == 'List Price') upliftedPrice = (ql.SBQQ__ListPrice__c*(1+ (upliftpercent/100)))* ql.SBQQ__Quantity__c;//ql.SBQQ__EffectiveQuantity__c;
        }
        system.debug('GK::SBQQ__BillingCountry__c::beforeUpliftedPrice::upliftpercent::upliftedPrice'+beforeUpliftedPrice +','+upliftpercent +','+upliftedPrice+','+ql.SBQQ__Quote__r.SBQQ__BillingCountry__c);  
        return upliftedPrice;
    }
 
   public decimal CalctotalPPMPrice(string iterationYear,string quoteLineName, decimal totalRenewalPrice,decimal netPrice){
        decimal totalPPMPrice=0;
        system.debug('GK::discountSchedules::'+discountSchedules);
        if(iterationYear == '1 Year')	totalPPMPrice = totalRenewalPrice;
        else{
            for(DiscountScheduleView dsv : discountSchedules){                
                if(dsv.quoteLineName == quoteLineName){
                    for(TierOption tOpt : dsv.tierOptions){                        
                        integer itrCnt = Integer.valueOf(tOpt.label.substring(0, 1))  + 1;
                        string iterYear = itrCnt + ' Year'+(itrCnt>1? 's':'');
                      //  system.debug('GK::iterYear::iterationYear::'+iterYear+','+iterationYear+','+tOpt);
                        if(iterYear == iterationYear)	totalPPMPrice = tOpt.price + netPrice;
                    }
                }
            }
        }
        return totalPPMPrice.setScale(2);
    }

        public void loadRenewalSchedule(){                      
        for(integer j=1; j<=4 && discountscheduleViews.size()>0; j++){
            string iterationYr = j + ' Year'+(j>1? 's':'');
            ConsolidatedScheduleView tempDiscView = new ConsolidatedScheduleView();
            tempDiscView.iterationYear='';
            tempDiscView.totalRenewalPrice=0;
            tempDiscView.totalPPMPrice=0;
            tempDiscView.totalSavingsDiff=0;
            for(NewDiscountScheduleView discViews : discountscheduleViews){
                if(discViews.iterationYear == iterationYr){                    
                    tempDiscView.iterationYear = discViews.iterationYear;
                    tempDiscView.totalRenewalPrice += discViews.totalRenewalPrice;
                    tempDiscView.totalPPMPrice += discViews.totalPPMPrice;
                    tempDiscView.totalSavingsDiff += discViews.totalSavingsDiff;		                    
                }
            }
            consolidatedScheduleViews.add(tempDiscView);
        }
        system.debug('GK::consolidatedScheduleViews::'+consolidatedScheduleViews);
            if (this.consolidatedScheduleViews != null && this.consolidatedScheduleViews.size() > 0){
				this.showConsView = true;   
            	this.showSavingsPerline = (this.quote.Show_Cost_Savings_Per_Line__c != null ? this.quote.Show_Cost_Savings_Per_Line__c : false);
            }
    }

    
	/**
	 * Load the quote and quoteline details
	 */
	public void loadQuoteDetails (Id qId) {

    	this.quote = [SELECT Id, SBQQ__Status__c, SBQQ__Primary__c, CurrencyISOCode, SBQQ__PriceBook__c, SBQQ__PricebookId__c, OwnerId, Partner_Level__c, Is_Deal_Reg__c, SBQQ__Distributor__c, Quote_Source__c,SBQQ__Type__c,SBQQ__BillingCountry__c,Show_Cost_Savings_Per_Line__c FROM SBQQ__Quote__c WHERE Id= :qId LIMIT 1]; 
    	
		System.debug('QuoteDiscountScheduleViewController.loadQuoteDetails :: quote = ' + this.quote);
        if (this.quote != null && this.quote.SBQQ__BillingCountry__c != null && this.quote.SBQQ__BillingCountry__c !=''){
            for(Renewal_Uplift_Matrix__c renUpMatrix : [select id,name,Country_Name__c,Uplift_Percentage__c,Country__c from Renewal_Uplift_Matrix__c]){
                this.countryUpliftMap.put(renUpMatrix.Country_Name__c,renUpMatrix.Uplift_Percentage__c);
            }                
        }

    	this.showDecimals = true;
		if (this.quote != null && (this.quote.CurrencyISOCode == 'JPY' || this.quote.CurrencyISOCode == 'KRW')) {
    		this.showDecimals = false;
		}

    	if (this.quote != null) {
			this.quoteLines = new Map<Id, SBQQ__QuoteLine__c>([SELECT Id, SBQQ__Product__c, SBQQ__ProductCode__c, SBQQ__RequiredBy__c, SBQQ__ListPrice__c, SBQQ__Quantity__c, SBQQ__NetPrice__c, SBQQ__Discount__c, SBQQ__AdditionalDiscountAmount__c, SBQQ__PartnerDiscount__c, SBQQ__DiscountSchedule__c, SBQQ__Description__c,
																SBQQ__Product__r.Description, SBQQ__Product__r.Name, Quote_Line_Type__c, SBQQ__TermDiscountSchedule__c
                                                                ,SBQQ__Product__r.SBQQ__RenewalProduct__r.Name , SBQQ__Product__r.SBQQ__RenewalProduct__c, SBQQ__Product__r.Renewal_Percentage__c,Renewal_Interval__c,Renewal_Price__c,Support_Percentage__c,Renewal_Base_Price__c,SBQQ__Uplift__c,SBQQ__RegularPrice__c,SBQQ__Quote__r.SBQQ__Type__c,Uplift_Percentage__c,SBQQ__Quote__r.SBQQ__BillingCountry__c,Renewal_Pricing_Method__c,Name,SBQQ__EffectiveQuantity__c,SBQQ__NetTotal__c,QuoteDoc_Line_Number__c
																FROM SBQQ__QuoteLine__c 
                                    		  					WHERE SBQQ__Quote__c = :qId
																AND SBQQ__OptionType__c != 'Component'
											  					AND Show_PPM_Schedule__c != false]);

			System.debug('QuoteDiscountScheduleViewController.loadQuoteDetails :: quoteLines = ' + this.quoteLines);

			if (this.quoteLines.size() > 0) {
				// find all the forward this.quoteLines with a parent license and map them
				this.psSkuMap = this.getPsSkuMap(this.quoteLines);
				
				// find the remaining standalone license lines
				this.licSkus = this.getlicSkus(this.quoteLines);
			}

    	}
    }
	
	/**
	 * Load and existing PS SKU on the quote to retrieve their configure pricing and discounts
	 * excluding existing KS SKUs for now... 
	 */
	public Map<Id, Id> getPsSkuMap(Map<Id, SBQQ__QuoteLine__c> quoteLines) {
		Map<Id, Id> psMap = new Map<Id, Id>();

		for (Id qId : quoteLines.keySet()) {
			SBQQ__QuoteLine__c line = quoteLines.get(qId);
			if (line.Quote_Line_Type__c == 'Forward Maintenance' && line.SBQQ__RequiredBy__c != null && quoteLines.containsKey(line.SBQQ__RequiredBy__c) && !line.SBQQ__ProductCode__c.endsWithIgnoreCase('-ks')) {
				psMap.put(line.Id, line.SBQQ__RequiredBy__c);
			}
		}
		System.debug('QuoteDiscountScheduleViewController.getPsSkuMap :: psMap = ' + psMap);

		return psMap;
	}

	/**
	 * Load any license SKU that do not have a corresponding PS/KS sku on the quote
	 */
	public Set<Id> getlicSkus(Map<Id, SBQQ__QuoteLine__c> quoteLines) {
		Set<Id> licSkus = new Set<Id>();

		List<Id> pairedSkus = this.psSkuMap.values();

		for (Id qId : quoteLines.keySet()) {
			SBQQ__QuoteLine__c line = quoteLines.get(qId);
			if (line.Quote_Line_Type__c != 'Forward Maintenance' && line.SBQQ__RequiredBy__c == null && (!pairedSkus.contains(qId))) {
				licSkus.add(line.Id);
			}
		}
		System.debug('QuoteDiscountScheduleViewController.getlicSkus :: licSkus = ' + licSkus);

		return licSkus;
	}
	
	/**
	 * Load discount schedules and build the PPM view, handles both scenarios where the PS line is already on the quote and 
	 * when the license is added as a standalone but does have an optional sku
	 */
	public void loadDiscountSchedule() {

		if (this.quoteLines == null || this.quoteLines.size() == 0)
			return;

		Set<Id> scheduleIds = new Set<Id>();
    	Map<Id, SBQQ__ProductOption__c> productOptionMap = new Map<Id, SBQQ__ProductOption__c>();
    	Map<Id, Id> scheduleMap = new Map<Id, Id>();
    	Set<Id> packSkus = new Set<Id>();
		Map<Id, Decimal> productPriceMap = new Map<Id, Decimal>();
		Map<Id, Decimal> partnerDiscountMap = new Map<Id, Decimal>();
		Map<Id, Decimal> packPriceMap = new Map<Id, Decimal>();

		//Get schedules from the PS lines, map PS line to the lined schedule


		Map<Id, Id> psScheduleMap = new Map<Id, Id>();
		if (this.psSkuMap.size() > 0) {
			for (Id lineId: this.psSkuMap.keySet()) {
				SBQQ__QuoteLine__c line = this.quoteLines.get(lineId);
				if (line.SBQQ__TermDiscountSchedule__c != null) {  
					scheduleIds.add(line.SBQQ__TermDiscountSchedule__c);
					psScheduleMap.put(line.Id, line.SBQQ__TermDiscountSchedule__c);
				}

			}
		}
		System.debug('QuoteDiscountScheduleViewController.loadDiscountSchedule :: psScheduleMap = ' + psScheduleMap);

		// for standalone sku load the option PPM product options and load the linked discount schedule
		if (this.licSkus.size() > 0) {
			Set<Id> prodIds = new Set<Id>();
			for (Id lineId: licSkus) 
				prodIds.add(this.quoteLines.get(lineId).SBQQ__Product__c);


			List<SBQQ__ProductOption__c> productOptions = [SELECT Id, SBQQ__OptionalSKU__c, SBQQ__ConfiguredSKU__c, SBQQ__OptionalSKU__r.ProductCode, SBQQ__OptionalSKU__r.Description, SBQQ__OptionalSKU__r.Name, SBQQ__OptionalSKU__r.SBQQ__TermDiscountSchedule__c,
	        											   SBQQ__ConfiguredSKU__r.ProductCode, SBQQ__ConfiguredSKU__r.Description, SBQQ__ConfiguredSKU__r.Name
	                                                 	   FROM SBQQ__ProductOption__c
	                                                 	   WHERE SBQQ__ConfiguredSKU__c IN :prodIds AND SBQQ__OptionalSKU__c != ''];
			System.debug('QuoteDiscountScheduleViewController.loadDiscountSchedule :: productOptions = ' + productOptions);

			// collect the options skus and load the discount schedules
	    	Set<Id> optionalSkus = new Set<Id>();
	    	for (SBQQ__ProductOption__c po: productOptions)
	    		optionalSkus.add(po.SBQQ__OptionalSKU__c);

	    	// Map optional product id to term discounts
	    	Map<Id, Id> termDiscounts = new Map<Id, Id>();
	    	List<AggregateResult> productDiscountSchedules  = [SELECT Product__c, MAX(Discount_Schedule__c) Discount_Schedule__c FROM Product_Discount_Schedule__c WHERE Product__c IN :optionalSkus GROUP BY Product__c];
	    	if (productDiscountSchedules.size() > 0)
	    		for (AggregateResult pds : productDiscountSchedules)
	    			termDiscounts.put((Id)pds.get('Product__c'), (Id)pds.get('Discount_Schedule__c'));

	    	System.debug(LoggingLevel.DEBUG, 'QuoteDiscountScheduleViewController.loadDiscountSchedule :: termDiscounts = ' + termDiscounts);
	    	
	    	// Build the schedule map, values in this will gaurantee the PPM option sku has a term discount schedule linked
	    	if (productOptions.size() > 0) {
	    		for (SBQQ__ProductOption__c po: productOptions) {
						
					if (termDiscounts.containsKey(po.SBQQ__OptionalSKU__c))	{
						productOptionMap.put(po.SBQQ__ConfiguredSKU__c, po);
	    				scheduleMap.put(po.SBQQ__OptionalSKU__c, termDiscounts.get(po.SBQQ__OptionalSKU__c)); 

						// add schedule id to the main set
						scheduleIds.add(termDiscounts.get(po.SBQQ__OptionalSKU__c));

	    				// save pack sku for calculating its commponents pricing
	    				if (po.SBQQ__OptionalSKU__r.ProductCode.endsWithIgnoreCase('-ks'))
	    					packSkus.add(po.SBQQ__OptionalSKU__c);
					}
	    		}
	    	}

			System.debug('QuoteDiscountScheduleViewController.loadDiscountSchedule :: productOptions = ' + scheduleMap);
	    	System.debug('QuoteDiscountScheduleViewController.loadDiscountSchedule :: scheduleMap = ' + scheduleMap);

			if (scheduleMap.size() > 0) {

	    		// Load partner discounts
	    		if (this.quote.Quote_Source__c == 'Channel') {
                    //LDW 6/14/20 brkfx-1555 change family & class to the 2 formula fields
		    		List<Product2> ppmProducts = [SELECT Id, Product_Family_Translated__c, Special_Discount_Exception_Translated__c, Product_Class_Formula__c FROM Product2 WHERE Id IN :scheduleMap.keySet()];
		    		DiscountMatrix_Batch b = new DiscountMatrix_Batch();
	        		partnerDiscountMap = b.getPartnerDiscount(this.quote, ppmProducts);
	        		System.debug(LoggingLevel.DEBUG, 'QuoteDiscountScheduleViewController.loadDiscountSchedule :: partnerDiscountMap = ' + partnerDiscountMap);
	        	}

	    		// Calculate the pack prices
	    		packPriceMap = this.getPackPriceMap(packSkus);
		    	// load the price list for the optional skus for non pack pricing
		    	List<PricebookEntry> pricebookEntries =  [SELECT Product2Id, UnitPrice FROM PricebookEntry WHERE Product2Id IN :scheduleMap.keySet() AND CurrencyISOCode=:this.quote.CurrencyISOCode AND Pricebook2Id=:this.quote.SBQQ__PriceBook__c];
		    	if (pricebookEntries.size() > 0)
		    		for (PricebookEntry pbe: pricebookEntries)
		    			productPriceMap.put(pbe.Product2Id, pbe.UnitPrice);

			}
		}
		
		
		/* Load the discount schedules for both standlone and PS skus */
		
		
		
		// combine the schedules for PS lines and standalone skus load the tiers
		// load the discount tiers and map by schedule
		Map<Id, List<SBQQ__DiscountTier__c>> tierMap = new Map<Id, List<SBQQ__DiscountTier__c>>();
		List<SBQQ__DiscountTier__c> tiers = [SELECT Id, Name, SBQQ__Schedule__c, SBQQ__Price__c, SBQQ__Discount__c, SBQQ__LowerBound__c, SBQQ__UpperBound__c
												FROM SBQQ__DiscountTier__c 
												WHERE SBQQ__Schedule__c IN :scheduleIds
												ORDER BY SBQQ__LowerBound__c ASC];
		System.debug('QuoteDiscountScheduleViewController.loadDiscountSchedule :: tiers = ' + tiers);

		if (tiers.size() > 0) {
			for (SBQQ__DiscountTier__c t : tiers) {
				if (!tierMap.containsKey(t.SBQQ__Schedule__c))
					tierMap.put(t.SBQQ__Schedule__c, new List<SBQQ__DiscountTier__c>());

				List<SBQQ__DiscountTier__c> tierTemp = tierMap.get(t.SBQQ__Schedule__c);
				tierTemp.add(t);
				tierMap.put(t.SBQQ__Schedule__c, tierTemp);
			}
		}
		System.debug('QuoteDiscountScheduleViewController.loadDiscountSchedule :: tierMap = ' + tierMap);


		// Build the schedule views

		if (this.psSkuMap.size() > 0) {
			for (Id lineId: this.psSkuMap.keySet()) {
				SBQQ__QuoteLine__c ps = this.quoteLines.get(lineId);
				SBQQ__QuoteLine__c pb = this.quoteLines.get(this.psSkuMap.get(lineId));

				// make sure list is available
				if (ps.SBQQ__ListPrice__c == null || ps.SBQQ__ListPrice__c == 0)
					continue;

				// make a schedule is available
				if (ps.SBQQ__TermDiscountSchedule__c == null || !tierMap.containsKey(ps.SBQQ__TermDiscountSchedule__c))
					continue;

				DiscountScheduleView view = new DiscountScheduleView();
				// showing maintanence for PB...
				view.productId   = pb.SBQQ__Product__c;
				view.productname = pb.SBQQ__Product__r.Name;
				view.description = pb.SBQQ__Product__r.Description;
				view.productCode = pb.SBQQ__ProductCode__c;
				// prices based on the ps ...
				view.listPrice   = ps.SBQQ__ListPrice__c;
				view.quantity    = ps.SBQQ__Quantity__c ;
                view.quoteLineName = pb.Name;

				if (ps.SBQQ__Discount__c != null)
					view.additionalDiscount = ps.SBQQ__Discount__c;
				else if (ps.SBQQ__AdditionalDiscountAmount__c != null) 
					view.additionalDiscountAmt = ps.SBQQ__AdditionalDiscountAmount__c;
				
				if (ps.SBQQ__PartnerDiscount__c != null)
					view.channelDiscount = ps.SBQQ__PartnerDiscount__c;
				
				view.addTiers(tierMap.get(ps.SBQQ__TermDiscountSchedule__c));


				system.debug('GK::view:psSkuMap:'+ view);
				this.discountSchedules.add(view);
                scheduledQuoteLines.add(pb.Name); 
                addNewDiscountScheduleView(pb);	//GK-invoke renewal schedule code						
			}
		}

		// Standalone
		if (this.licSkus.size() > 0) {
			for (Id lineId: licSkus) {
				SBQQ__QuoteLine__c pb = this.quoteLines.get(lineId);
                system.debug('GK::PB::'+ pb);
				
				if (productOptionMap.containsKey(pb.SBQQ__Product__c)) {

					SBQQ__ProductOption__c productOption = productOptionMap.get(pb.SBQQ__Product__c);					
					Decimal listPrice = 0;

					if (packSkus.contains(productOption.SBQQ__OptionalSKU__c) && packPriceMap.get(productOption.SBQQ__OptionalSKU__c) != null) {
						listPrice = packPriceMap.get(productOption.SBQQ__OptionalSKU__c);
						System.debug('QuoteDiscountScheduleViewController.loadDiscountSchedule :: Getting Price from packPriceMap...'); 	   
					} else if (productPriceMap.containsKey(productOption.SBQQ__OptionalSKU__c) && productPriceMap.get(productOption.SBQQ__OptionalSKU__c) != null) {
						listPrice = productPriceMap.get(productOption.SBQQ__OptionalSKU__c);
					}
					System.debug('QuoteDiscountScheduleViewController.loadDiscountSchedule :: Pid = ' + pb.SBQQ__Product__c + ' , unitPrice = ' + listPrice);

					if (listPrice > 0) {
						DiscountScheduleView view = new DiscountScheduleView();
						view.productId   = pb.SBQQ__Product__c;
						view.productname = pb.SBQQ__Product__r.Name;
						view.description = pb.SBQQ__Product__r.Description;
						view.productCode = pb.SBQQ__ProductCode__c;
						view.quoteLineName = pb.Name;
						view.listPrice = listPrice;
						view.quantity    = pb.SBQQ__Quantity__c ;

						if (pb.SBQQ__Discount__c != null)
							view.additionalDiscount = pb.SBQQ__Discount__c;
						else if (pb.SBQQ__AdditionalDiscountAmount__c != null) 
							view.additionalDiscountAmt = pb.SBQQ__AdditionalDiscountAmount__c;
						
						
						if (this.quote.Quote_Source__c == 'Channel' && partnerDiscountMap.containsKey(productOption.SBQQ__OptionalSKU__c))
							view.channelDiscount = partnerDiscountMap.get(productOption.SBQQ__OptionalSKU__c);
						
						if (productOption.SBQQ__OptionalSKU__c != null && scheduleMap.containsKey(productOption.SBQQ__OptionalSKU__c)) {
							Id scheduleId = scheduleMap.get(productOption.SBQQ__OptionalSKU__c);
							if (tierMap.containsKey(scheduleId) && tierMap.get(scheduleId) != null)
								view.addTiers(tierMap.get(scheduleId));

							this.discountSchedules.add(view); system.debug('GK::view:licSkus:'+ view);
                            scheduledQuoteLines.add(pb.Name); 
                            addNewDiscountScheduleView(pb);	//GK-invoke renewal schedule code
						}
					}

				}	

			}

		} 


		if (this.discountSchedules != null && this.discountSchedules.size() > 0)
			this.show = true;
	}

	private Map<Id, Decimal> getPackPriceMap(Set<Id> packSkus) {

    	Map<Id, Decimal> packSum = new Map<Id, Decimal>();

    	if (packSkus.size() > 0) {

	    	System.debug(LoggingLevel.DEBUG, 'QuoteDiscountScheduleViewController.loadDiscountSchedule :: packSkus = ' + packSkus);
			Map<Id, Decimal> productPriceMap = new Map<Id, Decimal>();
			Set<Id> packProductIds = new Set<Id>();
			Map<Id, List<Id>> packComponentMap = new Map<Id, List<Id>>(); 

			// load all the skus required component options
			List<SBQQ__ProductOption__c> packComponents = [SELECT Id, SBQQ__ConfiguredSKU__c, SBQQ__OptionalSKU__c FROM SBQQ__ProductOption__c
                                	           		   		WHERE SBQQ__ConfiguredSKU__c IN :packSkus
                                	           		   		AND SBQQ__Required__c = true
                                	           		   		AND SBQQ__Type__c = 'Component'];
            // get pack product ids
        	for (SBQQ__ProductOption__c pc: packComponents) {
        		packProductIds.add(pc.SBQQ__OptionalSKU__c);

        		// store all component sku within main sku
        		if (!packComponentMap.containsKey(pc.SBQQ__ConfiguredSKU__c))
        			packComponentMap.put(pc.SBQQ__ConfiguredSKU__c, new List<Id>());

        		List<Id> optList = packComponentMap.get(pc.SBQQ__ConfiguredSKU__c);
        		optList.add(pc.SBQQ__OptionalSKU__c);

        		packComponentMap.put(pc.SBQQ__ConfiguredSKU__c, optList);
        	}

        	System.debug('PCM = ' + packComponentMap);

        	
        	// load component prices
        	List<PricebookEntry> pricebookEntries =  [SELECT Product2Id, UnitPrice FROM PricebookEntry WHERE Product2Id IN :packProductIds AND CurrencyISOCode=:this.quote.CurrencyISOCode AND Pricebook2Id=:this.quote.SBQQ__PriceBook__c];	
        	if (pricebookEntries.size() > 0) {
	    		for (PricebookEntry pbe: pricebookEntries) {
	    			productPriceMap.put(pbe.Product2Id, pbe.UnitPrice);
	    		}
	    	}

	    	// for each pack sku, sum all components
	    	for (Id packSkuId :packSkus) {
	    		// make sure at least one component exists
	    		if (packComponentMap.containsKey(packSkuId)) {

	    			Decimal packPrice = 0;
	    			for (Id cId :packComponentMap.get(packSkuId)) {
	    				// lookup price and add it
	    				if (productPriceMap.containsKey(cId))
	    					packPrice += productPriceMap.get(cId);
	    			}

	    			packSum.put(packSkuId, packPrice);

	    		}
	    	}

        }

        System.debug('QuoteDiscountScheduleViewController.getPackPriceMap :: packSum = ' + packSum);

        return packSum;
    }
	public class NewDiscountScheduleView {

    public string quoteLineName {get; set;}  
    public string quoteLineNumber {get; set;}  
    public string productCode {get; set;}  
	public string iterationYear {get; set;}
	public Decimal totalRenewalPrice {get; set;}
	public Decimal totalPPMPrice {get; set;}
	public Decimal totalSavingsDiff {get; set;}             

	}
    public class ConsolidatedScheduleView {
    	public string iterationYear {get; set;}
        public Decimal totalRenewalPrice {get; set;}
        public Decimal totalPPMPrice {get; set;}
        public Decimal totalSavingsDiff {get; set;}             
    
    }
	
	/**
	 * Object structure that represents a products discount schedule
	 */
	public class DiscountScheduleView {

		public Id productId {get; set;}
		public String productName {get; set;}
		public String productCode {get; set;}
		public String description {get; set;}
		public Decimal listPrice {get; set;}
		public Decimal quantity {get; set;}
		
		public Decimal additionalDiscount {get; set;}
		public Decimal additionalDiscountAmt {get; set;}
		public Decimal channelDiscount {get; set;}
		public string quoteLineName {get; set;}
		public Integer tierCount {get; set;}

		public List<SBQQ__DiscountTier__c> discountTiers {get; set;}
		public List<TierOption> tierOptions {get; set;}                    	
		public DiscountScheduleView() {

		}             
		/**
		 * Add tiers and calculate pricing for each tier
		 * Discounts are applied in the following order
		 *  - Term
		 *  - Additional Discount
		 *  - Partner Discount
		 *  - Distributor Discount
		 */
		public void addTiers (List<SBQQ__DiscountTier__c> tiers) {
			
			this.discountTiers = tiers;
			this.tierCount = tiers.size();
			this.tierOptions = new List<TierOption>();
			

			for (Integer i=1; i <= SCHEDULE_YEARS; i++) { 
				Decimal netPrice = 0;
				Decimal netTotal = 0;

				String label = i + ' Year'+(i>1?'s':'');

				// apply discount 
				Decimal termDiscount = getTierDiscount(i*12);
				
				netPrice = this.listPrice;
				if (termDiscount > 0)
					netPrice = netPrice - (netPrice * (termDiscount/100));

				if (this.additionalDiscount > 0)
					netPrice = netPrice - (netPrice * (this.additionalDiscount/100));
				else if (this.additionalDiscountAmt > 0)
					netPrice -= this.additionalDiscountAmt;

				if (this.channelDiscount > 0) 
					netPrice = netPrice - (netPrice * (this.channelDiscount/100));

				System.debug(LoggingLevel.DEBUG, 'QuoteDiscountScheduleViewController.DiscountScheduleView.addTiers :: Tier '+i +' :: netPrice = ' + this.discountTiers);

				netTotal = ((netPrice * this.quantity) * i);
				
				this.tierOptions.add(new TierOption(label, netTotal));
			}

		}

		public Decimal getTierDiscount(Integer months) {
			
			Decimal discount = 0.00;
			
			System.debug(LoggingLevel.DEBUG, 'QuoteDiscountScheduleViewController.DiscountScheduleView.getTierDiscount :: this.discountTiers = ' + this.discountTiers);

			if (this.discountTiers.size() == 1)
				return discount + this.discountTiers[0].SBQQ__Discount__c;

			// find the tier based on lower and upper bound
			
			//>=SBQQ__LowerBound__c, < SBQQ__UpperBound__c
			for (SBQQ__DiscountTier__c t : this.discountTiers) {
				if (months >= t.SBQQ__LowerBound__c && months < t.SBQQ__UpperBound__c) {
					discount += t.SBQQ__Discount__c;
					return discount;
				}
			}
			System.debug(LoggingLevel.DEBUG, 'QuoteDiscountScheduleViewController.DiscountScheduleView.getTierDiscount :: discount = ' + discount);

			return discount;
		}

	}

	public class TierOption {

		public String label {get; set;}
		public Decimal price {get; set;}
		public Decimal amountSaved {get; set;}

		public TierOption(String l, Decimal p) {
			this.label = l;
			this.price = p;
		}
	}
}
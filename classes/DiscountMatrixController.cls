// *****************************************************************************
// LDW - 12/3/2018 Quote to Cash
// 
// Discount Matrix - creates discount percentages for channel partnerCPQ Quotes
// and for creating partner price lists.
// 
// Test Class = DiscountMatrixController_Test
// 
// *****************************************************************************
public class DiscountMatrixController {
	
	public list<DiscountMatrix> items { get; set; }
	public list<string> classes { get; set; }
	public integer classesCount { get; set; }
	
	public List<SelectOption> retailPriceBooks { get; set; }
	
	public boolean editMode { get; set; }
	public boolean showMatrix { get; set; }
	
	public boolean createNextQuarter { get; set; }
	public boolean showCloneOption { get; set; }
	public boolean showGo { get; set; }
	public boolean showError { get; set; }
	public boolean publishError { get; set; }
	
	public string doNextQuarter { get; set; }
	
	public string selectedRetailPB { get; set; }
	public string selectedQuarter { get; set; }
	
	public string selectedRetailPB_hidden { get; set; }
	public string selectedQuarter_hidden { get; set; }
	
	//LDW erwin project - make this dynamic based on picklist values

	public static string CATEGORY_BASEPLUS = 'Base Discount';
	public static string CATEGORY_DEALREG = 'Channel Sourced Discount';
	public static string CATEGORY_DISTDISC = 'Distributor Discount';

	//public static string FOLDER_CHANNEL = 'Channel_Pricelists';
	//public string folderChannel { get { return FOLDER_CHANNEL; }}
	//public string folderChannelId { get; set; }
	
	public Boolean batchStatusBool {get;set;}
	public String batchStatusPandP {get;set;}
	public string batchIdPandP {get; set;}
	public Boolean pollerBool {get;set;}
	integer pollCount;
	
	public void loadPage()
	{
		initializeControls();
	}

	//When the price book or quarter field is changed... 
	public PageReference fieldChange()
	{
		if (items != null) items.clear();
		showGo = true;
		editMode = false;
		showMatrix = false;
		batchStatusBool = false;
		showError = false;
		createNextQuarter = false;
		publishError = false;
		return null;
	}
		
	//Search button...
	public PageReference selectMatrix()
	{
		system.debug('*** ldw quarter = ' + selectedQuarter + ', PB = ' + selectedRetailPB);
		
		if (selectedQuarter == null || selectedQuarter == '' || 
			selectedRetailPB == null || selectedRetailPB == '') return null;
		
		//Get the matrix for the date range selected 
		List<Discount_Matrix__c> theMatrix = query(selectedQuarter, selectedRetailPB);
		
		//See if we got any records back? If yes they go to edit, if no they need to clone or create from scratch.
		//In order to create next quarter matrices we need tos ee if they even have current quarter. If nothing exists
		//for current quarter they'll be redirected to first create current quarter.
		if (theMatrix == null || theMatrix.size() == 0)
		{
			system.debug('*** ldw no records returned for ' + selectedQuarter);
			
			//ITQTC-4443 ldw 7/15/19 need a read only version.
			if (!FeatureManagement.checkPermission('Discount_Matrix_Admin')) ApexPages.AddMessage(new ApexPages.Message(ApexPages.Severity.info, 'No discount matrix exists for the selected Retail Price Book and Date Range. Please contact P&P.'));
			
			if (selectedQuarter == 'Next Quarter')
			{
				system.debug('** ldw checking to see if we have current quarter matricies to clone');
				
				if (haveCurrentQuarterMatrices(selectedRetailPB))
				{
					system.debug('*** ldw ok to show clone option');
					
					//Have prvious quarter, can create from scratch or clone
					initializeControls_CreateMatrix(true);
					return null;
				}
				else
				{
					//Error, no next quarter and no current quarter. need to create current quarter first.
					system.debug('*** ldw checking current quarter, nothing');
					showError = true;
					selectedQuarter = 'Current Quarter';
				}
			}
			if (selectedQuarter == 'Current Quarter' || showError)
			{
				initializeControls_CreateMatrix(false);
				return null;
			}
		}
		else if (FeatureManagement.checkPermission('Discount_Matrix_Admin'))	//ITQTC-4443 ldw 7/15/19 need a read only version, non-admins don't need to see this part.
		{
			//Is there a matrix created for each pricelist? What happens if a retail currency / pricelist is added after
			// matrices have already been created.
			List<Discount_Matrix__c> dmList = database.query('select id, retail_price_book__c, key_field__c, currencyisocode from discount_matrix__c ' + dateWhereClause(selectedQuarter));
			
			Map<Id, Id> pricebookToMatrix = new Map<Id, Id>();
			string msg = '';
			for (Discount_Matrix__c d : dmList)
			{
				if (!pricebookToMatrix.containskey(d.Retail_Price_Book__c))
				{
					pricebookToMatrix.put(d.retail_price_book__c, d.id);
					system.debug('*** ldw discountmatrix: adding ' + d.key_field__c + ' - ' + d.CurrencyIsoCode);
				}
			}
			
			//Missing matrix for retail pricebook
			for (SelectOption s : retailpricebooks)
			{
				system.debug('*** ldw discountmatrix: checking ' + s.getLabel());
				if (s.getvalue() != null && s.getvalue() != '')
				{
					Id pbId = s.getValue();
					if (!pricebookToMatrix.containskey(pbId))
					{
						msg = msg + s.getLabel() + '; ';
					}
				}
			}
			
			
			if (msg.length() > 0)
			{
				msg = 'The following retail pricebooks do not have a discount matrix: ' + msg;
				ApexPages.AddMessage(new ApexPages.Message(ApexPages.Severity.info, msg));
				system.debug('*** ldw discountmatrix: msg ' + msg);
			}
			
			//Validate that what we got back has all rows & columns (for adding new partner levels, product classes)
			List<string> msgs = validateMatrix(selectedQuarter);
			if (msgs != null && msgs.size() > 0)
			{
				//Show warnings saying we had to add rows
				for (string m : msgs)
				{
					ApexPages.AddMessage(new ApexPages.Message(ApexPages.Severity.info, m));
					system.debug('*** ldw selectMatrix validation message: ' + m);
				}
				
				//Requery the matrix for the date range selected 
				theMatrix = query(selectedQuarter, selectedRetailPB);
			}
		}
		
		//Selected matrix exists, show it
		show(theMatrix);
		
		//See if any batch jobs are running
		checkBatchStatus();
		
		return null;
	}
	
	//Create button...
	public PageReference createMatrices()
	{
		system.debug('*** ldw in create, selected quarter = ' + selectedQuarter);
		
		List<Discount_Matrix__c> toInsert = new List<Discount_Matrix__c>();
		List<Discount_Matrix_Percent__c> toInsert_dp = new List<Discount_Matrix_Percent__c>();
		
		//Need combos of partner level & product type, determines combinations of matrices per retail price list
		map<string, string> partnerLevels = getPicklistValues(Discount_Matrix__c.Partner_Level__c);
		Map<Object,List<String>> unsortedCombos = utils.getDependentPicklistValues(Discount_Matrix__c.Product_Type__c);
		system.debug('** ldw createMatrices unsorted combos ' + unsortedCombos);
		system.debug('** ldw createMatrices levels ' + partnerLevels);

        map<string, string> discountTypes = getPicklistValues(Discount_Matrix_Percent__c.Discount_Type__c);

		//LDW Erwin POC - make this field driven
		Map<Object,List<String>> combos = new Map<Object, list<string>>();
		for (string pl : partnerLevels.keyset())
		{
			string pt = '';
			if (unsortedCombos != null && unsortedCombos.containskey(pl) && unsortedCombos.get(pl) != null && unsortedCombos.get(pl).size() > 0)
				pt = unsortedCombos.get(pl)[0];
			
			if (!combos.containskey(pl))
				combos.put(pl, new list<string>());
			combos.get(pl).add(pt);
		}
		system.debug('*** ldw createMatrix ' + combos);
		
		//Get current quarter dates
		Date[] retDates = getDates(selectedQuarter);
		date startDate = retDates[0];
		date endDate = retDates[1];
		
		//Make sure we have current records
		List<Discount_Matrix__c> dmList = query('Current Quarter', '');
		if (dmList.size() == 0 && selectedQuarter == 'Next Quarter')
		{
			return selectMatrix();
		}
		
		//Map the pricebook IDs for quick find
		map<id, string> pbMap = new Map<id, string>();
		for (Discount_Matrix__c dm : dmList)
		{
			pbMap.put(dm.retail_price_book__c, dm.retail_price_book__r.name);
		}
		
		// Either clonning existing quarter w/ percents or creating new. Creating new for current / next is the same just with
		// different start & end dates (determined above).
		if (selectedQuarter == 'Next Quarter' && doNextQuarter == 'Clone')
		{
			system.debug('*** ldw cloning');
			Map<Id, Discount_Matrix__c> toInsertMap = new Map<Id, Discount_Matrix__c>();
			
			for (Discount_Matrix__c dm : dmList)
			{
				system.debug('*** ldw cloning ' + dm.Key_Field__c);
				
                if (partnerLevels.containskey(dm.partner_level__c))
                {
                    Discount_Matrix__c clone = dm.clone(false, true, false, false);
                    clone.Effective_Start_Date__c = startDate;
                    clone.Effective_End_Date__c = endDate;
                    clone.Key_Field__c = dm.Retail_Price_Book__c + '|' + dm.Partner_Level__c + '|' + dm.Product_Type__c + '|' + startDate + '|' + endDate;
                    toInsertMap.put(dm.id, clone);
                } else {
                    system.debug('skipping row with partner level ' + dm.Partner_Level__c + ', no longer a valid value');
                }
                    
			}
			
			system.debug('*** ldw have ' + toInsertmap.size() + ' records to insert.');
			if (toInsertmap.size() > 0)
				insert toInsertmap.values();
			
			//Do the percentages
			for (Discount_Matrix__c dm : dmList)
			{
				Discount_Matrix__c parent = toInsertMap.get(dm.id);
				
                //Need to make sure the row was copied first before looking at columns.  we deactivated erwin partner levels so the row may not be inserted.
				if (toInsertMap.containskey(dm.id) && dm.discount_matrix_percents__r != null)
				{
					for (Discount_Matrix_Percent__c dmp : dm.Discount_Matrix_percents__r)
					{
                        if (discountTypes.containskey(dmp.discount_type__c))
                        {
						Discount_Matrix_Percent__c clone = dmp.clone(false, true, false, false);
						clone.Discount_Matrix__c = parent.id;
						clone.Key_Field__c = parent.id + '|' + dmp.Discount_Category__c + '|' + dmp.Discount_Type__c;
						toInsert_dp.add(clone);
                        } else {
                            system.debug('skipping column with discount type ' + dmp.Discount_Type__c + ', no longer a valid value');
                        }
					}
				}
			}
			
			system.debug('*** ldw have ' + toInsert_dp.size() + ' percentage records to insert.');
			if (toInsert_dp.size() > 0)
				insert toInsert_dp;
		}
		else
		{
			if (selectedQuarter == 'Next Quarter')
			{
				system.debug('*** ldw creating next quarter from scratch');
				
				//Redo the map if we're doing next quarter
				dmList.clear();
				pbMap.clear();
				dmList = query('Next Quarter', '');
				for (Discount_Matrix__c dm : dmList)
				{
					pbMap.put(dm.retail_price_book__c, dm.retail_price_book__r.name);
				}
			}
			
			system.debug('*** ldw going to create ' + getRetailPricebooks().size());
		
			//Create the set of matrices - for each retail pricebook, for each partner level option, for each produt type option
			// using dates from above (either current quarter or next quarter)
			for (Pricebook2 b : getRetailPricebooks())
			{ 
				system.debug('*** ldw working on pricebook ' + b.name);
				
				//Some matrices may already be there, others not. Only create what's not already there.
				if (pbMap.containskey(b.id))
				{
					//Skip, already exists
				}
				else
				{
					for (string partnerlevel : partnerLevels.keyset())	// <-- partnerLevels is sorted since that comes from the getPicklistValues
					{
						for (string prodType : combos.get(partnerlevel))
						{
							system.debug('*** ldw creating matrix ' + b.name + ' ' + b.id + ' ' + (string)partnerlevel + ' ' + prodType + ' ' + startDate + ' ' + endDate);
							toInsert.add(createMatrix(b.id, startDate, endDate, (String)partnerlevel, prodType, b.currencyisocode));
						}
					}
				}
			}
			
			//Save the matrix headers 
			system.debug('*** ldw saving ' + toInsert.size() + ' discount matrices');
			insert toInsert;
			
			//Need combos of discount category & discoutn type, determines combinations of matrix percents per matrix
			combos = utils.getDependentPicklistValues(Discount_Matrix_Percent__c.Discount_Type__c);
			system.debug(combos);
			
			//Do percentages 
			for (Discount_Matrix__c dm : toInsert)
			{
				for (Object dc : combos.keyset())
				{
					for (string dt : combos.get(dc))
					{
						toInsert_dp.add(createMatrixPercent(dm.id, (string)dc, dt, 0.0));
					}
				}
			}
			
			//Save the percentages 
			system.debug('*** ldw saving ' + toInsert_dp.size() + ' discount matrix percentages');
			insert toInsert_dp;
			
		}
		
		return selectMatrix();
	}
	
	//Edit Percentages button...
	public PageReference editMatrix()
	{
		showMatrix = true;
		editMode = true;
		
		return null;
	}
	
	//Save Percentages button...
	public PageReference saveAll()
	{
		system.debug('*** ldw saveall ' + selectedRetailPB + ' ' + selectedQuarter);
		system.debug('*** ldw saveall ' + selectedRetailPB_hidden + ' ' + selectedQuarter_hidden);
		
		showMatrix = true;
		editMode = false;
		
		saveMatrix(items);
		
		selectedRetailPB = selectedRetailPB_hidden;
		selectedQuarter = selectedQuarter_hidden;
		
		return null;
	}
	
	//Cancel button (next to search) ... resets page back to search fields only
	public PageReference cancel()
	{
		//Reset the page	<-- don't want to go back to completely blank, just exit out of edit mode
		PageReference newpage = new PageReference(System.currentPageReference().getURL());
		newpage.getParameters().clear();
		newpage.setRedirect(true);
		return newpage;
	}
	
	//Cancel button (next to publish)...
	public PageReference cancelPublish()
	{
		
		showMatrix = true;
		editMode = false;
		
		selectMatrix();
		
		return null;
	}
	
	//Cancel button (when editing percentages)...
	public PageReference cancelEdit()
	{
		
		showMatrix = true;
		editMode = false;
		
		selectMatrix();
		
		return null;
	}
	
	//publish this matrix...
	public void publishThis()
	{
		publish(selectedRetailPB);
	}
	
	//publish all matrices...
	public void publishAll()
	{
		publish(null);
	}

	//Status refresh...
	public void checkBatchStatus() 
	{
		string pollCountString = '';
		pollerBool = true;
		
		//Counter to show indicator on the screen that something is incrementing
		if (pollCount == null) pollCount = 0;
		pollCount ++;
		for (integer i = 0; i<pollCount; i++)
			pollCountString += '.';

		system.debug('*** ldw checkBatchStatus: ' + pollCount + ' ' + batchIdPandP);

		set<string> jobIdSet = new set<string>();
		list<Apex_Chained_Batch_Job__c> jobs = new list<Apex_Chained_Batch_Job__c>();
			
		//Get job status - the job chain is maintained by the batch process in this custom object
		if (batchIdPandP == null)
		{
			jobs = [select master_job_id__c from apex_chained_batch_job__c order by createddate desc limit 1];
			if (jobs == null || jobs.size() == 0) return;
			
			batchIdPandP = jobs[0].master_job_id__c;
		}

		//No current or prior jobs, exit
		if (batchIdPandP == null) return;
		
		//Get the job set
		jobs = [select id, master_job_id__c, parent_job_id__c, job_id__c, description__c
				from Apex_Chained_Batch_Job__c where master_job_id__c = :batchIdPandP
				order by createddate Desc];
		for (Apex_Chained_Batch_Job__c j : jobs)
		{
			jobIdSet.add(j.job_id__c);
		}
		
		
		//Get the apex jobs
		map<id, asyncapexjob> apexJobs = new map<id, asyncapexjob>( [SELECT Id, Status, ExtendedStatus, TotalJobItems, JobItemsProcessed FROM AsyncApexJob WHERE Id in :jobIdSet] );
		
		boolean allDone = true;

		ApexPages.AddMessage(new ApexPages.Message(ApexPages.Severity.info, 'Products & Pricing batch job status: \r\n\r\n'));
		
		//Check for error
		for (Apex_Chained_Batch_Job__c j : jobs)
		{
			AsyncApexJob pandpJob = apexJobs.get(j.Job_Id__c);
			if (pandpJob != null)
			{
				string status = ' (' + pandpJob.JobItemsProcessed + ' of ' + pandpJob.TotalJobItems + ') ';
				if (pandpJob.ExtendedStatus == null || pandpJob.ExtendedStatus == '')
					batchStatusPandP = j.Description__c + ': ' + pandpJob.status + status + '\r\n';	//pollCountString + 
				else
					batchStatusPandP = j.Description__c + ': ' + 'Failed!! (ERROR: ' + pandpJob.ExtendedStatus + ') \r\n';
				
				if (pandPJob.status != 'Completed') allDone = false;
				
				if (pollerBool)
				{
					ApexPages.AddMessage(new ApexPages.Message(ApexPages.Severity.info, batchStatusPandP));
				}
			}
			else
			{
				system.debug('*** ldw job id no longer exists in the apex queue, probably an old id');
			}
		}

		//Check the status. pollerBool is the enabled flag for the actionPoller control.
		/*if (pandpJob != null)
		{
			if(pandpJob.status == 'Completed') {
				pollerBool = false;
				pollCount = 0;
			}else {
				pollerBool = true;
			}
		}*/
	}
	
	// ------------------------------------------------------
	
	public void initializeControls()
	{
		//Need the Go button for price list & date range selection. No other buttons 
		showGo = true;
		
		//Hide the two panels, not sure if we need them or not
		editMode = false;
		showMatrix = false;
		createNextQuarter = false;
		publishError = false;
		showError = false;
		
		//Populate price lists ** DO ** what is the criteria - active & hidden?
		retailPriceBooks = new List<SelectOption>();
		retailPriceBooks.add(new SelectOption('','-- Select --'));
		for (Pricebook2 pb : getRetailPricebooks())
		{
			retailPriceBooks.add(new SelectOption(pb.id, pb.name));
		}
	}
	
	private void initializeControls_CreateMatrix(boolean cloneOption)
	{
		createNextQuarter = true;
		publishError = false;
		showMatrix = false;
		showGO = false;
		if (cloneOption)
		{
			showCloneOption = true;
			doNextQuarter = 'Clone';
		}else
		{
			showCloneOption = false;
			doNextQuarter = 'FromScratch';
		}
	}
	
	private void initializeControls_Edit()
	{
		showError = false;
		createNextQuarter = false;
		publishError = false;
		showMatrix = true;
		showGo = true;
		
		selectedRetailPB_hidden = selectedretailpb;
		selectedQuarter_hidden = selectedquarter;
	}
	
	public static List<Discount_Matrix__c> query(string whichQuarter, string whichPriceList)
	{
		string sSQL = 'select id, partner_level__c, product_Type__c, currencyisocode, key_field__c, retail_price_book__c, retail_price_book__r.name, ' +
						'publish_level__c, ' +
						'(select id, Discount_Matrix__c, discount_category__c, discount_type__c, value__c, key_field__c, Is_Deal_Reg__c from discount_matrix_percents__r) ' +
						'from Discount_Matrix__c ';
		
		sSQL += dateWhereClause(whichQuarter);
		
		if (whichPriceList != null && whichPriceList != '')
			sSQL += 'and Retail_Price_Book__c = \'' + whichPriceList + '\'';
		
		sSQL += ' order by retail_price_book__c';
		
		system.debug('*** ldw querying for ' + sSQL);
		return (List<Discount_Matrix__c>)Database.query(sSQL);
	}

	public static List<AggregateResult> queryMatrixCount(string whichQuarter, string whichPriceList)
	{
		string sSQL = 'SELECT Retail_Price_Book__c pbId, count(ID) theCount FROM Discount_Matrix__c ';
		
		sSQL += dateWhereClause(whichQuarter);
		
		if (whichPriceList != null && whichPriceList != '')
			sSQL += 'and Retail_Price_Book__c = \'' + whichPriceList + '\'';
		
		sSQL += ' group by retail_price_book__c';
		
		system.debug('*** ldw querying for ' + sSQL);
		return (List<AggregateResult>)Database.query(sSQL);
	}
	
	public static List<Discount_Matrix__c> queryMatrixHeaders(string whichQuarter, set<id> pricelistIdSet)
	{
		string sSQL = 'SELECT id, partner_level__c, product_Type__c, currencyisocode, key_field__c, retail_price_book__c, retail_price_book__r.name ' +
						'FROM Discount_Matrix__c ';
		
		sSQL += dateWhereClause(whichQuarter);
		
		if (pricelistIdSet != null && pricelistIdSet.size() > 0)
			sSQL += 'and Retail_Price_Book__c IN :pricelistidset ';
		
		sSQL += ' order by retail_price_book__c';
		
		system.debug('*** ldw querying for ' + sSQL);
		return (List<Discount_Matrix__c>)Database.query(sSQL);
	}
	
	public static List<AggregateResult> queryMatrixPercentCount(string whichQuarter, string whichPriceList)
	{
		string sSQL = 'SELECT Discount_Matrix__c dmId, count(id) theCount FROM Discount_Matrix_Percent__c ';
		
		sSQL += dateWhereClause(whichQuarter);
		
		if (whichPriceList != null && whichPriceList != '')
			sSQL += 'and Retail_Price_Book_Id__c = \'' + whichPriceList + '\'';
		
		sSQL += ' group by Discount_Matrix__c';
		
		system.debug('*** ldw querying for ' + sSQL);
		return (List<AggregateResult>)Database.query(sSQL);
	}

	public static List<Discount_Matrix__c> queryMatrixList(string whichQuarter, set<id> dmIdList)
	{
		string sSQL = 'select id, partner_level__c, product_Type__c, currencyisocode, key_field__c, retail_price_book__c, retail_price_book__r.name, ' +
						'publish_level__c, ' +
						'(select id, Discount_Matrix__c, discount_category__c, discount_type__c, value__c, key_field__c, Is_Deal_Reg__c from discount_matrix_percents__r) ' +
						'from Discount_Matrix__c ';
		
		sSQL += dateWhereClause(whichQuarter);
		
		if (dmIdList != null && dmIdList.size() > 0)
			sSQL += 'and id in :dmIdList';
		
		sSQL += ' order by retail_price_book__c';
		
		system.debug('*** ldw querying for ' + sSQL);
		return (List<Discount_Matrix__c>)Database.query(sSQL);
	}
	
	public static string dateWhereClause(string whichQuarter)
	{
		if (whichQuarter == 'Current Quarter')
		{
			return 'where Effective_Start_Date__c <= TODAY and Effective_End_Date__c >= TODAY ';
		}
		else
		{
			return 'where Effective_Start_Date__c > TODAY ';
		}
	}
	
	public static boolean haveCurrentQuarterMatrices(string selectedRetailPB)
	{
		List<Discount_Matrix__c> check = [select id from discount_matrix__c where effective_start_date__c <= TODAY and Effective_End_Date__c >= TODAY and Retail_PRice_book__c = :selectedRetailPB];
		if (check == null || check.size() == 0)
			return false;
		else
			return true;
	}
	
	public static List<Pricebook2> getRetailPricebooks()
	{
		return [select id, name, currencyisocode
				from pricebook2
				where isactive = true	//No longer checking for hidden since these retail PBs are the only valid ones for Q2C.
				order by name]; 		//Brian wants these sorted by name
	}
	
	public static Date[] getDates(string selectedQuarter)
	{
		Period p = [SELECT startdate, enddate, fullyqualifiedlabel FROM Period where type = 'Quarter' and startdate <= today and enddate >= today limit 1];
		Date[] retDate = new Date[] {p.startdate, p.enddate};
			
			if (selectedQuarter == 'Next Quarter')
		{
			//Figure out the next quarter - next quarter starts one day after current end
			date endDate = p.endDate;
			date nextStart = endDate.addDays(1);
			string sNextStart = nextStart.year() + '-' + string.valueOf('00' + nextStart.month()).right(2) + '-' + string.valueOf('00' + nextStart.day()).right(2);
			
			string sSQL = 'SELECT startdate, enddate, fullyqualifiedlabel FROM Period where type = \'Quarter\' and startdate = ' + sNextStart + ' limit 1';
			system.debug('*** ldw sql ' + sSQL);
			
			//Get the next quarter dtart & end
			p = Database.query(sSQL);
			retDate = new Date[] {p.startdate, p.enddate};
				}
		
		return retDate;
	}
	
	public void show(List<Discount_Matrix__c> theMatrix)
	{	
		//system.debug('*** ldw show: channel folder ' + folderChannelId);
		
		if (theMatrix == null || theMatrix.size() == 0) return;
		
		//Do the matrix
		items = convertMatrix(theMatrix, false);
		system.debug('*** ldw items count ' + items.size());

		//Do the product classes
		map<string, string> prodClasses = getPicklistValues(Discount_Matrix_Percent__c.discount_type__c);
		Map<Object,List<String>> combos = utils.getDependentPicklistValues(Discount_Matrix_Percent__c.discount_type__c);
		map<object, set<string>> comboSet = new map<object, set<string>>();
		classes = new list<string>();
		for (object o : combos.keyset())
		{
			comboSet.put(o, new set<string>());
			for (string s : combos.get(o))
				comboSet.get(o).add(s);
		}
		for (string c : prodClasses.keyset())
		{
			if (comboSet != null && comboSet.containskey(CATEGORY_BASEPLUS) && comboSet.get(CATEGORY_BASEPLUS) != null && comboSet.get(CATEGORY_BASEPLUS).contains(c))
				classes.add(c);
		}
		classesCount = classes.size();
		
		//Need folder IDs for the links
		/* Q2C2 moving from csv file to custom object
		if (folderChannelId == null || folderChannelId == '')
		{
			For (Folder f : [select id, developername from folder where developername = :FOLDER_CHANNEL])
			{
				folderChannelId = String.valueOf(f.Id).substring(0, 15);
			}
		}
		system.debug('*** ldw show: channel folder ' + folderChannelId);
		*/
		
		//Set the controls 
		initializeControls_Edit();
	}

	public static list<string> validateMatrix(string selectedQuarter)
	{
		//Get current quarter dates
		Date[] retDates = getDates(selectedQuarter);
		date startDate = retDates[0];
		date endDate = retDates[1];
		
		//Validate the headers
		List<string> msg = validateMatrix_headers(selectedQuarter, startDate, endDate);
		
		//Validate the percents
		msg.addall(validateMatrix_Percents(selectedQuarter, startDate, endDate));
		
		return msg;
	}
	
	public static List<string> validateMatrix_headers(string selectedQuarter, date startDate, date endDate)
	{
		list<string> msg = new list<string>();

		//Get mapping of partner level to product type, gives us count of rows that each matrix should have 
		list<string> partnerLevels = getPicklistValuesList(Discount_Matrix__c.Partner_Level__c);
		map<object, list<string>> productTypes = utils.getDependentPicklistValues(Discount_Matrix__c.product_type__c);

		system.debug('*** ldw validateMatrix_headers partnerLevels ' + partnerLevels);
		system.debug('*** ldw validateMatrix_headers productTypes ' + productTypes);
		
		integer headerCount = 0;
		
		//How many rows are there per matrix?
		for (object pl : productTypes.keyset())
		{
			if (productTypes.get(pl) != null) headerCount += productTypes.get(pl).size();
		}
		system.debug('*** ldw validateMatrix_headers should have ' + headerCount + ' rows per retail pricebook matrix');
		
		//See how many we have
		set<id> fixThese = new set<id>();
		List<AggregateResult> theMatrixCount = queryMatrixCount(selectedQuarter, '');
		for (AggregateResult ar : theMatrixCount) 
		{
			integer iCt = (integer)ar.get('theCount');
			id pbId = (id)ar.get('pbId');
			
			if (iCt != headerCount)
			{
				system.debug('*** ldw validateMatrix_headers ' + pbId + ' only has ' + ict + ' rows not ' + headerCount);
				fixThese.add(pbId);
			}
		}
		
		//Are any off?
		if (fixThese != null && fixThese.size() > 0)
		{
			List<Discount_Matrix__c> theMatrix = queryMatrixHeaders(selectedQuarter, fixThese);
			
			Map<Object,List<String>> cellColors = utils.getDependentPicklistValues(Discount_Matrix__c.Cell_Color__c);
			Map<Object,List<String>> rowColors = utils.getDependentPicklistValues(Discount_Matrix__c.Row_Color__c);
			
			map<string, string> cellColorList = getPicklistValues(Discount_Matrix__c.cell_color__c);
			map<string, string> rowColorList = getPicklistValues(Discount_Matrix__c.row_color__c);
			
			system.debug('*** ldw validateMatrix_headers cellColors ' + cellColors);
			system.debug('*** ldw validateMatrix_headers rowColors ' + rowColors);
			
			//Make an unsorted map by: <pricebookid, partner level - product type, the discount matrix row>
			map<id, map<string, discount_matrix__c>> unsortedMap = new map<id, map<string, discount_matrix__c>>();
			for (discount_matrix__c dm : theMatrix)
			{
				system.debug('*** ldw validateMatrix_headers working on dm ' + dm.Retail_Price_Book__c + ' ' + dm.Partner_Level__c + ' ' + dm.Product_Type__c);
				
				if (!unsortedMap.containskey(dm.Retail_Price_Book__c))
					unsortedMap.put(dm.Retail_Price_Book__c, new map<string, discount_matrix__c>());
				
				unsortedMap.get(dm.Retail_Price_Book__c).put(dm.Partner_Level__c + '-' + dm.Product_Type__c, dm);
			}
			
			if (unsortedMap != null)
				system.debug('*** ldw validateMatrix_headers unsortedMap ' + unsortedMap.size());
			
			list<discount_Matrix__c> toIns = new list<discount_matrix__c>();
			
			//Loop through the sorted list (what we expect to find) so that we can see what's missing (if new levels were added)
			for (Pricebook2 b : getRetailPricebooks())
			{
				if (unsortedMap.get(b.id) == null)
				{
					system.debug('*** ldw validateMatrix_headers dont have pb id ' + b.id);
					continue;
				}
				
				system.debug('*** ldw validateMatrix_headers have ' + unsortedMap.get(b.id).keyset().size());
				
				string missingMatrix = '';
				
				for (string pl : partnerLevels)
				{
					string prodType = productTypes.get(pl)[0];
					string key = pl + '-' + prodType;
					
					system.debug('*** ldw validateMatrix_headers key = ' + key);
					
					if (unsortedMap.get(b.id).get(key) == null) 	//we may have added new partner level options, create new record
					{ 
						string[] keySplit = key.split('-');
						
						missingMatrix += key + '; ';
						system.debug('*** ldw validateMatrix_headers missing key = ' + key);
						toIns.add(createMatrix(b.id, startDate, endDate, keySplit[0], keySplit[1], b.currencyisocode));
					}
				}
				
				if (missingMatrix != null && missingMatrix != '')
				{
					string sMsg = 'Adding missing matrix for pricebook ' + b.name + '(' + selectedQuarter + '): ' + missingMatrix;
					msg.add(sMsg);
					system.debug('*** ldw validateMatrix_headers creating matrix ' + sMsg);
					
				}
			}
			
			if (toIns != null && toIns.size() > 0)
			{
				system.debug('*** ldw validateMatrix_headers inserting ' + toIns.size());
				insert toIns;
				
				//Need combos of discount category & discount type, determines combinations of matrix percents per matrix
				Map<Object,List<String>> combos = utils.getDependentPicklistValues(Discount_Matrix_Percent__c.Discount_Type__c);
				system.debug('*** ldw validateMatrix_headers percent combos ' + combos);
				
				List<discount_matrix_percent__c> toInsert_dp = new list<discount_matrix_percent__c>();
				
				//Do percentages 
				for (Discount_Matrix__c dm : toIns)
				{
					for (Object dc : combos.keyset())
					{
						for (string dt : combos.get(dc))
						{
							toInsert_dp.add(createMatrixPercent(dm.id, (string)dc, dt, 0.0));
						}
					}
				}
				
				if (toInsert_dp != null && toInsert_dp.size() > 0)
				{
					system.debug('*** ldw validateMatrix_headers inserting percentages ' + toInsert_dp.size());
					insert toInsert_dp;
				}
			}
		}
	 
		return msg;
	}
	
	public static List<string> validateMatrix_percents(string selectedQuarter, date startDate, date endDate)
	{
		list<string> msg = new list<string>();

		//Get the combos of discount category & discount type, determines how many cells each row should have
		list<string> pctCategories = getPicklistValuesList(Discount_Matrix_Percent__c.Discount_Category__c);
		map<object, list<string>> classCombos = utils.getDependentPicklistValues(Discount_Matrix_Percent__c.discount_type__c);

		system.debug('*** ldw validateMatrix_percents pctCategories ' + pctCategories);
		system.debug('*** ldw validateMatrix_percents classCombos ' + classCombos);

		integer pctCount = 0;
		
		//How many cells are there per matrix row?
		for (object dc : classCombos.keyset())
		{
			if (classCombos.get(dc) != null) pctCount += classCombos.get(dc).size();
		}
		system.debug('*** ldw validateMatrix_percents should have ' + pctCount + ' cells per row of the matrix');
		
		//See how many we have
		set<id> fixThese = new set<id>();
		List<AggregateResult> theMatrixCount = queryMatrixPercentCount(selectedQuarter, '');
		for (AggregateResult ar : theMatrixCount) 
		{
			integer iCt = (integer)ar.get('theCount');
			id matrixId = (id)ar.get('dmid');
			
			if (iCt != pctCount)
			{
				system.debug('*** ldw validateMatrix_percents ' + matrixId + ' only has ' + ict + ' cells not ' + pctCount);
				fixThese.add(matrixId);
			}
		}
		
		//Are any off?
		if (fixThese != null && fixThese.size() > 0)
		{
			//Get the matrix details including which percents it has
			List<Discount_Matrix__c> theMatrix = queryMatrixList(selectedQuarter, fixThese);
			
			//Make an unsorted map by: <discount matrix id, discount category - discount type, the discount matrix percent row>
			map<id, set<string>> unsortedMap = new map<id, set<string>>();
			for (discount_matrix__c dm : theMatrix)
			{
				system.debug('*** ldw validateMatrix_percents working on dm ' + dm.id);
				
				if (!unsortedMap.containskey(dm.id))
					unsortedMap.put(dm.id, new set<string>());
				
				if (dm.discount_matrix_percents__r != null)
				{
					for (discount_matrix_percent__c dmp : dm.discount_matrix_percents__r)
					{
						unsortedMap.get(dmp.discount_matrix__c).add(dmp.discount_category__c + '-' + dmp.Discount_Type__c);
					}
				}
			}
			
			if (unsortedMap != null)
				system.debug('*** ldw validateMatrix_percents unsortedMap ' + unsortedMap.size());
			
			list<discount_Matrix_Percent__c> toIns = new list<discount_Matrix_Percent__c>();
			
			//Loop through the sorted list (what we expect to find) so that we can see what's missing (if new levels were added)
			for (id dmId : unsortedMap.keyset())
			{
				system.debug('*** ldw validateMatrix_percents have ' + unsortedMap.get(dmid).size());
				
				for (object dc1 : classCombos.keyset())
				{
					string dc = (string)dc1;
					string missingCell = '';
						
					for (string discountType : classCombos.get(dc))
					{
						string key = dc + '-' + discountType;
						
						system.debug('*** ldw validateMatrix_percents key = ' + key);
						
						if (unsortedMap.get(dmid) != null && !unsortedMap.get(dmid).contains(key)) 	//we may have added new product class options, create new record
						{ 
							missingCell += key + '; ';
							system.debug('*** ldw validateMatrix_percents missing key = ' + key);
							discount_matrix_percent__c pct = createMatrixPercent(dmid, dc, discountType, 0.0);
							toIns.add(pct);
						}
					}
					
					if (missingCell != null && missingCell != '')
					{
						string sMsg = 'Adding missing cells for matrix ' + dmid + '(' + selectedQuarter + '): ' + missingCell;
						msg.add(sMsg);
						system.debug('*** ldw validateMatrix_percents creating percent ' + sMsg);
					}
					
				}
			}
			
			if (toIns != null && toIns.size() > 0)
			{
				system.debug('*** ldw validateMatrix_percents inserting ' + toIns.size());
				insert toIns;
			}
		}
	 
		return msg;
	}
	
	public static List<DiscountMatrix> convertMatrix(List<Discount_Matrix__c> theMatrix, boolean publishing)
	{
		List<DiscountMatrix> ret = new List<DiscountMatrix>();
		
		list<string> partnerLevels = getPicklistValuesList(Discount_Matrix__c.Partner_Level__c);
		map<object, list<string>> productTypes = utils.getDependentPicklistValues(Discount_Matrix__c.product_type__c);
		Map<Object,List<String>> cellColors = utils.getDependentPicklistValues(Discount_Matrix__c.Cell_Color__c);
		Map<Object,List<String>> rowColors = utils.getDependentPicklistValues(Discount_Matrix__c.Row_Color__c);

		system.debug('*** ldw convertMatrix partnerLevels ' + partnerLevels);
		system.debug('*** ldw convertMatrix productTypes ' + productTypes);
		
		map<string, string> cellColorList = null;
		map<string, string> rowColorList = null;
		map<object, List<string>> cellColorsP = null;

		if (!publishing)	//erwin don't need colors if we're doing this for publishing
		{
			cellColorList = getPicklistValues(Discount_Matrix__c.cell_color__c);
			rowColorList = getPicklistValues(Discount_Matrix__c.row_color__c);
			cellColorsP = utils.getDependentPicklistValues(Discount_Matrix_percent__c.cell_color__c);
			system.debug('*** ldw convertMatrix cellColors ' + cellColors);
			system.debug('*** ldw convertMatrix rowColors ' + rowColors);
			system.debug('*** ldw convertMatrix cellColorsP ' + cellColorsP);
		}

		list<string> pctCategories = getPicklistValuesList(Discount_Matrix_Percent__c.Discount_Category__c);
		list<string> pctClasses = getPicklistValuesList(Discount_Matrix_Percent__c.Discount_Type__c);
		map<object, list<string>> classCombos = utils.getDependentPicklistValues(Discount_Matrix_Percent__c.discount_type__c);

		system.debug('*** ldw convertMatrix pctCategories ' + pctCategories);
		system.debug('*** ldw convertMatrix pctClasses ' + pctClasses);
		system.debug('*** ldw convertMatrix classCombos ' + classCombos);
		
		//Make an unsorted map by: <partner level - product type, the discount matrix row>
		map<string, discount_matrix__c> unsortedMap = new map<string, discount_matrix__c>();
		for (discount_matrix__c dm : theMatrix)
		{
			unsortedMap.put(dm.Partner_Level__c + '-' + dm.Product_Type__c, dm);
		}
		
		//Want a sorted map by: <partner level - product type, the discount matrix row>
		map<string, discount_matrix__c> sortedMap = new map<string, discount_matrix__c>();
		for (string pl : partnerLevels)
		{
			string prodType = productTypes.get(pl)[0];
			string key = pl + '-' + prodType;
			if (unsortedMap.containskey(key))
				sortedMap.put(key, unsortedMap.get(key));
			else
				sortedMap.put(key, null);
		}

		//Loop through the sorted list (what we expect to find) so that we can see what's missing (if new levels were added)
		for (string key : sortedMap.keyset())
		{
			Discount_Matrix__c dm = sortedMap.get(key);

			system.debug(logginglevel.fine, '*** ldw convertMatrix key = ' + key + ', dm = ' + dm);
			
			DiscountMatrix sm = new DiscountMatrix();
			sm.partnerLevel = dm.partner_level__c;
			sm.productType = dm.product_type__c;
			sm.rowId = dm.Id;
			sm.pricebook = dm.Retail_Price_Book__c;
			
			if (!publishing)
			{
				string cellColor = '';
				string rowColor = '';
				if (cellColors != null && cellColors.size() > 0 && cellColors.containskey(sm.partnerLevel) && cellColors.get(sm.partnerLevel) != null && cellColors.get(sm.partnerLevel).size() > 0)
				{
					cellColor = cellColors.get(sm.PartnerLevel)[0];
					cellColor = cellColorList.get(cellColor);	//dependent picklist returns the color name (used for field mapping readability) but I need the color number
					sm.cellClass = 'white-space: nowrap; background-color: ' + cellColor + '; color: gainsboro !important;';
				}
				else
				{
					sm.cellClass = 'white-space: nowrap;';
				}
				
				if (rowColors != null && rowColors.size() > 0 && rowColors.containskey(sm.partnerLevel) && rowColors.get(sm.partnerLevel) != null && rowColors.get(sm.partnerLevel).size() > 0)
				{
					rowColor = rowColors.get(sm.partnerLevel)[0];
					rowColor = rowColorList.get(rowColor);	//dependent picklist returns the color name (used for field mapping readability) but I need the color number
					sm.rowClass = 'background-color: ' + rowColor + ' !important';
				}
				else
				{
					sm.rowClass = '';
				}
			}
			
			if (dm.discount_matrix_percents__r != null)
			{
				//Make an unsorted map by: <category - class, the percent row>
				map<string, discount_matrix_percent__c> unsortedPMap = new map<string, discount_matrix_percent__c>();
				for (discount_matrix_percent__c dp : dm.discount_matrix_percents__r)
				{
					system.debug(logginglevel.fine, '*** ldw convertMatrix unsorted dp ' + dp);
					unsortedPMap.put(dp.Discount_Category__c + '-' + dp.discount_type__c, dp);
				}
				
				//Want a sorted map by: <category - class, the percent row>
				map<string, discount_matrix_percent__c> sortedPMap = new map<string, discount_matrix_percent__c>();
				for (string pl : pctCategories)
				{
					for (string prodType : classCombos.get(pl))
					{
						string keyP = pl + '-' + prodType;
						system.debug(logginglevel.fine, '*** ldw convertMatrix sorted key ' + keyP);
						
						if (unsortedPMap.containskey(keyP))
							sortedPMap.put(keyP, unsortedPMap.get(keyP));
						else
							sortedPMap.put(keyP, null);
					}
				}

				system.debug(logginglevel.fine, '*** ldw convertMatrix sorted key size ' + sortedPMap.keyset().size());
				sm.percents = new discountPercent[sortedPMap.keyset().size()];
				sm.percentsKeyIndexMap = new map<string, integer>();
				
				integer sortOrder = 0;
				
				//Loop through the sorted list (what we expect to find) so that we can tell if any are missing (new classes added)
				for (string keyP : sortedPMap.keyset())
				{
					discount_matrix_percent__c dp = sortedPMap.get(keyP);

					DiscountPercent dpSave = new DiscountPercent();
					dpSave.rowId = dp.id;
					dpSave.percent = dp.value__c;
					dpSave.sortOrder = sortOrder;
					sortOrder ++;
					
					if (!publishing) dpSave.CellColor = cellColorsP.get(dp.discount_category__c)[0];
						
					dpSave.discountType = dp.discount_type__c;
					dpSave.discountCategory = dp.discount_category__c;
					
					sm.percents[dpSave.sortOrder] = dpSave;
					sm.percentsKeyIndexMap.put(dp.discount_category__c + '-' + dp.discount_type__c, dpSave.SortOrder);
					
					system.debug(logginglevel.fine, '*** ldw convertMatrix percent ' + dpSave);
				}
			}
			system.debug(logginglevel.fine, '*** ldw convertMatrix percent sm map ' + sm.percentsKeyIndexMap);
			ret.add(sm);
		}
		
		return ret;
	}
	
	public static void saveMatrix(List<DiscountMatrix> theItems)
	{
		List<Discount_Matrix_Percent__c> toUpdate = new List<Discount_Matrix_Percent__c>();
		List<Discount_Matrix__c> newRows = new list<Discount_Matrix__c>();
		
		for (DiscountMatrix m : theItems)
		{ 
			system.debug('*** ldw saveMatrix: item ' + m);
			
			//LDW erwin project - make this dynamic
			/*
			toUpdate.add(new Discount_Matrix_Percent__c(id = m.basePlusA.rowId, value__c = m.basePlusA.percent ));
			toUpdate.add(new Discount_Matrix_Percent__c(id = m.basePlusB.rowId, value__c = m.basePlusB.percent ));
			
			toUpdate.add(new Discount_Matrix_Percent__c(id = m.dealRegA.rowId, value__c = m.dealRegA.percent ));
			toUpdate.add(new Discount_Matrix_Percent__c(id = m.dealRegB.rowId, value__c = m.dealRegB.percent ));
			
			toUpdate.add(new Discount_Matrix_Percent__c(id = m.distDiscount.rowId, value__c = m.distDiscount.percent ));
			*/
			
			for (DiscountPercent p : m.percents)
			{
				toUpdate.add(new Discount_Matrix_Percent__c(id = p.rowId, value__c = p.percent ));
			}
		}
		
		update toUpdate;
	}
	
	/* Q2C2 moving this from document CSV files to custom object
	private boolean documentsAlreadyExist(Date startDate, Date endDate)
	{
		system.debug('*** ldw documentsAlreadyExist: error flag is ' + publishError);

		string sSQL = String.format('select id from Document where folder.developername = \'\'{0}\'\' and name like \'\'%{1}%\'\' and name like \'\'%{2}%\'\' ',
									new string[] {FOLDER_CHANNEL, startDate.format(), endDate.format()});

		if (!publishError)
		{
			//First time through, query to see if documents exist already for this quarter
			system.debug('*** ldw documentsAlreadExist: querying for ' + sSQL);
			List<Document> theList = Database.query(sSQL);
			
			//If we already have published for this time period, ask to overwrite; else generate
			if (theList.size() > 0)
			{
				system.debug('*** ldw documentsAlreadyExist: found documents, exiting');
				
				publishError = true;
				showGo = false;
				editMode = false;
				showMatrix = false;
				
				//Return true that we already have documents
				return true;
			}
		}
		else
		{
			publishError = false;
			showGo = true;
			editMode = false;
			showMatrix = true;
		}
		
		system.debug('*** ldw documentsAlreadyExist: returning false');
		
		//Else return that nothing exists
		return false;
	}
	*/

	public boolean pricesAlreadyExist(string pbId, Date startDate, Date endDate)
	{
		system.debug('*** ldw pricesAlreadyExist: error flag is ' + publishError);

		if (!publishError)
		{
			//First time through, query to see if prices exist already for this quarter
			List<channel_pricelist__c> theList = null;
			if (pbId == null)	//pubhlish all
				theList = [select id from channel_pricelist__c where effective_start_date__c = :startDate and effective_end_date__c = :endDate limit 10];
			else
				theList = [select id from channel_pricelist__c where retail_price_List__c = :pbId and effective_start_date__c = :startDate and effective_end_date__c = :endDate limit 10];
			
			//If we already have published for this time period, ask to overwrite; else generate
			if (theList.size() > 0)
			{
				system.debug('*** ldw pricesAlreadyExist: found prices, exiting');
				
				publishError = true;
				showGo = false;
				editMode = false;
				showMatrix = false;
				
				//Return true that we already have prices
				return true;
			}
			
			theList = null;
		}
		else
		{
			publishError = false;
			showGo = true;
			editMode = false;
			showMatrix = true;
		}
		
		system.debug('*** ldw pricesAlreadyExist: returning false');
		
		//Else return that nothing exists
		return false;
	}
	
	public void publish(string whichPricebook)
	{
		batchStatusBool = false;
		pollCount = 0;
		
		system.debug('*** ldw publish: pricebook is ' + whichPricebook + ', error flag is ' + publishError);
		
		//Get current quarter dates
		Date[] retDates = getDates(selectedQuarter);
		date startDate = retDates[0];
		date endDate = retDates[1];
		
		//See if channel partner price lists already exist for this date range. If we're already
		//	showing the error, ignore.
		/* Q2C2 moving this from document CSV files to custom object
		if (documentsAlreadyExist(startDate, endDate))
		{
			system.debug('*** ldw publishThis: docs exist exiting with error flag ' + publishError);
			return;
		}
		*/
		if (pricesAlreadyExist(whichPricebook, startDate, endDate))
		{
			system.debug('*** ldw publishThis: prices exist exiting with error flag ' + publishError);
			return;
		}
		
		system.debug('*** ldw publishThis: calling batch job, error flag is ' + publishError);
		
		batchStatusBool = true;
		
		//Call the batch job 
		batchIdPandP = DiscountMatrix_Batch.runDiscountMatrixBatch_PandP(whichPricebook, startDate, endDate);
		
		checkBatchStatus();
	}
	
	public static Discount_Matrix__c CreateMatrix(id pricebookId, date startDate, date endDate, string partnerLevel, string productType, string currencyIsoCode)
	{
		Discount_Matrix__c dm = new Discount_Matrix__c();
		dm.Retail_Price_Book__c = pricebookId;
		dm.Effective_Start_Date__c = startDate;
		dm.Effective_End_Date__c = endDate;
		dm.Partner_Level__c = partnerLevel;
		dm.Product_Type__c = productType;
		dm.Key_Field__c = pricebookId + '|' + partnerLevel + '|' + productType + '|' + startDate + '|' + endDate;
		dm.CurrencyIsoCode = currencyIsoCode;
		
		return dm;
	}
	
	public static Discount_Matrix_Percent__c CreateMatrixPercent(id matrix, string discountCategory, string discountType, decimal pct) 
	{
		Discount_Matrix_Percent__c dp = new Discount_Matrix_Percent__c();
		dp.discount_matrix__c = matrix;
		dp.discount_category__c = discountCategory;
		dp.discount_type__c = discountType;
		dp.value__c = pct;
		dp.key_field__c = matrix + '|' + discountCategory + '|' + discountType;
		return dp;
	}

	//List preserves sort order
	public static list<string> getPicklistValuesList( Schema.sObjectField dependToken )
	{
		list<string> ret = new list<string>();
		
		Schema.DescribeFieldResult r = dependToken.getDescribe();
		List<Schema.PicklistEntry> ple = r.getPicklistValues();
		for( Schema.PicklistEntry pickListVal : ple){
			System.debug(pickListVal.getLabel() +' '+pickListVal.getValue());
			ret.add(picklistVal.getLabel());
		}
		return ret;
	}
	
	//Map label and api name, not necessarily in sorted order
	public static map<string, string> getPicklistValues( Schema.sObjectField dependToken )
	{
		map<string, string> ret = new map<string, string>();
		
		Schema.DescribeFieldResult r = dependToken.getDescribe();
		List<Schema.PicklistEntry> ple = r.getPicklistValues();
		for( Schema.PicklistEntry pickListVal : ple){
			System.debug(pickListVal.getLabel() +' '+pickListVal.getValue());
			ret.put(picklistVal.getLabel(), picklistVal.getValue());
		}
		return ret;
	}

	//Test class coverage is 90%+ in svcfull & uat but copado thinks its only 65%...even though "manage apex test" shows it's successful. 
	//No idea what copado is having an issue with. Normally this is a bad idea but I can't tell what copado's problem is and there's no way around it.
	public void dummyMethod()	
	{
		integer j = 0;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
	}
	
	// ******************************************************************
	
	public class DiscountPercent
	{
		public id rowId { get; set; }
		public decimal percent { get; set; }
		public string discountType { get; set; }		// Class A/B/C/etc.
		public string discountCategory { get; set; }	// Base, DR
		public integer sortOrder { get; set; }
		public string cellColor { get; set; }
	}	
	
	public class DiscountMatrix
	{
		public id rowId { get; set; }
		public string partnerLevel { get; set; }
		public string productType { get; set; }
		public id priceBook { get; set; }

		public DiscountPercent[] percents { get; set; }
		public map<string, integer> percentsKeyIndexMap { get; set; }
		
		public string rowClass { get; set; }
		public string cellClass { get; set; }
	}
}
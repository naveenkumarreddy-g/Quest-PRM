//Test class = DiscountMatrixController_Test

global with sharing class DiscountMatrix_Batch implements Database.Batchable<sObject>, Database.Stateful
{
    public class MatrixException extends Exception {}
    
    ///////////////////////////////////////////////////
    //  Constants
    ///////////////////////////////////////////////////

    public static final Integer RU_DEFAULT_BATCHSIZE = 1;
    
    public static string LEVEL_NOACCRED = 'All Partners No Accreditation';
    public static string LEVEL_WITHACCRED = 'Silver';	//ldw erwin don't want to change the output, keep these consolidated but silver is the winner: 'Silver, Gold, Platinum w/ Accreditation';
    public static string LEVEL_PSO_SELECT = 'PSO Select';
    public static string LEVEL_PSO_SELECT_PLUS = 'PSO Select Plus';

    public static string OPT_NOACCRED = 'WO/ACCRED';
    public static string OPT_WITHACCRED = 'W/ACCRED';
    public static string OPT_DISTI_YES = 'W/DISTI';
    public static string OPT_DISTI_NO = 'WO/DISTI';	//per Brian he doesn't use the "w/o distributor" prices so we can ignore, however this constant still used for the method cory calls to get the right percent
    public static string OPT_DR_YES = 'W/DR';
    public static string OPT_DR_NO = 'WO/DR';
    
    public static string TYPE_A = 'A';
    public static string TYPE_B = 'B';
    public static string TYPE_ALLCLASSES = 'A/B Only';	//erwin disti discount only applies to A/B:  'All Classes';
    public static string PROD_LICENSE = 'License';
    
    public static final string EXCEPTION_BASE = 'BASE_RATE';
    public static final string EXCEPTION_FLAT = 'FLAT_RATE';
    public static final string EXCEPTION_NONE = 'NO_DISCOUNT';
    public static final string EXCEPTION_PSO = 'PSO SELECT';
    public static final string EXCEPTION_PSO_PLUS = 'PSO SELECT PLUS';
    
    public static final String RUNTYPE_DELETE = 'Deleting existing Channel Pricelist records.';
    public static final String RUNTYPE_GROUP1 = 'Processing products by BU - Group 1 = DP';
    public static final String RUNTYPE_GROUP2 = 'Processing products by BU - Group 2 = OI';
    public static final String RUNTYPE_GROUP3 = 'Processing products by BU - Group 3 = IM';
    public static final String RUNTYPE_GROUP4 = 'Processing products by BU - Group 4 = PM';
    public static final String RUNTYPE_GROUP5 = 'Processing products by BU - Group 5 = UEM';
    public static final String RUNTYPE_GROUP6 = 'Processing products by BU - Group 6 = any other BU';
    
    ///////////////////////////////////////////////////
    //  Member variables
    ///////////////////////////////////////////////////
   
    global String m_strType = null;    // deleting, group 1, group 2
    global integer m_iBatchSize = 0;    // Number of records to process per batch. If null, then use default values from NumberSetting (Custom Setting)
    global Id m_idPricelist = null;
    global Date m_dStartdate = null;
    global Date m_dEndDate = null;

    //global DiscountMatrixController.DiscountMatrix noAccredLicense = null;
    //global DiscountMatrixController.DiscountMatrix accredLicense = null;
    //global DiscountMatrixController.DiscountMatrix psoSelect = null;
    //global DiscountMatrixController.DiscountMatrix psoSelectPlus = null;
    global map<string, DiscountMatrixController.DiscountMatrix> levelToRowMap = new map<string, DiscountMatrixController.DiscountMatrix>();
    
    global set<string> errorMsg = new set<string>();
    
    // Constructor
    global DiscountMatrix_Batch()
    {
        
    }
    global DiscountMatrix_Batch(Id pricelistId, date startdate, date enddate, string strType, integer iBatchSize)
    {
        m_idPricelist = pricelistId;
        m_dStartDate = startdate;
        m_dEndDate = enddate;
        m_iBatchSize = 1;	// force batch size 1 for 1 pricelist at a time. iBatchSize;  
        m_strType = strType;
    }
    
    //----------------------------------------------------------------------- 
    //  runDiscountMatrixBatch
    //
    //  This method is provided in order to initiate the batch job from any Apex code.
    //  Standard default parameters used. All processes are run in succession.
    //----------------------------------------------------------------------- 
    global static ID runDiscountMatrixBatch_PandP(Id pricelistId, date startdate, date enddate)
    {
        Id idJob = null;
        
        system.debug(Logginglevel.WARN, 'runDiscountMatrixBatch_PandP pricelistId = ' + pricelistId + ', startDate = ' + startDate + ', endDate = ' + endDate);

        //For the first time through, do the delete
        idJob = runDiscountMatrixBatch_RunStep(pricelistId, startDate, endDate, 2000, RUNTYPE_DELETE, null);
        
        system.debug(Logginglevel.WARN, 'runDiscountMatrixBatch_PandP returning ID = ' + idJob);
        
        return idJob;
    }

    global static ID runDiscountMatrixBatch_RunStep(Id pricelistId, date startdate, date enddate, integer iBatchSize, string strType, string parentJobId)
    {
        Id idJob = null;
        
        system.debug(Logginglevel.WARN, 'runDiscountMatrixBatch_RunStep pricelistId = ' + pricelistId + ', startDate = ' + startDate + ', endDate = ' + endDate + ', iBatchSize = ' + iBatchSize);

        // The calculation is going to be done in batch. Create an instance of the Apex Batch class and initiate the batch processing.
        DiscountMatrix_Batch batchDM = new DiscountMatrix_Batch(pricelistId, startdate, enddate, strType, iBatchsize);
        
        // The calculation is going to be done in batch. Create an instance of the Apex Batch class and
        // initiate the batch processing.
        idJob = database.executeBatch(batchDM, iBatchSize);
        system.debug(Logginglevel.WARN, 'runDiscountMatrixBatch_RunStep: Batch job successfully queued. ID = ' + idJob);
        
        string pbName = ' (All pricebooks)';
        if (pricelistId != null)
        {
            pricebook2 pb = [select name from pricebook2 where id = :pricelistId];
            pbName = ' (' + pb.name + ')';
        }
        
        //Save the batch job id
        if (parentJobId == null || parentJobId == '')
        {
            Apex_Chained_Batch_Job__c j = new Apex_Chained_Batch_Job__c(batch_job__c = 'Discount Matrix Publishing', 
                                                                        Master_Job_Id__c = idJob, 
                                                                        job_id__c = idJob, 
                                                                        parent_job_id__c = null,
                                                                        Description__c = strType + pbName);
            insert j;
        }
        else
        {
            //Get the parent job, need the master ID to link the jobs together from the UI side
            Apex_Chained_Batch_Job__c p = [select id, job_id__c, master_job_id__c from apex_chained_batch_job__c where job_id__c = :parentJobId];
            Apex_Chained_Batch_Job__c j = new Apex_Chained_Batch_Job__c(batch_job__c = 'Discount Matrix Publishing', 
                                                                        Master_Job_Id__c = p.master_job_id__c, 
                                                                        job_id__c = idJob, 
                                                                        parent_job_id__c = parentJobId,
                                                                        Description__c = strType);
            insert j;
        }
        
        return idJob;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        system.debug('*** ldw in start, run type ' + m_strType);

        string sSQL = '';
        
        if (m_strType == RUNTYPE_DELETE)
        {
            sSQL = 'select id from channel_pricelist__c where effective_start_date__c = :m_dStartDate ';
            if (m_idPricelist != null)
				sSQL += 'and retail_price_list__c = :m_idPricelist';
        }
        else
        {
            //Query for the pricebooks not the discount matrix.  PublishAll needs to do all PBs with 1 batch job to report status to the user.
            sSQL = 'select id, name, currencyisocode from pricebook2 ';
            
            //Can either do a specific pricebook or all, depending on if ID is null or has a value
            if (m_idPricelist != null)
                sSQL = sSQL + 'where Id = \'' + m_idPricelist + '\'';
            else
                sSQL = sSQL + 'where isactive = true';
            
            if (Test.isRunningTest())
                sSQL += ' limit 1';
        }
        
        system.debug('*** ldw DiscountMatrix_Batch.start:  querying for ' + sSQL);
        
        return Database.getQueryLocator(sSQL);  
            
    }
    
    global void execute(Database.BatchableContext BC, sObject[] listObjects)
    {
        system.debug('*** ldw in execute, run type ' + m_strType);
        
		//Process based on input type        
        if (m_strType == RUNTYPE_DELETE)
        {
            delete listObjects;
        }
        else
        {
            createPricelists(listObjects);        
        }
    }
    
    global void finish(Database.BatchableContext BC)
    {
        system.debug('*** ldw in finish, run type ' + m_strType);
        
        // Get the ID of the AsyncApexJob representing this batch job from Database.BatchableContext.
        // Query the AsyncApexJob object to retrieve the current job's information.
        ID idJob = BC.getJobId();
        AsyncApexJob apexjobUP =  [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email, ExtendedStatus
                                    FROM AsyncApexJob WHERE Id = :idJob];

        string sMsg = 'Your Disount Matrix Batch Job (' + m_strType + ') completed with ' + apexjobUP.NumberOfErrors + ' error(s).\n\n';
        system.debug(sMsg);
        
        boolean stop = false;
        if (apexjobUP.NumberOfErrors > 0)
        {	
            stop = true;
            sMsg +=  'If your Account job requests continue to fail, contact your system administrator. \n\n' + apexjobUP.ExtendedStatus + '\n\n';
            system.debug('stop:  ' + sMsg);
        }
        
		//Message
        sMsg += 'Product related errors:\n\n';
        for (string e : errorMsg)
        {
            system.debug('*** error ' + e);
            smsg += e + '\n\n';

            system.debug(e);
        }
        
        sendFinalEmail(sMsg, apexjobUP.CreatedBy.Email);
        
        system.debug('after email');
        
        if (!stop)
        {
            if (m_strType == RUNTYPE_DELETE)
            {
                system.debug('just finished delete, launching group 1');
                id batchIdPandP = runDiscountMatrixBatch_RunStep(m_idPricelist, m_dStartDate, m_dEndDate, 1, RUNTYPE_GROUP1, idJob);
            }
            else if (m_strType == RUNTYPE_GROUP1)
            {
                system.debug('just finished group 1, launching group 2');
                id batchIdPandP = runDiscountMatrixBatch_RunStep(m_idPricelist, m_dStartDate, m_dEndDate, 1, RUNTYPE_GROUP2, idJob);
            }
            else if (m_strType == RUNTYPE_GROUP2)
            {
                system.debug('just finished group 2, launching group 3');
                id batchIdPandP = runDiscountMatrixBatch_RunStep(m_idPricelist, m_dStartDate, m_dEndDate, 1, RUNTYPE_GROUP3, idJob);
            }
            else if (m_strType == RUNTYPE_GROUP3)
            {
                system.debug('just finished group 3, launching group 4');
                id batchIdPandP = runDiscountMatrixBatch_RunStep(m_idPricelist, m_dStartDate, m_dEndDate, 1, RUNTYPE_GROUP4, idJob);
            }
            else if (m_strType == RUNTYPE_GROUP4)
            {
                system.debug('just finished group 4, launching group 5');
                id batchIdPandP = runDiscountMatrixBatch_RunStep(m_idPricelist, m_dStartDate, m_dEndDate, 1, RUNTYPE_GROUP5, idJob);
            }
            else if (m_strType == RUNTYPE_GROUP5)
            {
                system.debug('just finished group 5, launching group 6');
                id batchIdPandP = runDiscountMatrixBatch_RunStep(m_idPricelist, m_dStartDate, m_dEndDate, 1, RUNTYPE_GROUP6, idJob);
            }
            else if (m_strType == RUNTYPE_GROUP6)
            {
                system.debug('just finished group 6, done');
            }
            else
            {
                system.debug('invalid type : ' + m_strType);
            }
            
        }
    }
    
    public void sendFinalEmail(string sMsg, string sendTo)
    {
        // Send the message
        Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {sendTo};
        emailNotify.setToAddresses(toAddresses);
        emailNotify.setSubject('Discount Matrix Batch Job - ' + m_strType + ' - Completed');
        emailNotify.PlainTextBody = sMsg;
            
        // if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
        if (!Test.isRunningTest())
        {
            try {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
            } catch (Exception ex)
            {
                
            }
        }
    }
    
    public void createPricelists(sObject[] listObjects)
    {
        //Objects is pricebook & pricebook items, not discount matrix
        List<Pricebook2> thePBList = (List<Pricebook2>)listObjects;
        if (thePBList == null || thePBList.size() == 0) return;

        system.debug('*** ldw DiscountMatrix_Batch.createPricelists: pricebook size ' + thePBList.size() + ', run type ' + m_strType + ', pb ' + thepblist);    

        //Get the discount matrices for this pricebook.  Batch size is 1 so we should only be getting one pricebook at a time
        List<Discount_Matrix__c> listDM = getMatrix(thePBList[0].id);
        
        //system.debug(logginglevel.info, '*** ldw heap size 1 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
            
        if (listDM == null || listDM.size() == 0)
        {
            string msg = 'getMatrix returned null for pricelist ' + thePBList[0].name + ' (' + thePBList[0].id + ')';
            system.debug('*** ldw DiscountMatrix_Batch.createPricelists:  ' + msg);
            errormsg.add(msg);
            return;
        }
        
		//Convert the matrix to the easier format    
		splitTheMatrix(listDM);    

        //system.debug(logginglevel.info, '*** ldw heap size 2 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());

        //Get pack headers & components.  Cannot create rollup fields on product to identify pack headers and there's no relationship to pricebook entries
        // LDW 4/6/21 BKFX-755 - only want product options of type component
        // LDW 9/16/21 #3415 - removing:	 'and sbqq__required__c = true ' +
        // 		KS packs end up on the price list for partners to order renewals however their components are only marked 
        // 		as selected, not required.  As a result they end up with price $0.
        // 	** also adding "or is on pricebook"
        set<id> componentProducts = new set<id>();
		map<id, map<id, SBQQ__ProductOption__c>> packProducts = new map<id, map<id, SBQQ__ProductOption__c>>();

        string sSQL = 'select SBQQ__ConfiguredSKU__c, SBQQ__OptionalSKU__c, sbqq__OptionalSKU__r.productcode, SBQQ__Quantity__c ' +
                                          'from SBQQ__ProductOption__c  ' +
                                          'where sbqq__selected__c = true ' +
                                          'and sbqq__type__c = \'Component\' ' + 
                                          'and SBQQ__ConfiguredSKU__r.isactive = true ' +
                                          'and (SBQQ__ConfiguredSKU__r.include_on_price_list__c = true or SBQQ__ConfiguredSKU__r.Include_on_Price_Book__c = true) ';
        
        set<string> group1 = new set<string>{ 'Data Protection', 'DP' };
        set<string> group2 = new set<string>{ 'Identity and Security Management', 'OI' };
        set<string> group3 = new set<string>{ 'Platform Management', 'PM' };
        set<string> group4 = new set<string>{ 'Information Management', 'IM' };
        set<string> group5 = new set<string>{ 'Unified Endpoint Management', 'UEM' };
        set<string> group6 = new set<string>();
        group6.addall(group1);
        group6.addall(group2);
        group6.addall(group3);
        group6.addall(group4);
        group6.addall(group5);
        
        if (m_strType == RUNTYPE_GROUP1)
            sSQL += 'and SBQQ__ConfiguredSKU__r.Business_Unit__c in :group1 ';
        else if (m_strType == RUNTYPE_GROUP2)
            sSQL += 'and SBQQ__ConfiguredSKU__r.Business_Unit__c in :group2 ';
        else if (m_strType == RUNTYPE_GROUP3)
        	sSQL += 'and SBQQ__ConfiguredSKU__r.Business_Unit__c in :group3 ';
        else if (m_strType == RUNTYPE_GROUP4)
        	sSQL += 'and SBQQ__ConfiguredSKU__r.Business_Unit__c in :group4 ';
        else if (m_strType == RUNTYPE_GROUP5)
        	sSQL += 'and SBQQ__ConfiguredSKU__r.Business_Unit__c in :group5 ';
        else if (m_strType == RUNTYPE_GROUP6)
        	sSQL += 'and SBQQ__ConfiguredSKU__r.Business_Unit__c not in :group6 ';
        
        
        sSQL += 'order by SBQQ__ConfiguredSKU__r.productcode, SBQQ__OptionalSKU__r.productcode';
        
        system.debug(logginglevel.info, '*** ldw product option query ' + sSQL);
        
        for (SBQQ__ProductOption__c po : database.query(sSQL))
        {
            //Need to add component prouducts to pricebookentry query below since they would likely be set to not "show in price list"
            componentProducts.add(po.SBQQ__OptionalSKU__c);

            //system.debug('*** ldw header ' + po.SBQQ__ConfiguredSKU__c + ', component ' + po.SBQQ__OptionalSKU__c);
            
            //Map for pricing
            if (packProducts.containskey(po.sbqq__configuredsku__c))
            {
                packProducts.get(po.sbqq__configuredsku__c).put(po.SBQQ__OptionalSKU__c, po);
            }
            else
            {
                packProducts.put(po.SBQQ__ConfiguredSKU__c, new map<id, SBQQ__ProductOption__c> { po.SBQQ__OptionalSKU__c => po } );
            }
            //system.debug('*** ldw pack product ' + po.SBQQ__ConfiguredSKU__c + ' has ' + packproducts.get(po.SBQQ__ConfiguredSKU__c).size() + ' components');
        }
        
        //system.debug(logginglevel.info, '*** ldw heap size 3 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
        
        system.debug(logginglevel.info, '*** ldw pack products count ' + packProducts.size());
        system.debug(logginglevel.info, '*** ldw component products count ' + componentProducts.size());
        
        //Start
        Pricebook2 thePB = thePBList[0];
        id thePbId = thePb.id;
        List<pricebookentry> pbEntries = new List<pricebookentry>();

        /* NAM USD RETAIL PRICING - counts by BU
         * DP	1947	group 1
         * IM	1708	group 2
         * OI	621		group 1
         * PM	1408	group 2
		Grand Total 5684
		*/
        
        //erwin - need translated family since we only have "License" as a row in the matrix
        //LDW 9/1/21 need to make sure to only take active pricebook entries, some with invalid currencies have been inactivated
        //LDW 9/16/21 want to include those on pricebook too.  Brian will filter but then use the output for dual purpose
        sSQL = 'select name, unitprice, product2.id, product2.product_class_formula__c, product2.Product_Family_Translated__c, ' +
                             'product2.special_discount_exception_translated__c, product2.productcode, ' +
                             'product2.isActive, product2.Include_On_Price_list__c, product2.Include_On_PRice_Book__c, ' +
                             'product2.Description, product2.product_Group__c,  ' +
                         	 'product2.Minimum_Purchase_Requirement__c, product2.Minimum_Purchase_Quantity__c, product2.Minimum_Purchase_Amount__c, ' +
                             'product2.pso_required__c, product2.deal_reg_eligible__c, product2.special_discount_exception__c, ' +
                             'product2.notes_conditions_and_exceptions__c, product2.special_terms__c, product2.Product_Hierarchy__r.Business_Unit_Code__c, ' +
                         	'product2.accreditation__c, createddate, lastmodifieddate, pricebook2.CurrencyIsoCode ' +
                         'from pricebookentry  ' +
                         'where pricebook2id = :thePBid and isactive = true ' +
            			 'and ( product2id in :componentProducts or ' +
            			 ' ( (product2.include_on_price_list__c = true or product2.Include_on_Price_Book__c = true) and ';
                        
        //LDW 6/11/2021 packs apparently cross BUs, header can be in one BU and components in another.  So get the headers by 
        //  BU but all components regardless of BU
        if (m_strType == RUNTYPE_GROUP1)
            sSQL += ' product2.Product_Hierarchy__r.Business_Unit_Code__c in :group1 ) ) ';
        else if (m_strType == RUNTYPE_GROUP2)
            sSQL += ' product2.Product_Hierarchy__r.Business_Unit_Code__c in :group2 ) ) ';
        else if (m_strType == RUNTYPE_GROUP3)
            sSQL += ' product2.Product_Hierarchy__r.Business_Unit_Code__c in :group3 ) ) ';
        else if (m_strType == RUNTYPE_GROUP4)
            sSQL += ' product2.Product_Hierarchy__r.Business_Unit_Code__c in :group4 ) ) ';
        else if (m_strType == RUNTYPE_GROUP5)
            sSQL += ' product2.Product_Hierarchy__r.Business_Unit_Code__c in :group5 ) ) ';
        else if (m_strType == RUNTYPE_GROUP6)
            sSQL += ' product2.Product_Hierarchy__r.Business_Unit_Code__c not in :group6 ) ) ';
        
        system.debug(logginglevel.info, '*** ldw product query ' + sSQL);
        
        pbEntries = database.query(sSQL); 	// erwin fix this
                  
        system.debug(logginglevel.info, 'pbEntries size ' + pbEntries.size());
        //system.debug(logginglevel.info, '*** ldw heap size 4 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
        
        //Build the map of products.  Will have to store prices here rather than output directly since I need
        //to account for pack headers where total price is sum of components.
        map<id, Product> pricelistProducts = new map<id, Product>();
        for (PriceBookEntry pbe : pbEntries)
        {
			//If this is a pack header
			if (packProducts.containskey(pbe.product2.id))
            {
                system.debug('*** ldw adding pack product ' + pbe.product2.id);
                pricelistProducts.put(pbe.product2.id, new Product(pbe, 0));
            }
            
			//If this is a pack component
			else if (componentProducts.contains(pbe.product2.id))
            {
                system.debug('*** ldw adding component product ' + pbe.product2.id);
				pricelistProducts.put(pbe.product2.id, new Product(pbe, 1));                
            }
            
			//Stand-alone product
			else
            {
                system.debug('*** ldw adding standalone product ' + pbe.product2.id);
                pricelistProducts.put(pbe.product2.id, new Product(pbe, 2));
            }
        }
        
        system.debug(logginglevel.info, 'pricelistProducts size ' + pricelistProducts.size());
        //system.debug(logginglevel.info, '*** ldw heap size 5 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
        
        //Store components under packs
        for (id theId : pricelistProducts.keyset())
        {
            Product p = pricelistProducts.get(theId);

            system.debug(logginglevel.info, 'working on pack ' + p.productid + ': ' + p);
            
            if (p.isPackHeader)
            {
                system.debug(LoggingLevel.debug, '*** ldw getting components for pack product ' + p.productid);

				p.retailPrice = 0.0;
                
                //Get the pack from the pack map
                if (packProducts.containskey(p.productId))
                {
                    map<id, SBQQ__ProductOption__c> compMap = packProducts.get(p.productId);
                    
                    //For each component in the pack store it in 
                    for (Id c : compMap.keyset())
                    {
                        //Components can have required minimum quantity which impacts the retail price of the header
                        SBQQ__ProductOption__c prodOpt = compMap.get(c);
						decimal qty = 1;
                        if (prodOpt.sbqq__quantity__c != null) qty = prodOpt.sbqq__quantity__c;
						                        
                        if (pricelistProducts.containskey(c))
                        {
                            system.debug(LoggingLevel.FINE, '*** ldw found component ' + c);
                            
                            Product comp = pricelistProducts.get(c);
                            p.components.put(c, new Component(comp.pbe));     
                            p.retailPrice += (comp.retailPrice * qty);

                            system.debug(LoggingLevel.FINE, '*** ldw found component ' + c + ', pack price is now ' + p.retailPrice);
                        }
                        else
                        {
                            string msg = 'Cannot find component ' + c + ' (' + prodOpt.sbqq__OptionalSKU__r.productcode + ') in the pricelistProducts map for pricebook ' + thePB.name + '; ';
                            p.errorMsg += msg;
                            errorMsg.add(msg);
                            system.debug(LoggingLevel.FINE, '*** ldw error: ' + msg);
                        }
                    }
                }
                else
                {
                    string msg = 'Cannot find product ' + theId + ' in the packProducts map';
                    p.errorMsg = msg;
                    errorMsg.add(msg);
                    system.debug(LoggingLevel.FINE, '*** ldw error: ' + msg);
                }
            }
        }

        system.debug(logginglevel.info, 'pricelistProducts size ' + pricelistProducts.size());
        //system.debug(logginglevel.info, '*** ldw heap size 6 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());

        //Done with this
        pbentries.clear();
        componentProducts.clear();
        packProducts.clear();

        //system.debug(logginglevel.info, '*** ldw heap size 7 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
        
        system.debug('*** ldw DiscountMatrix_Batch.createPricelists: working on ' + thePB.name);
        system.debug('*** ldw DiscountMatrix_Batch.createPricelists: checking pricebook is null ' + string.valueOf(thePB == null));
        system.debug('*** ldw DiscountMatrix_Batch.createPricelists: checking pricebookentries is null ' + string.valueOf(pricelistProducts == null));
        system.debug('*** ldw DiscountMatrix_Batch.createPricelists: checking pricebookentries size ' + pricelistProducts.size());
        
        //Was going to exit if no price book entries but then we don't even get the shell of the file to see there's an issue.
        //if (thePB == null || pbEntries == null || pbEntries.size() == 0)
        //{
        //    system.debug('*** ldw DiscountMatrix_Batch.createPricelists: no pricebook entries, exiting');
        //    return;
        //}

		system.debug('*** ldw DiscountMatrix_Batch:createPricelists: type is ' + m_strType);
        createChannelPricelists(thePB, pricelistProducts, 
                                getOptions(getLevelOptions()), 
                                getOptions(getDROptions()), 
                                getOptions(getDistiOptions()));
        
        //system.debug(logginglevel.info, '*** ldw heap size 8 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
        
    }
    
    private void createChannelPricelists(Pricebook2 thePB, map<id, Product> pbEntries, List<String> levels, List<string> dealregs, List<string> distis)
    {
        List<String> content = new List<String>();

        system.debug('*** ldw DiscountMatrix_Batch: in createChannelPricelists');
        
        /*
        //Need folder ID	<-- Q2C2 using custom object not CSV files, so we can import into the DWH and build formatted report
        Folder f = [select id, developername from folder where developername = :DiscountMatrixController.FOLDER_CHANNEL limit 1];
        if (f == null) 
            throw new MatrixException('Document folder "' + DiscountMatrixController.FOLDER_CHANNEL + '" is missing, cannot continue');
        
        system.debug('*** ldw DiscountMatrix_Batch.createChannelPricelists: found folder ' + f.DeveloperName);
        
        
        //Get existing documents, map by name so I know if it's a new one or I'm updating file
        string sSQL = String.format('select id, name from Document where folder.developername = \'\'{0}\'\' and name like \'\'%{1}%\'\' and name like \'\'%{2}%\'\' ',
                                    new string[] {DiscountMatrixController.FOLDER_CHANNEL, m_dStartDate.format(), m_dEndDate.format()});
        Map<string, id> docMap = new Map<String, Id>();
        for (Document d : Database.query(sSQL))
        {
            docMap.put(d.name, d.id);
        }
        
        system.debug('*** ldw DiscountMatrix_Batch.createChannelPricelists: found ' + docMap.size() + ' existing documents');
        
        
        //Generate channel pricelists for each pricelist in this date range.  Name will just be retail pricebook
        //  and products will contain retail price + the 16 price variations
        string channelPricelistName = thePB.name + ' - CHANNEL PRICING';
        
        system.debug('*** ldw DiscountMatrix_Batch.createChannelPricelists: working on ' + channelpricelistName);
        
        //start building the header row
        string header = '"CURRENCY_CODE","EFFECTIVE_START","EFFECTIVE_END","PRODUCT_ID","STATUS","PL","PB","PRODUCT_CODE","PRODUCT_DESCRIPTION",' +
            			'"LICENSE_MODEL","PRODUCT_GROUP","PRODUTC_CLASS","MIN_PUR","MIN_PUR_AMT","MIN_PUR_QTY","PSO","DEAL_REG","DOMAIN","ACCREDITATION","RETAIL_PRICE","SPECIAL_DISCOUNTS"';
		boolean firstRow = true;
        */
        
        //system.debug(logginglevel.info, '*** ldw heap size 9 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
        
        
        //Delete the existing channel prices for this PB & quarter
        if (m_strType == RUNTYPE_GROUP1)
        {
            delete ([select id from channel_pricelist__c 
                                            where retail_price_list__c = :thePB.id 
                                            and effective_start_date__c = :m_dStartDate
                                           and effective_end_date__c = :m_dEndDate]);
        }
        
        //system.debug(logginglevel.info, '*** ldw heap size 10 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());

        List<Channel_Pricelist__c> priceList = new list<channel_pricelist__c>();
        
        //For each product...        
        for (product prod : pbEntries.values())
        {
            //system.debug(logginglevel.debug, '*** ldw heap size 12 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
            
            pricebookEntry pbe = prod.pbe;
            
            //List contains extras so only do pack headers & stand-alone products.  Components are already figured into pack retail price.
            //LDW 10/16/19 ITSM626123 Component products can be saleable on their own too, QST-OCA-PB-247-5YR is a required comonent for AAA-BAK-PK-247-5YR but it can
            //also be sold on its own.
            //LDW 10/28/21 also includeing pricebook ones, so either/or
            if (!pbe.Product2.Include_On_Price_List__c && !pbe.product2.Include_on_Price_Book__c)
                continue;
                        
            //Start with the base product line
	        //ITQTC-3569 need product code for channel pricelists not 
	        /*
            String txt = '"' + thePB.name + '","' + m_dStartDate.format() + '","' + m_dEndDate.format() + '","' + pbe.name  + 
                		'","' + (pbe.Product2.isActive ? 'Active' : 'Inactive') + '","' + pbe.Product2.Include_On_Price_List__c + 
                		'","' + pbe.Product2.include_On_Price_Book__c + '","' + pbe.product2.productcode + '","' + pbe.Product2.Description + '","' + pbe.Product2.Special_Terms__c +
                		'","' + pbe.Product2.Product_Group__c + '","' + pbe.Product2.product_class_formula__c + 
                		'","' + (pbe.Product2.Minimum_Purchase_Requirement__c ? 'Y' : 'N') + '","' + pbe.Product2.Minimum_Purchase_Amount__c + '","' + pbe.Product2.Minimum_Purchase_Quantity__c +
                		'","' + pbe.Product2.PSO_Required__c + '","' + pbe.Product2.Deal_Reg_Eligible__c + '","' + pbe.product2.Product_Hierarchy__r.Business_Unit_Code__c + 
                		'","' + pbe.Product2.accreditation__c  + '","' +  (prod.isPackHeader ? prod.retailPrice : pbe.UnitPrice) + '","' + pbe.Product2.Special_Discount_Exception__c + '"';
			*/
            
            Channel_pricelist__c pl = new channel_pricelist__c();
            pl.effective_start_date__c = m_dStartDate;
            pl.Effective_End_Date__c = m_dEndDate;
            pl.Retail_Price_List__c = thePb.id;
            pl.Retail_Price__c = (prod.isPackHeader ? prod.retailPrice : pbe.UnitPrice);
            pl.Product__c = pbe.Product2Id;
            pl.CurrencyIsoCode = pbe.pricebook2.CurrencyIsoCode;

            //For each publish option - level + deal reg + disti, generate a column with appropriately calculated price
            for (string disti : distis)
            {
                for (string level : levels)
                {
                    system.debug('*** ldw createchannelpricelists ' + disti + ' ' + level + ' ' + pbe.product2.Product_Family_Translated__c + ' ' + pbe.product2.special_discount_exception_translated__c + ' ' + pbe.product2.productcode);
                                
                    //Get the right matrix row
                    DiscountMatrixController.DiscountMatrix useMe = getTheRightRow(level, pbe.product2.Product_Family_Translated__c, pbe.product2.special_discount_exception_translated__c);
                    
                    for (string dr : dealregs)
                    {
                        /*
                        if (firstRow)
                        {
                        	header += ',"' + level + '_' + dr + '_' + disti + '"';
                        }
                        */
                        
                        //Get the starting percentage (base or DR by class)
                        decimal thePercent = getTheRightPercent(useMe, pbe.product2.special_discount_exception_translated__c, pbe.product2.product_class_formula__c, dr, disti);
                        
                        //2/7/19 BUG - disti discount is added to the percent above not applied separately.  $100 * 15% * 3% = $82.45 is not the same as $100 * (15% + 3%) = $82.
                        //Find additional distributor discount only if we're not doing flat rate and only if it's not "no discount"
                        //LDW 7/12/19 ITQTC-4715 - additional disti discount also applies to PSO SELECT / + products.
                        //LDW 12/6/19 FY2021 Q1 rewrite - removing maintenance lines so it's possible UseMe is null
                        //LDW erwin - disti discount only applies to class A & B based on formula to split out erwin to C-F
                        
                        if (useMe != null && 
                            disti == OPT_DISTI_YES && 
                            (pbe.product2.special_discount_exception_translated__c == EXCEPTION_BASE || 
                             pbe.product2.special_discount_exception_translated__c == EXCEPTION_PSO ||
                             pbe.product2.special_discount_exception_translated__c == EXCEPTION_PSO_PLUS) 
                            &&
                            (pbe.product2.product_class_formula__c == TYPE_A || pbe.product2.product_class_formula__c == TYPE_B)
                            )
                        {
                            //system.debug('*** ldw disti discount applies, pct before ' + thePercent );

                            if (useMe.percentsKeyIndexMap != null)
                            {
                                //Get the index of the disti percent from the map
                                integer index = useMe.percentsKeyIndexMap.get(DiscountMatrixController.CATEGORY_DISTDISC + '-' + TYPE_ALLCLASSES);
                                
                                //thePercent = thePercent + useMe.distDiscount.percent;		
                                thePercent = thePercent + useMe.percents[index].percent;
                            }
                            
                            //system.debug('*** ldw disti discount applies, pct after ' + thePercent );
                        }

                        //Now calculate thep rice as List x (base % + disti % if applicable).
                        //LDW 7/16/19 apparently the default is round .05 down not up :-(
                        decimal thePrice = ((prod.isPackHeader ? prod.retailPrice : pbe.UnitPrice) * (1 - (thePercent / 100))).setScale(2, RoundingMode.HALF_UP);
                        
                        system.debug('*** ldw thePrice ' + thePrice);
                        
                        //Output the price
                        //txt += ',"' + thePrice + '"';
                        
                        //Set the price in the appropriate field
                        string fieldName = level + '_' + dr + '_' + disti + '__c';
                        pl.put(fieldName.replace('/',''), thePrice);
                    }
                }
            }
           
            //system.debug(logginglevel.info, '*** ldw heap size 13 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
            
            /*
            if (firstRow)
            {
                header += ',"MODIFIED","NEW","NOTES_CONDIT_EXCEPT","ERROR_MSG"';
            }     
                        
            txt += ',"' + pbe.LastModifiedDate + '","' + pbe.CreatedDate + '","' + (pbe.Product2.notes_Conditions_and_Exceptions__c == null ? '' : pbe.Product2.notes_Conditions_and_Exceptions__c) + '","' + prod.errormsg + '"';
            */
            
            //Add any error message like missing pack components
            pl.error_message__c = prod.errormsg;
            
            system.debug('*** ldw line ' + pl);
            
            //Store the row
            //content.add(txt);
			//firstRow = false;           
			priceList.add(pl);
            
            system.debug(logginglevel.info, 'priceList size ' + priceList.size());

        }
        
        //system.debug(logginglevel.info, '*** ldw heap size 14 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
        
        /*
        Blob txtBlob = Blob.valueOf(header.replace('/','') + '\n' + string.join(content, '\n'));
        content.clear();
        
        Document tDoc = new Document();
        tDoc.Name = channelPricelistName + '_' + m_dStartDate.format() + '_' + m_dEndDate.format() + '.csv';
        tDoc.Type = 'csv';
        tDoc.body = txtBlob;
        tDoc.FolderId = f.id; 
        tDoc.IsInternalUseOnly = FALSE;
        tDoc.keywords = 'Start:' + m_dStartDate.format();
        tDoc.Description = 'End:' + m_dEndDate.format();
        
        //Existing or new doc?
        if (docMap.containsKey(tDoc.name))
        {
            system.debug('*** ldw DiscountMatrix_Batch.createPricelists: doc name exists, updating');
            tDoc.id = docMap.get(tDoc.name);
        }
        else
        {
            system.debug('*** ldw DiscountMatrix_Batch.createPricelists: doc name does not exist, creating');
            
        }
        */

        //system.debug(logginglevel.info, '*** ldw heap size 15 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());
        
        //Insert / update documents
        //upsert tDoc;
        insert priceLIst;

        //system.debug(logginglevel.info, '*** ldw heap size 16 ' + limits.getHeapSize() + ' out of ' + limits.getLimitHeapSize());

        system.debug('*** ldw DiscountMatrix_Batch.createPricelists: done');
    }

    // Quote = SBQQ__PricbookId__c, Partner_Level__c, Is_Deal_Reg__c, SBQQ__Distributor__c 
    // Product = Id, Product_Family_Translated__c, Special_Discount_Exception_Translated__c, product_class_formula__c
    public map<Id, Decimal> getPartnerDiscount(SBQQ__Quote__c quote, List<Product2> productList)
    {
        //Validate
        if (quote == null)
            throw new MatrixException('Quote cannot be null');
        if (quote.SBQQ__PricebookId__c == null)
            throw new MatrixException('Quote does not have a SBQQ__PricebookId__c');
        //if (quote.Partner_Level__c == null || quote.Partner_Level__c == '')		<-- the formula field always has a default so this isn't necessary
        //    throw new MatrixException('Quote Partner does not have a Level');
        if (productList == null || productList.size() == 0)
            throw new MatrixException('Product List cannot be null/empty');
        
        string isDealReg = quote.Is_Deal_Reg__c ? OPT_DR_YES : OPT_DR_NO;
        string isDisti = Quote.SBQQ__Distributor__c == null ? OPT_DISTI_NO : OPT_DISTI_YES;

        Map<Id, Decimal> ret = new Map<Id, Decimal>();
        for (Product2 p : productList)
        {
            ret.put(p.id, 0.0);
        }
        
        //Translate partner level
        //LDW erwin project - make this dynamic
        string partnerLevel = '';
        /*
        switch on (quote.Partner_Level__c)
        {    
            when 'With Accreditation' { partnerLevel = OPT_WITHACCRED; } 
            when 'No Accreditation' { partnerLevel = OPT_NOACCRED; }
            when else { return ret; }
        }
*/
        Map<Object,List<String>> combos = utils.getDependentPicklistValues(Discount_Matrix__c.Publish_Level__c);
        if (combos != null && combos.containskey(quote.partner_level__c) && combos.get(quote.Partner_Level__c) != null && combos.get(quote.partner_level__c).size() > 0)
        {
            partnerLevel = combos.get(quote.Partner_Level__c)[0];
        }   
        else
        {
			return ret;
        }
        
        m_idPricelist = quote.SBQQ__PricebookId__c;
        
        Period p = [SELECT startdate, enddate, fullyqualifiedlabel FROM Period where type = 'Quarter' and startdate <= today and enddate >= today limit 1];
        m_dStartDate = p.startdate;
        m_dEndDate = p.enddate;
        
        //Get the records
		List<Discount_Matrix__c> listDM = getMatrix(quote.SBQQ__PricebookId__c);
        
        if (listDM == null || listDM.size() == 0)
            throw new MatrixException('Could not find Discount Matrix for price book ' + quote.SBQQ__PriceBookId__c);
        
		//Convert the matrix to the easier format    
		splitTheMatrix(listDM);  
        
        for (Product2 prd : productList)
        {
            system.debug('*** ldw looking for ' + partnerLevel + ', ' + prd.Product_Family_Translated__c + ', ' + prd.special_discount_exception_translated__c);
            
            DiscountMatrixController.DiscountMatrix useMe = getTheRightRow(partnerLevel, prd.Product_Family_Translated__c, prd.special_discount_exception_translated__c);
            
            decimal thePercent = 0.0;
            if (useMe != null)
            {
                thePercent = getTheRightPercent(useMe, prd.special_discount_exception_translated__c, prd.product_class_formula__c, isDealReg, isDisti);
                
                //Find additional distributor discount only if we're not doing flat rate and only if it's not "no discount"
                
                //LDW 7/12/19 ITQTC-4715 - additional disti discount also applies to PSO SELECT / + products.

                if (quote.sbqq__distributor__c != null && 
                    (prd.special_discount_exception_translated__c == EXCEPTION_BASE ||
                    prd.special_discount_exception_translated__c == EXCEPTION_PSO ||
                    prd.special_discount_exception_translated__c == EXCEPTION_PSO_PLUS)
                    )
                {
                    if (useMe.percentsKeyIndexMap != null)
                    {
                        //Get the index of the disti percent from the map
                        integer index = useMe.percentsKeyIndexMap.get(DiscountMatrixController.CATEGORY_DISTDISC + '-' + TYPE_ALLCLASSES);
                        
                        //thePercent = thePercent + useMe.distDiscount.percent;		
                        thePercent = thePercent + useMe.percents[index].percent;
                    }
                }
            }
            
            //Add
            ret.put(prd.id, thePercent);
        }
        
        return ret;
    }
    
    private List<Discount_Matrix__c> getMatrix(Id thePBId)
    {
       // Query String that drives the batch process - Find all Top Level accounts.
        string sSQL = 'select id, partner_level__c, product_Type__c, currencyisocode, key_field__c, retail_price_book__c, ' +
            				'publish_level__c, ' +
                    		'(select id, Discount_Matrix__c, discount_category__c, discount_type__c, value__c, key_field__c, Is_Deal_Reg__c from discount_matrix_percents__r) ' +
                    'from Discount_Matrix__c ' +
                    'where Effective_Start_Date__c = :m_dStartDate  ' +
                    'and Effective_End_Date__c = :m_dEndDate ';
        
        //Can either do a specific pricebook or all, depending on if ID is null or has a value
        if (thePBId != null)
            sSQL = sSQL + 'and Retail_Price_Book__c = \'' + thePBId + '\'';
        
        system.debug('*** ldw getMatrix: querying for ' + sSQL);
            
        return Database.query(sSQL);
    }
    
    public void splitTheMatrix(List<Discount_Matrix__c> listDM)
    {
        //Level is the 'WOACCRED' value, need to map to the row in the matrix (word form)

        //getLevelOptions - combos {All Partners No Accreditation=(WO/ACCRED), Silver=(W/ACCRED)}
        list<selectOption> combos = getLevelOptions();
        
        map<string, string> combosTextToCodeMap = new map<string, string>();
        for (selectOption s : combos)
        {
            system.debug('*** ldw splitTheMatrix combo ' + s.getLabel() + ' ' + s.getvalue());  // *** ldw splitTheMatrix combo erwin Diamond ERWINDIAMOND
            combosTextToCodeMap.put(s.getLabel(), s.getValue());
        }
        
        for (DiscountMatrixController.DiscountMatrix dm : DiscountMatrixController.convertMatrix(ListDM, true))
        {
            system.debug('*** ldw splitTheMatrix partnerLevel ' + dm.PartnerLevel + ', partner level code ' + combosTextToCodeMap.get(dm.partnerlevel) + ', product type ' + dm.productType);	// text version (the label in combos)
			if (combosTextToCodeMap.containskey(dm.partnerLevel))   
            	levelToRowMap.put(combosTextToCodeMap.get(dm.partnerLevel), dm);	//store as code to dm row
            else if (dm.partnerLevel.equalsignorecase(EXCEPTION_PSO))
                levelToRowMap.put(EXCEPTION_PSO, dm);
            else if (dm.partnerLevel.equalsignorecase(EXCEPTION_PSO_PLUS))
                levelToRowMap.put(EXCEPTION_PSO_PLUS, dm);

			/*            
            if (dm.partnerLevel == LEVEL_NOACCRED)
            {
                if (dm.productType == PROD_LICENSE)
                    noAccredLicense = dm;
            }
            else if (dm.partnerLevel == LEVEL_WITHACCRED)
            {
                if (dm.productType == PROD_LICENSE)
                    accredLicense = dm;
            }
            else if (dm.partnerLevel == LEVEL_PSO_SELECT)
                psoSelect = dm;
            else if (dm.partnerLevel == LEVEL_PSO_SELECT_PLUS) 
                psoSelectPlus = dm;
            else
                system.debug('*** ldw splitTheMatrix partnerLevel no match!');
			*/
        }
        
        //for (string s : levelToRowMap.keyset())
        //    system.debug('*** ldw splitTheMatrix levelToRowMap : ' + s + ', ' + levelToRowMap.get(s));
    }
    
    private DiscountMatrixController.DiscountMatrix getTheRightRow(string level, string family, string specialException)
    {
        //Level is the 'WOACCRED' value, need to map to the row in the matrix (word form)
        
        system.debug('*** ldw GetTheRightRow - ' + level + ' ' + family + ' ' + specialException + ' (' + EXCEPTION_PSO + ' ' + EXCEPTION_PSO_PLUS + ')');
        
        DiscountMatrixController.DiscountMatrix ret = null;
        
        if (!string.isblank(specialException) && (specialException == EXCEPTION_PSO || specialException == EXCEPTION_PSO_PLUS))
        {
            ret = levelTorowMap.get(specialException);
	        system.debug('*** ldw getTheRightRow returning for specialException ' + specialException + ': ' + ret);
        }
        else if (levelToRowMap.containskey(level))
        {
            ret = levelToRowMap.get(level);
            system.debug('*** ldw getTheRightRow returning for level ' + level + ': ' + ret);
		}
        
        if (ret != null)
            return ret;
        
        system.debug('*** ldw getTheRightRow returning null for level ' + level);
        return null;
        
        /*
        if (specialException == EXCEPTION_PSO)
            return psoSelect;
        
        if (specialException == EXCEPTION_PSO_PLUS) 
            return psoSelectPlus;
        
        if (level == OPT_NOACCRED)
        {
            if (family == PROD_LICENSE)
                return noAccredLicense;
        }
        
        if (level == OPT_WITHACCRED)
        {
            if (family == PROD_LICENSE)
                return accredLicense;
        }
        */
    }

    private decimal getTheRightPercent(DiscountMatrixController.DiscountMatrix useMe, string specialException, string productClass, string dr, string distis)
    {
        system.debug('*** ldw getTheRightPercent - ' + specialException + ' ' + productClass + ' ' + dr + ' ' + distis);
        
        //Some products get no discount at all
        if (specialException == EXCEPTION_NONE)
            return 0.0;
        
        //LDW 12/6/19 FY21 Q1 rewrite - removing maintenance line, just license discounts
        if (useMe == null)
            return 0.0;
        
        //The majority get base or deal reg discount
        //ITQTC-3742 it's not the right ticket but I'm modifying this code anyway, the calculation is wrong.  Base & Deal Reg is not an either-or it's a combination.
        //  First start with base %, if deal reg then add that on top, if disti then add that on top as well.
        if (specialException == EXCEPTION_BASE || specialException == EXCEPTION_PSO || specialException == EXCEPTION_PSO_PLUS)
        {
            decimal pct = 0.0;
            
            /* erwin make this dynamic
            if (productClass == TYPE_A) 
                pct = useMe.basePlusA.percent;
            if (productClass == TYPE_B)
                pct = useMe.basePlusB.percent;
			*/
            if (useMe.percentsKeyIndexMap != null)
            {
                //Get the index of the disti percent from the map
                integer index = useMe.percentsKeyIndexMap.get(DiscountMatrixController.CATEGORY_BASEPLUS + '-' + productClass);
                
                system.debug('*** ldw getTheRightPercent index ' + index + ' ' + discountmatrixcontroller.Category_Baseplus + ' ' + productClass);
                
                //erwin - not all produts translate to 
                if (index == null) 
                    return 0.0;
                
                pct = useMe.percents[index].percent;
            }
            
            system.debug('*** ldw getTheRightPercent base = ' + pct);
            
            //LDW 7/12/19 ITQTC-4715 - deal reg discount does not apply to PSO SELECT / +

            if (dr == OPT_DR_YES && specialException == EXCEPTION_BASE)
            {
                /* erwin make this dynamic
                if (productClass == DiscountMatrixController.TYPE_A) 
                    pct = pct + useMe.dealRegA.percent;
                if (productClass == DiscountMatrixController.TYPE_B)
                    pct = pct + useMe.dealRegB.percent;
                */
                if (useMe.percentsKeyIndexMap != null)
                {
                    //Get the index of the disti percent from the map
                    integer index = useMe.percentsKeyIndexMap.get(DiscountMatrixController.CATEGORY_DEALREG + '-' + productClass);

                    system.debug('*** ldw getTheRightPercent index ' + index + ' ' + discountmatrixcontroller.Category_Baseplus + ' ' + productClass);

                    pct = pct + useMe.percents[index].percent;
                }                
                
                system.debug('*** ldw getTheRightPercent dr = ' + pct);
            
            }
            
            return pct;
        }
        
        //Any other special discount exception treat as no discount
        return 0.0;
    }    
    
    public List<String> getOptions(List<SelectOption> theList)
    {
        list<String> ret = new List<String>();
        
        for (SelectOption s : theList)
            ret.add(s.getValue());
        
        return ret;
    }
    
    public static list<selectOption> getLevelOptions(){
        List<selectOption> myOptions = new list<selectOption>();
        
		//Get the picklist values        
        map<string, string> partnerLevels = DiscountMatrixController.getPicklistValues(Discount_Matrix__c.Partner_Level__c);
        Map<Object,List<String>> combos = utils.getDependentPicklistValues(Discount_Matrix__c.Publish_Level__c);
        system.debug('** ldw getLevelOptions - partnerLevels ' + partnerLevels);
        system.debug('** ldw getLevelOptions - combos ' + combos);
        
		for (string l : partnerLevels.keyset())
        {
            system.debug('** ldw getLevelOptions - working on level ' + l);
            
            if (combos != null && combos.containskey(l) && combos.get(l) != null && combos.get(l).size() >= 0)
            {
                string pl = combos.get(l)[0];
                myOptions.add(new selectOption(pl, l));	// <-- publish level, level
            }
        }

        system.debug('** ldw getLevelOptions - myOptions ' + myOptions);
        
        return myOptions;
    }

    public static list<selectOption> getDROptions(){
        //create list of checkboxes
        list<selectOption> myOptions = new list<selectOption>();
        myOptions.add(new selectOption(OPT_DR_NO, 'Without Channel Sourced Discount')); 
        myOptions.add(new selectOption(OPT_DR_YES, 'With Channel Sourced Discount')); 
        
        return myOptions;
    }
    public static list<selectOption> getDistiOptions(){
        //create list of checkboxes
        list<selectOption> myOptions = new list<selectOption>();
        myOptions.add(new selectOption(OPT_DISTI_YES, 'With Distributor Discount')); 
        //myOptions.add(new selectOption(OPT_DISTI_NO, 'Without Distributor Discount')); 		<-- per Brian he doesn't publish the "w/o distributor" pricing so we can ignore
        return myOptions;
    }
    
    private class Component
    {
        private id productId { get; set; }
        private PriceBookEntry pbe { get; set; }
        private decimal retailPrice { get; set; }
        private decimal channelPrice { get; set; }
        private decimal quantity { get; set; }
        
        private Component(PricebookEntry rec)
        {
            pbe = rec;
            productId = rec.product2.id;
            retailPrice = rec.UnitPrice;
            channelPrice = 0.0;
			quantity = 0.0;
        }
    }
    
    private class Product 
    {
        private id productId { get; set; }
        private decimal retailPrice { get; set; }
        private decimal channelPrice { get; set; }
        private PriceBookEntry pbe { get; set; }
        private map<id, Component> components { get; set; }
        private string errorMsg { get; set; }
        private boolean isPackHeader { get; set; }
        private boolean isPackComponent { get; set; }
        private boolean isStandalone { get; set; }
        
        private Product(PriceBookEntry rec, integer theType)
        {
            pbe = rec;
            productId = rec.product2.id;
            retailPrice = rec.UnitPrice;
            channelPrice = 0.0;
            components = new map<id, component>();
            errorMsg = '';
            
            isPackHeader = (theType == 0);
            isPackComponent = (theType == 1);
            isStandalone = (theType == 2);
        }
    }    
}
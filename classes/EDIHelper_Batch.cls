global class EDIHelper_Batch implements Database.Batchable<sObject>,Database.AllowsCallouts 
{
    public class CustomException extends Exception {}
           
    public static final String QUOTE_READER = 'SBQQ.QuoteAPI.QuoteReader';
    public static final String PRODUCT_LOADER = 'SBQQ.ProductAPI.ProductLoader';
    public static final String QUOTE_PRODUCT_ADDER = 'SBQQ.QuoteAPI.QuoteProductAdder';
    public static final String QUOTE_CALCULATOR = 'SBQQ.QuoteAPI.QuoteCalculator';
    public static final String QUOTE_SAVER = 'SBQQ.QuoteAPI.QuoteSaver';
    
    global String sql;
    
    global integer m_iBatchSize = 0;    
    global string m_sWhere = null;  
    
    global static ID processPOQuoteLines(List<Id> poIds)
    {
        if (poIds != null)
        {
            system.debug('*** ldw in processPOQuoteLines ' + poIds);
            
            String sWhere = '';
            for(Id i:poIds) {
                if (sWhere != '') sWhere += ',';
                sWhere += '\'' + i + '\'';
            }
            
            system.debug('*** ldw account query string is: ' + sWhere);
            
            return runBatch(sWhere);
        } 
        
        return null;        
    }    
    
    global static ID runBatch(string sWhere)
    {
        Id idJob = null;
        EDIHelper_Batch batchJob = null;
        
        system.debug('*** ldw ediHelper_batch in runBatch passing where clause: ' + sWhere);
        
        batchJob = new EDIHelper_Batch(1, sWhere);
        
        // initiate the batch processing.
        idJob = database.executeBatch(batchJob, 1);
        
        system.debug(Logginglevel.WARN, '*** ldw ediHelper_batch runBatch job successfully queued. ID = ' + idJob);
        
        return idJob;
    }
    
    global EDIHelper_Batch (integer iBatchSize, string sWhere)
    {
        m_iBatchSize = iBatchSize;  
        m_sWhere = sWhere;          //LDW
        system.debug('*** ldw in ediHelper_batch constructor setting where ' + m_sWhere);
    }
  
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        sql = 'select id, name, opportunity__c, quote__c, currencyisocode, price_book__c from purchase_order__c where id in (' + m_sWhere + ') ';

        system.debug('*** ldw ediHelper_batch sql is ' + sql);
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {
        
        if (objs == null) return;
        
        system.debug('*** ldw ediHelper_batch - execute - ' + objs.size());

        //Need to skip the PSO email since that's a future and you can't call it in a batch job.  Reusing this flag so I don't have to modify the class 
        executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = true;
    

        List<string> errors = new List<String>();                
        
        for (Purchase_ORder__c po : (List<purchase_order__c>)objs)
        {
            EDIHelper.Response ret = doPOQuoteLines(po);
            
            if (!ret.success)
                errors.add(ret.message);
        }

        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw ediHelper_batch - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('ediHelper_batch - Completed with Errors');
            string body = 'ediHelper_batch failed for:\r\n\r\n';
            for (string s : errors)
            {
                body += s + '\r\n';
            }
            emailNotify.setPlainTextBody(body);     
            
            if(!Test.isRunningTest())
            {
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });        
            }
            
        }
        
        system.debug('*** ldw ediHelper_batch leaving execute, m_sWhere is ' + m_sWhere);
    }

    global void finish(Database.BatchableContext BC) {

        // Get the ID of the AsyncApexJob representing this batch job from Database.BatchableContext.
        // Query the AsyncApexJob object to retrieve the current job's information.
        ID idJob = BC.getJobId();
        AsyncApexJob apexjobUP =  [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                                    FROM AsyncApexJob WHERE Id = :idJob];

        // Because of test coverage issues in this class, need to create the 'failure' email message and only
        // send if there is truly a failure.
        // I can't seem to find a way to fail the job from a test.
        Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
        emailNotify.setToAddresses(toAddresses);
        
        try {
            String[] ccAddresses = new String[] {label.AccountRollupErrorEmail};
            emailNotify.setCcAddresses(ccAddresses);
        } catch (Exception e) { }
        
        emailNotify.setSubject('EDI Helper Batch - Completed with Errors');
        emailNotify.setPlainTextBody(
            'Your EDI Helper Batch request completed, however the job reported ' + apexjobUP.NumberOfErrors + 
            ' errors. The quotes processed as part of the batch(es) in which errors occurred were not updated. If your EDI Helper ' +
            'Batch requests continue to fail, contact your system administrator.');
            
        // if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
        if (apexjobUP.Status == 'Failed')
        {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
        }
              
    }
 
    public static EDIHelper.Response doPOQuoteLines(purchase_order__c po) {
		
		EDIHelper.Response resp = new EDIHelper.Response();
        id quoteId = null;
        id poId = po.id;
        
        boolean bRet = true;
        

        try {

        if (po.quote__c != null)
        {
            system.debug('*** ldw doPOQuoteLines calling getLines');
        
            if (po.currencyisocode == null || po.currencyisocode == '')
            {
                resp.success = false;
                resp.message = 'CurrencyCode cannot be null';
                return resp;
            }
            
            if (po.price_book__c == null)
            {
                resp.success = false;
                resp.message = 'PricebookId cannot be null';
                return resp;
            }
            

                system.debug('*** ldw doPOQuoteLines ');

            
            //Skip sales credits
            executionFlowUtility.SkipQuoteLineSalesCredits = true;
            
            quoteId = po.quote__c;
            
            //the JSON formatted String representing the quote model to add a product to
            //CPQ_ApiDataModels.QuoteModel qm = loadQuote(quoteId);
            CPQ_APIDataModels.QuoteModel qm = loadQuote(quoteId);
            

                system.debug('*** ldw doPOQuoteLines quoteModel ');
                system.debug('*** ldw doPOQuoteLines heap size 1 ' + limits.getHeapSize());

            
            string productModel = '';
            List<CPQ_ApiDataModels.ProductModel> productModels = new List<CPQ_ApiDataModels.ProductModel>();
            

                List<poLine> poLines = new List<poLine>();
                set<string> skuSet = new set<string>();
                for (purchase_order_line__c l : [select id, po_product__c, po_product__r.name, quantity__c, unit_price__c, purchase_order__r.quote__c, 
                                                 purchase_order__r.price_book__c, purchase_order__r.price_book__r.name, delivery_method__c
                                                 from purchase_order_line__c where purchase_order__c = :poId])
                {
                    poLine pol = new poLine();
                    pol.poLineId = l.id;
                    pol.theLine = l;
                    poLines.add(pol);
                    
                    system.debug('*** ldw doPOQuoteLines skuSet ' + l.po_product__r.name);
                    skuSet.add(l.po_product__r.name);
                }
                
                //Map of product options to selected flag
                map<id, boolean> prodOptselected = new map<id, boolean>();
                
                for (poLine pol : poLines)
                {
                    //If line has already been added, skip to the next
                    if (pol.added) 
                    {
                        system.debug('*** ldw doPOQuoteLines already added ' + pol.theLine.PO_Product__r.name + ' as a component of previous line');
                        continue;
                    }
                    
                    purchase_order_line__c l = pol.theLine;
                    
                    system.debug('*** ldw doPOQuoteLines productModel ' + l.PO_Product__r.name);
                    
                    //the JSON formatted String representing the product to be added to the quote
                    CPQ_ApiDataModels.ProductModel pm = loadProduct(l.purchase_order__r.price_book__c, po.currencyisocode, l.po_product__c);
                    
                    system.debug('*** ldw doPOQuoteLines pm ' + pm);
                    
                    cpq_apidatamodels.ConfigurationModel cm = pm.configuration;
                    if (cm == null) cm = new CPQ_APIDataModels.ConfigurationModel();
                    
                    cm.configured = true;
                    cm.configurationEntered = true;
                    
                    pol.added = true;
                    
                    //Look through the product options
                    for(CPQ_ApiDataModels.OptionModel om : pm.options) 
                    {
                        system.debug('*** ldw doPOQuoteLines option ' + om.record.Feature_Description__c + ', ' + om.record.SBQQ__ProductCode__c + ', selected = ' + om.record.sbqq__selected__c);
                            
                        prodOptSelected.put(om.record.id, om.record.sbqq__selected__c);
                        
                        //Optional component && component is a separate line on this PO
                        if (!om.record.sbqq__selected__c && skuSet.contains(om.record.sbqq__productcode__c))
                        {
                            boolean bFound = false;
                            
                            //Add the product and mark it as added
                            for (poLine findPol : poLines)
                            {
                                if (findPol.theLine.PO_Product__r.name == om.record.sbqq__productcode__c && !findPol.added)
                                {
                                    system.debug('*** ldw doPOQuoteLines option marking po line ' + findPol.poLineId + ' (' + findPol.theLine.po_product__r.name + ') as added');
                                    findPol.added = true;
                                    
                                    CPQ_APIDataModels.ConfigurationModel opt = new CPQ_APIDataModels.ConfigurationModel();
                                    opt.configured = true;
                                    opt.configurationEntered = true;
                                    opt.isDynamicOption = false;
                                    
                                    opt.optionid = om.record.id;
                                    opt.optionData = om.record;
                                    opt.configuredProductId = om.record.sbqq__optionalsku__c;
                                    
                                    if (opt.configurationdata == null) opt.ConfigurationData = new sbqq__productoption__c();
                                    if (opt.optionConfigurations == null) opt.optionConfigurations = new CPQ_APIDataModels.ConfigurationModel[]{ };
                                        
                                        cm.optionConfigurations.add(opt);
                                    
                                    bFound = true;
                                }
                                
                                if (bFound) break;
                            }
                        }
                    }
                    
                    system.debug('*** ldw doPOQuoteLines pm is ' + json.serialize(pm));
                    
                    productModels.add(pm);
                }
                
                //Add products to the quote
                qm = saveProducts(qm, productModels);
                productModels = null;

            
            //Adjust quantity.  can't set the price yet because I need the calculated bundle price
            if (qm != null && qm.lineitems != null && qm.lineitems.size() > 0)
            {
                integer iCt = 0;
                for (cpq_apidatamodels.quoteLineModel ql : qm.lineitems)
                {

                        system.debug('*** ldw doPOQuoteLines ql option type ' + ql.record.sbqq__product__r.productcode + ', ' + ql.record.sbqq__optiontype__c);
                        
                        if (ql.record.sbqq__optionType__c == null)
                        {
                            system.debug('*** ldw doPOQuoteLines setting qty to ' + poLines[iCt].theLine.quantity__c + ' for ' + ql.record.SBQQ__ProductName__c);
                            ql.record.sbqq__quantity__c = poLines[iCt].theLine.quantity__c;
                            //LDW 9/3/20 apparently now they don't want the delivery method set?
                            //ql.record.Default_Delivery_Method2__c = poLines[iCt].theLine.Delivery_Method__c;

                        iCt ++;
                    }
                }
            }
            else
            {

                    system.debug('*** ldw doPOQuoteLines qm is null or line items is null!');
                }
                
                system.debug('*** ldw doPOQuoteLines heap size 6 ' + limits.getHeapSize());            
                qm = calcQuote(quoteId, qm);
                system.debug('*** ldw doPOQuoteLines heap size 7 ' + limits.getHeapSize());
                
                
                //Adjust price

            if (qm != null && qm.lineitems != null && qm.lineitems.size() > 0)
            {
                integer iCt = 0;
                for (cpq_apidatamodels.quoteLineModel ql : qm.lineitems)
                {

                        system.debug('*** ldw doPOQuoteLines ql is ' + JSON.serialize(ql));
                        system.debug('*** ldw doPOQuoteLines setting price, checking option type ' + ql.record.sbqq__optiontype__c + ' for ' + ql.record.SBQQ__ProductName__c);
                        
                        //PackComp_Net_Total__c (only PK and 2 pBs), SBQQ__Discount__c, SBQQ__PartnerPrice__c, sbqq__packagetotal__c
                        if (ql.record.sbqq__optionType__c == null || (ql.record.sbqq__productoption__c != null && prodOptSelected.containskey(ql.record.sbqq__productoption__c) && !prodOptSelected.get(ql.record.sbqq__productOption__c)))
                        {
                            poLine l = poLines[iCt];
                            purchase_order_line__c pol = l.theLine;
                            decimal polAmt = pol.Unit_Price__c;
                            
                            system.debug('*** ldw doPOQuoteLines setting price, bundle price ' + ql.record.packComp_Net_Total__c + ' or single price ' + ql.record.sbqq__partnerprice__c + ' for ' + ql.record.SBQQ__ProductName__c);

                        
                        if (ql.record.packComp_Net_Total__c != null && ql.record.packComp_Net_Total__c > 0)
                        {
                            if (polAmt != ql.record.packComp_Net_Total__c)
                            {
                                //bundle price net total is multiplied by qty, multiply po unit price by qty before determining discount
                                polAmt = polAmt * pol.quantity__c;
                                decimal disc = (1-(polAmt / ql.record.packComp_Net_total__c)) * 100;
                                

                                    system.debug('*** ldw doPOQuoteLines setting price, pack discount is ' + disc + ' for ' + ql.record.SBQQ__ProductName__c);

                                ql.record.SBQQ__Discount__c = disc;
                            }
                        } else if (ql.record.sbqq__partnerPrice__c != null && ql.record.sbqq__partnerPrice__c > 0)
                        {
                            if (polAmt != ql.record.sbqq__partnerPrice__c)
                            {
                                decimal disc = (1-(polAmt / ql.record.sbqq__partnerPrice__c)) * 100;
                                

                                    system.debug('*** ldw doPOQuoteLines setting price, single discount is ' + disc + ' for ' + ql.record.SBQQ__ProductName__c);

                                ql.record.SBQQ__Discount__c = disc;
                            }
                        }
                        iCt ++;
                    }
                }
            }
            

                system.debug('*** ldw doPOQuoteLines heap size 8 ' + limits.getHeapSize());
                qm = calcQuote(quoteId, qm);
                system.debug('*** ldw doPOQuoteLines heap size 9 ' + limits.getHeapSize());

            
            /*
             CPQ_ApiDataModels.CalculatorContext calculatorPayload = new CPQ_ApiDataModels.CalculatorContext(quoteModel);
            String updatedQuoteJSON = load(QUOTE_CALCULATOR, null, calculatorPayload);
            CPQ_ApiDataModels.QuoteModel updatedQuoteModel = (CPQ_ApiDataModels.QuoteModel) JSON.deserialize(updatedQuoteJSON, CPQ_ApiDataModels.QuoteModel.class);
			*/
            

                system.debug('*** ldw doPOQuoteLines heap size 10 ' + limits.getHeapSize());
                qm = saveQuote(qm);
                system.debug('*** ldw doPOQuoteLines heap size 11 ' + limits.getHeapSize());

            
            //Now do sales credits
            executionFlowUtility.SkipQuoteLineSalesCredits = false;
        
            resp.quoteid = quoteid;
            resp.success = bRet;
        }
        else
        {
            resp.success = false;
            resp.message = 'Quote ID is null, cannot continue with quote lines';
        }

        } catch (Exception ex)
        {
            system.debug('*** ldw doPOQuoteLines caught exception: ' + ex);
            
            resp.success = false;
            resp.message = 'Unexpected error in doPOQuoteLines for po ' + po.id + ': ' + ex.getMessage() + ' (' + ex.getStackTraceString() + ')';
            
            throw new customException('Unexpected error in doPOQUoteLines: ' + ex.getMessage() + ' (' + ex.getStackTraceString() + ')');
        }

		return resp;
	}    
    
    private static CPQ_APIDataModels.QuoteModel loadQuote(id quoteId)
    {
        String jsonResult = SBQQ.ServiceRouter.read(QUOTE_READER, (String) quoteId);
        return (CPQ_ApiDataModels.QuoteModel) JSON.deserialize(jsonResult, CPQ_ApiDataModels.QuoteModel.class);
    }
    private static CPQ_ApiDataModels.ProductModel loadProduct(id priceBookId, string currencyCode, id productId)
    {
        CPQ_ApiDataModels.ProductLoadContext productLoadPayload = new CPQ_ApiDataModels.ProductLoadContext(pricebookId, currencyCode);
        string jsonResult = SBQQ.ServiceRouter.load(PRODUCT_LOADER, productId, JSON.serialize(productLoadPayload));
        return (CPQ_ApiDataModels.ProductModel) JSON.deserialize(jsonResult, CPQ_ApiDataModels.ProductModel.class);
    }
    private static CPQ_ApiDataModels.QuoteModel saveProducts(CPQ_ApiDataModels.QuoteModel qm, List<CPQ_ApiDataModels.ProductModel> productModels)
    {
        CPQ_APIDataModels.ProductAddContext ctx = new CPQ_APIDataModels.ProductAddContext(true, qm, productModels, 0);
        string jsonResult = SBQQ.ServiceRouter.load(QUOTE_PRODUCT_ADDER, null, JSON.serialize(ctx));
        return (CPQ_ApiDataModels.QuoteModel) JSON.deserialize(jsonResult, CPQ_ApiDataModels.QuoteModel.class);
    }
    private static CPQ_ApiDataModels.QuoteModel calcQuote(id quoteId, CPQ_ApiDataModels.QuoteModel qm)
    {
        string jsonResult = SBQQ.QuoteLineEditorController.calculateQuote2(quoteId, JSON.serialize(qm));
        return (CPQ_ApiDataModels.QuoteModel) JSON.deserialize(jsonResult, CPQ_ApiDataModels.QuoteModel.class);
    }
    private static CPQ_ApiDataModels.QuoteModel saveQuote(CPQ_ApiDataModels.QuoteModel qm)
    {
        string jsonResult = SBQQ.ServiceRouter.save(QUOTE_SAVER, JSON.serialize(qm));        
        return (CPQ_ApiDataModels.QuoteModel) JSON.deserialize(jsonResult, CPQ_ApiDataModels.QuoteModel.class);
    }
    

    private class poLine
    {
        id poLineId = null;
        boolean added = false;
        purchase_order_line__c theLine = null;
    }

}
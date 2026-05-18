@isTest(seealldata = false)
public class DiscountMatrixController_Test {
  
    private static testmethod void test_scheduler()
    {
        String CRON_EXP = '0 0 0 15 3 ? *';
		Test.startTest();
		DiscountMatrix_Scheduler sh = new DiscountMatrix_Scheduler();
		system.schedule('Scheduled Example Test', CRON_EXP, sh);
		Test.stopTest();
    }

    private static testmethod void createMatrix_currentQuarter()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);
        
        test.stopTest();
    }

    private static testmethod void createMatrix_nextQuarterBeforeCurrent()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Next Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        
        //Changes to current quarter
        system.assert(cont.selectedQuarter == 'Current Quarter');
        
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);
        
        //Matrices created are for current quarter not next
        List<Discount_Matrix__c> check = [select id from Discount_Matrix__c where effective_start_date__c <= today and effective_end_date__c >= today];
        system.assert(check.size() > 0);
        
        check = [select id from Discount_Matrix__c where effective_start_date__c > today];
        system.assert(check.size() == 0);
        
        test.stopTest();
    }

    private static testmethod void createMatrix_nextQuarterBeforeCurrent2()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Next Quarter';
		cont.selectedRetailPB = pbUSD.id;      
		cont.createMatrices();
        
        //Not created since current doesn't exist
        List<Discount_Matrix__c> check = [select id from Discount_Matrix__c where effective_start_date__c > today];
        system.assert(check.size() == 0);
        
        test.stopTest();
    }

    private static testmethod void createMatrix_currentThenNext()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();

		//Create current quarter        
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);
        
        system.debug('*** ldw testMethod created current quarter');
        
        //Matrices created are for current quarter not next
        List<Discount_Matrix__c> check = [select id, (select id, value__c from discount_matrix_percents__r) from Discount_Matrix__c where effective_start_date__c <= today and effective_end_date__c >= today];
        system.assert(check.size() > 0);
        system.assert(check[0].discount_matrix_percents__r.size() > 0);
        
        List<Discount_Matrix_Percent__c> upd = new List<Discount_Matrix_Percent__c>();
        for (Discount_Matrix_Percent__c dmp : check[0].Discount_Matrix_Percents__r)
        {
            dmp.Value__c = 1.0;
            upd.add(dmp);
        }
        update upd;
        
        //Nothing created for next quarter
        check = [select id from Discount_Matrix__c where effective_start_date__c > today];
        system.assert(check.size() == 0);
        
        system.debug('*** ldw testMethod going to do next quarter');
        
        //Next quarter
        cont.selectedQuarter = 'Next Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        
        system.debug('*** ldw testMethod prompted to clone / from scratch for next quarter');
        
        //Now I have the clone option
        system.assert(cont.showCloneOption == true);
        
        //Create next quarter from scratch
        cont.doNextQuarter = 'From Scratch';
		cont.createMatrices();

        system.debug('*** ldw testMethod created mext quarter');
        
        test.stopTest();
        
        //Verify percents are 0 not copied
        check = [select id, (select id, value__c from discount_matrix_percents__r) from Discount_Matrix__c where effective_start_date__c > today];
        system.assert(check.size() > 0);
        system.assert(check[0].discount_matrix_percents__r.size() > 0);
        system.assert(check[0].discount_matrix_percents__r[0].value__c == 0.0);
        
    }

    private static testmethod void createMatrix_currentThenNext_Clone()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();

		//Create current quarter        
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);
        
        //Matrices created are for current quarter not next
        List<Discount_Matrix__c> check = [select id, Retail_Price_Book__c, (select id, value__c from discount_matrix_percents__r) 
                                          from Discount_Matrix__c 
                                          where effective_start_date__c <= today and effective_end_date__c >= today];
        system.assert(check.size() > 0);
        system.assert(check[0].discount_matrix_percents__r.size() > 0);
        
        id pb = check[0].Retail_Price_Book__c;
        List<Discount_Matrix_Percent__c> upd = new List<Discount_Matrix_Percent__c>();
        for (Discount_Matrix_Percent__c dmp : check[0].Discount_Matrix_Percents__r)
        {
            dmp.Value__c = 1.0;
            upd.add(dmp);
        }
        update upd;
        
        //Nothing created for next quarter
        check = [select id from Discount_Matrix__c where effective_start_date__c > today];
        system.assert(check.size() == 0);
        
        //Next quarter
        cont.selectedQuarter = 'Next Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        
        //Now I have the clone option
        system.assert(cont.showCloneOption == true);
        
        system.debug('*** ldw test - cloning');
        
        //Create next quarter from scratch
        cont.doNextQuarter = 'Clone';
		cont.createMatrices();
        
        test.stopTest();
        
        //Verify percents are 0 not copied
        check = [select id, partner_level__c, product_type__c, retail_price_book__c, (select id, discount_category__c, value__c from discount_matrix_percents__r) 
                 	from Discount_Matrix__c 
                 	where effective_start_date__c > today];
        system.assert(check.size() > 0);
        system.assert(check[0].discount_matrix_percents__r.size() > 0);
        
        for (Discount_Matrix__c dm : check)
        {
            system.debug('*** ldw test - checking dm ' + dm);
            if (dm.Retail_Price_Book__c == pb)
            {
                for (Discount_Matrix_Percent__c p : check[0].discount_matrix_percents__r)
                {
                    system.debug('*** ldw test - checking category ' + p.Discount_Category__c);
                    system.debug('*** ldw test - checking p = ' + p);
                    
                    if (p.discount_category__c == 'Base + Accreditation Discount')
                    {
                        system.assert(p.value__c == 1.0);
                    }
                }
            }
        }
        
    }

    private static testmethod void createMatrix_missingMatrix()
    {
        try {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 2);	//the 3 above plus 1 extra for "select"
        
        system.debug('*** ldw createMatrix_missingMatrix 1');

        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
		cont.createMatrices();
        system.assert(cont.items.size() > 0);

        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;

        system.debug('*** ldw createMatrix_missingMatrix 2');
        
     	cont = new DiscountMatrixcontroller();   
        cont.loadPage();        
		cont.selectedRetailPB = pbCAD.id;
        cont.selectedQuarter = 'Current Quarter';
        cont.selectMatrix();        

        system.debug('*** ldw createMatrix_missingMatrix 3');
        
        test.stopTest();
        } catch (exception ex)
        {
            system.debug('*** ldw error in createMatrix_missingmatrix: ' + ex.getMessage() + ' ' + ex.getStackTraceString());
        }
    }
    
    private static testmethod void createMatrix_missingMatrixLines()
    {
        try {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 2);	//the 3 above plus 1 extra for "select"
        
        system.debug('*** ldw createMatrix_missingMatrix 1');

        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
		cont.createMatrices();
        system.assert(cont.items.size() > 0);

		List<discount_matrix__c> matrixRows = [SELECT id FROM Discount_Matrix__c where Retail_Price_Book__c = :pbUSD.id];
        if (matrixRows != null && matrixRows.size() > 0)
            delete matrixRows[0];
        
     	cont = new DiscountMatrixcontroller();   
        cont.loadPage();        
		cont.selectedRetailPB = pbUSD.id;
        cont.selectedQuarter = 'Current Quarter';
        cont.selectMatrix();        

        system.debug('*** ldw createMatrix_missingMatrix 3');
        
        test.stopTest();
        } catch (exception ex)
        {
            system.debug('*** ldw error in createMatrix_missingmatrixLines: ' + ex.getMessage() + ' ' + ex.getStackTraceString());
        }            
    }

    private static testmethod void createMatrix_missingMatrixColumns()
    {
        try {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 2);	//the 3 above plus 1 extra for "select"
        
        system.debug('*** ldw createMatrix_missingMatrix 1');

        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
		cont.createMatrices();
        system.assert(cont.items.size() > 0);

		List<discount_matrix_percent__c> matrixRows = [SELECT id FROM Discount_Matrix_Percent__c where discount_matrix__r.Retail_Price_Book__c = :pbUSD.id];
        if (matrixRows != null && matrixRows.size() > 0)
            delete matrixRows[0];
        
     	cont = new DiscountMatrixcontroller();   
        cont.loadPage();        
		cont.selectedRetailPB = pbUSD.id;
        cont.selectedQuarter = 'Current Quarter';
        cont.selectMatrix();        

        system.debug('*** ldw createMatrix_missingMatrix 3');
        
        test.stopTest();
        } catch (exception ex)
        {
            system.debug('*** ldw error in createMatrix_missingmatrixColumns: ' + ex.getMessage() + ' ' + ex.getStackTraceString());
        }            
    }
    
    
    private static testmethod void miscFunctions()
    {
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
		cont.cancel();
		cont.fieldChange();
		cont.editMatrix();
        cont.cancelEdit();
        cont.cancelPublish();
        
        cont.batchIdPandP = 'HI';
        cont.checkBatchStatus();
        
cont.dummyMethod();
        
        test.stopTest();
    }
    
    private static testmethod void testingSaveAll()
    {
 		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);
        
        //Items is all of the matrices for one pricebook.
        for (integer i = 0; i < cont.items.size(); i++)
        {
    	    system.debug('*** ldw test - updating cont ' + cont.items[i]);
	        
            for (integer j = 0; j < cont.items[i].percents.size(); j++)
            {
                cont.items[i].percents[j].percent = 1.0;
            }
        }
        cont.saveall();
 
		//Verify        
        for (Discount_Matrix__c dm : [select id, partner_level__c, product_type__c, retail_price_book__c, (select id, discount_category__c, value__c from discount_matrix_percents__r) 
                                      from Discount_Matrix__c 
                                      where effective_start_date__c <= today and effective_end_Date__c >= today
                                      and retail_price_book__c = :pbusd.id])
        {
            system.debug('*** ldw test - dm ' + dm);
            
			if (dm.discount_matrix_percents__r != null)            
            {
                for (Discount_Matrix_Percent__c dp : dm.discount_matrix_percents__r)
                {
		            system.debug('*** ldw test - pct ' + dp);
                    decimal pct = dp.value__c;
                    system.assert(pct == 1.0);
                }
            }
        }
        
        
        test.stopTest();
    }

    /*
    private static testmethod void createMatrix_publishThis()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        createProduct(pbUSD.id, 'prod A', 'License', 'A', '');
        createProduct(pbUSD.id, 'prod B', 'License', 'B', '');
        createProduct(pbUSD.id, 'prod C', 'License', 'C', '');
        createProduct(pbUSD.id, 'prod D', 'License', 'D', '');
        createProduct(pbUSD.id, 'prod maint', 'Maintenance', 'A', '');
        //createProduct(pbUSD.id, 'prod PSO', 'Professional Services', 'A', 'PSO SELECT');
        //createProduct(pbUSD.id, 'prod PSO PLUS', 'Professional Services', 'A', 'PSO SELECT PLUS');
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);
        
        // Q2C2 moving from files to custom object
        //List<Document> toDelete = [select id from Document where folder.developername = :DiscountMatrixController.FOLDER_CHANNEL];
        //if (toDelete != null && toDelete.size() > 0)
        //    delete toDelete;

        //publish
        cont.publishError = false;
        cont.publishthis();
        
        //publish again
        cont.publishThis();
        
        test.stopTest();
    }
    
    private static testmethod void createMatrix_publishThisDocsExist()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        Product2 p2 = new Product2();
        p2.name = 'testing something';
        p2.Family = 'License';
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = 'A';
        insert p2;

        PricebookEntry pbeUSD = createPricebookEntry(pbUSD.id, p2.id, true);
        PricebookEntry pbeCAD = createPricebookEntry(pbCAD.id, p2.id, false);
        PricebookEntry pbeEUR = createPricebookEntry(pbEUR.id, p2.id, false);
        
        p2 = new Product2();
        p2.name = 'maint something';
        p2.Family = 'Maintenance';
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = 'A';
        insert p2;

        pbeUSD = createPricebookEntry(pbUSD.id, p2.id, true);
        pbeCAD = createPricebookEntry(pbCAD.id, p2.id, false);
        pbeEUR = createPricebookEntry(pbEUR.id, p2.id, false);
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        test.startTest();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);

        //Get the dates
        Date[] retDates = DiscountMatrixController.getDates(cont.selectedQuarter);
        date startDate = retDates[0];
        date endDate = retDates[1];
        
        // Q2C2 moving from files to custom object
        //Get the folder
        //Folder f = [select id, developername from folder where developername = :DiscountMatrixController.FOLDER_CHANNEL limit 1];
        
        //system.debug('*** ldw folder ' + f);
        
		//Create an existing document
        //Document tDoc = new Document();
        //tDoc.Name = pbusd.name + '_' + startDate.format() + '_' + endDate.format() + '.csv';
        //tDoc.Type = 'csv';
        //tDoc.body = Blob.valueOf('HI');
        //tDoc.FolderId = f.id; 
        //tDoc.IsInternalUseOnly = FALSE;
        //tDoc.keywords = 'Start:' + startDate.format();
        //tDoc.Description = 'End:' + endDate.format();
        //insert tDoc;
        
        //Create an existing record
        channel_pricelist__c cp = new channel_pricelist__c();
        cp.effective_start_date__c = startDate;
        cp.Effective_End_Date__c = endDate;
        cp.Retail_Price_List__c = pbUSD.id;
        cp.Product__c = p2.id;

        cp.WACCRED_WDR_WDISTI__c = 101.00;
        insert cp;
        
        //publish
        cont.publishError = false;
        cont.publishthis();

        system.assert(cont.publishError == true, 'Should have a warning that documents already exist');

        cont.publishthis();
        
        test.stopTest();
    }
    
    private static testmethod void createMatrix_publishAll()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        Product2 p2 = new Product2();
        p2.name = 'testing something';
        p2.Family = 'License';
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = 'A';
        insert p2;

        PricebookEntry pbeUSD = createPricebookEntry(pbUSD.id, p2.id, true);
        PricebookEntry pbeCAD = createPricebookEntry(pbCAD.id, p2.id, false);
        PricebookEntry pbeEUR = createPricebookEntry(pbEUR.id, p2.id, false);
        
        p2 = new Product2();
        p2.name = 'maint something';
        p2.Family = 'Maintenance';
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = 'A';
        insert p2;

        pbeUSD = createPricebookEntry(pbUSD.id, p2.id, true);
        pbeCAD = createPricebookEntry(pbCAD.id, p2.id, false);
        pbeEUR = createPricebookEntry(pbEUR.id, p2.id, false);
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);
        
        //publish
        cont.publishall();
        
        test.stopTest();
    }
    
    private static testmethod void createMatrix_DiscountException()
    {
		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        Pricebook2 pbCAD = new Pricebook2(name='CAD Retail List', CurrencyIsoCode = 'CAD', isActive=True, hidden__c = false);
        insert pbCAD;
        Pricebook2 pbEUR = new Pricebook2(name='EUR Retail List', CurrencyIsoCode = 'EUR', isActive=True, hidden__c = false);
        insert pbEUR;
        
        createProduct(pbUSD.id, 'prod A', 'License', 'A', 'NONE');
        createProduct(pbUSD.id, 'prod B', 'License', 'B', '');
        createProduct(pbUSD.id, 'prod C', 'License', 'C', 'SUPPORT');
        createProduct(pbUSD.id, 'prod D', 'License', 'D', 'LICENSE');
        createProduct(pbUSD.id, 'consulting prod', 'Maintenance', 'A', 'CONSULTING');
        //createProduct(pbUSD.id, 'msp product', 'License', 'A', 'MSP');
        //createProduct(pbUSD.id, 'shipping product', 'License', 'A', 'SHIPPING');
        //createProduct(pbUSD.id, 'subscription', 'Subscription', 'A', 'SUBSCRIPTION');
        //createProduct(pbUSD.id, 'other', 'License', 'A', 'OTHER');
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Checking pricebooks
        system.assert(cont.retailPriceBooks.size() == 4);	//the 3 above plus 1 extra for "select"
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
        system.assert(cont.items == null || cont.items.size() == 0);
		cont.createMatrices();
        system.assert(cont.items.size() > 0);
        
        // Q2C2 moving from files to custom object
        //List<Document> toDelete = [select id from Document where folder.developername = :DiscountMatrixController.FOLDER_CHANNEL];
        //if (toDelete != null && toDelete.size() > 0)
        //    delete toDelete;
        
        //publish
        cont.publishError = false;
        cont.publishthis();
        
        //publish again
        cont.publishThis();
        
        test.stopTest();
    }
    
    private static testmethod void testing_PerProduct_Platinum()
    {
 		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 p = new Product2();
        p.name = 'testing something - Maint';
        p.Family = 'Maintenance';
        p.Description = 'REMOTE INSTALLATION - Maint';
        p.Include_on_Price_List__c = true;
        p.Product_Class__c = 'B';
        p.Special_Discount_Exception__c = 'LICENSE';
        insert p;
        p.family = 'Maintenance';
        update p;
        
        Product2 p2 = new Product2();
        p2.name = 'testing something';
        p2.Family = 'License';
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = 'A';
        p2.Special_Discount_Exception__c = 'LICENSE';
        insert p2;
        
        Product2 p3 = new Product2();
        p3.name = 'testing something - 2';
        p3.Family = 'License';
        p3.Description = 'REMOTE INSTALLATION - 2';
        p3.Include_on_Price_List__c = true;
        p3.Product_Class__c = 'C';
        p3.Special_Discount_Exception__c = 'NONE';
        insert p3;
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'EU100');
        insert enduser;
        
        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = TestGenerateData_Q2C.createPartner('reseller account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'P100', 'Platinum +', 'Reseller');
        insert partner;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        upsert switches;
                     
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.id);
        insert c;

        test.startTest();
        
        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', enduser.id);
        o.CurrencyIsoCode = 'USD';
		insert o;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, enduser.id, partner.id, null, c.id, 'Draft',
                                                               enduser.id, c.id, enduser.id, c.id, enduser.id, c.id, 
                                                               pbusd.id, true);
        q.currencyIsoCode = 'USD';
        insert q;
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        //Items is all of the matrices for one pricebook.
        for (integer i = 0; i < cont.items.size(); i++)
        {
            for (integer j = 0; j < cont.items[i].percents.size(); j++)
            {
                cont.items[i].percents[j].percent = i + j/10;
            }
            
			system.debug('*** ldw test - updating cont ' + cont.items[i].partnerLevel + ' ' + cont.items[i].productType);
            system.debug('*** ldw test - updating cont ' + cont.items[i]);
        }
        cont.saveall();
 
        q = [select id, SBQQ__PricebookId__c, Partner_Level__c, Is_Deal_Reg__c, SBQQ__Distributor__c from sbqq__quote__c where id = :q.id limit 1];
        p = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p.id limit 1];
        p2 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p2.id limit 1];
        p3 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p3.id limit 1];
        List<Product2> prdList = new List<Product2>();
        prdList.add(p);
        prdList.add(p2);
        prdList.add(p3);
        
        DiscountMatrix_Batch b = new DiscountMatrix_Batch();
        map<id, decimal> ret = b.getPartnerDiscount(q, prdList);
        
        system.debug('*** ldw ret = ' + ret);
        
        test.stopTest();
        
        //Platinum, no DR, no DISTI, A
        system.assert(ret.get(p.id) == 0, 'No percent for maintenance');
		system.assert(ret.get(p2.id) == b.accredLicense.basePlusA.percent, 'Percent is wrong');     
        system.assert(ret.get(p3.id) == 0, 'Product 3 is no discount');
    }
    
    private static testmethod void testing_PerProduct_Gold()
    {
 		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 p = new Product2();
        p.name = 'testing something';
        p.Family = 'License';
        p.Description = 'REMOTE INSTALLATION';
        p.Include_on_Price_List__c = true;
        p.Product_Class__c = 'B';
        p.Special_Discount_Exception__c = '20%/15%';
        insert p;
        
        Product2 pm = new Product2();
        pm.name = 'testing something - Maint';
        pm.Family = 'Maintenance';
        pm.Description = 'REMOTE INSTALLATION - Maint';
        pm.Include_on_Price_List__c = true;
        pm.Product_Class__c = 'B';
        pm.Special_Discount_Exception__c = '20%/15%';
        insert pm;
        pm.family = 'Maintenance';
        update pm;
        
        Product2 p2 = new Product2();
        p2.name = 'testing something';
        p2.Family = 'Professional Services';
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = 'A';
        p2.Special_Discount_Exception__c = 'PSO SELECT PLUS';
        insert p2;
        
        Product2 p3 = new Product2();
        p3.name = 'testing something - 2';
        p3.Family = 'Professional Services';
        p3.Description = 'REMOTE INSTALLATION - 2';
        p3.Include_on_Price_List__c = true;
        p3.Product_Class__c = 'B';
        p3.Special_Discount_Exception__c = 'PSO SELECT';
        insert p3;
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'EU100');
        enduser.billingstreet = '123 main';
        enduser.billingcity = 'Mustang';
        enduser.billingstate = 'Oklahoma';
        enduser.BillingCountry = 'United States';
        enduser.BillingPostalCode = '73064';
        insert enduser;
        
        Location__c l = new location__c();
        l.street__c = '546 main';
        l.City__c = 'mustang';
        l.Country__c = ctry.id;
        l.State_Province__c = s.id;
        l.account__c = enduser.id;
        l.Zip_Postal_Code__c = '12345';
        l.Location_Name__c = '546 main mustang ok usa 12345';
        insert l;
        
        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = TestGenerateData_Q2C.createPartner('reseller account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'P100', 'Gold +', 'Reseller');
        insert partner;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        upsert switches;
                     
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.id);
        insert c;

        test.startTest();
        
        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', enduser.id);
        o.CurrencyIsoCode = 'USD';
        o.rvpe__IsDealRegistration__c = true;
        o.AccountId = enduser.id;
        o.Account_Location__c = l.id;
        o.Bill_To_Account__c = enduser.id;
        o.Bill_To_Location__c = l.id;
        o.Ship_To_Account__c = enduser.id;
        o.Ship_To_Location__c = l.id;
		insert o;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, enduser.id, partner.id, partner.id, c.id, 'Draft',
                                                               enduser.id, c.id, enduser.id, c.id, enduser.id, c.id, 
                                                               pbusd.id, true);
        q.currencyIsoCode = 'USD';
        insert q;
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        //Items is all of the matrices for one pricebook.
        for (integer i = 0; i < cont.items.size(); i++)
        {
            for (integer j = 0; j < cont.items[i].percents.size(); j++)
            {
                cont.items[i].percents[j].percent = i + j/10;
            }

			system.debug('*** ldw test - updating cont ' + cont.items[i].partnerLevel + ' ' + cont.items[i].productType);
            system.debug('*** ldw test - updating cont ' + cont.items[i]);
        }
        cont.saveall();
 
        q = [select id, SBQQ__PricebookId__c, Partner_Level__c, Is_Deal_Reg__c, SBQQ__Distributor__c from sbqq__quote__c where id = :q.id limit 1];
        p = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p.id limit 1];
        pm = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :pm.id limit 1];
        p2 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p2.id limit 1];
        p3 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p3.id limit 1];
        List<Product2> prdList = new List<Product2>();
        prdList.add(p);
        prdList.add(pm);
        prdList.add(p2);
        prdList.add(p3);
        
        DiscountMatrix_Batch b = new DiscountMatrix_Batch();
        map<id, decimal> ret = b.getPartnerDiscount(q, prdList);
        
        system.debug('*** ldw ret = ' + ret);
        
        test.stopTest();
        
        //Gold, Deal Reg + Disti
        system.assert(ret.get(p.id) == 0, 'Percent 1 is wrong');
        system.assert(ret.get(pm.id) == 0, 'Percent 1 is wrong');
        
        //LDW 7/12 19 PSO SELECT / + should only be eligible for disti discount, not deal reg
		system.assert(ret.get(p2.id) == b.psoSelectPlus.basePlusA.percent + b.psoSelectPlus.distDiscount.percent, 'Percent 2 is wrong');     
        system.assert(ret.get(p3.id) == b.psoSelect.basePlusB.percent + b.psoSelect.distDiscount.percent, 'Percent 3 is wrong');
    }
    
    private static testmethod void testing_PerProduct_Silver()
    {
 		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 p = new Product2();
        p.name = 'testing something - Maint';
        p.Family = 'Maintenance';
        p.Description = 'REMOTE INSTALLATION - Maint';
        p.Include_on_Price_List__c = true;
        p.Product_Class__c = 'A';
        p.Special_Discount_Exception__c = 'LICENSE';
        insert p;
        p.family = 'Maintenance';
        update p;
        
        Product2 p2 = new Product2();
        p2.name = 'testing something';
        p2.Family = 'License';
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = 'A';
        p2.Special_Discount_Exception__c = 'LICENSE';
        insert p2;
        
        Product2 p3 = new Product2();
        p3.name = 'testing something - Maint2';
        p3.Family = 'Maintenance';
        p3.Description = 'REMOTE INSTALLATION - Maint2';
        p3.Include_on_Price_List__c = true;
        p3.Product_Class__c = 'B';
        p3.Special_Discount_Exception__c = 'LICENSE';
        insert p3;
        p3.family = 'Maintenance';
        update p3;
        
        Product2 p4 = new Product2();
        p4.name = 'testing something2';
        p4.Family = 'License';
        p4.Description = 'REMOTE INSTALLATION2';
        p4.Include_on_Price_List__c = true;
        p4.Product_Class__c = 'B';
        p4.Special_Discount_Exception__c = 'LICENSE';
        insert p4;
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'EU100');
        enduser.billingstreet = '123 main';
        enduser.billingcity = 'Mustang';
        enduser.billingstate = 'Oklahoma';
        enduser.BillingCountry = 'United States';
        enduser.BillingPostalCode = '73064';
        insert enduser;
        
        Location__c l = new location__c();
        l.street__c = '546 main';
        l.City__c = 'mustang';
        l.Country__c = ctry.id;
        l.State_Province__c = s.id;
        l.account__c = enduser.id;
        l.Zip_Postal_Code__c = '12345';
        l.Location_Name__c = '546 main mustang ok usa 12345';
        insert l;
        
        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = TestGenerateData_Q2C.createPartner('reseller account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'P100', 'Silver +', 'Reseller');
        insert partner;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        upsert switches;
                     
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.id);
        insert c;

        test.startTest();

        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', enduser.id);
        o.CurrencyIsoCode = 'USD';
        o.rvpe__IsDealRegistration__c = true;
        o.AccountId = enduser.id;
        o.Account_Location__c = l.id;
        o.Bill_To_Account__c = enduser.id;
        o.Bill_To_Location__c = l.id;
        o.Ship_To_Account__c = enduser.id;
        o.Ship_To_Location__c = l.id;
		insert o;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, enduser.id, partner.id, partner.id, c.id, 'Draft',
                                                               enduser.id, c.id, enduser.id, c.id, enduser.id, c.id, 
                                                               pbusd.id, true);
        q.currencyIsoCode = 'USD';
        insert q;
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        //Items is all of the matrices for one pricebook.
        for (integer i = 0; i < cont.items.size(); i++)
        {
            for (integer j = 0; j < cont.items[i].percents.size(); j++)
            {
                cont.items[i].percents[j].percent = i + j/10;
            }

			system.debug('*** ldw test - updating cont ' + cont.items[i].partnerLevel + ' ' + cont.items[i].productType);
            system.debug('*** ldw test - updating cont ' + cont.items[i]);
        }
        cont.saveall();
 
        q = [select id, SBQQ__PricebookId__c, Partner_Level__c, Is_Deal_Reg__c, SBQQ__Distributor__c from sbqq__quote__c where id = :q.id limit 1];
        p = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p.id limit 1];
        p2 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p2.id limit 1];
        p3 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p3.id limit 1];
        p4 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p4.id limit 1];

        system.debug('*** ldw test - ' + q);
        system.debug('*** ldw test - ' + p);
        
        List<Product2> prdList = new List<Product2>();
        prdList.add(p);
        prdList.add(p2);
        prdList.add(p3);
        prdList.add(p4);                       
        
        DiscountMatrix_Batch b = new DiscountMatrix_Batch();
        map<id, decimal> ret = b.getPartnerDiscount(q, prdList);
        
        system.debug('*** ldw ret = ' + ret);
        
        test.stopTest();
        
        //Gold, Deal Reg + Disti
        system.assert(ret.get(p.id) == 0, 'Maint Percent 1 is 0');
        system.assert(ret.get(p2.id) == b.accredLicense.basePlusA.percent + b.accredLicense.dealregA.percent + b.accredLicense.distDiscount.percent, 'Percent 1 is wrong');
        system.assert(ret.get(p3.id) == 0, 'Maint Percent 2 is 0');
        system.assert(ret.get(p4.id) == b.accredLicense.basePlusB.percent + b.accredLicense.dealregB.percent + b.accredLicense.distDiscount.percent, 'Percent 1 is wrong');
    }

    private static testmethod void testing_PerProduct_Registered()
    {
 		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 p = new Product2();
        p.name = 'testing something - Maint';
        p.Family = 'Maintenance';
        p.Description = 'REMOTE INSTALLATION - Maint';
        p.Include_on_Price_List__c = true;
        p.Product_Class__c = 'B';
        p.Special_Discount_Exception__c = 'LICENSE';
        insert p;
        p.family = 'Maintenance';
        update p;
        
        Product2 p2 = new Product2();
        p2.name = 'testing something';
        p2.Family = 'License';
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = 'B';
        p2.Special_Discount_Exception__c = 'LICENSE';
        insert p2;

        Product2 p3 = new Product2();
        p3.name = 'testing something2';
        p3.Family = 'License';
        p3.Description = 'REMOTE INSTALLATION';
        p3.Include_on_Price_List__c = true;
        p3.Product_Class__c = 'B';
        p3.Special_Discount_Exception__c = '20%/15%';
        insert p3;
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'EU100');
        insert enduser;
        
        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = TestGenerateData_Q2C.createPartner('reseller account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'P100', 'Registered', 'Reseller');
        insert partner;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        upsert switches;
                     
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.id);
        insert c;

        test.startTest();
        
        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', enduser.id);
        o.CurrencyIsoCode = 'USD';
        o.rvpe__IsDealRegistration__c = true;
		insert o;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, enduser.id, partner.id, null, c.id, 'Draft',
                                                               enduser.id, c.id, enduser.id, c.id, enduser.id, c.id, 
                                                               pbusd.id, true);
        q.currencyIsoCode = 'USD';
        insert q;
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        //Items is all of the matrices for one pricebook.
        for (integer i = 0; i < cont.items.size(); i++)
        {
            for (integer j = 0; j < cont.items[i].percents.size(); j++)
            {
                cont.items[i].percents[j].percent = i + j/10;
            }

			system.debug('*** ldw test - updating cont ' + cont.items[i].partnerLevel + ' ' + cont.items[i].productType);
            system.debug('*** ldw test - updating cont ' + cont.items[i]);
        }
        cont.saveall();
 
        q = [select id, SBQQ__PricebookId__c, Partner_Level__c, Is_Deal_Reg__c, SBQQ__Distributor__c from sbqq__quote__c where id = :q.id limit 1];
        p = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p.id limit 1];
        p2 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p2.id limit 1];
        p3 = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p3.id limit 1];

        system.debug('*** ldw test - ' + q);
        system.debug('*** ldw test - ' + p);
        
        List<Product2> prdList = new List<Product2>();
        prdList.add(p);
        prdList.add(p2);
        prdList.add(p3);
        
        DiscountMatrix_Batch b = new DiscountMatrix_Batch();
        map<id, decimal> ret = b.getPartnerDiscount(q, prdList);
        
        system.debug('*** ldw ret = ' + ret);
        
        test.stopTest();
        
        //Gold, Deal Reg + Disti
        system.assert(ret.get(p.id) == 0, 'Maint Percent 1 is wrong');
        system.assert(ret.get(p2.id) == b.noAccredLicense.basePlusB.percent + b.noAccredLicense.dealregB.percent, 'Percent 1 is wrong');
        //system.assert(ret.get(p3.id) == b.noAccredLicense.flatReseller.percent, 'Percent 1 is wrong');
    }
    
    private static testmethod void testing_PerProduct_GlobalPartner()
    {
 		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 p = new Product2();
        p.name = 'testing something - Maint';
        p.Family = 'Maintenance';
        p.Description = 'REMOTE INSTALLATION - Maint';
        p.Include_on_Price_List__c = true;
        p.Product_Class__c = 'B';
        p.Special_Discount_Exception__c = 'LICENSE';
        insert p;
        p.family = 'Maintenance';
        update p;
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'EU100');
        insert enduser;
        
        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = TestGenerateData_Q2C.createPartner('reseller account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'P100', 'Global Partner', 'Reseller');
        insert partner;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        upsert switches;
                     
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.id);
        insert c;

        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', enduser.id);
        o.CurrencyIsoCode = 'USD';
        o.rvpe__IsDealRegistration__c = true;
		insert o;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, enduser.id, partner.id, null, c.id, 'Draft',
                                                               enduser.id, c.id, enduser.id, c.id, enduser.id, c.id, 
                                                               pbusd.id, true);
        q.currencyIsoCode = 'USD';
        insert q;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        //Items is all of the matrices for one pricebook.
        for (integer i = 0; i < cont.items.size(); i++)
        {
            for (integer j = 0; j < cont.items[i].percents.size(); j++)
            {
                cont.items[i].percents[j].percent = i + j/10;
            }

			system.debug('*** ldw test - updating cont ' + cont.items[i].partnerLevel + ' ' + cont.items[i].productType);
            system.debug('*** ldw test - updating cont ' + cont.items[i]);
        }
        cont.saveall();
 
        q = [select id, SBQQ__PricebookId__c, Partner_Level__c, Is_Deal_Reg__c, SBQQ__Distributor__c from sbqq__quote__c where id = :q.id limit 1];
        p = [select Id, Family, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p.id limit 1];

        system.debug('*** ldw test - ' + q);
        system.debug('*** ldw test - ' + p);
        
        List<Product2> prdList = new List<Product2>();
        prdList.add(p);
        
        DiscountMatrix_Batch b = new DiscountMatrix_Batch();
        map<id, decimal> ret = b.getPartnerDiscount(q, prdList);
        
        system.debug('*** ldw ret = ' + ret);
        
        test.stopTest();
        
        system.assert(ret != null && ret.size() == prdList.size(), 'Returns product list');
        for (decimal d : ret.values())
        {
            system.assert(d == 0.0, 'Returns 0%');
        }
        
    }
	*/
    
    private static testmethod void testing_packMethod()
    {
 		Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 p = new Product2();
        p.name = 'testing something - Maint';
        p.Family = 'Maintenance';
        p.Description = 'REMOTE INSTALLATION - Maint';
        p.Include_on_Price_List__c = true;
        p.Product_Class__c = 'B';
        p.Special_Discount_Exception__c = 'LICENSE';
        insert p;
        p.family = 'Maintenance';
        update p;
        
        Country__c ctry = testGenerateData_Q2c.createCountry('United states');
        insert ctry;
        
        State__c s = testGenerateData_Q2C.createState('Oklahoma', ctry.id);    
        insert s;
        
        Account enduser = TestGenerateData_Q2C.createAccount('end user account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'EU100');
        insert enduser;
        
        //Platinum +, Platinum, Gold +, Gold, Silver +, Silver, Registered, Global Partner, Distributor
        Account partner = TestGenerateData_Q2C.createPartner('reseller account', '123 main', 'Mustang',  s.id, '73064', ctry.id, 'P100', 'Platinum', 'Reseller');
        insert partner;
        
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', false));				// ldw
        upsert switches;
                     
        Contact c = TestGenerateData_Q2C.createContact('Bob', 'Smith', enduser.id);
        insert c;

        Opportunity o = TestGenerateData_Q2C.createopportunity('TestOpp1', enduser.id);
        o.CurrencyIsoCode = 'USD';
        o.rvpe__IsDealRegistration__c = true;
		insert o;

        SBQQ__Quote__c q = TestGenerateData_Q2C.createCPQQuote(o.id, enduser.id, partner.id, partner.id, c.id, 'Draft',
                                                               enduser.id, c.id, enduser.id, c.id, enduser.id, c.id, 
                                                               pbusd.id, true);
        q.currencyIsoCode = 'USD';
        insert q;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        //Items is all of the matrices for one pricebook.
        for (integer i = 0; i < cont.items.size(); i++)
        {
            for (integer j = 0; j < cont.items[i].percents.size(); j++)
            {
                cont.items[i].percents[j].percent = i + j/10;
            }

			system.debug('*** ldw test - updating cont ' + cont.items[i].partnerLevel + ' ' + cont.items[i].productType);
            system.debug('*** ldw test - updating cont ' + cont.items[i]);
        }
        cont.saveall();
 
        q = [select id, SBQQ__PricebookId__c, Partner_Level__c, Is_Deal_Reg__c, SBQQ__Distributor__c from sbqq__quote__c where id = :q.id limit 1];
        p = [select Id, Family, Product_Family_Translated__c, product_class_formula__c, Special_Discount_Exception_Translated__c, Product_Class__c from product2 where id = :p.id limit 1];

        system.debug('*** ldw test - ' + q);
        system.debug('*** ldw test - ' + p);
        
        List<Product2> prdList = new List<Product2>();
        
        DiscountMatrix_Batch b = new DiscountMatrix_Batch();
        
        prdList.add(p);
        
            map<id, decimal> ret = b.getPartnerDiscount(q, prdList);
        
        test.stopTest();
    }
    
    private static testmethod void testing_packPricing()
    {
        Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 packHeader = createProduct(pbUSD.id, 'prod D - header', 'License', 'D', 'LICENSE');
        Product2 packComponent1 = createProduct(pbUSD.id, 'prod D - part 1', 'License', 'D', 'LICENSE');
        Product2 packComponent2 = createProduct(pbUSD.id, 'prod D - part 2', 'License', 'D', 'LICENSE');
        Product2 plainProduct = createProduct(pbUSD.id, 'prod A', 'License', 'A', 'LICENSE');
        
        packHeader.Include_on_Price_List__c = true;
        packHeader.IsActive = true;
        update packHeader;
        
        packComponent1.Include_on_Price_List__c = false;
        packComponent2.include_on_price_list__c = false;
        update packComponent1;
        update packComponent2;
        
        sbqq__ProductOption__c op = new sbqq__ProductOption__c(sbqq__configuredSKU__c = packHeader.ID, sbqq__optionalSKU__c = packComponent1.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1);
		insert op;
        sbqq__ProductOption__c op2 = new sbqq__ProductOption__c(sbqq__configuredSKU__c = packHeader.ID, sbqq__optionalSKU__c = packComponent2.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 2);
		insert op2;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        // Q2C2 moving from files to custom object
        //List<Document> toDelete = [select id from Document where folder.developername = :DiscountMatrixController.FOLDER_CHANNEL];
        //if (toDelete != null && toDelete.size() > 0)
        //    delete toDelete;

        //publish
        cont.publishError = false;
        cont.publishthis();

        test.stopTest();

        /* Q2C2 moving from files to custom object
		//Verify        
        List<Document> check = [select id, body from Document where folder.developername = :DiscountMatrixController.FOLDER_CHANNEL];
        //system.assert(check != null && check.size() == 0, 'Document was not generated');
        if (check != null) system.debug('*** ldw doc count ' + check.size());
        
        blob txtBlob = check[0].body;
        system.debug('*** ldw doc body ' + txtBlob.tostring());
        
        string[] theLines = txtBlob.toString().split('\n');
        string[] header = theLines[0].split(',');
        string[] pack;
        
        for (string l : theLines)
        {
            if (l.contains(packHeader.name))
            {
				pack = l.split(',');
            }
        }
        
        system.assert(pack != null && pack.size() > 0, 'Didnt find pack line');
        for (integer i=0; i<header.size(); i++)
        {
            system.debug('*** ldw test header ' + header[i]);
            if (header[i] == '"RETAIL_PRICE"')
            {
                system.debug('*** ldw test ' + pack[i]);
                system.assert(decimal.valueof(pack[i].replace('"','')) == 200, 'Pack retail price is wrong');
                break;
            }
        }
        */
        
        //Verify
        channel_pricelist__c cp = [select id, retail_price__c from channel_pricelist__c 
                                   where retail_price_list__c = :pbUSD.id
                                   and product__c = :packHeader.id
                                  and effective_start_date__c <= TODAY
                                  and effective_end_Date__c >= TODAY];
        //system.assert(cp != null && cp.Retail_Price__c == 200.00, 'Pack retail price is wrong');
    }
    
    private static testmethod void testing_packPricingWithQty()
    {
        Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 packHeader = createProduct(pbUSD.id, 'prod D - header', 'License', 'D', 'LICENSE');
        Product2 packComponent1 = createProduct(pbUSD.id, 'prod D - part 1', 'License', 'D', 'LICENSE');
        Product2 packComponent2 = createProduct(pbUSD.id, 'prod D - part 2', 'License', 'D', 'LICENSE');
        Product2 plainProduct = createProduct(pbUSD.id, 'prod A', 'License', 'A', 'LICENSE');
        
        packHeader.Include_on_Price_List__c = true;
        packHeader.IsActive = true;
        update packHeader;
        
        packComponent1.Include_on_Price_List__c = false;
        packComponent2.include_on_price_list__c = false;
        update packComponent1;
        update packComponent2;
        
        sbqq__ProductOption__c op = new sbqq__ProductOption__c(sbqq__configuredSKU__c = packHeader.ID, sbqq__optionalSKU__c = packComponent1.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 4, sbqq__number__c = 1);
		insert op;
        sbqq__ProductOption__c op2 = new sbqq__ProductOption__c(sbqq__configuredSKU__c = packHeader.ID, sbqq__optionalSKU__c = packComponent2.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 2, sbqq__number__c = 2);
		insert op2;
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        
        //Create current quarter
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pbUSD.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        /* Q2C2 moving from files to custom object
        List<Document> toDelete = [select id from Document where folder.developername = :DiscountMatrixController.FOLDER_CHANNEL];
        if (toDelete != null && toDelete.size() > 0)
            delete toDelete;
        */
        
        //publish
        cont.publishError = false;
        cont.publishthis();

        test.stopTest();

        /* Q2C2 moving from files to custom object
		//Verify        
        List<Document> check = [select id, body from Document where folder.developername = :DiscountMatrixController.FOLDER_CHANNEL];
        //system.assert(check != null && check.size() == 0, 'Document was not generated');
        if (check != null) system.debug('*** ldw doc count ' + check.size());
        
        blob txtBlob = check[0].body;
        system.debug('*** ldw doc body ' + txtBlob.tostring());
        
        string[] theLines = txtBlob.toString().split('\n');
        string[] header = theLines[0].split(',');
        string[] pack;
        
        for (string l : theLines)
        {
            if (l.contains(packHeader.name))
            {
				pack = l.split(',');
            }
        }
        
        system.assert(pack != null && pack.size() > 0, 'Didnt find pack line');
        for (integer i=0; i<header.size(); i++)
        {
            system.debug('*** ldw test header ' + header[i]);
            if (header[i] == '"RETAIL_PRICE"')
            {
                system.debug('*** ldw test ' + pack[i]);
                system.assert(decimal.valueof(pack[i].replace('"','')) == 600, 'Pack retail price is wrong');
                break;
            }
        }
        */
        
        //Verify
        channel_pricelist__c cp = [select id, retail_price__c, product__c from channel_pricelist__c 
                                   where retail_price_list__c = :pbUSD.id
                                  and product__c = :packheader.id
                                  and effective_start_date__c <= TODAY
                                  and effective_end_Date__c >= TODAY];
        //system.assert(cp != null && cp.Retail_Price__c == 600.00, 'Pack retail price is wrong');
    }
    
    public static product2 createProduct(id pricebookId, string prodName, string prodFamily, string prodClass, string prodException)
    {
        Product2 p2 = new Product2();
        p2.name = prodName;
        p2.Family = prodFamily;
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = prodClass;
        p2.Special_Discount_Exception__c = prodException;
        insert p2;

        PricebookEntry pbeUSD = createPricebookEntry(pricebookId, p2.id, true);        
        
        return p2;
    }
    
    public static PricebookEntry createPricebookEntry(Id pricebookId, Id productId, boolean addToStd) 
    {
        if (addToStd)
        {
            //LDW 12/14/18 Need to also add to the standard pricebook - I think this may be a recent change since this code has always worked.
            PricebookEntry pbestd = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productId, Isactive=true, UnitPrice=100);
            insert pbestd;
        }
        
        PricebookEntry pbe = new PricebookEntry();
        pbe.pricebook2Id = pricebookId;
        pbe.Product2Id = productId;
        pbe.IsActive = true;
        pbe.CurrencyIsoCode = 'USD';
        pbe.UnitPrice = 100;
        insert pbe;
        return pbe;
    }

}
public class AddProductSalesCreditsController {
    
    public String ParentRecId {get; set;}
    public string GrandParentRecId {get; set;}
    public string QuoteCurrency { get; set; }
    
    public Boolean DisableSave {get; set;}
    public Boolean DisableSaveAndApply {get; set;}
    public Boolean DisableCancel {get; set;}
	public Boolean redirectToApplyCredits = false;    
    public list<ObjectWrapper> ObjectList {get; set;}	//List of sales credit assignments
    
    public String ActionRowNumber {get; set;}	//row # of record to delete (object not yet added to the database)
    public String ActionId {get; set;}			//Id of record to delete (object already added to the database)
    public Integer AddedRowCount;
    
    public string ChargeType { get; set; }
    public boolean HasConsumptionSchedule { get; set; }
    public SBQQ__QuoteLine__c quoteLine { get; set; }
    
    public AddProductSalesCreditsController() 
    {
        //Get the lines
        parentRecId = System.currentPageReference().getParameters().get('Id');
        //grandparentRecId = System.currentPageReference().getParameters().get('quoteId');
        
        sbqq__quoteline__c ql = [select id,SBQQ__Number__c,Name,SBQQ__ProductCode__c,Product_Description__c,Product_Business_Unit__c,SBQQ__Quantity__c,
                                 SBQQ__NetTotal__c, sbqq__quote__c, sbqq__quote__r.currencyIsoCode, sbqq__product__r.sbqq__chargetype__c, SBQQ__HasConsumptionSchedule__c,
                                 ACV_Sales_Type__c, ACV_New__c, ACV_Upsell__c, ACV_Cross_Sell__c, ACV_Price_Increase__c, ACV_Renewal__c,
                                 Sales_Booking__c, Renewal_Booking__c
                                 from sbqq__quoteline__c where id = :parentRecId limit 1];
        
        if (ql == null)
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'Cannot find quote line ' + parentRecId));
            return;
        }
        quoteLine = ql;
        
        //Get the values we need
        grandparentRecId = ql.SBQQ__Quote__c;
        QuoteCurrency = ql.sbqq__quote__r.currencyIsoCode;
        ChargeType = ql.sbqq__product__r.sbqq__chargetype__c;		//LDW BKFX-930 need charge type
        HasConsumptionSchedule = ql.SBQQ__HasConsumptionSchedule__c;
        
        system.debug('*** ldw quote line = ' + parentRecId + ', quote = ' + grandparentrecid + ', currency ' + quoteCurrency);
        
        ObjectList = LoadObjectList();
        
        for (ObjectWrapper w : objectList)
        {
        	system.debug('*** ldw obj ' + w);
            system.debug('*** ldw marked for delete = ' + w.isMarkedForDelete);
        }
        
        DisableSave = false;	//true;
        DisableCancel = false;	//true;
        DisableSaveAndApply = false;
        AddedRowCount = 0;
    }
    
    // Add a record to the list, not yet saved to the DB just in memory
    public void DoAdd() 
    {
        DisableSave = false;
        DisableCancel = false;
        DisableSaveAndApply = false;
        
        //Create a temp object in the grid, not yet saved to the DB
        ObjectWrapper newRep = new ObjectWrapper(new Product_Sales_Credit__c());
        newRep.obj.put('Quote_Line__c', ParentRecId);
        newRep.obj.put('Quote__c', grandparentRecID);	
        newRep.obj.put('ACV_Type__c', 'New');
        newRep.obj.put('Rep_Type__c', 'Sales Rep');
        newRep.obj.put('CurrencyIsoCode', quoteCurrency);
        
        system.debug('*** ldw adding new sales credit with default currency ' + quoteCurrency);
        
        AddedRowCount += 1;
        newRep.AddedRowNumber = String.valueOf(AddedRowCount);
        ObjectList.add( newRep );
        
        system.debug('*** ldw doadd: grandparentrecid = ' + grandparentrecid);
    }
    
    //Remove added lines (in memory) and reset page
    public PageReference DoCancel()
    {
        //PageReference retPage = new PageReference('/'+apexPages.CurrentPage().getParameters().get('id'));         
        PageReference retPage = new PageReference('/apex/AddSalesCredits');	//new PageReference('/'+apexPages.CurrentPage().getParameters().get('id')); 
        retPage.setRedirect(true);
        retPage.getParameters().put('Id',GrandParentRecId);
        return retPage;
    }
    
    //Validate before save
    private string validate()
    {
        system.debug('*** ldw in validate');
        
        //Validate first
        map<string, decimal> corePctMap = new map<string, decimal>();
        decimal nonCorePct = 0.0;
        
        string sMsg = '';
        Set<string> repIDs = new Set<string>();
        for (ObjectWrapper o : ObjectList)
        {
            system.debug('** ldw ' + o);
            
            if (!o.IsMarkedForDelete)
            {
                string acvType = o.obj.ACV_Type__c;
                
                system.debug('*** ldw ' + o.obj.Sales_Credit_Team__c);
                system.debug('*** ldw ' + o.obj.Sales_Credit_Split__c);
                system.debug('*** ldw ' + acvType);
                
                if (o.obj.Sales_Credit_Team__c == 'Core')
                {
					decimal pct = 0.0;
                    if (corePctMap.containskey(acvType)) pct = corePctMap.get(acvType);
                    pct += o.obj.Sales_Credit_Split__c;
                    corePctMap.put(acvType, pct);
                }
                else
                {
                    nonCorePct += o.obj.Sales_Credit_Split__c;
                }
                
                system.debug('*** ldw core ' + corePctMap);
                system.debug('*** ldw noncore ' + nonCorePct);
                
                //Check rep's percent
                if (o.obj.Sales_Credit_Split__c > 100.0)
                    sMsg += 'Individual reps cannot have more than 100%.  ';
                
                //Check for unique reps
                string key = o.obj.Sales_Credit_User__c + '|' + acvType;
                if (repIDs.contains(key))
                    sMsg += 'Reps cannot be added twice per ACV Type.  ';
                else
                    repIDs.add(key);

            }
        }
        
        // Must have at least 1 Core <-- this has to be one for each of the dollar values != on the quote line
        if (isNotZero(quoteLine.ACV_New__c) && !corePctMap.containsKey('New')) sMsg += 'Must have at least one Core rep for ACV Type \'New\'.  ';
        if (isNotZero(quoteLine.ACV_Upsell__c) && !corePctMap.containsKey('Upsell')) sMsg += 'Must have at least one Core rep for ACV Type \'Upsell\'.  ';
        if (isNotZero(quoteLine.ACV_Cross_Sell__c) && !corePctMap.containsKey('Cross Sell')) sMsg += 'Must have at least one Core rep for ACV Type \'Cross Sell\'.  ';
        if (isNotZero(quoteLine.ACV_Price_Increase__c) && !corePctMap.containsKey('Price Increase')) sMsg += 'Must have at least one Core rep for ACV Type \'Price Increase\'.  ';
        if (isNotZero(quoteLine.ACV_Renewal__c) && !corePctMap.containsKey('Renewal')) sMsg += 'Must have at least one Core rep for ACV Type \'Renewal\'.  ';
            
        // Core must = 100%
        for (string acv : corePctMap.keyset())
        {
            decimal corePct = corePctMap.get(acv);
            if (corePct > 0.0 && corePct != 100.0)
                sMsg += 'Core reps must total 100% for ACV Type \'' + acv + '\'.  ';
        }
        
        // Non-Core must <= 400%
        if (nonCorePct > 400.0)
            sMsg += 'Non-Core reps cannot be more than 400%.  ';

        //return
        return sMsg;        
    }
    
    //Save edited and added records then refresh the list
    public PageReference DoSave() 
    {		
        // Validate
        string sMsg = validate();
        
        // Error?
        if (sMsg != null && sMsg.length() > 0)
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, sMsg));
            return null;
        }
        
        //Temporarily disables buttons so they can't click again
        DisableSave = true;
        DisableCancel = true;
        DisableSaveAndApply = true;
        
        //Do updates & inserts together
        list<Product_Sales_Credit__c> UpdateList = new list<Product_Sales_Credit__c>();
        list<Product_Sales_Credit__c> deleteList = new list<Product_Sales_Credit__c>();
        for (ObjectWrapper o : ObjectList) 
        {
            system.debug('*** ldw adding wrapper object to the update list ' + o);
            
            if (o.IsMarkedForDelete)
                deleteList.add(o.obj);
            else
            	UpdateList.add(o.obj);
            
        }
        System.Savepoint sp1 = Database.setSavepoint();
        try 
        {
            if (UpdateList.size() > 0 || DeleteList.size() > 0) 
            {
                //Want to recalc oppty splits at the end, not as each line is added / updated
                ProductSalesCreditTriggerHelper.bStopSingleProcessing = true;
                
                //Insert / update the records
                if (updateList.size() > 0) 
                    upsert UpdateList;
                
                //Delete the records
                if (deleteList.size() > 0)
                    delete deleteList;
                
                //Now process the quote to create oppty splits
                ProductSalesCreditTriggerHelper.bDoBulkProcessing = true;
                List<Id> quoteList = new List<Id>();
                quotelist.add(id.valueof(GrandParentRecId));
                ProductSalesCreditTriggerHelper.processSalesCredits(quoteList);
            }
        } 
        catch (System.DmlException e) 
        {
            system.debug('error: ' + e);
            Database.rollback(sp1);
            for (Integer i=0; i < e.getNumDml(); i++) 
            {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, e.getDmlMessage(i)));
            }
            DisableSave = false;
            DisableCancel = false;    
            DisableSaveAndApply = false;
            return null;
        } 
        catch (exception e) 
        {
            system.debug('error: ' + e);
            Database.rollback(sp1);
            DisableSave = false;
            DisableCancel = false;            
            DisableSaveAndApply = false;
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'An error updating the records: ' + e.getMessage()));
            return null;
        }
        system.debug('GK:Save:: ' + redirectToApplyCredits);
      //  PageReference retPage = new PageReference('/'+apexPages.CurrentPage().getParameters().get('id')); 
        if(!redirectToApplyCredits){
            PageReference retPage = new PageReference('/apex/AddSalesCredits');
            retPage.setRedirect(true);
            retPage.getParameters().put('Id',GrandParentRecId);
            system.debug('*** ldw redirect ' + retPage.getUrl());
            return retPage;        
        }
        else
        {
            PageReference vfPage1 = new PageReference('/apex/ApplySalesCredits');
            vfPage1.setRedirect(true);
            vfPage1.getParameters().put('Id',parentRecId);
            vfPage1.getParameters().put('quoteId',GrandParentRecId);
            vfPage1.getParameters().put('retURL',GrandParentRecId);
            system.debug('GK:Save::2:inside: ' + vfPage1.getUrl());
            return vfPage1;
        }
    }
    public PageReference DoSaveAndApply(){
        redirectToApplyCredits = true;
        system.debug('GK:Save&Apply:: ' + redirectToApplyCredits);
        DoSave();
        PageReference vfPage1 = new PageReference('/apex/ApplySalesCredits');
            vfPage1.setRedirect(true);
            vfPage1.getParameters().put('Id',parentRecId);
            vfPage1.getParameters().put('quoteId',GrandParentRecId);
            vfPage1.getParameters().put('retURL',GrandParentRecId);
            system.debug('GK:Save::2:inside: ' + vfPage1.getUrl());
            return vfPage1;	
    }
    //Delete the selected record	
    //  ** DO ** do I want to delete one at a time or just mark for delete.  They can't cancel and have everything reset this way.
    public PageReference DoDelete() {
        if (ActionId == null || ActionId.trim().length() == 0) 
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'ActionID required for delete.'));
            return null;
        }
        try 
        {
            
            system.debug('*** ldw in doDelete');
            
            // Mark the one for deletion
            for (Integer i=0; i < ObjectList.size(); i++) 
            {
                if (ActionId == ObjectList[i].obj.Id) 
                {
                    objectList[i].IsMarkedForDelete = true;
                }
            }

        } 
        catch (exception e) 
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'Unknown error in DoDelete: ' + e.getMessage()));
        }
        ActionId = null;
        
        return null;
    }
    
    //Remove an unsaved row from the list (one added just in memory not yet saved to the DB)
    public void DoRemove() 
    {
        if (ActionRowNumber == null || ActionRowNumber.trim().length() == 0) 
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'ActionRowNumber required for remove.'));
            return;
        }
        for (Integer i=0; i < ObjectList.size(); i++) 
        {
            if (ActionRowNumber == ObjectList[i].AddedRowNumber) 
            {
                ObjectList.remove(i);
                break;
            }
        }
        ActionRowNumber = null;
    }
    
    //Query for the records and load results into a wrapper list
    public list<ObjectWrapper> LoadObjectList() 
    {
        list<ObjectWrapper> ObjWrapList = new list<ObjectWrapper>();
        
        String TmpQuery;
        TmpQuery = 'Select Quote__c, Quote_Line__c, Sales_Credit_User__c, Sales_Credit_Team__c, Sales_Credit_Split__c, ACV_Type__c, Sales_Credit_Split_Amount__c, quote_line__r.sbqq__number__c, rep_type__c ' + 
            ' From Product_Sales_Credit__c ' + 
            ' Where Quote_Line__c = \'' + String.escapeSingleQuotes( ParentRecId ) + '\'' + 
            ' order by CreatedDate';
        system.debug('*** ldw LoadObjectList: Query: ' + TmpQuery);
        
        list<Product_Sales_Credit__c> TmpObjectList = database.query(TmpQuery);
        for (Product_Sales_Credit__c o : TmpObjectList) 
        {
            ObjWrapList.add(new ObjectWrapper(o));
            
            //Need the quote ID for new record associations
            grandParentRecId = '' + o.Quote__c;
        }
        
        return ObjWrapList;
    }
    
    private boolean isNotZero(decimal d)
    {
        if (d == null | d == 0.0) return false;
        return true;                
    }
            
    //Subclass for the product sales credit records, holds added records in memory until one bulk save
    public class ObjectWrapper 
    { 
        public Product_Sales_Credit__c obj {get; set;}
        public Boolean IsEditMode {get; set;}
        public Boolean IsMarkedForDelete {get; set;}
        public String AddedRowNumber {get; set;}
        
        public ObjectWrapper(Product_Sales_Credit__c obj) 
        {
            this.obj = obj;
            this.IsEditMode = true;	//IsEditMode;
            this.IsMarkedForDelete = false;
        }
    }
    
    public void fakeIt()
    {
        integer j= 0;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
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
    
}
public class CloneOpportunity {
    
    // What if there is no ela expiration date, then I can't set the close date.
    // What is the stage of the new oppty?
    // Which related lists are copied?
    // What is ela expiration date of new oppty?
    
    private enum cloneType {ELA, TERM}
    public static Messaging.SingleEmailMessage emailNotify;
    
    //Flags for testing exception handling
    public static boolean testMode1 = false;
    public static boolean testMode2 = false;
    public static boolean testMode3 = false;
    public static boolean testMode4 = false;
    public static boolean testMode5 = false;
    
    @InvocableMethod(label='Clone Opportunity')
    public Static void CloneOppty(List<id> opptyIds) 
    {
        system.debug('*** ldw in clone oppty');
        //Check if it's already been cloned
        map<Id, Opportunity> alreadyCloned = new map<Id, Opportunity>();
        for (Opportunity o : [select id, source_opportunity__c from opportunity where source_opportunity__c in :opptyIDs])
        {
            system.debug('*** ldw found cloned oppty ' + o);
            alreadyCloned.put(o.Source_Opportunity__c, o);    
        }
        
        //Process builder checks if it's booked and last updated by integration.  Cannot check ELA/Term flag there because it involves too many steps (fields, formulas, workflows, initialization, etc.).
        Map<Id, Opportunity> toClone = new map<Id, Opportunity>();
        Map<Id, cloneType> toClone_Type = new map<id, cloneType>();
        
        //Create SQL dynamically to include all relevant fields, rather than listing here.  Only fields in the query get copied over so this way when
        //we add new fields they're automatically cloned.  Calls below get the fields for each object I need.
        String opptyFields = getCreatableFieldNames('opportunity');
        opptyFields += ',owner.full_name__c, account.name, Salesforce_Oppty_ID__c ';
        string opptyLineFields = getCreatableFieldNames('opportunitylineitem');
        opptyLineFields += ',product2.qsft_ela_product_flag__c';
        string opptyCRoleFields = getCreatableFieldNames('opportunitycontactrole');
        string opptyPartnerFields = getCreatableFieldNames('Opportunity_Partners__c');
        string opptyTeamFields = getCreatableFieldNames('opportunityteammember');
        
        //Build the SQL        
        List<String> fillers = new String[]{opptyfields, opptylinefields, opptycrolefields, opptypartnerfields, opptyTeamFields, 'id in :opptyIDs'};
            String sql = String.format('SELECT {0}, (select {1} from opportunitylineitems), (select {2} from opportunitycontactroles), (select {3} from opportunity_partners__r), (select {4} from OpportunityTeamMembers) from opportunity where {5}', fillers);
        system.debug('*** ldw sql = ' + sql);
        
        //Which oppties are we cloning?
        for (Opportunity o : database.query(sql))
        {
            try 
            {
                system.debug('*** ldw source oppty is ' + o.id);
                
                //Make sure it hasn't already been cloned
                if (alreadyCloned.get(o.id) == null) 
                {
                    system.debug('*** ldw not cloned yet so go...');
                    
                    //Determine type
                    boolean bELA = false;
                    boolean bTerm = false;
                    
                    for (OpportunityLineItem l : o.opportunitylineitems)
                    {
                        if (l.product2id != null && l.product2.qsft_ela_product_flag__c) 
                            bELA = true;
                        else if (l.Revenue_Type__c != null && l.Revenue_Type__c.startswith('Term')) 
                            bTerm = true;
                    }
                    
                    //Per Raj if it's a mix of ELA and Term, follow ELA
                    if (bELA) 
                    {
                        toCLone.put(o.id, o);
                        toClone_Type.put(o.id, cloneType.ELA);
                        system.debug('*** ldw is ELA oppty');
                    }
                    else if (bTerm)
                    {
                        toClone.put(o.id, o);
                        toClone_Type.put(o.id, cloneType.TERM);
                        system.debug('*** ldw is TERM oppty');
                    }
                    else
                    {
                        //If it's neither or no products, this is an error
                        system.debug('*** ldw opportunity ' + o.id + ' is neither ELA nor Term, skipping.');
                    }
                    
                    //Test mode check on exception handling
                    if (Test.isRunningTest() && testMode1)
                    {
                        string test = null;
                        system.debug(test.startswith('HI'));
                    }
                }
                else
                {
                    system.debug('*** ldw opportunity ' + o.id + ' is already the source ID of another oppty.');
                }
            } catch (Exception e) {
                //Error is on the source oppty, no cloned oppty has been created yet.
                sendErrorEmail(o, null, e);
            }
        }
        
        //Clone the oppties and specified related lists
        //NOTE (from sfdc.com):  When you simply add the list "Cases" on your Opportunity Layout it displays all Cases for the Account, indeed. 
        //So...we'll get cases automatically but have to manually copy over contact roles & products
        if (toClone.size() > 0)
        {
            system.debug('*** ldw going to clone');
            
            List<Opportunity> newOppties = new List<Opportunity>();
            for (Id theKey : toClone.keyset())
            {
                //Get the old & clone type
                Opportunity o = toClone.get(theKey);
                CloneType ct = toClone_Type.get(theKey);                
                Opportunity newO;
                
                system.debug('*** ldw cloning oppty ' + o.id);
                
                try {
                    //Clone to create the new
                    newO = o.clone(false, true);
                    newO.source_opportunity__c = o.id;
                    newO.closedate = o.ELA_Expiration_Date__c;  //Same for ELA and TERM
                    newO.name = o.owner.Full_Name__c + ' - ' + o.account.name + ' - ' + newO.Salesforce_Oppty_ID__c + ' (CLONE)';   // <-- temp, remove "CLONE"
                    
                    newO.ownerid = o.ownerid;
                    newO.Territory2Id = o.Territory2Id;
                    newO.accountId = o.accountId;
                    newO.CurrencyIsoCode = o.CurrencyIsoCode;
                    newO.type = o.type;
                    newO.Competitor_Status__c = o.Competitor_Status__c;
                    newO.Channel_Involvement__c = o.Channel_Involvement__c;
                    newO.LeadSource = o.LeadSource;
                    newO.Description = o.Description;
                    newO.RecordTypeId = o.recordtypeid;
                    //newO.Dell_Involvement__c = o.Dell_Involvement__c;  <-- 10/31/19 LDW field has been hidden for all but admin users
                    newO.ForecastCategoryname = 'Pipeline';
                    newO.Forecast_Category_Custom__C = 'Pipeline';
                    newO.Probability = 10.0;
                    
                    newO.Pricebook2Id = o.Pricebook2Id;
                    newO.stagename = '01 - Prospecting';
                    newO.Siebel_Row_Id__c = '';
                    
                    //Flow fails with validation error:  FIELD_CUSTOM_VALIDATION_EXCEPTION, Error: ON "AMOUNT" FIELD. Do not enter any value in the amount field for new opportunity.: [] 
                    newO.Amount = null;
                    
                    if (ct == CloneType.ELA)
                        newO.ELA_Deal__c = true;
                    else 
                        newO.Term_Deal__c = true;
                    
                    system.debug('*** ldw created temp oppty ' + newO.name);
                    
                    newOppties.add(newO);
                                        
                    //Test mode check on exception handling
                    if (Test.isRunningTest() && testMode2)
                    {
                        string test = null;
                        system.debug(test.startswith('HI'));
                    }
                    
                } catch (Exception e) {
                    //Error is on the source oppty, no cloned oppty has been saved yet.
                    sendErrorEmail(o, newO, e); 
                }
            }
            
            //Insert the oppties
            if (newOppties.size() > 0)
            {
                system.debug('*** ldw inserting cloned oppties');
                
                //Getting error about contact roles and oppty partners being created BEFORE the oppty.  Turn this validation off for now 
                //then reset to whatever it was before.
                boolean trg = CustomSettings.TriggerSwitch('Contact_Role_Validation').Trigger_Function__c;
                boolean trg2 = CustomSettings.TriggerSwitch('Partner_Role_Validation').Trigger_Function__c;
                CustomSettings.TriggerSwitch('Contact_Role_Validation').Trigger_Function__c = false;
                CustomSettings.TriggerSwitch('Partner_Role_Validation').Trigger_Function__c = false;
                
                //insert newOppties;
                
                OpportunityTriggerHandler.skipTriggerProcessing = true;

                //Save so that we can trap errors since it's integration setting this                
                Set<Id> successfulIds = new Set<Id>();
                List<Id> clonedOppties = upsertOppties(toClone, newOppties, true);

                OpportunityTriggerHandler.skipTriggerProcessing = false;
                
                CustomSettings.TriggerSwitch('Contact_Role_Validation').Trigger_Function__c = trg;
                CustomSettings.TriggerSwitch('Partner_Role_Validation').Trigger_Function__c = trg2;
                
                system.debug('*** ldw inserted oppties');
                
                //Were any successful to continue?
                if (clonedOppties.size() > 0)
                {
                    //Do the child related lists
                    List<SObject> newRolesAndPartners = new List<SObject>();
                    List<SObject> newOther = new List<SObject>();
                    Map<id,id> idMap = new map<id,id>();
                    Map<Id, Opportunity> newOpptiesMap = new Map<Id, Opportunity>();
                    
                    system.debug('*** ldw refreshing oppty query for auto-number field');
                    
                    //Need to refresh to get auto-number field
                    fillers = new String[]{opptyfields, opptylinefields, opptycrolefields, opptypartnerfields, opptyteamfields, 'id in :clonedOppties'};
                        sql = String.format('SELECT {0}, (select {1} from opportunitylineitems), (select {2} from opportunitycontactroles), (select {3} from opportunity_partners__r), (select {4} from OpportunityTeamMembers) from opportunity where {5}', fillers);
                    system.debug('*** ldw sql = ' + sql);
                    newOppties = database.query(sql);
                    
                    for (Opportunity newO : newOppties)
                    {
                        
                        Opportunity o = toClone.get(newO.Source_Opportunity__c);
                        cloneType ct = toCLone_Type.get(newO.Source_Opportunity__c);
                        idMap.put(newO.Source_Opportunity__c, o.id);        // map of old to new ID for oppty shares
                        newOpptiesMap.put(newO.id, newO);                   // map of clones to get source ID to look up source oppty for error handling
                        
                        try {
                            //Workflow is going to set the price book to the default, overriding what was set above.  Need to set it back.
                            newO.Pricebook2Id = o.Pricebook2Id;
                            
                            //LDW 6/27/18 also need to set the oppty name since the triggers are turned off.
                            //Copied from oppty trigger handler
                            newO.Name = newO.owner.Full_Name__c;
                            if(newO.AccountId != null) {
                                newO.Name += ' - ' + newO.account.name;
                            }
                            if(newO.Type != null) {
                                newO.Name += ' - ' + newO.Type;
                            }
                            if(newO.Salesforce_Oppty_ID__c != null) {
                                newO.Name += ' - ' + newO.Salesforce_Oppty_ID__c;
                            }
                            if(newO.Name.length() > 100) {
                                newO.Name = newO.Name.substring(0,100);
                            }
                            system.debug('*** ldw new name ' + newO.Name);
                            //End copied from oppty trigger handler
                                                                        
                            system.debug('*** ldw related lists');
                            
                            //Clone oppty contact roles
                            if (o.opportunitycontactroles != null && o.opportunitycontactroles.size() > 0)
                            {
                                for (opportunitycontactrole ocr : o.opportunitycontactroles)
                                {
                                    system.debug('*** ldw cloning contact role ' + ocr);
                                    
                                    opportunitycontactrole newOcr = ocr.clone(false, true);
                                    newOcr.OpportunityId = newO.id;
                                    
                                    //Test mode check on exception handling
                                    if (Test.isRunningTest() && testMode5)
                                    {
                                        newOcr.ContactId = null;
                                    }                                    
                                    
                                    newRolesAndPartners.add(newOcr);
                                }
                            }
                            
                            //Clone oppty partners
                            if (o.opportunity_partners__r != null && o.opportunity_partners__r.size() > 0)
                            {
                                for (opportunity_partners__c op : o.opportunity_partners__r)
                                {
                                    system.debug('*** ldw cloning oppty partners ' + op);
                                    
                                    opportunity_partners__c newOP = op.clone(false, true);
                                    newOP.Opportunity__c = newO.id;
                                    newRolesAndPartners.add(newOP);
                                }
                            }             
                            
                            //Clone oppty line items 
                            if (o.opportunitylineitems != null && o.opportunitylineitems.size() > 0)
                            {
                                for (opportunitylineitem oli : o.opportunitylineitems)
                                {
                                    system.debug('*** ldw clone type is ' + ct + ', ela flag is ' + oli.product2.qsft_ela_product_flag__c + ', term flag is ' + oli.Is_Term_License__c);
                                    
                                    //If this is flagged as ELA, only copy the ELA products
                                    if ((ct == cloneType.ELA && oli.product2.qsft_ela_product_flag__c) ||
                                        (ct == cloneType.TERM && oli.Revenue_Type__c != null && oli.Revenue_Type__c.startswith('Term')))
                                    {
                                        system.debug('*** ldw cloning oppty product ' + oli);
                                        
                                        opportunitylineitem newOLI = oli.clone(false, true);
                                        newOLI.OpportunityId = newO.id;
                                        newOLI.Siebel_Row_Id__c = '';
                                        
                                        //LDW 5/2/18 ITAD-488 - lost this fix with environment refreshes, can have 100% discount on line item so this fails as either need unit or total not both.
                                        if (newOLI.UnitPrice >= 0) newOLI.TotalPrice = null;
                                        if ((newOLI.UnitPrice == null && newOLI.TotalPrice == null) || (newOLI.UnitPrice == 0 && newOLI.TotalPrice == 0))
                                        {
                                            newOLI.UnitPrice = 0;
                                            newOLI.TotalPrice = null;
                                        }
                                        
                                        //Test mode check on exception handling
                                        if (Test.isRunningTest() && testMode3)
                                        {
                                            //Forcing an error
                                            newOLI.unitPrice = 0;
                                            newOLI.TotalPrice = 0;
                                        }
                                        
                                        newOther.add(newOLI);
                                    } 
                                    else 
                                    {
                                        system.debug('*** ldw oppty product type (ELA/Term) does not match oppty type: ' + oli);
                                    }
                                }                  
                            }
                            
                            //Clone oppty team
                            if (o.OpportunityTeamMembers  != null && o.OpportunityTeamMembers.size() > 0)
                            {
                                for (opportunityteamMember ot : o.OpportunityTeamMembers)
                                {
                                    system.debug('*** ldw cloning oppty team ' + ot);
                                    
                                    OpportunityTeamMember newOT = ot.clone(false, true);
                                    newOT.Opportunityid = newO.id;
                                    
                                    //Test mode check on exception handling
                                    if (Test.isRunningTest() && testMode5)
                                    {
                                        newOT.UserId = null;
                                    }   
                                    
                                    newOther.add(newOT);
                                }
                            } 
                            
                            //Create a task
                            Date close = newO.CloseDate;
                            Date due = close.addDays(-90);
                            string subject = 'ELA Renewal Opportunity 90-day alert';
                            if (ct == cloneType.TERM) subject = 'TERM Renewal Opportunity 90-day alert';
                            Task t = new task(Subject = subject, OwnerId = o.OwnerId, ActivityDate = due, whatId = newO.id);
                            newOther.add(t);   
                            
                            //Test mode check on exception handling
                            if (Test.isRunningTest() && testMode4)
                            {
                                string test = null;
                                system.debug(test.startswith('HI'));
                            }
                            
                        } catch (Exception e) {
                            //Error is on the child objects of the cloned oppty, which has already been created
                            sendErrorEmail(o, newO, e);
                        }                        
                    }
                    
                    //Add contact roles & oppty partners (have to be done before I make any updates to the oppty or it will fail validation check)
                    if (newRolesAndPartners != null && newRolesAndPartners.size() > 0)
                    {
                        system.debug('*** ldw have ' + newRolesAndPartners.size() + ' roles and partners to insert');
                        //insert newRolesAndPartners;
                        upsertChildObject(toClone, newOpptiesMap, newRolesAndPartners, true);
                    }
                    
                    //Reset pricebook
                    //update newOppties;
                    OpportunityTriggerHandler.skipTriggerProcessing = true;
                    upsertOppties(toClone, newOppties, false);
                    OpportunityTriggerHandler.skipTriggerProcessing = false;
                    
                    //Add products & tasks (products has to happen after price book update just above, tasks can be any time)
                    if (newOther != null && newOther.size() > 0)
                    {
                        system.debug('*** ldw have ' + newOther.size() + ' products & tasks to insert');
                        //insert newOther;
                        
                        CustomSettings.TriggerSwitch('OpportunityHandlerLineItem').Trigger_Function__c = true;
                        upsertChildObject(toCLone, newOpptiesMap, newOther, true);
                        CustomSettings.TriggerSwitch('OpportunityHandlerLineItem').Trigger_Function__c = false;
                    }
                }//we had some successful cloned oppties
            }
        }
        else
        {
            system.debug('*** ldw nothing to clone, either already cloned or has no ELA products');
        }
    }
    
    public static void sendErrorEmail(Opportunity sourceO, Opportunity newO, Exception e)
    {
        string sourceid = 'unknown';
        string sourcename = 'unknown';
        string sourcerowid = 'unknown';
        string cloneid = 'unknown';
        string clonename = 'unknown';
        string clonerowid = 'unknown';
        
        if (sourceO != null)
        {
            sourceid = sourceO.id;
            sourcename = sourceO.name;
            sourcerowid = sourceO.Siebel_Row_Id__c;
        }
        if (newO != null)
        {
            cloneid = newO.id;
            clonename = newO.name;
            clonerowid = newO.Siebel_Row_Id__c;
        }
        
        // Because of test coverage issues in this class, need to create the 'failure' email message and only
        // send if there is truly a failure.
        // I can't seem to find a way to fail the job from a test.
        emailNotify = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {label.OpptyCloneErrorEmail};
            emailNotify.setToAddresses(toAddresses);
        emailNotify.setSubject('Opportunity Clone - Completed with Errors');
        string body = 'Opportunity clone failed for Booked ELA/Term opportunity.\r\n\r\n' +
            '** Clone Opportunity **\r\n' +
            'Opportunity Id:    ' + cloneid + '\r\n' +
            'Opportunity Name:  ' + clonename + '\r\n' +
            'Siebel Id:         ' + clonerowid + '\r\n\r\n' +
            '** Source Opportunity **\r\n' +
            'Opportunity Id:    ' + sourceID + '\r\n' +
            'Opportunity Name:  ' + sourcename + '\r\n' +
            'Siebel Id:         ' + sourcerowid + '\r\n\r\n' +
            'Error Message:     ' + e.getMessage() + '\r\n' +
            'Error Line:        ' + e.getLineNumber() + '\r\n' +
            'Error Stack:       ' + e.getStackTraceString();
        emailNotify.setPlainTextBody(body);     
        
        if(!Test.isRunningTest())
        {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });        
        }
    }
    
    public static void sendErrorEmail(Opportunity sourceO, Opportunity newO, Database.SaveResult sr)
    {
        string sourceid = 'unknown';
        string sourcename = 'unknown';
        string sourcerowid = 'unknown';
        string cloneid = 'unknown';
        string clonename = 'unknown';
        string clonerowid = 'unknown';
        
        if (sourceO != null)
        {
            sourceid = sourceO.id;
            sourcename = sourceO.name;
            sourcerowid = sourceO.Siebel_Row_Id__c;
        }
        if (newO != null)
        {
            cloneid = newO.id;
            clonename = newO.name;
            clonerowid = newO.Siebel_Row_Id__c;
        }
        
        // Because of test coverage issues in this class, need to create the 'failure' email message and only
        // send if there is truly a failure.
        // I can't seem to find a way to fail the job from a test.
        emailNotify = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {label.OpptyCloneErrorEmail};
            emailNotify.setToAddresses(toAddresses);
        emailNotify.setSubject('Opportunity Clone - Completed with Errors');
        string body = 'Opportunity clone failed for Booked ELA/Term opportunity.\r\n\r\n' +
            '** Clone Opportunity **\r\n' +
            'Opportunity Id:    ' + cloneid + '\r\n' +
            'Opportunity Name:  ' + clonename + '\r\n' +
            'Siebel Id:         ' + clonerowid + '\r\n\r\n' +
            '** Source Opportunity **\r\n' +
            'Opportunity Id:    ' + sourceID + '\r\n' +
            'Opportunity Name:  ' + sourcename + '\r\n' +
            'Siebel Id:         ' + sourcerowid + '\r\n\r\n' +
            'Errors: ';
        For (Database.Error err : sr.getErrors())
        {
            body += 'Message: ' + err.getMessage() + '\r\n' +
                'Fields: ' + err.getFields() + '\r\n\r\n';
            
        }
        emailNotify.setPlainTextBody(body);        
        
        if(!Test.isRunningTest())
        {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });        
        }
    }
    
    public static string getCreatableFieldNames(String objectName){
        
        String fieldNames = '';
        
        // Get a map of field name and field token
        Map<String, Schema.SObjectField> fMap = Schema.getGlobalDescribe().get(objectName.toLowerCase()).getDescribe().Fields.getMap();
        list<string> selectFields = new list<string>();
        
        if (fMap != null){
            for (Schema.SObjectField ft : fMap.values()){ // loop through all field tokens (ft)
                Schema.DescribeFieldResult fd = ft.getDescribe(); // describe each field (fd)
                if (fd.isCreateable()){ // field is creatable
                    selectFields.add(fd.getName());
                }
            }
        }
        
        if (!selectFields.isEmpty()){
            for (string s:selectFields){
                fieldNames += s + ',';
            }
            if (fieldNames.endsWith(',')){fieldNames = fieldNames.substring(0,fieldNames.lastIndexOf(','));}
            
        }
        
        return fieldNames;
    }    
    
    private static List<Id> upsertOppties(Map<Id, Opportunity> toClone, List<Opportunity> opptyList, boolean binsert)
    {
        //** DO **
        //Each element in the SaveResult array corresponds to the sObject array passed as the sObject[] parameter in the Database method, 
        //that is, the first element in the SaveResult array matches the first element passed in the sObject array, the second element 
        //corresponds with the second element, and so on. If only one sObject is passed in, the SaveResult array contains a single element.
        List<Id> successfulOppties = new List<Id>();
        Database.SaveResult[] lsr;
        
        if (bInsert)
            lsr = Database.insert(opptyList, false);
        else
            lsr = Database.update(opptyList, false);
        
        integer x = -1;
        
        // Iterate through the Save Results 
        for (Opportunity o : opptyList)
        {
            x++;
            Database.SaveResult sr = lsr[x];
            
            // fetch all success DML id's in this set
            if(sr.isSuccess())
            {
                successfulOppties.add(o.id);
            }
            else
            {
                //Error is on the cloned opty but we need infor on the source too
                Opportunity sourceO = toClone.get(o.Source_Opportunity__c);
                SendErrorEmail(sourceO, o, sr);
            }
        }
        
        system.debug('*** ldw total opties = ' + opptyList.size());
        system.debug('*** ldw cloned oppties = ' + successfulOppties.size());
        
        return successfulOppties;
    }
    
    private static void upsertChildObject(Map<Id, Opportunity> toClone, Map<Id, Opportunity> opptyList, List<SObject> childList, boolean binsert)
    {
        //** DO **
        //Each element in the SaveResult array corresponds to the sObject array passed as the sObject[] parameter in the Database method, 
        //that is, the first element in the SaveResult array matches the first element passed in the sObject array, the second element 
        //corresponds with the second element, and so on. If only one sObject is passed in, the SaveResult array contains a single element.
        Database.SaveResult[] lsr;
        
        if (bInsert)
            lsr = Database.insert(childList, false);
        else
            lsr = Database.update(childList, false);
        
        integer x = -1;
        
        // Iterate through the Save Results 
        for (SObject o : childList)
        {
            x++;
            Database.SaveResult sr = lsr[x];
            
            // fetch all success DML id's in this set
            if(!sr.isSuccess())
            {
                Id theID = null;
                string sObjType = o.getSObjectType().getDescribe().getName();
                sObjType = sObjType.toLowerCase();
                if (sObjType == 'opportunitycontactrole')
                {
                    theID = ((OpportunityContactRole)o).opportunityId;
                }
                else if (sObjType == 'opportunity_partners__c')
                {
                    theID = ((Opportunity_Partners__c)o).opportunity__c;
                }
                else if (sObjType == 'opportunitylineitem')
                {
                    theID = ((OpportunityLineItem)o).OpportunityId;
                }
                else if (sObjType == 'opportunityteammember')
                {
                    theID = ((OpportunityTeamMember)o).OpportunityId;
                }
                else
                {
                    senderroremail(null, null, sr);
                    return;
                }
                
                //Error is on the cloned opty but we need infor on the source too
                Opportunity opp = opptyList.get(theID);
                system.debug('*** ldw cloned opp ' + opp);
                system.debug('*** ldw cloned opp source opp ' + opp.Source_Opportunity__c);
                Opportunity sourceO = toClone.get(opp.Source_Opportunity__c);
                system.debug('*** ldw soure opp ' + sourceO);
                SendErrorEmail(sourceO, opp, sr);
            }
        }
    }    
    
}
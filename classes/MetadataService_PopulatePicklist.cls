public class MetadataService_PopulatePicklist {
    //Test Class = ProductGroupHelper_Test
    
    @future (callout=true)
    public static void accountTeam_ProductGroups()
    {
        String picklistapiname = 'AccountTeamMember.Product_Group__c';
        
        //Add all values, active or inactive so picklist matches the list of groups
        Map<string, MetadataService.CustomValue> values = new Map<string, MetadataService.CustomValue>();
        for (Product_Group__c c : [select id, name, isActive__c from Product_Group__c order by name])   
        {
            system.debug('*** ldw working on product group ' + c.name + ', active = ' + c.isActive__c);
            MetadataService.CustomValue v1 = new MetadataService.CustomValue();
            v1.fullName = c.name;
            v1.description = c.name;
            v1.label = c.name;
            v1.isActive = c.isActive__c;
            v1.default_x = false;
            values.put(c.name, v1);
        }
        
        initializeCustomPicklist(picklistapiname, values);
    }

    public static void initializeCustomPicklist(string picklistAPIName, Map<string, MetadataService.CustomValue> values)
    {
        system.debug('*** ldw initializeCustomPicklist for field ' + picklistAPIName);
        
        MetadataService.MetadataPort service = createService();    
        MetadataService.CustomField customField = (MetadataService.CustomField) service.readMetadata('CustomField', new String[] { picklistapiname}).getRecords()[0];
        
        //valueSetDefinition
        MetadataService.ValueSet vs = customField.valueSet;
        MetadataService.ValueSetValuesDefinition vsd = vs.valueSetDefinition;
        List<MetadataService.CustomValue> picklistValues = vsd.value;
        
        List<MetadataService.CustomValue> toAdd = new List<MetadataService.CustoMValue>();
        Set<string> alreadyHave = new set<string>();
        
        for (MetadataService.CustomValue v : picklistvalues)
        {
            system.debug('*** ldw initializeCustomPicklist already have ' + v.fullName + ', active = ' + v.isActive);
            
            alreadyHave.add(v.fullName);
            
            //If the value is already in the picklist, make sure the active / inactive is set correctly.  Else if no longer
            //in the list, inactivate it
            if (values.containskey(v.fullName))
            {
                system.debug('*** ldw initializeCustomPicklist still in the list');
                
                v.isActive = values.get(v.fullName).isActive;                
            }
            else
            {
                system.debug('*** ldw initializeCustomPicklist no longer in the list, inactivating');

                v.isActive = false;
            }
        }
        
        //Add any new ones
        for (MetadataService.CustomValue c : values.values())
        {
            if (!alreadyHave.contains(c.fullname))
            {
                system.debug('*** ldw initializeCustomPicklist adding new product group ' + c.fullname);
                toAdd.add(c);                
            }
        }
        
        if (toAdd != null && toAdd.size() > 0)
        {
            system.debug('*** ldw initializeCustomPicklist adding ' + toAdd.size() + ' extra values');
            picklistvalues.addall(toAdd);
        }
        
        vsd.value = picklistValues;
        vsd.sorted = true;
        vs.valueSetDefinition = vsd;
        customfield.valueset = vs;
        
        // Update Custom Field
        MetadataService.SaveResult saveResult = service.updateMetadata( new MetadataService.Metadata[] { customField })[0];  
        
        List<String> messages = new List<String>();
        if (saveResult != null && !saveResult.success)
        {
            // Construct error message and throw an exception
            messages.add(
                (saveResult.errors.size()==1 ? 'Error ' : 'Errors ') + 
                'occured processing component ' + saveResult.fullName + '.');
            
            for(MetadataService.Error error : saveResult.errors)
                messages.add(
                    error.message + ' (' + error.statusCode + ').' + 
                    ( error.fields!=null && error.fields.size()>0 ? 
                     ' Fields ' + String.join(error.fields, ',') + '.' : '' ) );
        }
        
        if (test.isRunningTest()) messages.add('This is a test');
        
        if (messages != null && messages.size() > 0)
        {
            system.debug('*** ldw initializeCustomPicklist future - errors ' + messages);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('initializeCustomPicklist - Completed with Errors');
            string body = 'initializeCustomPicklist failed for:\r\n\r\n';
            for (string s : messages)
            {
                body += s + '\r\n';
            }
            emailNotify.setPlainTextBody(body);     
            
            if(!Test.isRunningTest())
            {
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });        
            }
            
        } 
    }
    
   public static MetadataService.MetadataPort createService()
    {
        MetadataService.MetadataPort service = new MetadataService.MetadataPort();
        service.SessionHeader = new MetadataService.SessionHeader_element();
        service.SessionHeader.sessionId = UserInfo.getSessionId();
        return service;    
    }
    
}
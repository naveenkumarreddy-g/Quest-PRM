global class SetForecastGroupAmountUSD_batch implements Database.Batchable<sObject>, Database.Stateful
{
    global String sql;
    global set<id> opptyIDSet = new set<id>();
    
    global integer iRunType = 1;
    
    global SetForecastGroupAmountUSD_batch(integer i)
    {
        if (i == 1 || i == 2)
        {
            iRunType = i;
        } 
        else
        {
            throw new USDAmtException('Must supply a parameter:  1 = process current month and future; 2 = process all');
        }
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        system.debug('*** ldw run type = ' + iRunType);
        
        if (iRunType == 1)
        {
            sql = 'SELECT Opportunity__c FROM Opportunity_Forecast_Group__c ' +
                  'WHERE ((Opportunity__r.closedate = THIS_MONTH and Opportunity__r.closedate = THIS_YEAR) ' +
				  '   or Opportunity__r.closedate >= TODAY) and currencyisocode != \'USD\' ';
        }
        else
        {
            sql = 'SELECT Opportunity__c FROM Opportunity_Forecast_Group__c where amount__c != null and amount__c != 0 and (Amount_USD_at_Oppty_Close__c = null or Amount_USD_at_Oppty_Close__c = 0)';
        }
        
        system.debug('*** ldw set amount usd - query is ' + sql);
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {
        List<string> errors = new List<String>();

        system.debug('*** ldw in execute, objs is ' + objs);
        
        if (objs == null) return;

        system.debug('*** ldw set amount usd - execute - ' + objs.size());
        
        set<id> opptyIds = new set<id>();
        for(Opportunity_Forecast_Group__c fg : (List<Opportunity_Forecast_Group__c>)objs)
        {
            if (opptyIdSet.contains(fg.Opportunity__c))
            {
                system.debug('*** ldw set amount usd - already processed oppty ' +  fg.Opportunity__c);
            }
            else
            {
                opptyIds.add(fg.opportunity__c);
            }
        }
        
        if (opptyIds == null || opptyIds.size() == 0)
        {
            errors.add('opptyIds set is null, returning');
            return;
        }
            
        map<id, Opportunity> oppties = new map<id, opportunity>([select id, currencyisocode, closedate from opportunity where id in :opptyIds]);
        map<id, List<Opportunity_Forecast_Group__c>> forecastGroups = new map<id, List<Opportunity_Forecast_Group__c>>();
        
        for (Opportunity o : [select id, (select id, name, currencyisocode, opportunity__c, 
                                                  amount__c, Amount_USD_at_Oppty_Close__c, 
                                                  Bookings_Value__c, Bookings_Value_USD_at_Oppty_Close__c, 
                                                  ACV__c, ACV_USD_at_Oppty_Close__c, annual_contract_value__c,
                                                  TCV__c, TCV_USD_at_Oppty_Close__c, Total_Contract_Value__c, 
                                                  MRR__c, MRR_USD_at_Oppty_Close__c, Monthly_Recurring_Revenue__c
                                          from opportunity_forecast_groups__r)
                              from opportunity where id in :opptyIds ])
        {
            if (o.opportunity_forecast_groups__r != null && o.opportunity_forecast_groups__r.size() > 0)
            forecastGroups.put(o.id, o.opportunity_forecast_groups__r);
        }
            
        if (forecastGroups != null && forecastgroups.size() > 0)
        {
            try {
                //The function is used for both oppty forecast group trigger "before" and oppty close date change.  The first updates the trigger.new directly,
                //the latter updates a separate list.  Use the first method so I can update one by one and report record level errors.  Don't set the oppty trigger
                //handler flag.
                OpptyForecastGroupHelper.calculateAmountUSD(oppties, forecastGroups);
                
                List<Opportunity_Forecast_Group__c> toUpd = new List<Opportunity_Forecast_Group__c>();
                for (Id opp : forecastGroups.keyset())
                {
                    if (forecastgroups.get(opp) != null)
                    {
                        toUpd.addall(forecastgroups.get(opp));
                    }
                }
        	
                Database.SaveResult [] updateResult = Database.update(toUpd, false);
                
                for (integer i=0; i< updateResult.size(); i++)
                {
                    if (!updateResult[i].isSuccess())
                    {
                        for (Database.Error e : updateResult[i].getErrors())
                        { 
                            errors.add(toUpd[i].name + ' (' + toUpd[i].id + '): ' + e.getMessage());
                        }
                    }
                } 
                
                
            } catch (Exception e)
            {
                errors.add(e.getMessage());
            }
        }
        
        if (test.isRunningTest()) errors.add('This is a test');
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw set amount usd - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] { 'linnae.wright@quest.com' };
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('SetForecastGroupAmountUSD_batch - Completed with Errors');
            string body = 'SetForecastGroupAmountUSD_batch failed for:\r\n\r\n';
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
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }

    public class USDAmtException extends Exception{}
}
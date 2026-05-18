public class RunDellIntegrationOne {
	
	public static void runDellOneTime(integer bsize, integer row_limit)
	{
		integer batch_size = 0;
		batch_size = bsize;
		DellIntegrationOneTime dellb = new DellIntegrationOneTime();
		dellb.query = oneTimeDellOpptyUpdate(0);
		
		dellb.query = oneTimeDellOpptyUpdate(row_limit);
		
		ID batchprocessid = Database.executeBatch(dellb, batch_size);
		System.debug('Returned batch process ID: ' + batchProcessId);		
	}
	
	public static String oneTimeDellOpptyUpdate(integer row_limit)
	{
				
		List < RecordType > rtypes = [Select Name, Id From RecordType
            where sObjectType = 'Opportunity'
            and isActive = true];

        //Create a map between the Record Type Name and Id for easy retrieval
        Map < String, String > opptyRecordTypes = new Map < String, String > {};
        for (RecordType rt: rtypes)
           opptyRecordTypes.put(rt.Name, rt.Id);
		
		
		String query = 'Select id, Dell_Referral_Currency__c, Master_Related_Total__c,CurrencyIsoCode, closedate,Master_Opportunity__c from opportunity where (';
		
		//query += 'Master_Related_Total__c >= \'USD 10000\' and ';
		query += 'CloseDate >= 2011-06-30 and ';
		query += 'CloseDate <= 2013-04-11 and ';
		query += ' StageName = \'08 - Booked\' and ';		
		query += ' type != \'Maintenance Renewal\' and ';
		//query += ' type != \'Existing Business\' and ';
		//query += ' type != \'New Business\' and ';
		query += ' Dell_Deal_Type__c =null and ';
		query += ' Dell_Affinity_Id__c != null and ';
		query += ' Dell_Opty_ID__c = null and ';
		query += ' Dell_Referral_Opty_ID__c = null and ';
		query += ' Rebill_Flag__c != true and ';
		
		//query += ' id in (\'0063000000l7SDdAAM\',\'0063000000l7RIBAA2\') and ';
		
		query += ' recordtypeid not in(\'' + opptyRecordTypes.get('Related Opportunity-Long Sales Process') + '\',\'';
		query += opptyRecordTypes.get('Related Opportunity-Short Sales Process') + '\'))';
		if(row_limit > 0)
			query += ' limit ' +  row_limit;
		
		
		
		system.debug('Query: ' + query);
		
		//List<Opportunity> oppty_list = Database.query(query);
		
		//return oppty_list;
		
		
		return query;
			
		/*
		1. Stage = 08-Booked
		2. Close Date between 6/30/2011 & 4/11/2013
		3. Type <> Maintenance Renewal
		4. Dell Deal Type IS NULL
		5. Account Affinity Id IS NOT NULL
		6. ReBill <> True
		7 AND Opportunity Record Type NOT EQUAL TO “Related Opportunity-Long Sales Process,Related Opportunity-Short Sales Process”
		8. Dell Referral Id and Dell Opty Id IS NULL
		9. Over 10k
		*/

	}
	
	public static void checkAmount() 
	{
		Opportunity oppty = [Select id, Dell_Referral_Currency__c, Master_Related_Total__c,CurrencyIsoCode, closedate,Master_Opportunity__c from opportunity where id='0063000000l7RWtAAM' ];
		
		system.debug('return :' +moreThanTenkUsd(oppty) );
	}
	
	public static boolean moreThanTenkUsd(Opportunity oppty)
    {
    	double amt_to_compare = oppty.Master_Related_Total__c;
			 
		if(!(oppty.CurrencyIsoCode.equals('USD')))
		{
			//Double conversionRate = [SELECT conversionrate FROM currencytype WHERE isocode =:oppty.CurrencyIsoCode LIMIT 1].conversionRate;
			Double conversionRate = [SELECT id, conversionrate, STARTDATE, NEXTSTARTDATE FROM DatedConversionRate WHERE isocode =:oppty.CurrencyIsoCode AND STARTDATE<=:oppty.CloseDate AND NEXTSTARTDATE>:oppty.CloseDate LIMIT 1].conversionRate;
			amt_to_compare = oppty.Master_Related_Total__c / conversionRate;
		}
		
		return (amt_to_compare >= 10000);
			 
    }
	

}
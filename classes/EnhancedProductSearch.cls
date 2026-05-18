global class EnhancedProductSearch implements SBQQ.ProductSearchPlugin {
/*
 * Deverloper Name: Gokulnath K
 * Date: 04-01-2019
 * Jira: ITQTC-2713 - Channel and Status filters - Product Specific , Q2C2-698
 * Test Class:	EnhancedProductSearchTest
 */
    global EnhancedProductSearch(){
        system.debug('-GK-Call from Constructor.');
    }
    global Boolean isFilterHidden(SObject quote, String fieldName){
		return false;
	}

    global String getFilterDefaultValue(SObject quote, String fieldName){
		System.debug('-GK-METHOD CALLED: getFilterDefaultValue');
		return  NULL;
	}
    
    global Boolean isSearchCustom(SObject quote, Map<String,Object> fieldValuesMap){
		System.debug('-GK-METHOD CALLED: isSearchCustom');
		return false;
	}
    
    global String getAdditionalSearchFilters(SObject quote, Map<String,Object> fieldValuesMap){
		System.debug('-GK-METHOD CALLED: getAdditionalSearchFilters');
		String additionalFilter = NULL;
        
          if(! ProfileToSkipProductFilters__c.getAll().KeySet().contains(UserInfo.getProfileId())) {        //GK: Skip System Admin and Sales Ops Admin	
               additionalFilter = 'Product2.Quoteable__c = true';                                       
        	}
        	SBQQ__Quote__c qte = [select Quote_Source__c,MSP__c from SBQQ__Quote__c where Id =: quote.Id LIMIT 1];   
        	Boolean isMSPQuote = qte.MSP__c;
            //if(qte.MSP__c){
                if(additionalFilter == NULL)	additionalFilter = 'Product2.MSP_Price_List__c = ' + qte.MSP__c ;   
                else    additionalFilter += ' AND Product2.MSP_Price_List__c = ' + qte.MSP__c;               
            //}      
        system.debug('-GK-Quote.MSP__c: '+qte.MSP__c + ',additionalFilter: '+additionalFilter);
		return additionalFilter;
	}
    global List<PriceBookEntry> search(SObject quote, Map<String,Object> fieldValuesMap){
		System.debug('METHOD CALLED: search');
        SBQQ__Quote__c qte = [select SBQQ__PriceBook__c from SBQQ__Quote__c where Id =: quote.Id LIMIT 1];
		//GET ALL POSSIBLE FILTER FIELDS FROM THE SEARCH FILTER FIELD SET
		List<Schema.FieldSetMember> searchFilterFieldSetFields = SObjectType.Product2.FieldSets.SBQQ__SearchFilters.getFields();

		//GET ALL POSSIBLE FIELDS FROM THE SEARCH RESULTS FIELD SET
		List<Schema.FieldSetMember> searchResultFieldSetFields = SObjectType.Product2.FieldSets.SBQQ__SearchResults.getFields();

		//BUILD THE SELECT STRING
		String selectClause = 'SELECT ';

		for(Schema.FieldSetMember field : searchResultFieldSetFields){
			selectClause += 'Product2.' + field.getFieldPath() + ', ';
		}
        selectClause += 'Id, UnitPrice, PriceBook2Id, Product2Id, Product2.Id';

        //BUILD THE WHERE CLAUSE
        String whereClause = '';

		for(Schema.FieldSetMember field : searchFilterFieldSetFields){
			if(!fieldValuesMap.containsKey(field.getFieldPath())){
				continue;
			}

			if(field.getType() == Schema.DisplayType.String || field.getType() == Schema.DisplayType.Picklist){
				whereClause += 'Product2.' + field.getFieldPath() + ' LIKE \'%' + fieldValuesMap.get(field.getFieldPath()) + '%\' AND ';
			}
		}

		whereClause += 'PriceBook2Id = \'' + qte.get('SBQQ__PriceBook__c') + '\'';

		//BUILD THE QUERY
		String query = selectClause + ' FROM PriceBookEntry WHERE ' + whereClause;

		//DO THE QUERY
		system.debug('-GK-Framed Query is:- '+query);
		List<PriceBookEntry> pbes = new List<PriceBookEntry>();
		pbes = Database.query(query);

		return pbes;
    }
    //guided selling methods
    global Boolean isInputHidden(SObject quote, String input){
		return false;
	}
    global String getInputDefaultValue(SObject quote, String input){
		return NULL;
	}
	global Boolean isSuggestCustom(SObject quote, Map<String,Object> inputValuesMap){
		return false;
	}
    global String getAdditionalSuggestFilters(SObject quote, Map<String,Object> fieldValuesMap){
		return NULL;
	}
	
    global List<PriceBookEntry> suggest(SObject quote, Map<String,Object> fieldValuesMap){        
		System.debug('METHOD CALLED: Suggest');
        SBQQ__Quote__c qte = [select SBQQ__PriceBook__c from SBQQ__Quote__c where Id =: quote.Id LIMIT 1];
		//GET ALL POSSIBLE FILTER FIELDS FROM THE SEARCH FILTER FIELD SET
		List<Schema.FieldSetMember> searchFilterFieldSetFields = SObjectType.Product2.FieldSets.SBQQ__SearchFilters.getFields();

		//GET ALL POSSIBLE FIELDS FROM THE SEARCH RESULTS FIELD SET
		List<Schema.FieldSetMember> searchResultFieldSetFields = SObjectType.Product2.FieldSets.SBQQ__SearchResults.getFields();

		//BUILD THE SELECT STRING
		String selectClause = 'SELECT ';

		for(Schema.FieldSetMember field : searchResultFieldSetFields){
			selectClause += 'Product2.' + field.getFieldPath() + ', ';
		}
        selectClause += 'Id, UnitPrice, PriceBook2Id, Product2Id, Product2.Id';

        //BUILD THE WHERE CLAUSE
        String whereClause = '';

		for(Schema.FieldSetMember field : searchFilterFieldSetFields){
			if(!fieldValuesMap.containsKey(field.getFieldPath())){
				continue;
			}

			if(field.getType() == Schema.DisplayType.String || field.getType() == Schema.DisplayType.Picklist){
				whereClause += 'Product2.' + field.getFieldPath() + ' LIKE \'%' + fieldValuesMap.get(field.getFieldPath()) + '%\' AND ';
			}
		}

		whereClause += 'PriceBook2Id = \'' + qte.get('SBQQ__PriceBook__c') + '\'';

		//BUILD THE QUERY
		String query = selectClause + ' FROM PriceBookEntry WHERE ' + whereClause;

		//DO THE QUERY
		List<PriceBookEntry> pbes = new List<PriceBookEntry>();
		pbes = Database.query(query);

		return pbes;
    }
}
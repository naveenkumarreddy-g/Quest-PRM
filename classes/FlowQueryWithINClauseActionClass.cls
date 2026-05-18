public class FlowQueryWithINClauseActionClass {
    //Csethi- Created for querying objects with IN clause from Flows.
    @InvocableMethod(label='Query Records With IN clause filter from flow')
    public static FlowOutputParameters[] filterRecords(FlowInputParameters[] input){
        FlowOutputParameters[] result = new FlowOutputParameters[]{};
        
        /*Convert the filter value string list to a string of comma separated values*/
        string filterValuesList='(';
        for(integer i=0 ; i < input[0].filteringValuesCollection.size();i++){
            string filterValue = input[0].filteringValuesCollection[i];
            filterValuesList += '\''+filterValue+'\'';
            if(i != input[0].filteringValuesCollection.size()-1)
                filterValuesList += ',';
        }
        filterValuesList += ')';
        
        string query = 'Select '+ input[0].fieldsToQuery + ' FROM ' +  input[0].objectApiName + ' WHERE '+input[0].filterField +' IN ' + filterValuesList;
        system.debug(query);
        try{
            sObject[] recordList = database.query(query);
            
            FlowOutputParameters obj = new FlowOutputParameters();
            obj.records = recordList;
            
            result.add(obj);
        }catch(Exception e){
            system.debug(e.getMessage());
            throw e;
        }
        return result;
    }
    
    /* Input parameters for the Apex action */
    public class FlowInputParameters{
        @InvocableVariable(label='Api name of the Object' required = true )
        public string objectApiName;
        
        @InvocableVariable(label='Fields to query(Comma seperated)' required = true)
        public string fieldsToQuery;
            
        @InvocableVariable(label='Field Api name for IN Clause filter' required = true)
        public string filterField;
        
        @InvocableVariable(label='Text type collection of filter values' required = true)
        public string[] filteringValuesCollection;
        
    }
    
    /* Output parameters of the Apex action */
    public class FlowOutputParameters{
        
        public FlowOutputParameters(){
            records = new sObject[]{};
        }
        
        @InvocableVariable(label='Record Collection')
        public sObject[] records;
    }

}
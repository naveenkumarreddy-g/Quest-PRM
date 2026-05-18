public class LookupComponentController {

    public String redirectUrl {public get; private set;}
    public Boolean shouldRedirect {public get; private set;}
  
    public String pReloadUrl {get;set;}
    public String pAccountId {get;set;}
    public String pValue {get;set;}
    public String pId {get; set;}
    public String pFieldName {get;set;}
    private String pRecordId;
    public String pObjectName {get;set;}
    private String pLookupName {get;set;}
    
    public LookupComponentController()
    {
        pValue = '';
        pId = null;
  }
    
	public PageReference clearField()
    {
        system.debug('clearField: pFieldName = ' + pFieldName);
        system.debug('clearField: pObjectName = ' + pObjectName);
        system.debug('clearField: pRecordId = ' + pRecordId);
        
        if (!string.isblank(pFieldName) && !string.isblank(pObjectName) && !string.isblank(pRecordId))
            doClearField(pFieldName, pObjectName, pRecordId);
        
        shouldredirect = true;
        return null;
    }
    
    public void doClearField(string fn, string objName, string recId) {
        List<String> fillers = new String[]{fn, objName, 'id = :recId'};
        String query = String.format('SELECT id, {0} from {1} where {2} limit 1', fillers);
        
        system.debug('clearField : ' + query);
        list<sobject> results = database.query(query);
        for (sobject r : results)
        {
            r.put(fn, null);
        }
        update results;
    }
    
    public void setPRecordId(String value){
        pRecordId = value;
        String relationshipFieldName = pFieldName.contains('__c') ? pFieldName.replace('__c', '__r') : pFieldName;
        pLookupName = relationshipFieldName + '.Name';
        
        String query = 'SELECT Id, ' + pFieldName + ', ' + pLookupName + ' FROM ' + pObjectName + ' WHERE Id=\'' + pRecordId + '\'';
        List<SObject> results = Database.query(query);
        
        System.debug('pFieldName ' + pFieldName + ',pLookupName ' + pLookupName + ', pObjectName ' + pObjectName + ',pRecordId ' + pRecordId + '\nquery ' + query + '\nres ' + results);
    
        if (!results.isEmpty() && (SObject)results[0].getSobject(relationshipFieldName) != null ) {
            pValue = (String)((SObject)results[0].getSobject(relationshipFieldName)).get('Name');
            pId = (Id)((SObject)results[0].getSobject(relationshipFieldName)).get('Id');
            
            system.debug('pValue = ' + pValue);
            system.debug('pId = ' + pId);
        }
    }

    public String getPRecordId() {
        return pRecordId;
    }
    
    public PageReference realoadPage() {
        System.debug('realoadPage');
        shouldRedirect = true;
        redirectUrl = pReloadUrl;
        system.debug('redirectUrl = ' + redirectUrl);
        return null;
    }
}
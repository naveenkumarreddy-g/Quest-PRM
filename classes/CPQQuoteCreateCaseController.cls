public class CPQQuoteCreateCaseController {

	private SBQQ__Quote__c quote;

	private List<RecordType> recordTypes;
	public Boolean show {get; set;}
	public String caseType {get; set;}
	public List<SelectOption> caseOptions {
		get {
            if (caseOptions==null) {
    			List<SelectOption> options = new List<SelectOption>();
    			for (RecordType rt : this.recordTypes)
    				options.add(new SelectOption(rt.Id, rt.Name));
                caseOptions = options;
            }
        	return caseOptions;
		}
		set { caseOptions = value; }
	}


	public CPQQuoteCreateCaseController(ApexPages.StandardController stdController) {
		SBQQ__Quote__c q = (SBQQ__Quote__c)stdController.getRecord();
        this.quote = [SELECT Id, OwnerId, Name, SBQQ__Opportunity2__c, SBQQ__Opportunity2__r.Name, SBQQ__Account__c, SBQQ__Account__r.Name FROM SBQQ__Quote__c WHERE Id = :q.Id LIMIT 1];

        // by default show the case form
        this.show = true;

		Boolean isEnabled = FeatureManagement.checkPermission('QuoteCreateCase');


		
       	if (this.quote.ownerId == UserInfo.getUserId() || isEnabled) {
        	// this should be moved to a setting
        	Set<String> devNames = new Set<String>{'Sales_Support', 'EDQ_Record_Type' , 'Products_Pricing_Record_Type'};

        	this.recordTypes = [SELECT Id, Name FROM RecordType WHERE sObjectType='Case' AND DeveloperName IN :devNames];
    	} else {
			this.show = false;
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,Label.Quote_Create_Case_Owner));
		}
    }


    public PageReference Go () {
    	
        String quotefield_lkid = (Q2C_Settings__c.getOrgDefaults()).CaseQuoteField_LKID__c;

    	String params = 'CF00Ng00000042Btp=' + this.quote.Name
    					+ '&cas4_lkid=' + this.quote.SBQQ__Account__c
    					+ '&cas4=' + this.quote.SBQQ__Account__r.Name
    					+ '&'+quotefield_lkid+'=' + this.quote.Name
						+ '&'+quotefield_lkid+'_lkid=' + this.quote.Id
						+ '&CF00Na000000A05Vr=' + this.quote.SBQQ__Opportunity2__r.Name
						+ '&CF00Na000000A05Vr_lkid=' + this.quote.SBQQ__Opportunity2__c
						+ '&RecordType=' + this.caseType
                        + '&cas11=Quote'
                        + '&retURL=%2F' + this.quote.Id
                        + '&saveURL=%2F' + this.quote.Id;


    	PageReference pageRef = new PageReference('/500/e?' + params);
        return pageRef;

    }
}
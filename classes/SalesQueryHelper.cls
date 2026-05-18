public class SalesQueryHelper{
	//static private final ID Dell_Referral_RecordType = '012a0000001ROYIAA4';
	static private final ID Dell_Referral_RecordType = [Select Id from RecordType where SObjectType = 'Deal_Reg_Line_Items__c' and Developername = 'Dell_Referral_Record_Type'].Id;
    
    public class SalesQueryRequest{
        public SalesQueryRequest(Id Country, Id State, String D40Value, String Company, String AccountType, String AreaCode){
            this.Company = Company;
            this.AccountType = AccountType;
            this.Country = Country;
            this.State = State;
            this.D40Value = D40Value;
			this.AreaCode = AreaCode;
        }

        public String Company{get; set;}
        public String AccountType{get; set;}
        public String Country{get; set;}
        public String State{get; set;}
        public String D40Value{get; set;}
        public String AreaCode{get; set;}
    }
    
    public class SalesQueryResponse{
        public SalesQueryResponse(String FirstName, String LastName, String Title, String Phone, String Mobile, String Email, 
			String TimeZone, String City, String State, String Country, String Manager)
        {
			
			this.Name = FirstName + ' ' + LastName;
            this.FirstName = FirstName;
            this.LastName = LastName;
            this.Title = Title;
            this.Phone = Phone;
            this.Mobile = Mobile;
            this.Email = Email;
            this.TimeZone = TimeZone;
            this.City = City;
            this.State = State;
            this.Country = Country;
            this.Manager = Manager;
		}

		public String Name{get; set;}
        public String FirstName{get; set;}
        public String LastName{get; set;}
        public String Title{get; set;}
        public String Phone{get; set;}
        public String Mobile{get; set;}
        public String Email{get; set;}
        public String TimeZone{get; set;}
        public String City{get; set;}
        public String State{get; set;}
        public String Country{get; set;}
        public String Manager{get; set;}
    }

    public static SalesQueryResponse RequestRep(SalesQueryRequest req){
        SalesQueryResponse res = null;
system.debug('@@@req: ' + req);        
        system.Savepoint sp = Database.setSavepoint();
        
        executionFlowUtility.doNotFireTrigger = true;	//	Turn off triggers to prevent processing of temporary objects

        //	Create Lead Object for Assignment
        Lead lead = new Lead(Company = req.Company, account_type_2__c =  req.AccountType, Country__c = req.Country, State__c = req.State, 
			LastName = 'Not Required', Assignment_Area_Code__c = req.AreaCode);

        insert lead;

system.debug('@@@lead: ' + lead);
        
        //	Create Line Item for Assignment
        Deal_Reg_Line_Items__c lineitem = new Deal_Reg_Line_Items__c(D40_Value__c = req.D40Value, Lead_Product_Group__c = lead.Id, RecordTypeId = Dell_Referral_RecordType, 
			Run_Territory_Assignment__c = true);
        lineitem.Run_Territory_Assignment__c = true;
        insert lineitem;

system.debug('@@@lineitem: ' + lineitem);
        
        executionFlowUtility.doNotFireTrigger = false;	//	Turn on triggers because they're now required for assignments
        
        update lineitem;
        
        //	Assignment Would Have Update Sales Owner, If Found
        Deal_Reg_Line_Items__c liresult = [select Sales_Owner__r.City, Sales_Owner__r.Country, Sales_Owner__r.Email, Sales_Owner__r.Manager.Name, 
			Sales_Owner__r.MobilePhone, Sales_Owner__r.FirstName, Sales_Owner__r.LastName, Sales_Owner__r.Phone, Sales_Owner__r.PostalCode, Sales_Owner__r.State, Sales_Owner__r.TimeZoneSidKey, 
			Sales_Owner__r.Title from Deal_Reg_Line_Items__c Where Id =: lineitem.Id];

        //	Retrieve Sales Rep for REturn
        if(liresult != null){
            if(liresult.Sales_Owner__r != null){
                User sowner = liresult.Sales_Owner__r;
                
                String manager = '';
                if(sowner.Manager != null)
                    manager = sowner.Manager.Name;
                
                res = new SalesQueryResponse(sowner.FirstName, sowner.LastName, sowner.Title, sowner.Phone, sowner.MobilePhone, sowner.Email, 
					sowner.TimeZoneSidKey, sowner.City, sowner.State, sowner.Country, manager);
            }
        }
        
        Database.rollback(sp);
        
        return res;
    }

    /*static testMethod void executionFlowUtility(){
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = true),
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        
        Country__c c = new Country__c(Name = 'United States', active__c = true, Global_Geographic_Region__c = 'NAM');
        insert c;
        State__c s = new State__c(name = 'Oklahoma', val__c = 'OK', country__c = c.id); 
        insert s;
        SalesQueryRequest sq = new SalesQueryRequest(c.id, s.id, 'nothing', 'nothing', 'Commercial', '405');
		SalesQueryResponse.RequestRep(sq);
        
        SalesQueryResponse sr = new SalesQueryResponse('fn', 'ln', 'title', 'phone', 'mobile', 'email', 'tz', 'city', 'state', 'country', 'mgr');
	} */
}
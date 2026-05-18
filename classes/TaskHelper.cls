public class TaskHelper{
	
	Static String CLASSNAME = 'TaskHelper';
	Static String sourceOfError = 'Class : ' + CLASSNAME  ;
	Static String error = 'Field value is null.'  ;
	public  static boolean setFlag=false;
	public  static Task instance=null;
	public class CaseMailHelper{
		public string CaseOwner;
		public string TaskID;
		public string TaskSubject;
		public string CaseId;
		public string CaseNumber;
		public string CaseOwnerEmail; 
	}

//TO create Instance for task and this is being called by TaskAfter Trigger.
	public static task getInstance(Id id){
        //LMR-77 change - commented below line so to create new instance when multiple tasks are created in one transaction 
		//if(instance==null){
			instance=new Task(id=id);
		//}
		return instance;
	}
	
	public static void SendEmailToTaskOwner(List<Task> lsttsk, List<ID> lstWhatID)
	 {
		map<id, id> mapWhatid = new map<id, id>();
		Map<id, string> mapTaskOwner = new Map<id, string>();
		Map<id, string> mapOwnerEmail = new Map<id, string>();
		Map<id, Boolean> mapOwnerValid = new Map<id, Boolean>();
		
		for(Task t: lsttsk)
		{
			mapWhatID.put(t.whatid, t.id);
			mapTaskOwner.put(t.Whatid, t.ownerid);
		}
		 
		for(User u: [select id, email, managerid, Receive_Inbound_Lead_Notification__c from User where id in : mapTaskOwner.values()])
		{
			mapOwnerEmail.put(u.id, u.email);
			mapOwnerValid.put(u.id,u.Receive_Inbound_Lead_Notification__c);         
		}
		Messaging.Singleemailmessage[] msg = new Messaging.Singleemailmessage[0];
		List<string> lstToAddress = new List<String>(); 
		integer i=0;
		
		try
		{
			if(msg.size()>0)
			{
				Messaging.SendEmailResult[] result = Messaging.sendEmail(msg);
				if (result[0].success)
				{ 
					System.debug('The email was sent successfully');
				}
				else
				{
					Errorlog__c e1 = new Errorlog__c();
					e1.description__c = 'The email failed to send ' + result[0].errors[0].message;
					insert e1;              
				}
			}
		}
		catch (Exception e)
		{
			Errorlog__c e1 = new Errorlog__c();
			e1.description__c = 'The email failed to send ' + e.getMessage();
			insert e1; 
			system.debug('what is e1--'+e1);                 
		}
	} 
	
	public static void updateManager(List<Task> lstTask)
	{
		map<string, string> mapManager = new map<string, string>();
		map<string, string> mapManagerID = new map<string, string>();
		map<string, string> mapManagerName = new map<string, string>();
			
		for(Task Tsk: lstTask)
		{
			if(((string)tsk.OwnerId).startsWith('005'))
				mapManager.put(tsk.id, tsk.ownerID);
		}
		if(mapManager.size()>0)
		{
			for(User u :[select id,ManagerId,Name from User where id in : mapManager.values()])
			{
				mapManagerID.put(u.id, u.ManagerId);
				if(u.id==u.ManagerId){  mapManagerName.put(u.id, u.Name);}               
			}
		}
	  /*  if(mapManagerId.size()>0)
		{   
			for(User u :[select id,Name from User where id in : mapManagerID.values()])
			{
				mapManagerName.put(u.id, u.Name);               
			}
		} */
		map<string, string> mapTaskManager = new map<string, string>();
		for(string s: mapManager.keySet())
		{
			string TaskID = s;
			
			String ownerid = mapManager.get(s);
			string ManagerID = MapManagerID.get(OwnerID);
			string Manager = MapManagerName.get(managerID);
			mapTaskManager.put(s, Manager);         
		}
		if(mapTaskManager.size()>0)
		{
			for(Task tsk: lstTask) 
			{
				tsk.Manager__c = mapTaskManager.get(tsk.id);
			}
		}
	}
	
	public static void PopulateTitle(List<Task> lstTask)
	{
		List<id> lstLeadId = new List<id>();
		List<id> lstContactId = new List<id>();
		List<Lead> lstLead = new List<Lead>();
		List<Contact> lstContact = new List<Contact>();
			
		for(Task tsk: lstTask)
		{
			if(tsk.WhoId<>null)
			{
				string WhoId = tsk.WhoId;
				if(WhoId.startsWith('00Q'))
					lstLeadId.add(whoid);
				else if(WhoId.startsWith('003'))
					lstContactId.add(whoid);                
			}
		}
		if(lstLeadId.size()>0)
			lstLead = [select id, title from Lead where id in: lstLeadId];
		if(lstContactId.size()>0)
			lstContact = [select id, title from Contact where id in: lstContactId];
		
		Map<string, string> mapContact = new Map<string, string>();
		Map<string, string> mapLead = new Map<string, string>();
			
		if(lstLead.size()>0)
		{
			for(Lead l: lstLead)
			{
				mapLead.put(l.id, l.title);
			}
		}
				
		if(lstContact.size()>0)
		{
			for(Contact c: lstContact)
			{
				mapContact.put(c.id, c.title);
			}
		}
		
		for(Task tsk: lstTask)
		{
			if(tsk.WhoId<>null)
			{
				string whoID = tsk.whoid;
				if(WhoId.startsWith('00Q'))
					tsk.title__C = mapLead.get(whoid); 
				else if(WhoId.startsWith('003'))
					tsk.title__C = mapContact.get(whoid);
			}           
		}
			
	}
	
	public static void SendEmailToCaseOwner(List<Task> lsttsk, List<Id> lstWhatid)
	{
		//Messaging.Sendemailresult = null;
		
		List<Id> lstOwnerId = new List<ID>();
		Integer size = lsttsk.size();
		CaseMailHelper[] Casess = new CaseMailHelper[size];
		Map<id, Task> mapTaskCase = new Map<id, Task>(); 
		for(Task t: lsttsk)
		{
			mapTaskCase.put(t.whatid, t);
		}

		List<Case> lstCase = new List<Case>([select id, Ownerid, owner.name, owner.email, casenumber,recordType.Name from Case where id in : lstWhatid AND  recordType.Name != 'PSO Ops' ]);
		if(lstCase.size()>0)
		{
			Integer i=0;
			for(Case c: lstCase)
			{
				Task t = mapTaskCase.get(c.id);
				
				CaseMailHelper cas = new CaseMailHelper();
				
				cas.TaskID = t.id;
				cas.TaskSubject = t.Subject;
				cas.CaseId = c.Id;
				cas.CaseNumber = c.CaseNumber;
				cas.CaseOwner = c.owner.name;
				cas.CaseOwnerEmail = c.owner.email;
				Casess[i] = cas;
				i= i+1; 
			}
			 
			//update lstCase;
			TaskHelper.SendSingleEmailMessage(Casess);
		}
		
		//Messaging.Sendemailresult[] arrBatchResult = TaskHelper.SendEmail(lstWhatid, lstOwnerId);
	
	} 
	
	public static void SendSingleEmailMessage(CaseMailHelper[] Cases)
	{
	  
		Messaging.Singleemailmessage[] messages = new Messaging.Singleemailmessage[Cases.size()];
		 
		List<string> lstToAddress = new List<String>();
		String[] strToAddress = new String[Cases.size()];
		for(integer i=0; i< Cases.size(); i++)
		{
			//strToAddress[i] = new string();
			
			strToAddress[0] = Cases[i].CaseOwnerEmail;
			messages[i] = new Messaging.Singleemailmessage(); 
			
			messages[i].setBccSender(false);
			messages[i].setSaveAsActivity(false);
			messages[i].setSubject('CE CASE: Task Closed Notification Case #'+Cases[i].Casenumber);
			messages[i].setPlainTextBody('Hi ' + Cases[i].CaseOwner + ', \n\n The Task with subject: "' + Cases[i].TaskSubject + '" in the CASE with Number: "' + Cases[i].Casenumber + '" has been Completed. \n\n Click on the link for the case https://questsoftware.my.salesforce.com/'+Cases[i].CaseId + '\n\n Click on the link for the Task https://questsoftware.my.salesforce.com/'+Cases[i].TaskId + '\n\n Thanks.');
			messages[i].setToAddresses(strToAddress);
			
		 }
		try
		{
			Messaging.SendEmailResult[] result = Messaging.sendEmail(messages);
			if (result[0].success)
			{
				System.debug('The email was sent successfully');
			}
			else
			{
				 System.debug('The email failed to send: ' +
					result[0].errors[0].message);
			}
		}
		catch (Exception e)
		{
			System.debug('The email errored out');    
		}
	}
	
	public static void updateCase(List<Task> lsttsk, List<Id> lstWhatid)
	{
		//Messaging.Sendemailresult = null;
		//List<Id> lstOwnerId = new List<ID>();
		List<Case> lstCase = new List<Case>([select id, Ownerid, owner.name, owner.email from Case where id in : lstWhatid ]);
		if(lstCase.size()>0)
		{
			for(Case c: lstCase)
			{
				c.ActivityClosedMail__c = Datetime.now();
				//lstOwnerId.add(c.ownerid);
			}
			update lstCase;
		}
		//  Messaging.Sendemailresult[] arrBatchResult = TaskHelper.SendEmail(lstWhatid, lstOwnerId);
	} 
	
	public static void doActivityAssignment(set<id> taskIdSet){
		//LDW 5/8/25 repurposing Run_Activity_Assignment__c - quest lead response tasks with run activity assignment flag set.

		LeadAssignmentHandler.doTaskAssignment(taskIdSet); 
	}
	
}
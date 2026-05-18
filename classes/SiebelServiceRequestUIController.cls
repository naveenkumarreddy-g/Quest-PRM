public class SiebelServiceRequestUIController {
    
    public String id {get;set;}
    public Account acct {get;set;}
    public String objectMode {get;set;}
    public static Boolean isTestMode {get;set;}
    public String accountId {get;set;}
    public String contactId {get;set;}
    public transient  List<SRWrapper> srs {get;set;}
    public Boolean showNotes {get;set;}
    public transient  List<SRNoteWrapper> notes {get;set;}
    public String SRno{get;set;}
    public  transient SRWrapper sr2{get;set;}

    
    public void init() {
        isTestMode = false;
            
        loadData();
        system.debug('what is heap size0'+ Limits.getHeapSize());
    }
    
    public void initTest() {
        isTestMode = true;
            
        loadData();
        system.debug('what is heap size00'+ Limits.getHeapSize());
    }
    
    public void loadData() {
        
        id = ApexPages.currentPage().getParameters().get('Id');
      system.debug('what is id-'+id );
        if (id != null) {  
            system.debug('what is heap size'+ Limits.getHeapSize());
            getSRDetails();
            }
        
        else {
            getSRNotes();
        }
    }
    
    public void getSRDetails() {
        
        showNotes = false;
        
        String siebelRowId = null;
        if (id.startsWith('001')) {
            siebelRowId = [select Siebel_Row_Id__c from account where id = :id].siebel_row_id__c;
        }
        else if (id.startsWith('003')) {
            siebelRowId = [select Siebel_Row_Id__c from contact where id = :id].siebel_row_id__c;
        }
        else if (id.startsWith('500')) {
            SRno= [select Siebel_SR__c from Case where id = :id].Siebel_SR__c;
        }
        if (siebelRowId == null && SRno==null)
            return;     
         system.debug('what is SRno-'+SRno);        
        srs = new List<SRWrapper>();
        
        siebelComAsi.QuerySRResponse_element output = null;
        
        if (!isTestMode) {
            wwwApprouterComConnectorsWsdl_QuerySR.QuerySRsPort querySR = new wwwApprouterComConnectorsWsdl_QuerySR.QuerySRsPort();
            output = querySR.QuerySRs(id.startsWith('001') ? siebelRowId : null, id.startsWith('003') ? siebelRowId : null,id.startsWith('500') ? SRno : null);
            system.debug('what is heap size2'+ Limits.getHeapSize());
        }
        else {
            output = new siebelComAsi.QuerySRResponse_element();
             
            output.SiebelMessage = new wwwSiebelComXmlSr.ServiceRequestTopElmt();
            output.SiebelMessage.ServiceRequest = new List<wwwSiebelComXmlSr.ServiceRequest>();
           System.debug('Current Heap:::' + Limits.getHeapSize());
            output.SiebelMessage.ServiceRequest.add(new wwwSiebelComXmlSr.ServiceRequest());
        }
        
        if (output.SiebelMessage == null || output.SiebelMessage.ServiceRequest == null)
            return; 
        
      
        for (wwwSiebelComXmlSr.ServiceRequest sr : output.SiebelMessage.ServiceRequest) {
        
           if(sr2==null)sr2=new SRWrapper();
            sr2.srNumber = sr.SRNumber;
            sr2.contactFullName = sr.ContactFullName;
            sr2.abstractX = sr.Abstract_x;
            sr2.priority = sr.Priority;
            sr2.openedDate = sr.OpenedDate;
            sr2.qsftLastActivityUpdate = sr.QSFTLastActivityUpdate;
            sr2.status = sr.Status;
            sr2.ownerFirstName = sr.OwnerFirstName;
            sr2.ownerLastName = sr.OwnerLastName;
            sr2.qsftAge= sr.QSFTAge=='0' ? '1' : sr.QSFTAge;
            srs.add(sr2);
            sr2=null;
        }
    
        srs.sort();
    }
    public PageReference exportSRToExcel(){		
        PageReference retURLExcel = new PageReference('/apex/ExportSiebelSRs');
		return retURLExcel;
    }
    public void getSRNotes() {
        
        showNotes = true;
        
        notes = new List<SRNoteWrapper>();
        
        String srNumber = ApexPages.currentPage().getParameters().get('srNumber');
        siebelComCustomui.QSFT_Search_SRActivities_1_Output_element output = null;
  
        if (!isTestMode) {
            wwwApprouterComConnectorsWsdl.QuerySRActivitiesPort querySRA = new wwwApprouterComConnectorsWsdl.QuerySRActivitiesPort();
            output = querySRA.QuerySRActivities(srNumber);
        }
        else {
            output = new siebelComCustomui.QSFT_Search_SRActivities_1_Output_element();
            wwwSiebelComXmlQsftSrViewer.ListOfQsft_Sr_Viewer t = new wwwSiebelComXmlQsftSrViewer.ListOfQsft_Sr_Viewer();
            output.ListOfQsft_Sr_Viewer = t;
            output.ListOfQsft_Sr_Viewer.ServiceRequest = new List<wwwSiebelComXmlQsftSrViewer.ServiceRequest>();
            output.ListOfQsft_Sr_Viewer.ServiceRequest.add(new wwwSiebelComXmlQsftSrViewer.ServiceRequest());
            
            wwwSiebelComXmlQsftSrViewer.ListOfAction la = new wwwSiebelComXmlQsftSrViewer.ListOfAction();
            wwwSiebelComXmlQsftSrViewer.Action action = new wwwSiebelComXmlQsftSrViewer.Action();
            la.action = new List<wwwSiebelComXmlQsftSrViewer.Action>();
            la.action.add(action);
            
            output.ListOfQsft_Sr_Viewer.ServiceRequest[0].ListOfAction = la;
        }
        
        if (output.ListOfQsft_Sr_Viewer.ServiceRequest == null)
            return; 

        for (wwwSiebelComXmlQsftSrViewer.ServiceRequest sr : output.ListOfQsft_Sr_Viewer.ServiceRequest) {
            
            if (sr.ListOfAction.Action != null) {
            
                for (wwwSiebelComXmlQsftSrViewer.Action a : sr.ListOfAction.Action) {
                
                    SRNoteWrapper note = new SRNoteWrapper();
                    note.contactFullName = sr.ContactFullName;
                    note.owner = a.PrimaryOwnedBy;
                    note.isPublic = a.QSFTPublicFlag;
                    note.description = a.Description2;
                    note.status = a.Status;
                    note.contactEmail = a.EmailSenderAddress;
                    note.noteFrom = a.EmailSenderAddress;
                    note.noteType = a.Type_x;
                    note.openedDate = a.Created;
                    note.comments = a.Comment;
                    note.to = a.EmailToLine;
                    note.due = a.Due;
                    note.noteEnd = '';
                    notes.add(note);
                }
            }
        }
        
        notes.sort();
    }
    
    public class SRWrapper implements Comparable {
        
        public String abstractX {get;set;}
        public String contactFullName {get;set;}
        public string openedDate {get;set;}
        public String ownerFirstName {get;set;}
        public String ownerLastName {get;set;}
        public string priority {get;set;}
        public String srNumber {get;set;}
        public string status {get;set;}
        public String updated {get;set;}
        public String qsftLastActivityUpdate {get;set;}
        public string qsftAge{get;set;}
        
        public Integer compareTo(Object compareTo) {
        
            SRWrapper compareToSr = (SRWrapper)compareTo;
            
            Integer returnValue = 0;
            
            if (getDate(this.openedDate) > getDate(compareToSr.openedDate)) {
                returnValue = -1;
            } else if (getDate(this.openedDate) < getDate(compareToSr.openedDate)) {
                returnValue = 1;
            }
        
            return returnValue;       
        }
        
        private DateTime getDate(String dt) {
            
            String[] dt2 = dt.split(' ');
            String[] dtFields = dt2[0].split('/');
            String[] tmFields = dt2[1].split(':');
            return system.Datetime.newInstance(Integer.valueOf(dtFields[2]), Integer.valueOf(dtFields[0]), Integer.valueOf(dtFields[1]), 
                                                Integer.valueOf(tmFields[0]), Integer.valueOf(tmFields[1]), Integer.valueOf(tmFields[2]));
        }
    }
    
    public class SRNoteWrapper implements Comparable {
        
        public String abstractX {get;set;}
        public String owner {get;set;}
        public String description {get;set;}
        public String status {get;set;}
        public String noteType {get;set;}
        public String openedDate {get;set;}
        public String contactFullName {get;set;}
        public String contactEmail {get;set;}
        public String isPublic {get;set;}
        public String comments {get;set;}
        public String to {get;set;}
        public String noteFrom {get;set;}
        public String due {get;set;}
        public String noteEnd {get;set;}
        
        public Integer compareTo(Object compareTo) {
        
            SRNoteWrapper compareToSr = (SRNoteWrapper)compareTo;
            
            Integer returnValue = 0;
            
            if (getDate(this.openedDate) > getDate(compareToSr.openedDate)) {
                returnValue = -1;
            } else if (getDate(this.openedDate) < getDate(compareToSr.openedDate)) {
                returnValue = 1;
            }
        
            return returnValue;       
        }
        
        private DateTime getDate(String dt) {
            
            String[] dt2 = dt.split(' ');
            String[] dtFields = dt2[0].split('/');
            String[] tmFields = dt2[1].split(':');
            return system.Datetime.newInstance(Integer.valueOf(dtFields[2]), Integer.valueOf(dtFields[0]), Integer.valueOf(dtFields[1]), 
                                                Integer.valueOf(tmFields[0]), Integer.valueOf(tmFields[1]), Integer.valueOf(tmFields[2]));
        }
    }
}
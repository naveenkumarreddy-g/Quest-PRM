@isTest
public class TestSiebelServiceRequestController {

    
    static testMethod void testSiebelServiceRequestController() {
    
    
      Account a = new Account(name='Test Account');
            insert a;
          SiebelServiceRequestController sc = new SiebelServiceRequestController(new ApexPages.StandardController(a));
        
      
    
}
 static testMethod void testSiebelServiceRequestUIController() {
    
   
        ServerUrl__c ts = new ServerUrl__c(name='castIronServerQuerySRUrl');
        ts.ServerUrl__c = 'http://111.111.111.111/QuerySR';
        insert ts; 
        
      
        Account a = new Account(
        name='Test Account',
        Siebel_Row_Id__c='123', 
        SiebelAccountId__c='123');
      
           insert a;
     
       
       ApexPages.currentPage().getParameters().put('id', a.id);
       
      
      
        SiebelServiceRequestUIController sru = new SiebelServiceRequestUIController();
       
        sru.initTest();
                
       Contact c = new Contact(firstname='test', lastname='test',Siebel_Row_Id__c='123');

    insert c;
     ApexPages.currentPage().getParameters().put('id', c.id);
    
    
 SiebelServiceRequestController controller = new SiebelServiceRequestController(new ApexPages.StandardController(c));
 
      ApexPages.currentPage().getParameters().put('srNumber', 'srNumber');
      
      ApexPages.currentPage().getParameters().put('Siebel_Row_Id__c', 'Siebel_Row_Id__c');
     
   
       
       Case cs=new Case( Siebel_SR_Status__c='new',status='Accept',Siebel_SR__c='123',Record_Type__c='Sales_Case');
 
       insert cs;
       
       ApexPages.currentPage().getParameters().put('id', 'cs.id');
     
     
      
      sru = new SiebelServiceRequestUIController();
          
        sru.initTest();
        sru.loadData();
        sru.getSRDetails();
        sru.getSRNotes();
   
      
       sru.objectMode='true';
  
       sru.accountId='abc';
       sru.contactId='123';
      sru.id='123';
      sru.SRno='123';
      
      
}
/*
   public SiebelServiceRequestUIController.SRNoteWrapper(String dt) {
       this.openedDate = dt;
   
 List<SiebelServiceRequestUIController.SRNoteWrapper> testlist=new List<SiebelServiceRequestUIController.SRNoteWrapper >();

 testlist.add(newSiebelServiceRequestUIController.SRNoteWrapper('07/09/2015', '08:35:55'));
 
 testlist.add(new SiebelServiceRequestUIController.SRNoteWrapper ('07/07/2014',' 08:35:55'));
testlist.add(new SiebelServiceRequestUIController.SRNoteWrapper ('07/07/2020',' 08:35:55'));
testlist.add(new SiebelServiceRequestUIController.SRNoteWrapper ('07/09/2015',' 08:35:55'));
testlist.add(new SiebelServiceRequestUIController.SRNoteWrapper ('07/09/2015',' 08:35:55'));
testlist.sort();
system.assertEquals(testlist[1].openedDate, '07/09/2015 08:35:55');
 
  
   
   system.assertEquals(testlist[1],'07/09/2015 08:35:55');
  testlist.sort();  */
 
       
 static testMethod void testSiebelServiceRequestSRWrapper() {

SiebelServiceRequestUIController.SRWrapper testSSUISRWrapperObject = new SiebelServiceRequestUIController.SRWrapper();

Datetime myDT = Datetime.now();
String myDate = myDT.format('MM/dd/yyyy HH:MM:SS a');
String myOldDate='09/17/15 06:00 AM';

/*SiebelServiceRequestUIController.SRWrapper testSSUISRWrapperObject1 = new SiebelServiceRequestUIController.SRWrapper();
SiebelServiceRequestUIController.SRWrapper testSSUISRWrapperObjectWrap = new SiebelServiceRequestUIController.SRWrapper();



            testSSUISRWrapperObject.abstractX ='test AbstractX';
            testSSUISRWrapperObject.openedDate =myDate;
            testSSUISRWrapperObject.contactFullName='test Full name';
            testSSUISRWrapperObject.ownerFirstName='swetha';
            testSSUISRWrapperObject.ownerLastName ='Dandu';
            testSSUISRWrapperObject.priority ='test priority';
            testSSUISRWrapperObject.srNumber='1234'; 
            testSSUISRWrapperObject.status ='new';
            testSSUISRWrapperObject.updated ='true';
            testSSUISRWrapperObject.qsftLastActivityUpdate='update';
            testSSUISRWrapperObject.qsftAge='26';




            
            testSSUISRWrapperObjectWrap.abstractX ='test AbstractX';
            testSSUISRWrapperObjectWrap.openedDate =myOldDate;
            testSSUISRWrapperObjectWrap.contactFullName='test Full name';
            testSSUISRWrapperObjectWrap.ownerFirstName='Swetha';
            testSSUISRWrapperObjectWrap.ownerLastName ='Dandu';
            testSSUISRWrapperObjectWrap.priority ='test priority';
            testSSUISRWrapperObjectWrap.srNumber='1234'; 
            testSSUISRWrapperObjectWrap.status ='new';
            testSSUISRWrapperObjectWrap.updated ='true';
            testSSUISRWrapperObjectWrap.qsftLastActivityUpdate='update';
            testSSUISRWrapperObjectWrap.qsftAge='26';

    Integer testInteger=testSSUISRWrapperObject.compareTo(testSSUISRWrapperObjectWrap);
*/

} 

         



//static testMethod void testSiebelServiceRequestSRNoteWrapper() {

//SiebelServiceRequestUIController.SRNoteWrapper testSSUISRNoteWrapperObject = new SiebelServiceRequestUIController.SRNoteWrapper();
//
 //          Integer testInteger=testSSUISRNoteWrapperObject.compareTo(testSSUISRNoteWrapperObject);
//}
    static testMethod void testSiebelServiceRequestSRNoteWrapper() {

     SiebelServiceRequestUIController.SRNoteWrapper testSSUISRNoteWrapperObject = new SiebelServiceRequestUIController.SRNoteWrapper();
     
 Datetime myDT = Datetime.now();
String myDate = myDT.format('MM/dd/yyyy HH:MM:SS a');
String myOldDate='09/17/15 06:00 AM';


SiebelServiceRequestUIController.SRNoteWrapper testSSUISRNoteWrapperObject2 = new SiebelServiceRequestUIController.SRNoteWrapper();
     
  SiebelServiceRequestUIController.SRNoteWrapper testSSUISRNoteWrapperObjectWrap2 = new  SiebelServiceRequestUIController.SRNoteWrapper();
     
     
     testSSUISRNoteWrapperObject.abstractX ='test AbstractX';
          testSSUISRNoteWrapperObject.openedDate =myDate;
           testSSUISRNoteWrapperObject.contactFullName='test Fullname';
            testSSUISRNoteWrapperObject.owner='name';
            testSSUISRNoteWrapperObject.isPublic ='yes';
            testSSUISRNoteWrapperObject.description ='test ';
           testSSUISRNoteWrapperObject.contactEmail='swe@dell.com'; 
            testSSUISRNoteWrapperObject.status ='new';
           testSSUISRNoteWrapperObject.noteFrom ='true';
            testSSUISRNoteWrapperObject.noteType='text';
           testSSUISRNoteWrapperObject.comments='good';
              testSSUISRNoteWrapperObject.to='swe@gmail.com';
            testSSUISRNoteWrapperObject.due ='26/10/2015';
             testSSUISRNoteWrapperObject.noteEnd='27/10/2015';



            
            testSSUISRNoteWrapperObjectWrap2.abstractX ='test AbstractX';
            testSSUISRNoteWrapperObjectWrap2.openedDate =myOldDate;
            testSSUISRNoteWrapperObjectWrap2.contactFullName='test Full name';
            testSSUISRNoteWrapperObjectWrap2.owner='Swetha';
           testSSUISRNoteWrapperObjectWrap2.isPublic ='yes';
            testSSUISRNoteWrapperObjectWrap2.description ='test ';
            testSSUISRNoteWrapperObjectWrap2.contactEmail='swe@dell.com'; 
            testSSUISRNoteWrapperObjectWrap2.status ='new';
            testSSUISRNoteWrapperObjectWrap2.noteFrom ='true';          
            testSSUISRNoteWrapperObjectWrap2.comments='good';          
            testSSUISRNoteWrapperObjectWrap2.to='swe@gmail.com';
     testSSUISRNoteWrapperObjectWrap2.due ='26/10/2015';
             testSSUISRNoteWrapperObjectWrap2.noteEnd='27/10/2015';

     
     
     

            Integer testInteger=testSSUISRNoteWrapperObject.compareTo(testSSUISRNoteWrapperObject);  
            
}


        wwwSiebelComXmlQsftSrViewer sr = new wwwSiebelComXmlQsftSrViewer(); 
        wwwSiebelComXmlQsftSrViewer.ListOfQsft_Sr_ViewerTopElmt w2 = new wwwSiebelComXmlQsftSrViewer.ListOfQsft_Sr_ViewerTopElmt();
        wwwSiebelComXmlQsftSrViewer.ListOfQsft_Sr_Viewer w3 = new wwwSiebelComXmlQsftSrViewer.ListOfQsft_Sr_Viewer();
        wwwSiebelComXmlQsftSrViewer.ServiceRequest w4 = new wwwSiebelComXmlQsftSrViewer.ServiceRequest();
        wwwSiebelComXmlQsftSrViewer.Action w5 = new wwwSiebelComXmlQsftSrViewer.Action();
        wwwSiebelComXmlQsftSrViewer.ListOfAction w6 = new wwwSiebelComXmlQsftSrViewer.ListOfAction();
   
        wwwSiebelComXmlSr s1 = new wwwSiebelComXmlSr();
        wwwSiebelComXmlSr.ServiceRequest s2 = new wwwSiebelComXmlSr.ServiceRequest();
        
        wwwApprouterComConnectorsRequest135.NewDataSet_element w7 = new wwwApprouterComConnectorsRequest135.NewDataSet_element();
        wwwApprouterComConnectorsRequest135.Data_element w8 = new wwwApprouterComConnectorsRequest135.Data_element();
        siebelComAsi.SFDC_CreateSR_element w9 = new siebelComAsi.SFDC_CreateSR_element();
        siebelComAsi.SFDC_CreateSRResponse_element w10 = new siebelComAsi.SFDC_CreateSRResponse_element();
        siebelComAsi.QuerySRResponse_element w11 = new siebelComAsi.QuerySRResponse_element();
        siebelComAsi.QuerySR_element w12 = new siebelComAsi.QuerySR_element();
        
    
       wwwApprouterComConnectorsRequestQSRA.NewDataSet_element e = new wwwApprouterComConnectorsRequestQSRA.NewDataSet_element();
        wwwApprouterComConnectorsRequestQSRA.Data_element e2 = new wwwApprouterComConnectorsRequestQSRA.Data_element();
        
       wwwApprouterComConnectorsWsdl_QuerySR.QuerySRsPort p = new wwwApprouterComConnectorsWsdl_QuerySR.QuerySRsPort();
                 
}
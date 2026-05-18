public with sharing class AssetSearchController {
    /*
     * Gokulnath K
     * For Asset Search and Sync for Q2C
     * Date: 17-Dec-2018
     * Test Class: AssetSearchControllerTest
     * 
     */
     
//public Account acc{get;set;}
//public List<Account> accountList {get;set;}
    public string AcctName{get;set;}
    	public string astName{get;set;}
    	public string SFDCOrder{get;set;}
    	public string OracleOrder{get;set;}
    	public string SiebelOrderNumber{get;set;}
    	public string OracleInvoiceNumber{get;set;}
    	public Date MaintStartDate{get;set;}
    	public Date MaintEndDate{get;set;}    
    	public string Product2Id{get;set;}  
    public boolean syncSelected{get;set;}
    public string filterOperation{get;set;}
    public Asset ast{get;set;}
	public List<Asset> assetList{get;set;}
    public List<Asset> exportList{get;set;}
    public Set<String> AccIdsToSync {get;set;}
    public string exportQuery = '';
    Date MaintStDate, MaintEdDate;
// create a list of strings to hold the conditions
List<string> conditions = new List<string>();
private integer totalRecs = 0;
private integer OffsetSize = 0;
private integer LimitSize= 10;

public AssetSearchController(){
system.debug('==>AssetSearchController  is calling==>');
// acc = new Account();
 //ast = new Asset();
    AcctName = ''; astName = ''; SFDCOrder = ''; OracleOrder = ''; SiebelOrderNumber = ''; OracleInvoiceNumber = ''; MaintStartDate = null; MaintEndDate = null; Product2Id = ''; 
    syncSelected=false;
    AccIdsToSync=new set<String>();
    filterOperation='AND';
 //accountList  = new List<Account>();
}
public void addActId()
{
    String aid=Apexpages.currentPage().getParameters().get('aid');
	AccIdsToSync.add(aid);
    
    system.debug('Selected Account ID : '+AccIdsToSync);
}
    public void removeActId()
	{
        String Raid=Apexpages.currentPage().getParameters().get('Raid');
        AccIdsToSync.remove(Raid);      
        system.debug('Selected Account ID : '+AccIdsToSync);
	}
    
    public void SyncAccounts()
    {
        ApexPages.getMessages().clear();
        if(!AccIdsToSync.isEmpty()){
        	system.debug('Accounts to be Synched with Siebel:- '+ AccIdsToSync);
       //     ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'These Accounts will be Synched with Siebel :- '+AccIdsToSync));
       		 ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,    invokeSyncAssets())); 
        }
        else
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.INFO,'Please select minimum one Asset!')); 
    }
public void searchAcc(){
    totalRecs = 0;
    OffsetSize = 0;
  /*  if(accountList !=null && accountList.size()>0){
     accountList=null;
    }
    searchAccounts ();
    conditions.clear();
   */ 
    if(assetList !=null && assetList.size()>0){
     assetList=null;exportList=null;
    }
    ApexPages.getMessages().clear();
     
    if((astName ==null || astName =='') && (Product2Id == null || Product2Id=='') && (MaintStartDate == null ) && (MaintEndDate == null ) && (SFDCOrder ==null || SFDCOrder =='') && (OracleOrder ==null || OracleOrder =='') && (SiebelOrderNumber == null || SiebelOrderNumber =='') && (OracleInvoiceNumber ==null || OracleInvoiceNumber =='') && (AcctName ==null || AcctName =='')){
        ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Please Enter minimum one search criteria'));
            return;
    }
    if(AcctName != '')
        if(AcctName.length() < 3){
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'Please leave it blank or Enter minimum 3 characters for Account Name instead of : '+AcctName));
            return;
        }
	
    searchAssets ();

  
    conditions.clear();
   // AcctName = ''; 
    syncSelected=false;
 AccIdsToSync=new set<String>();
}


public Void searchAssets(){

    System.debug('Total Records is ==>'+totalRecs);
    System.debug('OffsetSize is ==>'+OffsetSize);
     if(assetList != null && !assetList.isEmpty()){
      assetList.clear();exportList.clear();
    }
    MaintStDate=null; MaintEdDate = null;
     String strQuery ='select id, Name, Account.id,Account.Name,Account.site,Account.parentid,Account.parent.Name,Account.parent.site,Contact.id,Contact.Name,PO__c,QSFT_ELA_Product_Flag__c,Product2.Name,Maint_Start_Date__c,Maint_End_Date__c,Maint_Curr_Start_Date__c,Quantity, Account.Siebel_Row_Id__c, SFDC_Order__c ,Product_Description__c,Business_Unit__c, Oracle_Order__c, Siebel_Order_Number__c, Oracle_Invoice_Number__c,Quest_Product_Group__c,Segment__c,Solution_Area__c,Quest_Product_Family__c,Quest_Product_Interest__c,Support_Product__c,Support_Level__c from Asset';
     if(astName !=null && astName !=''){
       conditions.add('Name Like \'%' + astName +'%\' ');
     }   
     if(SFDCOrder !=null && SFDCOrder !=''){
       conditions.add('SFDC_Order__c Like \'%' + SFDCOrder +'%\' ');
     }
    if(Product2Id !=null && Product2Id !='')
           conditions.add('Product2.Name Like \'%' + Product2Id +'%\' ');    
     if(OracleOrder !=null && OracleOrder !=''){
       conditions.add('Oracle_Order__c Like \'%' + OracleOrder +'%\' ');
     }
      if(SiebelOrderNumber !=null && SiebelOrderNumber !=''){
       conditions.add('Siebel_Order_Number__c Like\'%' + SiebelOrderNumber +'%\' ');
     }
    if(OracleInvoiceNumber !=null && OracleInvoiceNumber !=''){
       conditions.add('Oracle_Invoice_Number__c Like\'%' + OracleInvoiceNumber +'%\' ');
     }
	 if(MaintStartDate !=null){            
           // MaintStDate = Date.parse(MaintStartDate);               
       		conditions.add('Maint_Start_Date__c =:MaintStartDate');
        }
     if(MaintEndDate !=null){            
          //  MaintEdDate = Date.parse(MaintEndDate);               
       		conditions.add('Maint_End_Date__c =:MaintEndDate');
        }
    if(AcctName !=null && AcctName!=''){
       conditions.add('Account.Name Like\'%' +AcctName +'%\' ');
     }
    
      if (conditions.size() > 0) {
       strQuery += '  WHERE ' + conditions[0];
       for (Integer i = 1; i < conditions.size(); i++)
            //    strQuery += '  OR ' + conditions[i];
                strQuery += '  '+ filterOperation +' '+ conditions[i];
      }
     if(totalRecs !=null && totalRecs ==0){
        List<Asset> astTemp = Database.query(strQuery);
        totalRecs = (astTemp !=null &&astTemp.size()>0)?astTemp.size():0;
     }
    
    system.debug('Account Name ==> '+ AcctName);
     system.debug('strQuery ==>'+strQuery );
     
 exportQuery = strQuery + ' ORDER BY Account.Name  ASC LIMIT 1000';
   //   strQuery += ' ORDER BY Name  ASC, CreatedDate DESC LIMIT :LimitSize OFFSET :OffsetSize';
      strQuery += ' ORDER BY Account.Name  ASC LIMIT :LimitSize OFFSET :OffsetSize';
      assetList  =Database.query(strQuery);
	  exportList  =Database.query(exportQuery);
}
   
    public void FirstPage()
    {
        OffsetSize = 0;
        searchAssets();
    }
    public void previous()
    {
        OffsetSize = (OffsetSize-LimitSize);
        searchAssets();
    }
    public void next()
    {
        OffsetSize = OffsetSize + LimitSize;
        searchAssets();
    }
    public void LastPage()
    {
        OffsetSize = totalrecs - math.mod(totalRecs,LimitSize);
        searchAssets();
    }
    public boolean getprev()
    {
    
        if(OffsetSize == 0){
        
        return true;
        }
        else {
        
        return false;
        }
    }
    public boolean getnxt()
    {
        if((OffsetSize + LimitSize) > totalRecs){
        
        return true;
        }
        else {
        
        return false;
        }
    }
    public void clear(){
        AccIdsToSync.clear();
   //     PageReference pageRef = ApexPages.currentPage();
  //      pageRef.setRedirect(true);
   //     return pageRef;
	//	return null;
    }
    public pagereference ExportData(){
        PageReference OpenNewPage = New Pagereference('/apex'+'/ExportAssetData');//Page.ExportAssetData;
OpenNewPage.setRedirect(false);
return OpenNewPage;
    }
    public void cancel(){
        system.debug('==>Cancel button  is calling==>');
    // acc = new Account();
   //  ast = new Asset();
        AcctName = ''; astName = ''; SFDCOrder = ''; OracleOrder = ''; SiebelOrderNumber = ''; OracleInvoiceNumber = ''; MaintStartDate = null; MaintEndDate = null; Product2Id = ''; 
        syncSelected=false;
    //    AccIdsToSync.clear();
    //    assetList.clear();
    }
    public string invokeSyncAssets(){
        string responseString ='';
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');     
        req.setHeader('content-type', 'application/json');       
     //   req.setHeader('X-ApiKey', '1F9D977C-A976-4423-A570-F107F327013D');
        req.setHeader('Accept', 'application/json');
        req.setEndpoint(ServerUrl__c.getValues('SyncSFDCAssets').ServerUrl__c);
        req.setHeader('X-ApiKey', ServerUrl__c.getValues('SyncSFDCAssets').APIKey__c);
   //     req.setEndpoint('https://stage-api.quest.com/api/sfdc/SyncAssets');
        
    //    system.debug('custom setting server url'+ ServerUrl__c.getValues('SyncSFDCAssets').ServerUrl__c);
   //     system.debug('custom setting apikey'+ ServerUrl__c.getValues('SyncSFDCAssets').APIKey__c);

        string reqString = '{AccountIds:' + JSON.serialize(AccIdsToSync) + '}';
        req.setBody(reqString);
        system.debug('Request Body : ' + req.getBody());
            Http http = new Http();
            try{
                HTTPResponse res = http.send(req);                 
                //Executing web service call
           //     system.debug('Request : '+ req);
                
          //      system.debug('Response : '+ res);
          //      System.debug('STATUS:' + res.getStatus());
          //      System.debug('STATUS_CODE:' + res.getStatusCode());
                system.debug('Response Body: '+ res.getBody());
                
                responseString = res.getBody();
                
                if(res.getStatus() == 'OK' && res.getStatusCode() == 200 && responseString.contains('Sync process completed'))
                	responseString = 'Request Submitted, Sync process will be started';
            }
            catch(System.CalloutException e){
                //Exception handling goes here..
                system.debug(e);
                responseString = e.getMessage();
            }
        return responseString;
    }

}
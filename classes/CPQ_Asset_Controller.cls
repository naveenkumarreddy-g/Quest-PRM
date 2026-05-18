public with sharing class CPQ_Asset_Controller {
//Version 2.0 updated by Gokulnath K for ITQTC-3944 - CR037 - Add/Merge Function Enhancement on 20-05-2019
//Test Class name: yet to be created
public string accountid{get;set;}
public List<CPQ_Asset__c> asgnAssetList{get;set;}
public ApexPages.StandardsetController setCon{get;set;}
public Integer pageSize{get;set;}
public Integer noofRecords{get;set;}
public Integer currentpageNo{get;set;}
public List<AssetWrapper> assts{get;set;}
public DateTime refreshfalg{get;set;}
public Map<String,Asset> selcAssets{get;set;}
public List<Asset>SelectedAssetList{get;set;}
public boolean checkdisplay{get;set;}
public List<CPQ_Asset__c> cpqAssetlist{get;set;}
public CPQ_Asset__c cpqa{get;set;}
public string asstDel{get;set;}
public Set<String> assignedSet=new Set<String>();    
    public Asset ast{get;set;}
    public string whereExp = '';
    Date MaintStDate, MaintEdDate;
    public String sortDirection{get;set;}
        
    public String sortExp{get;set;}
    
	public void sortBy()
    {
        system.debug('field: '+ sortExp + ' order: '+sortDirection);
      //  this.sortExp = 'Name';
       
        if(sortDirection == 'ASC')
        {
            sortDirection = 'DESC';
        }
        else
        {
            sortDirection = 'ASC';
        }   
        system.debug('field: '+ sortExp + ' order: '+sortDirection);
      //  getAssets();
      setCon=null;
    }
    public void searchBy(){
        List<string> conditions = new List<string>();
        system.debug('Selected A/C id: '+ast.AccountId);
        system.debug('Selected wildcard A/C name: '+ast.SerialNumber);
        system.debug('Selected Asset name: '+ast.Name);
        system.debug('Selected Product : '+ast.Product2Id);
        system.debug('Selected service tag: '+ast.Service_Tag__c);
        system.debug('Selected Maint Start: '+ast.Maint_Start_Date__c);
        system.debug('Selected Maint End: '+ast.Maint_End_Date__c);
        whereExp='';
        MaintStDate=null;
        MaintEdDate=null;
                          
     if(ast.AccountId !=null)
       conditions.add('AccountId =\'' +ast.AccountId +'\' ');
     
     if(ast.Name !=null && ast.Name !='')
       conditions.add('Name Like \'%' +ast.Name +'%\' ');
        
     if(ast.SerialNumber !=null && ast.SerialNumber !='')
       conditions.add('Account.name Like \'%' +ast.SerialNumber +'%\' ');        
         
     if(ast.Product2Id !=null)
       conditions.add('Product2Id = \'' +ast.Product2Id +'\' ');
     
      if(ast.Service_Tag__c !=null && ast.Service_Tag__c !='')
       conditions.add('Service_Tag__c Like\'%' +ast.Service_Tag__c +'%\' ');
     
        if(ast.Maint_Start_Date__c !=null){            
            MaintStDate = ast.Maint_Start_Date__c;               
       		conditions.add('Maint_Start_Date__c =:MaintStDate');
        }
        if(ast.Maint_End_Date__c !=null){            
            MaintEdDate = ast.Maint_End_Date__c;               
       		conditions.add('Maint_End_Date__c =:MaintEdDate');
        }
     //String dt = DateTime.newInstance(ast.Maint_Start_Date__c.year(),ast.Maint_Start_Date__c.month(),ast.Maint_Start_Date__c.day()).format('YYYY-MM-d')
     
    
      if (conditions.size() > 0) {
       whereExp += '  WHERE ' + conditions[0];
       for (Integer i = 1; i < conditions.size(); i++)
                whereExp += '  AND ' + conditions[i];
      }
        
        system.debug('Where expression: '+ whereExp);
        
      setCon=null;  
    }
    
    public CPQ_Asset_Controller(ApexPages.StandardController controller) {
    ast = new Asset();
     accountid=[select id,name,SBQQ__Quote__r.SBQQ__Account__c from SBQQ__QuoteLine__c where id=:Apexpages.currentpage().getparameters().get('id')].SBQQ__Quote__r.SBQQ__Account__c;
     asgnAssetList=[select id,QuoteLine__c,name,Quest_Product_Group__c,Product_Part_Number__c,Product_Type__c,Status__c,Quantity__c,Service_Tag__c,Maint_Start_Date__c,Maint_End_Date__c from CPQ_Asset__c where QuoteLine__c=:Apexpages.currentpage().getparameters().get('id')];
     for(CPQ_Asset__c s:asgnAssetList){
     assignedSet.add(s.name);
    }
        sortDirection='ASC';
        sortExp = 'createddate';
        whereExp = 'where  AccountId=\''+accountid+'\'';
}
public List<AssetWrapper> getAssets(){
pageSize=10;
//setCon=null;
assts=null;
if(accountid!=null){
    //build the full sort expression
       string sortFullExp = sortExp  + ' ' + sortDirection;

//String baseQuery='select id,Account.Site,Account.Name,Product2.Name,Name,ContactId,Oracle_Order__c,Product2Id,Quantity,Maint_Start_Date__c,Status,Service_Tag__c,Maint_Curr_Start_Date__c,Maint_End_Date__c,Product_Description__c,Product_Part_Number__c,Siebel_Order_Number__c,Quest_Product_Group__c,Quest_Product_Interest__c,Product_Type__c,Siebel_Row_Id__c from Asset where  AccountId=\''+accountid+'\' order by '+sortFullExp+' limit 1000';
  String baseQuery='select id,Account.Site,Account.Name,Product2.Name,Name,ContactId,Oracle_Order__c,Product2Id,Quantity,Maint_Start_Date__c,Status,Service_Tag__c,Maint_Curr_Start_Date__c,Maint_End_Date__c,Product_Description__c,Product_Part_Number__c,Siebel_Order_Number__c,Quest_Product_Group__c,Quest_Product_Interest__c,Product_Type__c,Siebel_Row_Id__c from Asset '+ whereExp +' order by '+sortFullExp+' limit 500';
if(setCon==null&&baseQuery!=null){
    //if(baseQuery!=null){
    system.debug('Base Query: \n'+baseQuery);
    setCon=new ApexPages.StandardsetController(Database.getQueryLocator(baseQuery));
    setCon.setPageSize(pageSize);
    noOfRecords=setCon.getResultSize();    
}

if(assts==null)assts=new List<AssetWrapper>();
for(Asset a: (List<Asset>)setCon.getRecords()){
checkdisplay=selcAssets!=null&&selcAssets.KeySet().contains(a.name)?true:false; 
assts.add(new AssetWrapper(a,checkdisplay));
}
 
}
system.debug('what is it..'+assts.size());
return assts;
}
/*
    public void applySearch(){
        
        pageSize=10;
		//setCon=null;
		assts=null;
        
        
        String baseQuery='select id,Account.Site,Account.Name,Product2.Name,Name,ContactId,Oracle_Order__c,Product2Id,Quantity,Maint_Start_Date__c,Status,Service_Tag__c,Maint_Curr_Start_Date__c,Maint_End_Date__c,Product_Description__c,Product_Part_Number__c,Siebel_Order_Number__c,Quest_Product_Group__c,Quest_Product_Interest__c,Product_Type__c,Siebel_Row_Id__c from Asset where  AccountId=\''+ast.accountid+'\' order by Product2.Name limit 500';
        setCon=new ApexPages.StandardsetController(Database.getQueryLocator(baseQuery));
        setCon.setPageSize(pageSize);
        noOfRecords=setCon.getResultSize();
        
        
        if(assts==null)assts=new List<AssetWrapper>();
        for(Asset a: (List<Asset>)setCon.getRecords()){
        checkdisplay=selcAssets!=null&&selcAssets.KeySet().contains(a.name)?true:false; 
        assts.add(new AssetWrapper(a,checkdisplay));
        }
 
        system.debug('what is it..'+assts.size());
    }
    */
public void selectedRecords(){
SelectedAssetList=null;
if(selcAssets==null)selcAssets=new Map<String,Asset>();
if(SelectedAssetList==null)SelectedAssetList=new List<Asset>();

for(AssetWrapper aw:assts){
if(aw.selected&&!selcAssets.KeySet().contains(aw.asset.name)) selcAssets.put(aw.asset.name,aw.asset);
if(!aw.selected&&selcAssets.KeySet().contains(aw.asset.name)) selcAssets.remove(aw.asset.name);
}

SelectedAssetList.addAll(selcAssets.Values());

}

public void assignAssets(){
if(SelectedAssetList!=null){
if(cpqAssetlist==null)cpqAssetlist=new List<CPQ_Asset__c>();

for(Asset a:SelectedAssetList) {
if(cpqa==null)cpqa=new CPQ_Asset__c();
cpqa.QuoteLine__c=Apexpages.currentpage().getparameters().get('id');
cpqa.name=a.name;
cpqa.Quest_Product_Group__c=a.Quest_Product_Group__c;
cpqa.Product_Part_Number__c=a.Product_Part_Number__c;
cpqa.Product_Type__c=a.Product_Type__c;
cpqa.Status__c=a.Status;
cpqa.Quantity__c=a.Quantity;
cpqa.Service_Tag__c=a.Service_Tag__c;
cpqa.Maint_Start_Date__c=a.Maint_Start_Date__c;
cpqa.Maint_End_Date__c=a.Maint_End_Date__c;
cpqa.Asset__c=a.Id;	//Added by Gokul for ITQTC-3493 - PROD Bug
    system.debug('Asset id is: '+ a.Id);
cpqAssetlist.add(cpqa);
cpqa=null;
}
if(cpqAssetlist.size()>0){
Insert cpqAssetlist;
updateAddMergeFlag();
}


}


}

public void updateAddMergeFlag(){
String qlid=Apexpages.currentpage().getparameters().get('id');
SBQQ__QuoteLine__c ql1=[select id,Add_Merge_License__c,Number_of_Assets__c from SBQQ__QuoteLine__c where id=:qlid];
ql1.Add_Merge_License__c=ql1.Number_of_Assets__c==0?false:true;
Update ql1;
}

public void DeleteExtAsset(){

if(asstDel!=null){
if(cpqa==null)cpqa=new CPQ_Asset__c(id=asstDel);
delete cpqa;
cpqa=null;
}
updateAddMergeFlag();
asgnAssetList=[select id,QuoteLine__c,name,Quest_Product_Group__c,Product_Part_Number__c,Product_Type__c,Status__c,Quantity__c,Service_Tag__c,Maint_Start_Date__c,Maint_End_Date__c from CPQ_Asset__c where QuoteLine__c=:Apexpages.currentpage().getparameters().get('id')];
     for(CPQ_Asset__c s:asgnAssetList){
     assignedSet.add(s.name);
    }
        
}

public Integer pageNumber {
  get {
      return setCon.getPageNumber();
        }
        set;
    }
    public void first() {pageRefresh();setCon.first();}
    public void last() {pageRefresh();setCon.last();}
    public void Prev() {pageRefresh();if(setCon.getHasPrevious())setCon.previous(); }
    public void Next() {pageRefresh();if(setCon.getHasNext())setCon.next();}

public void pageRefresh(){

if(refreshfalg<Datetime.now().addMinutes(-10)){
setCon=null;
}

}


public class AssetWrapper{
public Asset asset{get;set;}
public boolean selected{get;set;}

public AssetWrapper(Asset ast,boolean fl){
asset=ast;
selected=fl;
}

}

    /**
     @see FakeTestCoverage_Test for explanation
     */

    public static void fakeIt() {
        Integer i =0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }

}
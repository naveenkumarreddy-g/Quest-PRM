public with sharing class Promote_To_Reseller_Controller{

public String ptype { get; set; }
public String sacrowid{get;set;}
public String partnerLevel{get;set;}
//public string partnertype{get;set;}
public Account acc{get;set;}
public Third_Party_Account__c tparty{get;set;}
public boolean ptypeflag{get;set;}
public boolean plflag{get;set;}
public boolean submitflag{get;set;}
//public PageReference resPage{get;set;}
public String accName{get;set;}
public Promote_To_Reseller_Controller() {

sacrowid=ApexPages.currentPage().getParameters().get('srid');
sacrowid=sacrowid.replace(' ','+');
acc=[select id,name,Partner_Level__c,Partner_Type__c,NS_Partner_Tier__c  from account where Siebel_Row_Id__c=:sacrowid limit 1];
tparty=[select id,Name,DSGAccount__c,LatteOrgId__c,siebel_account_row_id__c,Partner_level__c,Partner_Level_Prior_Value__c,Partner_Type_Prior_Value__c,Partner_Type__c,Promote_To_Reseller_flag__c,StoreCaseDescription__c from Third_Party_Account__c where id=:ApexPages.currentPage().getParameters().get('id') limit 1];
        accName=tparty.Name;
         tparty.Partner_Level_Prior_Value__c= tparty.Partner_level__c;
         tparty.Partner_Type_Prior_Value__c=tparty.Partner_Type__c;
        
                if(acc.NS_Partner_Tier__c==null){
                tparty.Partner_level__c='None';
                partnerLevel='None';
                plflag=false;
                }else{
                 tparty.Partner_level__c=acc.NS_Partner_Tier__c;
                 partnerLevel=acc.NS_Partner_Tier__c;
                 plflag=true;
                }
         
            ptype='Reseller';
            tparty.Partner_Type__c=ptype;
          if(tparty.Promote_To_Reseller_flag__c) 
           submitflag=true;        
 system.debug('flag--'+ptypeflag+'ptype--'+ptype+'Partner_Type__c--'+tparty.Partner_Type__c);       
  }
 public PageReference cancel() {
        return new PageReference('/'+ApexPages.currentPage().getParameters().get('id'));
    } 
    
     public void Submit(){
       if(partnerLevel=='None'){
        plflag=false;
       }else if(partnerLevel!=null&&partnerLevel!='None'){
             plflag=true;
              //tparty.Partner_Level_Prior_Value__c= tparty.Partner_level__c;
             
             tparty.Partner_level__c=partnerLevel; 
            
             tparty.StoreCaseDescription__c=tparty.Name+'\n'+tparty.LatteOrgId__c+'\n'+tparty.siebel_account_row_id__c+'\n '+tparty.Partner_level__c+'\n'+tparty.Partner_Type__c;
             ptypeflag=true;
             tparty.DSGAccount__c=acc.id;
             tparty.Promote_To_Reseller_flag__c=true;
         update tparty;
        }

     }   
        
}
/*
 * Name: POPartyReviewController
 * Type: extension Apex Class
 * Test Class: POPartyReviewController_Test
 * Description:  Class called from VF Page POPartyReview
 * Change History:
 *=========================================================================================================
 * Version     Author               Date  Modified              Description
 * 1.0         Chetan                07/01/2020                1. Initial Version created
 */

public class POPartyReviewController {
    public List <Purchase_Order_Party__c> POParty {get; set;}
    public List <PO_Matched_Parties_Account__c> MatchedAccnts {get; set;}
    public List <PO_Matched_Parties_Contact__c> MatchedConts {get; set;}
    public string POPartyId {get; set;}
    public string MatchedAccntId {get; set;}
    public string MatchedContId {get; set;}
    public string MatchedConRec {get; set;}
    public string MatchedAccRec {get; set;}
    Purchase_Order_Party__c ParRec = new Purchase_Order_Party__c();
    PO_Matched_Parties_Account__c SelAcc= new PO_Matched_Parties_Account__c();
    PO_Matched_Parties_Contact__c SelCon= new PO_Matched_Parties_Contact__c();
    list <Purchase_Order_Party__c> UpdateValue= new list <Purchase_Order_Party__c>();
    map<string, Purchase_Order_Party__c> UpdateMap= new  map<string, Purchase_Order_Party__c>();
    map<set<Id>, sObject> ObjMap=new map<set<Id>, sObject>();
    map<string, Purchase_Order_Party__c> Partymap= new map<string, Purchase_Order_Party__c>();
    map<string, PO_Matched_Parties_Account__c> MtchAct = new map<string, PO_Matched_Parties_Account__c>();
    map<string, PO_Matched_Parties_Contact__c> MtchCon = new map<string, PO_Matched_Parties_Contact__c>();
    set<id> MtchIds= new set<Id>();
    list<sObject> UpdateList = new list<sObject>();
    public POPartyReviewController (ApexPages.StandardController controller){
        
        POParty = [SELECT Id, Account_Name__c, Address_Line_1__c, City__c, Contact_Email__c, Contact_First_Name__c, Contact_Last_Name__c, Country__c, Complete_Address__c
                ,Matched_Account__c,Matched_Contact__c, PO_Party_Type__c, State__c, Zip_Postal_Code__c,Contact_Name__c, Account_Status__c, Contact_Status__c 
                from Purchase_Order_Party__c
                where Purchase_Order__c =: ApexPages.currentpage().getParameters().get('id') order by PO_Party_Type__c];
             
    }
    public Pagereference GetMatchedParty(){
        if(POParty.size()>0)
        {
                for(Purchase_Order_Party__c par : POParty)
            {
                UpdateMap.put(par.Id, par);
                MtchIds.add(par.Id);
                }
        }
       System.debug('CSETHI: Party Map: ' +UpdateMap);  
        if(POPartyId!=null){
                          MatchedAccnts =[SELECT id, Matched_Account__c, Matched_Party_Type__c, Match_Percent__c, Parent_PO_Party__c, Select__c, Account_Country__c,
                          Account_Region__c,Account_Site__c,Account_Type__c                
                          from PO_Matched_Parties_Account__c
                          where Purchase_Order__c=: ApexPages.currentpage().getParameters().get('id') and Parent_PO_Party__c=: POPartyId and Account_Type__c=:'Commercial'LIMIT 4];
               
            
            System.debug('CSETHI: Inside Getmatchedparty:POPartyId ' +POPartyId + '::Matched Accounts: ' +MatchedAccnts );
            
            MatchedConts=[SELECT id, Matched_Contact__c, Matched_Party_Type__c, Match_Percent__c, Parent_PO_Party__c, Related_Account__c,Contact_Email__c
                         ,Contact_Phone__c, PurchaseOrder__c, Purchase_Order_Party__c, Account_Site__c, County__c,Country__c
                         from PO_Matched_Parties_Contact__c
                         where Parent_PO_Party__c=: POPartyId LIMIT 4];
            
            System.debug('CSETHI: Inside Getmatchedparty:POPartyId ' +POPartyId + '::Matched Contacts: ' +MatchedConts );
            UpdateRecs();
        }
        
    return null;
    }
    Public PageReference UpdateRecs(){
        if(MatchedAccntId!=null ||MatchedContId!=null ){
                
                if(MatchedAccntId!=null)
                {
                    ParRec.Id=UpdateMap.get(POPartyId).Id;
                    ParRec.Matched_Account__c= MatchedAccntId;
                    ParRec.Account_Status__c = 'Existing Record';
                    
                }
                else{
                        ParRec.Id=UpdateMap.get(POPartyId).Id;
                        ParRec.Account_Status__c = 'New';  
                }
                if(MatchedContId!=null){
                      
                      ParRec.Id=UpdateMap.get(POPartyId).Id;
                      ParRec.Matched_Contact__c= MatchedContId ;
                      ParRec.Contact_Status__c = 'Existing Record';
                        
                    }
                else{
                        ParRec.Id=UpdateMap.get(POPartyId).Id;
                        ParRec.Contact_Status__c = 'New';  
                }
                
                if(ParRec!=null){
                    Partymap.put(UpdateMap.get(POPartyId).Id, ParRec);
                    System.debug('CSETHI: Inside Getmatchedparty:UpdateMatchedParty ' +POPartyId + '::Size' + Partymap.keySet() + '::Matched Rec: ' +Partymap );
                }
            if(MatchedAccRec!=null){
                SelAcc.Id= MatchedAccRec;
                SelAcc.Select__c= true;
                MtchAct.put(MatchedAccRec, SelAcc);
            }
            if(MatchedConRec!=null)  {
                SelCon.Id=MatchedConRec;
                SelCon.Select__c=true;
                MtchCon.put(MatchedConRec, SelCon);
            }
                       
       }
      return null;
    }
    public PageReference saveSelection()
        {
            Set<sobject> DupSet = new Set<sobject>();
                List<sobject> FinalList = new List<sobject>();
            if(Partymap.size()>0){
                UpdateList.addAll(Partymap.values())  ;
                UpdateList.addAll(MtchCon.values())  ;
                UpdateList.addAll(MtchAct.values())  ;
                System.debug('CSETHI: SaveInitialList:ListSize ' +UpdateList.size()+'  Values:: ' +UpdateList );
                DupSet.addAll(UpdateList);
                FinalList.addAll(DupSet);
                System.debug('CSETHI: SaveInitialList:ListSize ' +FinalList.size()+'  Values:: ' +FinalList );
                        update  FinalList;
         }
            
            PageReference page = new PageReference( '/apex/POPartyReview?Id='+ ApexPages.currentpage().getParameters().get('id'));
            page.setRedirect(true);
            return page;
                     
        }
        public PageReference saveAndReturn()
        {
            UpdateList.clear();
            Purchase_Order__c POHeader = new Purchase_Order__c();
            POHeader.Id=ApexPages.currentpage().getParameters().get('id');
            POHeader.Party_Match_Done__c=true;
            UpdateList.add(POHeader);
            update UpdateList;
            PageReference page = new PageReference( '/apex/POOpptyMatch?Id='+ ApexPages.currentpage().getParameters().get('id'));
            page.setRedirect(true);
            return page;
                     
        }
        public PageReference Cancel()
        {
            PageReference page = new PageReference( '/lightning/r/Purchase_Order__c/'+ ApexPages.currentpage().getParameters().get('id')+ '/view');
            page.setRedirect(true);
            return page;
                     
        }
                public PageReference Previous()
        {
            PageReference page = new PageReference( '/apex/POLineReview?Id='+ ApexPages.currentpage().getParameters().get('id'));
            page.setRedirect(true);
            return page;
                     
        }
}
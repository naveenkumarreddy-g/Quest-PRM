@RestResource(urlMapping='/api/v1/LocationsMerge/*')
global class QSTMergeLocations {
  
    global class inputRequest{
        string locationMDMId;
        string accountMDMId;
        list<string> duplicateLocations;
    }
    global class serviceResponse{
        String success;
        String message;
    }
     @HttpPost
    global static serviceResponse MergeLocations() {
    string SurvivorId ;
        map<string, SObject> ToUpdate = new map<string, SObject>();
        map<string, Contract> ContractUpd = new map<string, Contract>();
        map<string, Opportunity> OpptyUpd = new map<string, Opportunity>();
        map<string, Order> OrdUpd = new map<string, Order>();
        map<string, SBQQ__Quote__c> QuoteUpd = new map<string, SBQQ__Quote__c>();
        List <SObject> ObLst = new List<SObject>();
    	list<Location__c> LocRecs =new list<Location__c>();	
        List<Location__c> SurvivorRec= new List<Location__c>();
        String requestBody = RestContext.request.requestBody.toString();
       inputRequest req = (inputRequest)JSON.deserialize(requestBody, inputRequest.class);
        serviceResponse response = new serviceResponse();
       System.debug('Call Parameters: ' +  req);
        set<string> Ids= new set<string>();
        if(req.locationMDMId!='' && !Ids.contains(req.locationMDMId)){
           SurvivorRec=[SELECT Id, Account__c,MDM_ID__c, SFDC_Location_Id__c, Is_Primary_End_User_Location__c from Location__c where MDM_ID__c =: req.locationMDMId limit 1];
        if(SurvivorRec.size()<=0){
            response.message='No Survivor record found with this MDM ID.';
        	response.success='False';
            return response;
        }
        }
        else{
            response.message='Survivor Id cannot be null.';
        	response.success='False';
            return response;
        }
        if(req.duplicateLocations.size()>0)
            Ids.addAll(req.duplicateLocations);
        else{
            response.message='Victim Id cannot be null.';
            response.success='False';
            return response;
        }
        System.debug('Merge MDM Ids: ' +  Ids);
        LocRecs= [SELECT id,Account__c,MDM_ID__c, SFDC_Location_Id__c, Is_Primary_End_User_Location__c, (Select id, Ship_To_Location__c from Contracts__r) ST_Contract, (Select id, Bill_To_Location__c from Contracts1__r) BT_Contract,(Select id, Account_Location__c from Contracts2__r) EU_Contract,  
                  (select Id, Bill_To_Location__c, Account_Location__c, Ship_To_Location__c  from Opportunities_BillTo__r) BT_Oppty, (select Id, Account_Location__c from Opportunities_EndUser__r) EU_Oppty, (select Id, Ship_To_Location__c from Opportunities_ShipTo__r) ST_Oppty,
                  (SELECT Id, Bill_To_Location__c,End_User_Location__c,Ship_To_Location__c from Orders__r) BT_Order, (SELECT Id, End_User_Location__c from Orders1__r) EU_Order, (SELECT Id, Ship_To_Location__c from Orders2__r) ST_Order,
                  (select id, Bill_To_Location__c,End_User_Location__c,Ship_To_Location__c from Quotes_BillToLocation__r) BT_Quote, (select id, End_User_Location__c from Quotes_EndUserLocation__r) EU_Quote, (select id, Ship_To_Location__c from Quotes_ShipToLocation__r) ST_Quote 
                  from Location__c where MDM_ID__c IN : Ids ];
        System.debug('Victim Related Records: ' +  LocRecs);
        set<id> OppIds = new set<Id>();
        set<id> ContractIds = new set<Id>();
        set<id> QuoteIds = new set<Id>();
        set<id> OrderIds = new set<Id>();
        set<id> VictimIds = new set<id>();
        if(LocRecs.size()<=0){
            response.message='No Location Records found for Victim MDM Ids';
			response.success='False';
            return response;
        }
        if (LocRecs.size()>0 && SurvivorRec.size()>0){
            for (Location__c Rec : LocRecs){
                VictimIds.add(Rec.Id);
            	if(Rec.Opportunities_BillTo__r.size()>0){
                     for (Opportunity OppRec: Rec.Opportunities_BillTo__r){
                       OppIds.add(OppRec.id);  
                     } 
                 }
                 if(Rec.Opportunities_ShipTo__r.size()>0){
                     for(Opportunity OppRec: Rec.Opportunities_ShipTo__r)
                         OppIds.add(OppRec.id);
                 }
                 if(Rec.Opportunities_EndUser__r.size()>0){
                     for(Opportunity OppRec: Rec.Opportunities_EndUser__r)
                         OppIds.add(OppRec.id);
                 } 
                 if(Rec.Quotes_BillToLocation__r.size()>0){
                     for (SBQQ__Quote__c QuoteRec: Rec.Quotes_BillToLocation__r){
                      QuoteIds.add(QuoteRec.id);   
                     }
                 }
                 if(Rec.Quotes_EndUserLocation__r.size()>0){
                     for (SBQQ__Quote__c QuoteRec: Rec.Quotes_EndUserLocation__r){
                      QuoteIds.add(QuoteRec.id);   
                     }
                 }
                 if(Rec.Quotes_ShipToLocation__r.size()>0){
                     for (SBQQ__Quote__c QuoteRec: Rec.Quotes_ShipToLocation__r){
                       QuoteIds.add(QuoteRec.id);  
                     }
                 }
                 if(Rec.Orders__r.size()>0){
                     for (Order OrdRec: Rec.Orders__r){
                      OrderIds.add(OrdRec.id);   
                     }
                 }
                 if(Rec.Orders1__r.size()>0){
                     for (Order OrdRec: Rec.Orders1__r){
                        OrderIds.add(OrdRec.id); 
                     }
                 }
                 if(Rec.Orders2__r.size()>0){
                     for (Order OrdRec: Rec.Orders2__r){
                         OrderIds.add(OrdRec.id);
                     }
                 }
                 if(Rec.Contracts__r.size()>0 ){
                     for (Contract ConRec: Rec.Contracts__r){
                         ContractIds.add(ConRec.id);
                     }
                 }
                 if(Rec.Contracts1__r.size()>0){
                     for (Contract ConRec: Rec.Contracts1__r){
                          ContractIds.add(ConRec.id);
                     }
                 }
                 if(Rec.Contracts2__r.size()>0){
                     for (Contract ConRec: Rec.Contracts2__r){
                          ContractIds.add(ConRec.id);
                     }
                 }
          
        }
       System.debug('ToUpdate Records: ' +  ContractIds+ ' : '+ OrderIds+' : '+ QuoteIds+ ' : '+ OppIds);
         System.debug('VictimsId Records: ' + VictimIds);   
            if(OppIds.size()>0){
                List<Opportunity> OppList= [Select id,Bill_To_Location__c, Account_Location__c, Ship_To_Location__c from Opportunity where id in:OppIds ];
                if(OppList.size()>0){
                    for(Opportunity OppRec : OppList){
                       if(VictimIds.contains(OppRec.Ship_To_Location__c))
                        OppRec.Ship_To_Location__c= SurvivorRec[0].id;
                       if(VictimIds.contains(OppRec.Account_Location__c))
                           OppRec.Account_Location__c= SurvivorRec[0].id;
                       if(VictimIds.contains(OppRec.Bill_To_Location__c))
                            OppRec.Bill_To_Location__c= SurvivorRec[0].id;
                        OpptyUpd.put(OppRec.id, OppRec);
                    }
                }
            }
            if(OrderIds.size()>0){
                list<Order> OrdList=[select id, Bill_To_Location__c, End_User_Location__c, Ship_To_Location__c from order where Id IN: OrderIds];
                if(OrdList.size()>0){
                    for(Order OrdRec : OrdList){
                     if(VictimIds.contains(OrdRec.Bill_To_Location__c)) 
                         OrdRec.Bill_To_Location__c= SurvivorRec[0].id;
                     if(VictimIds.contains(OrdRec.End_User_Location__c))
                         OrdRec.End_User_Location__c= SurvivorRec[0].id;
                     if(VictimIds.contains(OrdRec.Ship_To_Location__c))
                         OrdRec.Ship_To_Location__c= SurvivorRec[0].id;
                        OrdUpd.put(OrdRec.id, OrdRec);
                    }
                   
                }
            }
            if(QuoteIds.size()>0){
                list<SBQQ__Quote__c> QuoteList=[select id,Bill_To_Location__c, End_User_Location__c, Ship_To_Location__c from SBQQ__Quote__c where Id IN: QuoteIds];
                if(QuoteList.size()>0){
                    for (SBQQ__Quote__c QuoteRec: QuoteList){
                     if(VictimIds.contains(QuoteRec.Ship_To_Location__c)) 
                        QuoteRec.Ship_To_Location__c= SurvivorRec[0].id;
                     if(VictimIds.contains(QuoteRec.End_User_Location__c))
                        QuoteRec.End_User_Location__c= SurvivorRec[0].id;
                     if(VictimIds.contains(QuoteRec.Bill_To_Location__c))
                        QuoteRec.Bill_To_Location__c= SurvivorRec[0].id;
                        QuoteUpd.put(QuoteRec.id, QuoteRec);
                    }
                }
            }
            if(ContractIds.size()>0){
                List<Contract> ContList=[select id, Ship_To_Location__c,Bill_To_Location__c, Account_Location__c from Contract where Id in:ContractIds ];
                if(ContList.size()>0){
                    for (Contract ContRec: ContList){
                        if(VictimIds.contains(ContRec.Ship_To_Location__c))
                           ContRec.Ship_To_Location__c = SurvivorRec[0].id ;
                        if(VictimIds.contains(ContRec.Account_Location__c))
                            ContRec.Account_Location__c= SurvivorRec[0].id;
                        if(VictimIds.contains(ContRec.Bill_To_Location__c))
                            ContRec.Bill_To_Location__c= SurvivorRec[0].id;
                         ContractUpd.put(ContRec.id, ContRec);                             
                    }
                }
            }
      
     	if(ContractUpd.size()>0)
           ObLst.addAll(ContractUpd.values());
        if(OpptyUpd.size()>0)
            ObLst.addAll(OpptyUpd.values());
        if(OrdUpd.size()>0)
            ObLst.addAll(OrdUpd.values());
        if(QuoteUpd.size()>0)
            ObLst.addAll(QuoteUpd.values());
        if(ObLst.size()>0){
            try{
                System.debug('ToUpdate Final List: ' +  ObLst + ' Size : ' + ObLst.size());
                update ObLst;
             	}catch (exception e){
               response.success='False';
               response.message= 'Error encountered for Merge: ' + e.getMessage();
            }
        }
           if(LocRecs.size()>0){
                try{
                  delete LocRecs;
                  response.success='True';
               	  response.message= 'Merge successful';
                }catch (exception e){
               response.success='False';
               response.message= 'Error encountered for Delete: ' + e.getMessage();
            }
            }
       	
    }
     return response;
  }

}
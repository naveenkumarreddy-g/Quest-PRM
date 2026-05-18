/*
*********************************************************
Class Name         : LeadTriggerHandler
Created Date       : December 20, 2023
@description       : This class will handle all logic of Lead trigger
@author            : Upendra Kumar

LDW 2/24/25 ADO 9587 users need to be able to update cognism or zoom info leads in the UI to provide
     missing address information in order to get past the MDM requirements.  Currently the logic doesn't allow
     an update because we update the custom fields in the UI but logic assumes that cognism and zoom info addresses
     only come from integration to the standard address fields. so when updating the custom fields on a cognism or
     zoominfo lead I need to know if we're updating the custom fields because of the sync from standard to custom
     (integration) or custom to standard (ui).  Unfortunately it all comes through as being updated by the rep.
     no other distinction. So rewriting the logic to either copy custom to standard or vice versa depending on
	current user (IMPartner) or "not cognism and not zoom info" or "changing standard or custom field check"
    
*********************************************************
*/
public class LeadTriggerHandler {
    
    Static Map<String, String> stateMap = new Map<String, String>();
    Static Map<String, String> countryMap = new Map<String, String>();
    Static Map<String, String> regionMap = new Map<String, String>();
    Static Map<String, String> subRegion1Map = new Map<String, String>();
    Static Map<String, String> subRegion2Map = new Map<String, String>();
    Static Set<String> postalCodes = new Set<String>();
    Static Map<Id, Lead> contactIdToLeadMap = new Map<Id, Lead>();
    Static Set<Id> convertedOppIds = new Set<Id>();
    Static Set<Id> setUserID = new Set<Id>();
    static Id DealRegRec= Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName()
            .get('Deal_Registration_Lead_Record_Type').getRecordTypeId();
    
    /*
    *********************************************************
    Method Name        : handleBeforeInsert
    Created Date       : December 20, 2023
    @description       : This method will handle all before insert logic
    @author            : Upendra Kumar
    *********************************************************
    */
    public static void handleBeforeInsert(List<Lead> newLeadList){ //**** BEFORE INSERT
        For(Lead objLead : newLeadList){
            
            //Maps are used in copyStandardAddressToCustom so this is ok on insert, impartner/cognism/zoominfo integrate to standard fields.
            //  But it's also used for currency, we need to get both standard and custom regardless of creator or integrated field.
            stateMap.put(objLead.State, null);
			stateMap.put(objLead.state__c, null);            	
            countryMap.put(objLead.Country, null);
            countryMap.put(objLead.country__c, null);
            
            system.debug('*** ldw handleBeforeInsert, state is ' + objLead.state);
            system.debug('*** ldw handleBeforeInsert, state id is ' + objLead.state__c);
            system.debug('*** ldw handleBeforeInsert, country is ' + objLead.country);
            system.debug('*** ldw handleBeforeInsert, country id is ' + objLead.country__c);
            
            //Only used in copyCustomAddressToStandard
            if(objLead.Zip_Postal_Code__c != null){
                postalCodes.add(objLead.Zip_Postal_Code__c);
            }
        }
        
        List<State__c> stateList = [SELECT Id, Name FROM State__c WHERE Name IN : stateMap.keyset() or id in :stateMap.keyset()];
        List<Country__c> countryList = [SELECT Id, Name, Global_Geographic_Region__c, sales_region_lvl1__c, sales_region_lvl2__c FROM Country__c WHERE Name IN : countryMap.keyset() or id in :countryMap.keyset()];
        
        system.debug('*** ldw handleBeforeInsert, countryList is ' + countryList);
        
        For(State__c objState : stateList){
            stateMap.put(objState.Name, objState.Id);
        }
        
        For(Country__c objCountry : countryList){
            system.debug('*** ldw handleBeforeInsert, region is ' + objCountry.Global_Geographic_region__c);
            
            countryMap.put(objCountry.Name, objCountry.Id);
            regionMap.put(objCountry.Name, objCountry.Global_Geographic_Region__c);
            subRegion1Map.put(objCountry.Name, objCountry.sales_region_lvl1__c);
            subRegion2Map.put(objCountry.Name, objCountry.sales_region_lvl2__c);
        }
        
        for(User objUser : [SELECT Id FROM User WHERE DLT__C != '' AND isActive = True]){
            setUserID.add(objUser.Id);
        }
        
        if(postalCodes.size() > 0){
            CopyAddressFromPostalCode.GetAddressData(postalCodes);
        }
        
        /*********************************************************************************************
        ******************************************* LOGIC ********************************************
        *********************************************************************************************/
        for(Lead objLead : newLeadList){
            
            //Logic of trigger name Lead
            mapOwnerAndDLT(objLead);
            
            //LDW 2/24/25 ADO 9587
            if (whichAddressFieldsChanged(objLead, null) == 'standard')
            {
                //LeadTAHelper.copyStandardAddressFieldsIMPartnerUser
                //copyStandardAddressFieldsIMPartnerUser(objLead);
                copyStandardAddressToCustom(objLead);
            }
            else if (whichAddressFieldsChanged(objLead, null) == 'custom')
            {
                //LeadTAHelper.copyAddressFields
                //copyAddressFields(objLead);
                copyCustomAddressToStandard(objLead);
            }
            
            //ADO 9080 only default the currency on insert (moved out of copy standard address fields)
            //ADO 12875 deal reg record type is set via workflow based on lead source, apparently after this code runs since
            //  the currency is still changing for deal reg leads.  Look at lead source.  Changing order - if lead
            //  source is deal reg or if record type is deal reg then always USD, else figure based on logic.
            if(objLead.LeadSource == 'Deal Registration' || (DealRegRec!=null && objLead.recordtypeid == DealRegRec))
            	objLead.CurrencyIsoCode = getLeadCurrency(objLead.country, true);
            else
               objLead.CurrencyIsoCode = getLeadCurrency(objLead.country, false);
            
            //Logic of trigger name TrgLeadCountryState
            trgLeadCountryState(objLead, null);
            
        }
    }
    
    /*
    *********************************************************
    Method Name        : handleAfterInsert
    Created Date       : December 20, 2023
    @description       : This method will handle all after insert logic
    @author            : Upendra Kumar
    *********************************************************
    */
    public static void handleAfterInsert(List<Lead> newLeadList){ //**** AFTER INSERT
    }
    
    /*
    *********************************************************
    Method Name        : handleBeforeUpdate
    Created Date       : December 20, 2023
    @description       : This method will handle all before update logic
    @author            : Upendra Kumar
    *********************************************************
    */
    public static void handleBeforeUpdate(List<Lead> newLeadList, Map<Id, Lead> oldLeadMap){ //**** BEFORE UPDATE
        
        For(Lead objLead : newLeadList){

            //Maps are only used in copyStandardAddressToCustom so this is ok on insert, these 3 integrate to standard fields.
            //  On update, if we're updating custom fields this won't matter because it's not being used.  If we're updating
            //  standard fields via any of the 3 integrations then this will be used.
            if(UserInfo.getUserId() == label.Impartner_Name || 
               objLead.Last_Integrated_By__c == 'Zoominfo' || 
               objLead.Last_Integrated_By__c == 'Cognism'){
                   stateMap.put(objLead.State, null);
                   countryMap.put(objLead.Country, null);
               }
            
            //Only used in copyCustomAddressToStandard
            if(objLead.Zip_Postal_Code__c != null){
                postalCodes.add(objLead.Zip_Postal_Code__c);
            }
        }
        
        List<State__c> stateList = [SELECT Id, Name FROM State__c WHERE Name IN : stateMap.keyset()];
        List<Country__c> countryList = [SELECT Id, Name, Global_Geographic_Region__c FROM Country__c WHERE Name IN : countryMap.keyset()];
        
        For(State__c objState : stateList){
            stateMap.put(objState.Name, objState.Id);
        }
        
        For(Country__c objCountry : countryList){
            countryMap.put(objCountry.Name, objCountry.Id);
            regionMap.put(objCountry.Name, objCountry.Global_Geographic_Region__c);
        }     
        
        for(User objUser : [SELECT Id FROM User WHERE DLT__C != '' AND isActive = True]){
            setUserID.add(objUser.Id);
        }
        
        if(postalCodes.size() > 0){
            CopyAddressFromPostalCode.GetAddressData(postalCodes);
        }
        
        /*********************************************************************************************
        ******************************************* LOGIC ********************************************
        *********************************************************************************************/
        for(Lead objLead : newLeadList){
            
            //Get old lead to see what's changing
            lead oldLead = oldLeadMap.containskey(objLead.id) ? oldLeadMap.get(objLead.id) : null;
            
            //Logic of trigger name Lead
            mapOwnerAndDLT(objLead);
            
            //LDW 2/24/25 ADO 9587
            if (whichAddressFieldsChanged(objLead, oldLead) == 'standard')
            {
                //LeadTAHelper.copyStandardAddressFieldsIMPartnerUser
                //copyStandardAddressFieldsIMPartnerUser(objLead);
                copyStandardAddressToCustom(objLead);
            }
            else if (whichAddressFieldsChanged(objLead, oldLead) == 'custom')
            {
                //LeadTAHelper.copyAddressFields
                //copyAddressFields(objLead);
                copyCustomAddressToStandard(objLead);
            }
            
            //Logic of trigger name TrgLeadCountryState
            trgLeadCountryState(objLead, oldLeadMap);
        }
    }
    
    /*
    *********************************************************
    Method Name        : handleAfterUpdate
    Created Date       : December 20, 2023
    @description       : This method will handle all after update logic
    @author            : Upendra Kumar
    *********************************************************
    */
    public static void handleAfterUpdate(List<Lead> newLeadList, Map<Id, Lead> oldLeadMap){ //**** AFTER UPDATE
        set<id> leadAssignIdSet = new set<id>();
        map<id, id> leadOwnerMap = new map<id, id>();
        
        Id partnerRegistrationRTId = 
            Schema.SObjectType.Lead.getRecordTypeInfosByDeveloperName()
            .get('Partner_Registration_Lead_Record_Type').getRecordTypeId();
        List<Account> listOfAcc = new List<Account>();
        set<Id> CallForMDM_IDs= new set<Id>();
        map<string, string> OpptyCon = new map<string, string>();
        for (Lead objLead : newLeadList){
            leadOwnerMap.put(objLead.Id, objLead.ownerid);
            
            if (objLead.run_assignment__c && !oldLeadMap.get(objLead.id).run_assignment__c)
            	leadAssignIdSet.add(objLead.id);
            
            if(objLead.IsConverted && objLead.ConvertedContactId != null){
                contactIdToLeadMap.put(objLead.ConvertedContactId, objLead);               
            }
            if(oldLeadMap.get(objLead.Id).IsConverted == false && 
               objLead.IsConverted == true &&
               objLead.ConvertedOpportunityId != null){
                   convertedOppIds.add(objLead.ConvertedOpportunityId);
               }
            if(objLead.IsConverted && objLead.RecordTypeId == partnerRegistrationRTId){
                Account objAcc = new Account(Id = objLead.ConvertedAccountId);
                objAcc.Type = 'Partner';
                objAcc.Partner__c = true;
                
                listOfAcc.add(objAcc);
            }
            if(objLead.ConvertedOpportunityId != null && objLead.ConvertedContactId != null)
                OpptyCon.put(objLead.ConvertedOpportunityId, objLead.ConvertedContactId);
            //Call MDM system for Search
            if(!objLead.IsConverted && String.valueOf(oldLeadMap.get(objLead.Id).status)!='EDQ Qualification' && String.valueOf(objLead.status)=='EDQ Qualification'){
              CallForMDM_IDs.add(objLead.Id); 
            }
        }
        
        /*********************************************************************************************
        ******************************************* LOGIC ********************************************
        *********************************************************************************************/        
        //Lead Conversion Updates to related objects
        if (contactIdToLeadMap != null && contactIdToLeadMap.size() > 0)
        {	
            updateContact();
            updateLeadActions();
            updateLeadTasks(leadOwnerMap);
        }
        setPrimaryContactRole();
        
        if(!listOfAcc.isEmpty()){
            update listOfAcc;
        }
        //Call MDM for Account details
        if(!CallForMDM_IDs.isEmpty())
           MDM_LeadHandler.CalloutMDM(CallForMDM_IDs);
        
        if(!executionFlowUtility.doNotFireLeadTrigger && leadAssignIdSet != null && leadAssignIdSet.size() > 0){
            executionFlowUtility.doNotFireLeadTrigger = true;
            //LeadAssignmentHandler.doLeadAssignment(newLeadList);
            LeadAssignmentHandler.doLeadAssignment(leadAssignIdSet);
        }
        if(OpptyCon.size()>0)
            UpdateOpportunityContact(OpptyCon);
    }
    
    /*
    *********************************************************
    Method Name        : handleBeforeDelete
    Created Date       : December 20, 2023
    @description       : This method will handle all before delete logic
    @author            : Upendra Kumar
    *********************************************************
    */    
    public static void handleBeforeDelete(List<Lead> oldLeadList){ //**** BEFORE DELETE
        
    }
    
    /*
    *********************************************************
    Method Name        : handleAfterDelete
    Created Date       : December 20, 2023
    @description       : This method will handle all after delete logic
    @author            : Upendra Kumar
    *********************************************************
    */
    public static void handleAfterDelete(List<Lead> oldLeadList){ //**** AFTER DELETE
        
    }
    
    /*
    *********************************************************
    Method Name        : handleAfterUndelete
    Created Date       : December 20, 2023
    @description       : This method will handle all after undelete logic
    @author            : Upendra Kumar
    *********************************************************
    */
    public static void handleAfterUndelete(List<Lead> newLeadList){ //**** AFTER UNDELETE
        
    }
    
    /*************************************************************************************************************
    ************************************************* Code Logic *************************************************
    *************************************************************************************************************/
    
    public static void mapOwnerAndDLT(Lead objLead){
        
        if(objLead.LeadSource != 'Partner Registration' && 
           objLead.LeadSource != 'Deal Registration'){
               if(((String)objLead.OwnerId).substring(0,3) == '005'){
                   objLead.Lead_Owner_ID__c = objLead.OwnerId;
               }
               else{
                   objLead.Lead_Owner_ID__c = null;
               }
           }
        
        if(setUserID.contains(objLead.OwnerId) && objLead.DLT__c == False){
            objLead.DLT__c = true;
        }
    }
    
    private static string updatephone(String phonenumvalue){
        
        phonenumvalue = phonenumvalue.replaceAll('[^0-9xX]', '');
        
        if(phonenumvalue.startsWith('1')){
            phonenumvalue= phonenumvalue.substring(1, phonenumvalue.length());
        }
        
        return phonenumvalue;
    }
    
    public static string whichAddressFieldsChanged(lead newLead, lead oldLead) {
        string std = 'standard';
        string cst = 'custom';
        string neither = '';

        //Leads that aren't ZoomInfo / Cognism /IMPartner are other leads, always created through UI (custom fields) or integrate to custom fields
        if (newLead.Last_Integrated_By__c != 'Zoominfo' && newLead.Last_Integrated_By__c != 'Cognism' && userinfo.getuserid() != label.Impartner_Name) return cst;

        //On insert, we won't have an old lead only new.  Use a dummy one to compare to.
        if (oldLead == null) oldLead = new Lead();
        
        //IMPartner / Cognism / ZoomInfo can be updated via integration (standard fields) or via UI (custom fields)
        if (fieldChange(oldLead.Street, newLead.Street) ||
           fieldChange(oldLead.City, newLead.City) ||
           fieldChange(oldLead.State, newLead.State) ||
           fieldChange(oldLead.PostalCode, newLead.PostalCode) ||
           fieldChange(oldLead.Country, newLead.country))
            return std;

        if (fieldChange(oldLead.Street__c, newLead.Street__c) ||
                fieldChange(oldLead.City__c, newLead.City__c) ||
                fieldChange(oldLead.State__c, newLead.State__c) ||
                fieldChange(oldLead.Zip_Postal_Code__c, newLead.Zip_Postal_Code__c) ||
                fieldChange(oldLead.Country__c, newLead.Country__c))
            return cst;
        
        return neither;
    }
        
    public static void copyCustomAddressToStandard(Lead objLead){
        
        system.debug('*** ldw copyCustomAddressToStandard');
        
        String loc = '';
        
        //LDW 2/24/25 ADO 9587
        //if(userinfo.getuserid() != label.Impartner_Name &&
        //   objLead.Last_Integrated_By__c != 'Zoominfo' && 
        //   objLead.Last_Integrated_By__c != 'Cognism') 
        //{      
        
            loc = objLead.Country__c + '_' + objLead.Zip_Postal_Code__c;  
            objLead.Street = objLead.Street__c;
            objLead.City = objLead.City__c;
            
            if(objLead.State__c == null && CopyAddressFromPostalCode.StateMap != null){
                objLead.State__c = CopyAddressFromPostalCode.StateMap.get(loc) != null ?
                    CopyAddressFromPostalCode.StateMap.get(loc) :
                null;                        
            }
            else if(objLead.City__c == null && CopyAddressFromPostalCode.CityMap != null){
                objLead.City__c = CopyAddressFromPostalCode.CityMap.get(loc) != null ?
                    CopyAddressFromPostalCode.CityMap.get(loc) :
                null;
            }
            
            if(objLead.State__c == null){
                objLead.State = '';
            }
            else if (objLead.State__c != null && 
                     CountryStateHelper.stateMap != null && 
                     CountryStateHelper.stateMap.get(objLead.State__c) != null){
                         objLead.State = CountryStateHelper.stateMap.get(objLead.State__c).VAL__c;
                     }
            objLead.PostalCode = objLead.Zip_Postal_Code__c;
            if (objLead.Country__c == null){
                objLead.Country = '';
            }
            else if(objLead.Country__c != null && 
                    CountryStateHelper.countryMap != null && 
                    CountryStateHelper.countryMap.get(objLead.Country__c) != null)
            {
                country__c ctry = CountryStateHelper.countryMap.get(objLead.Country__c);
                objLead.Country = ctry.Name;
            }
        //}
    }
    
    public static void copyStandardAddressToCustom(Lead objLead){
        
        system.debug('*** ldw copyStandardAddressToCustom');
        
        //LDW 2/24/25 ADO 9587
        //if(UserInfo.getUserId() == label.Impartner_Name || 
        //   objLead.Last_Integrated_By__c == 'Zoominfo' || 
        //   objLead.Last_Integrated_By__c == 'Cognism'){
        
               objLead.Street__c = objLead.Street;
               objLead.city__c = objLead.City;
               objLead.Zip_Postal_Code__c = objLead.PostalCode;
               objLead.State__c = stateMap.get(objLead.State);
               objLead.Country__c = countryMap.get(objLead.Country);
        
       //    }
        
        if(objLead.Phone != '' && objLead.Phone != null){
            String phoneNum = String.valueOf(objLead.Phone);
            if (!phoneNum.startsWith('+') && phoneNum.length() > 10){
                objLead.Phone = updatephone(phoneNum);
            }
        }
        
        if(objLead.MobilePhone != '' && objLead.MobilePhone != null){
            String mobNum = String.valueOf(objLead.MobilePhone);
            if (!mobNum.startsWith('+') && mobNum.length() > 10){
                objLead.MobilePhone = updatephone(mobNum);
            }
        }
    }
    
    public static string getLeadCurrency(string country, boolean isDealReg)
    {
        string region = regionMap.get(country);
        string subRegion1 = subRegion1Map.get(country);
        string subRegion2 = subRegion2Map.get(country);
        
        system.debug('*** ldw getLeadCurrency, country is ' + country);
        system.debug('*** ldw getLeadCurrency, region is ' + region);
        system.debug('*** ldw getLeadCurrency, subRegion1 is ' + subRegion1);
        system.debug('*** ldw getLeadCurrency, subRegion2 is ' + subRegion2);
        
        //ADO 12875 Deal Reg leads USD except for TEEAM - CEE, they're EUR.
        if (isDealReg)
        {
            if (subRegion1 == 'TEEAM' && subRegion2 == 'CEE')
        	    return 'EUR';
            else
                return 'USD';
        }
        
        //LDW CRMEHMT-1831 if more countries need to be mapped to lead default currency we should use currency field on the country record.
        //  Fixing this so when a lead is converted to an existing oppty we don't get an error on currency.  Doesn't solve all, hopefully 
        //  a majority so reps don't have to change currency on the lead manually.
        if (country == 'United Kingdom')
            return 'GBP';
        else if (region == 'EMEA')
            return 'EUR';
        else
            return 'USD';
    }
    
    public static void updateContact(){
        list<Contact> contactListToUpdate = new list<Contact>();
        
        for(Contact objCon : [SELECT Zip_Postal_Code__c, Street__c, State__c, Country__c, City__c 
                              FROM Contact 
                              WHERE Id IN : contactIdToLeadMap.keyset()]){
                 if(contactIdToLeadMap.containsKey(objCon.Id)){
                     Lead tempLead = contactIdToLeadMap.get(objCon.Id);
                     objCon.City__c = tempLead.City__c;
                     objCon.Country__c = tempLead.Country__c;
                     objCon.State__c = tempLead.State__c;
                     objCon.Street__c = tempLead.Street__c;
                     objCon.Zip_Postal_Code__c = tempLead.Zip_Postal_Code__c;
                     
                 }
                 contactListToUpdate.add(objCon);
             }
        if(contactListToUpdate.Size() > 0){
            update contactListToUpdate;
        }
    }
    
    public static void updateLeadActions(){
        list<Lead_Action__c> toUpd = new list<Lead_Action__c>();
        map<id,id> leadToConMap = new map<id,id>();
        
        for (id c : contactIdToLeadMap.keyset())
            leadToConMap.put(contactIdToLeadMap.get(c)?.id, c);
        
        for(Lead_Action__c la : [select id, lead__c, contact__c from lead_action__c where lead__c in :leadToConMap.keyset() and contact__c = null])
        {
            //10708 preserve lead id after conversion
            toUpd.add(new Lead_Action__c(Id = la.id, contact__c = leadToConMap.get(la.lead__c)));
        }
        
        if(toUpd.Size() > 0){
            update toUpd;
        }
    }
    
    public static void updateLeadTasks(map<id, id> leadOwnerMap){
        list<Task> toUpd = new list<Task>();
        map<id,id> leadToConMap = new map<id,id>();
        
        for (id c : contactIdToLeadMap.keyset())
            leadToConMap.put(contactIdToLeadMap.get(c)?.id, c);
        
        for(Task t : [select id, lead__c, contact__c, status, ownerid, lead__r.recordtype.developername from task where lead__c in :leadToConMap.keyset() and contact__c = null])
        {
            //on lead convert update status only on same owner's tasks, only for marketing leads, only when task status is new
            string newStatus = t.status;
            
            //ADO 18881 do the same for trial leads
            if (leadOwnerMap != null && leadOwnerMap.containskey(t.lead__c) && t.ownerId == leadOwnerMap.get(t.lead__c) && t.status == 'New' && 
                (t.lead__r.recordtype.developername == 'Marketing_Lead_Record_Type' || t.lead__r.recordtype.developername == 'Trial'))
            {
                newStatus = 'Oppty Created';
			}
            //10708 preserve lead id after conversion
            toUpd.add(new task(Id = t.id, contact__c = leadToConMap.get(t.lead__c), status = newStatus));
        }
        
        if(toUpd.Size() > 0){
            update toUpd;
        }
    }
    
    public static void setPrimaryContactRole(){
        
        list<OpportunityContactRole> oppContactRoles = new list<OpportunityContactRole>();
        
        if(convertedOppIds.size() > 0){
            for(OpportunityContactRole oppContactRole : [SELECT Id, Role 
                                                         FROM OpportunityContactRole 
                                                         WHERE OpportunityId IN : convertedOppIds]){
                     oppContactRole.Role = 'Other';
                     oppContactRole.IsPrimary = true;
                     oppContactRoles.add(oppContactRole);
                 }
        }
        if(oppContactRoles.size() > 0){
            update oppContactRoles;
        }
    }
    
    public static void UpdateOpportunityContact(Map<string, string> OpptyRecs){
        list<Opportunity> UpdLst= new list<Opportunity>();
        for(Opportunity Rec: [SELECT ID, End_User_Contact__c,Bill_to_Contact__c,Ship_to_Contact__c from Opportunity where id IN : OpptyRecs.Keyset()]){
            Rec.End_User_Contact__c= OpptyRecs.get(Rec.Id);
            Rec.Bill_to_Contact__c = OpptyRecs.get(Rec.Id);
            Rec.Ship_to_Contact__c = OpptyRecs.get(Rec.Id);
            UpdLst.add(Rec);
        }
        if(UpdLst.size()>0)
        update UpdLst;
    }
    
    public static void trgLeadCountryState(Lead objLead, Map<Id, Lead> oldLeadMap){
        if(oldLeadMap == null){
            if(objLead.CountryID__c != null && objLead.CountryID__c.startsWith('a0k')){
                objLead.Country__c = objLead.CountryID__c;
            }
        }
        
        if(objLead.Email != null){
            objLead.Domain__c = objLead.Email.substringAfter('@');
        }
        
        if(objLead.Phone != null){
            String countryCode = Utils.GetPhoneNumPart(objLead.Phone, Utils.PhoneNumberParts.CountryCode);
            String areaCode = null;
            
            //  Check for North American Area Code
            if(countryCode == null || countryCode == '1'){
                areaCode = Utils.GetPhoneNumPart(objLead.Phone, Utils.PhoneNumberParts.AreaCode);
            } 
            
            if(areaCode != null){
                // Before Assigning Area Code, further Check for Correct Length  
                if(areaCode.length() == 3){
                    objLead.Assignment_Area_Code__c = areaCode;
                }
            }
        }
        
        //Map status change date
        if(oldLeadMap != null && objLead.Status != oldLeadMap.get(objLead.Id).Status){
            objLead.Status_Date__c = Date.today();
        }
    }
    
	public static boolean fieldChange(string oldStr, string newStr)
	{
		if ((oldStr == null && newStr != null) ||
			(oldStr != null && newStr == null) ||
			(oldStr != newStr))
			return true;
		else
			return false;
	}       
	public static boolean fieldChange(id oldStr, id newStr)
	{
		if ((oldStr == null && newStr != null) ||
			(oldStr != null && newStr == null) ||
			(oldStr != newStr))
			return true;
		else
			return false;
	}	
    
}
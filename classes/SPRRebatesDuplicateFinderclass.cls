/*======================================================================================================= 
* Author : Hareesh Vennam
* Description: This Apex class is invoked from Process builder to find duplicate cases created from Email  
*              2 Case creation
* Created Date: 01/05/2017
* Change History: -N/A 
========================================================================================================*/
Public class SPRRebatesDuplicateFinderclass {
@InvocableMethod(label='Duplicate Finder for Cases')
    Public static void Dupefinder(list<string> Duplicate){
        list<case> Cases = [select id,contact.name,subject,contact.region__C,createddate from case where duplicate_finder__C in:duplicate offset 1];
        list<Case> Updatecases = new list<case>();
        for(case c :cases){
            c.Inquiry_Type__c = 'Duplicate Case';
            updatecases.add(c);
        }
        if(updatecases.size() > 0){
         update updatecases;   
        }
        
    }
}
/******************************************************************
 Name : QuestContactIFrameController
 Created By : Jeff Douglas
 Created Date : January 20, 1010
 Description : Controller class for the QuestContactIFrame
 page that queries for the contact's email and SSO Id but
 ensure that a null values are passed (instead of spaces) when
 the fields are blank.
********************************************************************/

public with sharing class QuestContactIFrameController {

  public String email {get;set;}
  public String ssoId {get;set;}
  public String estoreUrl{get;private set;}
  
    // initialize the controller
    public QuestContactIFrameController(ApexPages.StandardController controller) {
     
        /**
        * query for the fields as the standard controller may not pick them up if 
        * not part of the page layout. Can return the record since it will 
        * guarantee to exist if we are at this page.
        **/
        Contact c = [select SSO_ID__c, email from Contact where Id = :((Contact)controller.getRecord()).id];
        
        if (c.SSO_ID__c != null) {
            if (c.SSO_ID__c.length() > 1) ssoId = c.SSO_ID__c;
        }
        
        // will probably never be blank but just in case
    if (c.Email != null) {
      if (c.Email.length() > 1) email = c.Email;
    }
        
        estoreUrl = ServerUrl__c.getall().get('estoreURL').ServerUrl__c;   
    }       


}
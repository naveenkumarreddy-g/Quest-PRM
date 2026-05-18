// =================================================================
// Component: Salesforce CPQ Data Fix Email Notification - Interface
//    Author: Ramesh Bellamkonda
// Copyright: 2020 by Quest Software
//   Purpose: Standard Interface that is implemented by all Services 
//   			that support automated Email notification of any data issues 
//   			pertaining to any object like Order, Contracts, Entitlements etc. 
// =================================================================
// ChangeLog: 2020-11-20 RB Initial version.
// =================================================================
global interface ISBDFEmailNotificationService {
    
    Object prepareData();
     
}
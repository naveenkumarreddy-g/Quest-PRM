/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class is a cache of various sObject records pulled from the database via SOQL queries.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVCache {
    //
    // --- Cached Components ----------------------------------------------------------------------
    //

    // Use lazy loading for this SOQL resource
    global static Organization SFDCOrganization {
        get {
            if (SFDCOrganization == null) {
                SFDCOrganization = [
                    SELECT Name, OrganizationType, FiscalYearStartMonth, UsesStartDateAsFiscalYearName
                    FROM Organization
                    WHERE Id = :Userinfo.getOrganizationId()
                    LIMIT 1
                ];
                //RVLog.debug('RVCache.SFDCOrganization.01', 'SFDCOrganization: [' + SFDCOrganization + ']');
            }
            return SFDCOrganization;
        }
        private set;
    }
    
    // Lazy load record type list
    global static List<RecordType> RecordTypes {
        get {
            if (RecordTypes == null) {
                RecordTypes = [SELECT Name, DeveloperName, SobjectType FROM RecordType WHERE isActive = true];
                //RVLog.debug('RVCache.RecordTypes.01', 'RecordTypes: [' + RecordTypes + ']');
            }
            return RecordTypes;
        }
    }

    // Lazy load Active User list
    global static List<User> ActiveUsers {
        get {
            if (ActiveUsers == null) {
                ActiveUsers = [SELECT Name, Username, ProfileId FROM User WHERE isActive = true];
                //RVLog.debug('RVCache.ActiveUsers.01', 'ActiveUsers: [' + ActiveUsers + ']');
            }
            return ActiveUsers;
        }
    }

    // Lazy load Active User Lookup by Username
    global static Map<String, User> LookupActiveUsersByUserName {
        get {
            if (LookupActiveUsersByUserName == null) {
                LookupActiveUsersByUserName = new Map<String, User> ();
                for (User aUser : ActiveUsers) {
                    LookupActiveUsersByUserName.put(aUser.Username, aUser);
                }
                //RVLog.debug('RVCache.LookupActiveUsersByUserName.01', 'LookupActiveUsersByUserName: [' + LookupActiveUsersByUserName + ']');
            }
            return LookupActiveUsersByUserName;
        }
    }

    // Lazy load Active User Lookup by Id
    global static Map<Id, User> LookupActiveUsersById {
        get {
            if (LookupActiveUsersById == null) {
                LookupActiveUsersById = new Map<Id, User> (ActiveUsers);
                //RVLog.debug('RVCache.LookupActiveUsersById.01', 'LookupActiveUsersById: [' + LookupActiveUsersById + ']');
            }
            return LookupActiveUsersById;
        }
    }
}
global class qst_ContactEmailDomainBatch implements Database.Batchable<SObject> {

    private Set<Id> contactIds;
    private List<Id> contactIdList;

    global qst_ContactEmailDomainBatch() {
        this.contactIds    = null;
        this.contactIdList = null;
    }

    global qst_ContactEmailDomainBatch(Set<Id> contactIds) {
        this.contactIds    = contactIds;
        this.contactIdList = new List<Id>(contactIds);
    }

    global qst_ContactEmailDomainBatch(Id contactId) {
        this.contactIds    = new Set<Id>{ contactId };
        this.contactIdList = new List<Id>{ contactId };
    }

    // ── start ──────────────────────────────────────────────────────────────────
    global Database.QueryLocator start(Database.BatchableContext bc) {

        if (contactIdList != null && !contactIdList.isEmpty()) {
            // Also filter: only contacts whose Account has no domain yet
            return Database.getQueryLocator(
                'SELECT Id, Email, AccountId ' +
                'FROM Contact ' +
                'WHERE Id IN :contactIdList ' +
                'AND Email != null ' +
                'AND AccountId != null ' +
                'AND Account.qst_prm_Email_Domain__c = null'
            );
        }

        return Database.getQueryLocator(
            'SELECT Id, Email, AccountId ' +
            'FROM Contact ' +
            'WHERE Email != null ' +
            'AND AccountId != null ' +
            'AND Account.qst_prm_Email_Domain__c = null'
        );
    }

    // ── execute ────────────────────────────────────────────────────────────────
    global void execute(Database.BatchableContext bc, List<Contact> contacts) {

        System.debug('>>> Batch execute() fired. Contact count: ' + contacts.size());

        if (contacts.isEmpty()) {
            System.debug('>>> No contacts to process — all linked Accounts already have a domain set.');
            return;
        }

        // Collect AccountIds from this batch chunk
        Set<Id> accountIds = new Set<Id>();
        for (Contact con : contacts) {
            accountIds.add(con.AccountId);
        }

        // Double-check at Account level — re-query to confirm field is still blank
        // Prevents race condition if another batch chunk updated the same Account
        Map<Id, Account> accountsWithNoDomain = new Map<Id, Account>([
            SELECT Id, qst_prm_Email_Domain__c
            FROM Account
            WHERE Id IN :accountIds
            AND qst_prm_Email_Domain__c = null
        ]);

        System.debug('Accounts eligible for update: ' + accountsWithNoDomain.keySet());

        Map<Id, String> accountDomainMap = new Map<Id, String>();

        for (Contact con : contacts) {
            System.debug('Processing Contact: ' + con.Id + ' | Email: ' + con.Email + ' | AccountId: ' + con.AccountId);

            // Skip if Account already has a domain (safety net)
            if (!accountsWithNoDomain.containsKey(con.AccountId)) {
                System.debug('Skipping — Account already has domain: ' + con.AccountId);
                continue;
            }

            if (con.Email != null && con.Email.contains('@')) {
                String domain = con.Email.substringAfter('@').toLowerCase().trim();
                System.debug('Extracted domain: ' + domain);

                // Only set once per Account per batch chunk
                if (!accountDomainMap.containsKey(con.AccountId)) {
                    accountDomainMap.put(con.AccountId, domain);
                }
            }
        }

        System.debug('Account domain map: ' + accountDomainMap);

        List<Account> accountsToUpdate = new List<Account>();
        for (Id accountId : accountDomainMap.keySet()) {
            accountsToUpdate.add(new Account(
                Id                      = accountId,
                qst_prm_Email_Domain__c = accountDomainMap.get(accountId)
            ));
        }

        if (!accountsToUpdate.isEmpty()) {
            List<Database.SaveResult> results = Database.update(accountsToUpdate, false);
            for (Database.SaveResult sr : results) {
                if (sr.isSuccess()) {
                    System.debug('Account updated: ' + sr.getId());
                } else {
                    for (Database.Error err : sr.getErrors()) {
                        System.debug('Update failed — Account: ' + sr.getId()
                            + ' | Error: '      + err.getMessage()
                            + ' | StatusCode: ' + err.getStatusCode()
                            + ' | Fields: '     + err.getFields());
                    }
                }
            }
        } else {
            System.debug('No accounts to update — all already had a domain or map was empty.');
        }
    }

    // ── finish ─────────────────────────────────────────────────────────────────
    global void finish(Database.BatchableContext bc) {
        System.debug('Batch finished. ContactIds processed: ' + contactIds);
    }
}
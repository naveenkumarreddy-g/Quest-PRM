@isTest
public class TabPanelControllerTest {
    @isTest static void testGetRecords() {
        // Create test Account records
        Account acc1 = new Account(Name = 'Account 1');
        Account acc2 = new Account(Name = 'Account 2');
        Account acc3 = new Account(Name = 'Account 3');
        Account acc4 = new Account(Name = 'Account 4'); // This will be ignored due to the LIMIT in the SOQL query

        insert new List<Account>{acc1, acc2, acc3, acc4};  // Insert the records

        // Instantiate the controller and call the method
        tabPanelController controller = new tabPanelController();
        List<Account> result = controller.getRecords();

        // Assert that only 3 records are returned (due to the LIMIT 3 in the SOQL query)
        System.assertEquals(3, result.size(), 'The number of accounts returned should be 3.');
        
        // Optionally, check if the records returned are the correct ones
        Set<String> expectedAccountNames = new Set<String>{'Account 1', 'Account 2', 'Account 3'};
        Set<String> returnedAccountNames = new Set<String>();
        for (Account acc : result) {
            returnedAccountNames.add(acc.Name);
        }
        
        System.assertEquals(expectedAccountNames, returnedAccountNames, 'The returned account names should match the expected values.');
    }
}
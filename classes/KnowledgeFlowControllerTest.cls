@isTest
public class KnowledgeFlowControllerTest {

    @isTest
    static void testGetFinishLocation_NullFlow() {
        
        KnowledgeFlowController controller = new KnowledgeFlowController();
        controller.myflow = null;
        String finishLocation = controller.getFinishLocation();

        System.assertEquals(null, finishLocation);
    }

    @isTest
    static void testDoRedirect() {
        // Instantiate the controller
        KnowledgeFlowController controller = new KnowledgeFlowController();

        // Call the doRedirect method
        PageReference pageRef = controller.doRedirect();

        // Assert the expected results
        System.assertNotEquals(null, pageRef, 'Page reference should not be null');
        System.assert(pageRef.getUrl().contains('/lightning/o/Knowledge__kav/list?filterName=__Recent'), 'Page reference should contain the expected URL');
    }}
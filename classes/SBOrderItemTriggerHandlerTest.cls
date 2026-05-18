@IsTest
private class SBOrderItemTriggerHandlerTest {

    @IsTest
    static void resetSegmentDetailsOnOrderItemsBeforeInsertTest() {
        OrderItem oi = new OrderItem();
        oi.SBQQ__SegmentIndex__c = 3;
        oi.SBQQ__SegmentKey__c   = 'SEG-001';

        List<OrderItem> items = new List<OrderItem>{ oi };

        Test.startTest();
        SBOrderItemTriggerHandler.resetSegmentDetailsOnOrderItemsBeforeInsert(items);
        Test.stopTest();

        System.assertEquals(3, oi.SB_SegmentIndex__c);
    }

    @IsTest
    static void resetSegmentDetailsOnOrderItemsTest() {
        OrderItem oi = new OrderItem();
        oi.Id = (Id)('802000000000001AAA');

        oi.SBQQ__Contracted__c = true;
        oi.SB_SegmentIndex__c  = 7;
        oi.SB_SegmentKey__c    = 'SB-SEG-007';

        Map<Id, OrderItem> oldMap = new Map<Id, OrderItem>{
            oi.Id => new OrderItem(
                Id = oi.Id,
                SBQQ__Contracted__c = false
            )
        };

        Test.startTest();
        SBOrderItemTriggerHandler.resetSegmentDetailsOnOrderItems(new List<OrderItem>{ oi }, oldMap);
        Test.stopTest();

        System.assertEquals(7, oi.SBQQ__SegmentIndex__c);
    }
}
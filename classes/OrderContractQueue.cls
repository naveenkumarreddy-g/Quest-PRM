global without sharing class OrderContractQueue implements Queueable{   

	global Id orderId; 

	global OrderContractQueue(Id oId) {
		this.orderId = oId;
	}

	global void execute(QueueableContext context) {

		try {
			// Generate assets
			AssetService.createAssets(orderId);

			//Generate Support Entitlements
			EntitlementService.process(orderId);

			
			// trigger contract creation
			Order o = new Order();
			o.Id = orderId;
			o.SBQQ__Contracted__c=true;
			update o;

		} catch (Exception e){
			System.debug('OrderContractQueue.execute: exception ' + e.getMessage());
			System.debug('OrderContractQueue.execute: exception line ' + e.getLineNumber());
		}

		

	}


	
}
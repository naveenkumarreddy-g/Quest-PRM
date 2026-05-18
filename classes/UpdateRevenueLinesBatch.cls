global class UpdateRevenueLinesBatch implements Database.Batchable<SObject> {
	public final String query;

	public UpdateRevenueLinesBatch(String q){
		query=q;
	}

	public Database.QueryLocator start(Database.BatchableContext BC){
		return Database.getQueryLocator(query);
	}

	public void execute(Database.BatchableContext BC, List<sObject> scope){
		for(sobject s : scope){
			System.debug(s);
		}
	}

	public void finish(Database.BatchableContext BC){
	}
}
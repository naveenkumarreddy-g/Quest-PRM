global with sharing class DiscountMatrix_Scheduler implements Schedulable
{
	global void execute(SchedulableContext SC) 
	{
		Period p = [SELECT startdate, enddate, fullyqualifiedlabel 
					FROM Period where type = 'Quarter' and startdate <= today and enddate >= today limit 1];
		Date[] retDate = new Date[] {p.startdate, p.enddate};

		Id idJob = DiscountMatrix_Batch.runDiscountMatrixBatch_PandP(null, retDate[0], retDate[1]);
	}
}
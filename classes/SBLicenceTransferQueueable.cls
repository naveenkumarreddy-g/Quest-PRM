public with sharing class SBLicenceTransferQueueable  implements Queueable,Database.AllowsCallouts {

    public String reqDataStr;
    
    public SBLicenceTransferQueueable() {}
    public SBLicenceTransferQueueable(String reqDataStr) {
        this.reqDataStr = reqDataStr;
    }
    public void execute(QueueableContext context) { 
        SBLicenceTransferController.tranferAssets(reqDataStr, true);
    }
}
public without sharing class SBAssetModel {
	
        public SBAssetModel(){}
        
        public SBAssetModel(Asset asset){
            this.assetNumber = asset.Name;
            this.assetId = asset.Id;
            this.accountId = asset.AccountId;
            this.accountName = asset.Account.Name;
            this.productCode = asset.Product2.ProductCode;
            this.createdDate = asset.CreatedDate;
            this.quantity = asset.Quantity;
        }
        
        public String assetNumber {get; set;}
        public String assetId {get; set;}
        public String accountId {get; set;}
        public String accountName {get; set;}
        public String productCode {get; set;}
        public DateTime createdDate {get; set;}
        public Double quantity {get; set;}
}
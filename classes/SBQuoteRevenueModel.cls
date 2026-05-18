/**
 * Created by hmudunuri on 12/28/20.
 */

public without sharing class SBQuoteRevenueModel {
    public String renewedSubscriptionId;
    public String renewedAssetId;
    public String renewedSku; 
    public Double originalQuantity;
    public Double assetListPrice; 

    public static List<SBQuoteRevenueModel> parse(String json) {
        return (List<SBQuoteRevenueModel>) System.JSON.deserialize(json, List<SBQuoteRevenueModel>.class);
    }
}
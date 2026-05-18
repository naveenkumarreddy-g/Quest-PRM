// Test Class: OrderContractQueueTest

global without sharing class AssetService {

	public static final String ASSET_CREATION_ONEPER_QL='One per quote line';
	public static final String ASSET_CREATION_ONEPER_UNIT='One per unit';
	
	global static List<Asset> createAssets(String orderId) {
		List<Asset> assetList = new List<Asset>();
		List<OrderItem> orderItemList = SBEntitlementService.filterPSOLines(SBOrderSelector.getOrderItems(orderId));
		List<Asset> assetListPPM = new List<Asset>();
		//Map<String, Double> assetNumberToIdMap = new Map<Double, Id>(); 
		Map<Id, Id> oiParentMap = new Map<Id, Id>();
		Map<Id, Id> oiToAssetMap = new Map<Id, Id>();
		 List<OrderItem> orderItemListRen= new List<OrderItem>();
		boolean updateAssets=false;

        Map<String, Date> segmentKeyToStartDate = new Map<String, Date>();
        Map<String, Date> segmentKeyToEndDate = new Map<String, Date>();
        Map<String, Set<String>> segmentKeyToOrderProdIds = new Map<String, Set<String>>();
        Map<String, String> oiToSegKey = new Map<String, String>();
        
		if (orderItemList.size() > 0) {
			List<Date> ppmDates = new List<Date>();
			for (OrderItem ordItem : orderItemList) {
				String productType = ordItem.SBQQ__QuoteLine__r.SBQQ__Product__r.Product_Type__c;
				if (String.isNotBlank(productType) && productType.contains('LICENSE/PPM')) {
					ppmDates.add(ordItem.EndDate);
				}
			}
			String opportunityId = orderItemList[0].Order.OpportunityId; 
			System.debug('AssetService: createAssets: opportunityId ' + opportunityId);
			//retrieve quote and quote type
			String quoteId = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__c; 
			string quoteType= orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c;
			
		   
			set<string> assetIdsDedup=new set<string>();
            set<string> ppmassetIdsDedup=new set<string>();

			if(String.isNotBlank(quoteType) && (quoteType=='Renewal' || quoteType=='Amendment'))
				updateAssets=true;
            for (OrderItem oi : orderItemList) {
                String segmentKey = String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : oi.SB_SegmentKey__c;
                if(String.isNotBlank(segmentKey)){
                    Date startDate = oi.SBQQ__QuoteLine__r.SBQQ__StartDate__c != null ? oi.SBQQ__QuoteLine__r.SBQQ__StartDate__c : oi.ServiceDate;
                    Date endDate = oi.EndDate;
                    if(startDate != null && (!segmentKeyToStartDate.containsKey(segmentKey) || segmentKeyToStartDate.get(segmentKey) > startDate)){
                        segmentKeyToStartDate.put(segmentKey, startDate);
                    }
                    if(endDate != null && (!segmentKeyToEndDate.containsKey(segmentKey) || segmentKeyToEndDate.get(segmentKey)< endDate)){
                        segmentKeyToEndDate.put(segmentKey, endDate);
                    }
                    if(!segmentKeyToOrderProdIds.containsKey(segmentKey)){
                        segmentKeyToOrderProdIds.put(segmentKey, new Set<String>());
                    }
                    segmentKeyToOrderProdIds.get(segmentKey).add(oi.Id);
                    oiToSegKey.put(oi.Id, segmentKey);
                }
            }
			for (OrderItem oi : orderItemList) {
                //We assume quantities for all segments will be same so we just merge the lines to have single asset. 
                //In case the quantities for each segment will be different, we'll need to handle it accordingly'
                String segmentKey = String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : oi.SB_SegmentKey__c;
                Decimal segmentIndex = oi.SBQQ__QuoteLine__r != null ? oi.SBQQ__QuoteLine__r.SBQQ__SegmentIndex__c : null;
                if(segmentIndex != null && segmentIndex > 1){
                    continue;
                }
                if(String.isNotBlank(segmentKey)){
                    if(segmentKeyToStartDate.containsKey(segmentKey)){
                        oi.ServiceDate = segmentKeyToStartDate.get(segmentKey);
                        oi.SBQQ__QuoteLine__r.SBQQ__StartDate__c = segmentKeyToStartDate.get(segmentKey);
                    }
                    if(segmentKeyToEndDate.containsKey(segmentKey)){
                        oi.EndDate = segmentKeyToEndDate.get(segmentKey);
                    }
                }
				string AssetId= oi.SBQQ__QuoteLine__r.Asset__c;
				String assetCreation = oi.SBQQ__QuoteLine__r.SBQQ__Product__r.Asset_Creation__c;
				Decimal quantity = oi.SBQQ__QuoteLine__r.SBQQ__EffectiveQuantity__c;
				Date endDate = oi.EndDate;

				if (!ppmDates.isEmpty()) {
					System.debug('AssetService: createAssets: ppmDates ' + ppmDates);
					ppmDates.sort();
					endDate = ppmDates.get(ppmDates.size()-1);
				}

				Map<String, Object> assetProductMap = new Map<String, Object>();
				assetProductMap.put('QUANTITY', quantity);
				assetProductMap.put('ENDDATE', endDate);

				System.debug('AssetService: createAssets: assetCreation ' + assetCreation);

				if (String.isNotBlank(assetCreation) &&  String.isBlank(oi.SBQQ__QuoteLine__r.Asset__c)) {
					if (assetCreation == ASSET_CREATION_ONEPER_QL) {
						Asset a = AssetService.createAsset(oi, assetProductMap);

						if (oi.SBQQ__RequiredBy__c != null)
							oiParentMap.put(oi.Id, oi.SBQQ__RequiredBy__c);
						//oi.SBQQ__Asset__c= a.Id;
						//orderItemListRen.add(oi);
						assetList.add(a);
					} else if (assetCreation == ASSET_CREATION_ONEPER_UNIT) {
						for (Integer index=0; index<quantity; index++) {
							assetProductMap.put('QUANTITY', 1.0);
                            asset a= AssetService.createAsset(oi, assetProductMap, (index));
							//assetList.add(AssetService.createAsset(oi, assetProductMap, (index)));
							//oi.SBQQ__Asset__c= a.Id;
							//orderItemListRen.add(oi);
							assetList.add(a);
						}
						/*if(assetList.size()>0){
						  //  oi.SBQQ__Asset__c= assetList[0].Id;
							orderItemListRen.add(oi);
						}*/
							
					}

				} else if (updateAssets && String.isNotBlank(oi.SBQQ__QuoteLine__r.Asset__c)) {
					string lineType=oi.SBQQ__QuoteLine__r.Quote_Line_Type__c; 
					asset RenAsset= AssetService.UpdateAsset(oi, AssetId, lineType);
					oi.SBQQ__Asset__c= AssetId;
					orderItemListRen.add(oi);
					if (LineType!='Forward Maintenance') {
						if (!assetIdsDedup.contains(AssetId)) {
					 		assetList.add(RenAsset);
							assetIdsDedup.add(AssetId);
						}
					} else if (LineType=='Forward Maintenance' && !ppmassetIdsDedup.contains(AssetId)) {
						assetListPPM.add(RenAsset);
                        ppmassetIdsDedup.add(AssetId);
					}
				}
			}
		}

		System.debug('AssetService: createAssets: assetList ' + assetList);
		System.debug('AssetService: createAssets: assetList:count' + assetList.size());

		if (!assetList.isEmpty()) {
			upsert assetList;

			if(assetListPPM.size()>0)
				update assetListPPM;
			
			//if (orderItemListRen.size()>0) {
				try{
					List<OrderItem> oiUpdates = new List<OrderItem>();
					set<string> oiIdsDedup=new set<string>();
					if (!assetList.isEmpty()){
						for (Asset a: assetList){
							if(!oiIdsDedup.contains(a.SBQQ__OrderProduct__c)){
                                if(a.SBQQ__OrderProduct__r.SBQQ__Asset__c== null){
                                    oiUpdates.add(new OrderItem(Id = a.SBQQ__OrderProduct__c, SBQQ__Asset__c = a.Id));
                                    //Make sure we update all segment key OIs with same asset id for relation
                                    if(oiToSegKey.containsKey(a.SBQQ__OrderProduct__c) && segmentKeyToOrderProdIds.containsKey(oiToSegKey.get(a.SBQQ__OrderProduct__c))){
                                        for(String oiId: segmentKeyToOrderProdIds.get(oiToSegKey.get(a.SBQQ__OrderProduct__c))){
                                            if(!oiIdsDedup.contains(oiId)){
                                                oiUpdates.add(new OrderItem(Id = oiId, SBQQ__Asset__c = a.Id));
                                                oiIdsDedup.add(oiId);
                                            }
                                        }
                                    }
                                }
                                System.debug('AssetService: Update Orderlines: OrderNumber ' + a.SBQQ__OrderProduct__c + ' Asset# '+a.Name);
								oiIdsDedup.add(a.SBQQ__OrderProduct__c);
							}
						}
					}
					SBQQ.TriggerControl.disable();
					if(oiUpdates.size()>0)
						update oiUpdates;
					if (orderItemListRen.size()>0)
						update orderItemListRen;
					SBQQ.TriggerControl.enable();
				}Catch (Exception e){
				  SBQQ.TriggerControl.enable();  
				}finally {
                    SBQQ.TriggerControl.enable();
                }
		//	}

			// Attemp to reparent child assets
			if (oiParentMap.size() > 0) {
				List<Asset> updates = new List<Asset>();
				// create oi to asset map
				for (Asset a :assetList)
					oiToAssetMap.put(a.SBQQ__OrderProduct__c, a.Id);

				System.debug('AssetService.createAsset :: oiToAssetMap = ' + oiToAssetMap);

				for (Id oiId : oiParentMap.keySet()) {
					Id parentOiId = oiParentMap.get(oiId);
					if (oiToAssetMap.containsKey(oiId) && oiToAssetMap.containsKey(parentOiId))  {
						Id curAssetID = oiToAssetMap.get(oiId);
						Id parentAssetId = oiToAssetMap.get(parentOiId);
						updates.add(new Asset(Id=curAssetID, SBQQ__RequiredByAsset__c=parentAssetId, SBQQ__RequiredById__c=parentAssetId));
					}
				}
				System.debug('AssetService.createAsset() :: updates = ' + updates);
				if (updates.size() > 0)
					update updates;
			}
			
		}
		return assetList;
	}

	global static Asset createAsset(OrderItem oi, Map<String, Object> assetProductMap) {
		return AssetService.createAsset(oi, assetProductMap, null);
	}

	global static Asset UpdateAsset(OrderItem oi, string AssetId, string lineType){
		Asset RenAsset = new Asset();
		RenAsset.id=AssetId;
		RenAsset.SBQQ__LatestQuoteLine__c = oi.SBQQ__QuoteLine__r.Id;
		RenAsset.Current__c=oi.SBQQ__QuoteLine__r.SBQQ__Quantity__c; 
		RenAsset.AccountId = oi.Order.AccountId;
		RenAsset.End_User_Account__c=oi.SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Account__c;
		RenAsset.End_User_Contact__c = oi.SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Contact__c;
		RenAsset.SBQQ__OrderProduct__c = oi.Id;
		RenAsset.Maint_Curr_Start_Date__c = oi.SBQQ__QuoteLine__r.SBQQ__StartDate__c;
		RenAsset.Maint_End_Date__c=oi.EndDate;
		RenAsset.Price = oi.SBQQ__QuoteLine__r.SBQQ__NetPrice__c;
		
		
		if (LineType=='Forward Maintenance') {
			RenAsset.PPM_Start_Date__c= oi.SBQQ__QuoteLine__r.SBQQ__StartDate__c;
			RenAsset.PPM_Quantity__c= oi.Quantity; 
		}
		return RenAsset;
	}

	global static Asset createAsset(OrderItem oi, Map<String, Object> assetProductMap, Integer assetNumber) {  
		Asset asset = new Asset();
		asset.Name = oi.OrderItemNumber+(assetNumber!=null && assetNumber!=0 ? '_' + assetNumber : '');
		asset.Status = 'Completed';
		asset.AccountId = oi.Order.AccountId;
		asset.Product2Id = oi.SBQQ__QuoteLine__r.SBQQ__Product__r.Id;
		asset.SBQQ__QuoteLine__c = oi.SBQQ__QuoteLine__r.Id;
		asset.SBQQ__LatestQuoteLine__c = oi.SBQQ__QuoteLine__r.Id;
		asset.SBQQ__OrderProduct__c = oi.Id;
		asset.SBQQ__ProductOption__c = oi.SBQQ__QuoteLine__r.SBQQ__ProductOption__c;
		asset.SBQQ__RequiredByProduct__c = oi.SBQQ__QuoteLine__r.SBQQ__RequiredBy__r.SBQQ__Product__c;
		asset.Original_License_Order__c = oi.OrderId;
		Decimal quantity = (Decimal)SSUtil.getValueFromMap(assetProductMap, 'QUANTITY');
		asset.Quantity = quantity;
		asset.Current__c = quantity;
		asset.SBQQ__BundledQuantity__c = quantity;
		asset.SBQQ__ChargeType__c = oi.SBQQ__QuoteLine__r.SBQQ__Product__r.SBQQ__ChargeType__c;
		asset.SBQQ__ListPrice__c = oi.SBQQ__QuoteLine__r.SBQQ__ListPrice__c;
		asset.SBQQ__Number__c = oi.SBQQ__QuoteLine__r.SBQQ__Number__c;
		asset.SBQQ__OptionLevel__c = oi.SBQQ__QuoteLine__r.SBQQ__OptionLevel__c;
		asset.SBQQ__OptionType__c = oi.SBQQ__QuoteLine__r.SBQQ__OptionType__c;
		asset.SBQQ__RegularPrice__c = oi.SBQQ__QuoteLine__r.SBQQ__RegularPrice__c;
		asset.SBQQ__PartnerDiscount__c = oi.SBQQ__QuoteLine__r.SBQQ__PartnerDiscount__c;
		asset.SBQQ__DistributorDiscount__c = oi.SBQQ__QuoteLine__r.SBQQ__DistributorDiscount__c;
		//asset.SBQQ__RequiredByAsset__c = '';
		//asset.SBQQ__RootAsset__c = '';
		//asset.SBQQ__RootId__c = '';
		asset.SBQQ__Discount__c = oi.SBQQ__QuoteLine__r.SBQQ__Discount__c;
		asset.SBQQ__AdditionalDiscountAmount__c = oi.SBQQ__QuoteLine__r.SBQQ__AdditionalDiscountAmount__c;
		asset.SBQQ__Bundled__c = oi.SBQQ__QuoteLine__r.SBQQ__Bundled__c;
		asset.Price = oi.SBQQ__QuoteLine__r.SBQQ__NetPrice__c;
		asset.Maint_Curr_Start_Date__c = oi.SBQQ__QuoteLine__r.SBQQ__StartDate__c;
		asset.Maint_Start_Date__c = oi.SBQQ__QuoteLine__r.SBQQ__StartDate__c;
		Date endDate = (Date)SSUtil.getValueFromMap(assetProductMap, 'ENDDATE');
		asset.Maint_End_Date__c = endDate;
		asset.SBQQ__Bundle__c = oi.SBQQ__QuoteLine__r.SBQQ__Bundle__c;
		asset.SBQQ__Bundled__c = oi.SBQQ__QuoteLine__r.SBQQ__Bundled__c;
		asset.End_User_Account__c=oi.SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Account__c;
		asset.End_User_Contact__c = oi.SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Contact__c;
		asset.Hardware_Serial_Number__c = oi.Hardware_Serial_Number__c; 
		System.debug('SBAssetDomain.createAsset  asset ' + JSON.serialize(asset, true));
		return asset;
	}
}
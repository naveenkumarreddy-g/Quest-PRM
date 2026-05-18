public with sharing class CampaignHelper {
	
	public static void CampaignMemberStatusValues(List<Campaign> lstCMP)
	{
		List<String> lstCMId = new List<string>();
			List<CampaignMemberStatus> lstCMD = new List<CampaignMemberStatus>();
			List<CampaignMemberStatus> lstCMI = new List<CampaignMemberStatus>();
			//List<CampaignMemberStatus> lstCMDL = new List<CampaignMemberStatus>();
			
			for(Campaign c: lstCMP)
				lstCMID.add(c.id);
				
			if(lstCMID.size()>0) 
			{
				for(CampaignMemberStatus CMS: [Select CampaignId, HasResponded, Id, IsDefault, IsDeleted, Label, SortOrder from CampaignMemberStatus where campaignId in : lstCMId])
				{
					if(CMS.Label == 'Sent')
					{						
						lstCMD.add(CMS);						
						CampaignMemberStatus CMSADD1 = new CampaignMemberStatus(CampaignId=CMS.CampaignID, Label='Not Contacted', HasResponded=false, IsDefault = true, SortOrder=3);
						CampaignMemberStatus CMSADD2 = new CampaignMemberStatus(CampaignId=CMS.CampaignID, Label='Contacted', HasResponded=true, IsDefault = false, SortOrder=4);
						CampaignMemberStatus CMSADD3 = new CampaignMemberStatus(CampaignId=CMS.CampaignID, Label='Existing Opportunity', HasResponded=false, IsDefault = false, SortOrder=5);
						CampaignMemberStatus CMSADD4 = new CampaignMemberStatus(CampaignId=CMS.CampaignID, Label='Bad Contact', HasResponded=false, IsDefault = false, SortOrder=6);   
						lstCMI.add(CMSADD1);
						lstCMI.add(CMSADD2);
						lstCMI.add(CMSADD3);
						lstCMI.add(CMSADD4);												   
					}
					else if(CMS.Label == 'Responded')
					    lstCMD.add(CMS);
					//else
						//lstCMD.add(CMS);					
				}				
			}
			
			
			
			if(lstCMI.size()>0)
				insert lstCMI;
			if(lstCMD.size()>0)
			    delete lstCMD;	
	}
}
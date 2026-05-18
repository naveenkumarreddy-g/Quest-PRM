/* 
####################################
Developer Name : Rajesh Thumu
Description: o  Ability for SFDC to detect conflicts when Territory + Account Type + Product Group + Country + State + City + Postal Code + Prefix + Industry + Company Size…all exact matches
ITSM#/Project Name: DSG427903/SRC CONFLICT CHECKER
Test Class Name: SRC_Conflict_Checker_Test
Referenced in : 
Reviewed By:

LDW 1/21/22 adding in sales usd & company size, response routing address, mql type

####################################
*/
global class SRC_Conflict_Checker{
	Map<String,Set<String>>TerritoryUserMap=new Map<String,Set<String>>();
	map<string, string> mqlMap = new map<string, string>();
	map<string, string> objMap = new map<string, string>();
	map<string, string> terrMap = new map<string, string>();
	
	Map<String,Set<String>>Prods=new Map<String,Set<String>>();
	Map<String,string>userSRCmap=new Map<String,string>();
	Map<string,string>srcnamenamemap=new Map<String,String>();

	public Map<String,String> productmatches =new Map<String,String>();

	public Boolean prodflag,terrFlag,objFlag;
	public boolean mqlFlag;
	public static Sales_Rep_Configuration__c instance=null;
	String Matchedsrcs{get;set;}

	map<String,List<String>> terrMapList =new Map<String,List<String>>();
	map<String,List<String>> objMapList =new Map<String,List<String>>();
	map<string, list<string>> mqlmapList = new map<string, list<string>>();
	
	List<Sales_Rep_Configuration__c>srctoUpdate=new List<Sales_Rep_Configuration__c>();
	map<string,String>removesrcname=new Map<String,String>();
	List<Sales_Rep_Configuration__c>srcupdate=new List<Sales_Rep_Configuration__c>();
	Set<String> srcs=new Set<String>();
	
	global void Find_Matching_SRC(List<String> Territorylist,String srcname,string repid,String action,string cws){
		
		system.debug('*** ldw find_matching_src: territoryList = ' + territoryList);
		system.debug('*** ldw find_matching_src: srcName = ' + srcName + ', repId = ' + repId + ', action = ' + action + ', cws = ' + cws);
		
		Prods.clear(); objMap.clear(); terrMap.clear(); mqlmap.clear();
		terrMapList.clear();objMapList.clear();mqlmaplist.clear();
		removesrcname.clear();
		Set<String>AllReps=new Set<String>();
		
		//Get Active users for Each Territory    
		for(UserTerritory2Association a : [SELECT UserId, Territory2.Name FROM UserTerritory2Association  WHERE  user.isActive = true
										   and Territory2.Name IN:Territorylist])
		{
			if(!TerritoryUserMap.KeySet().contains(a.Territory2.Name)){
				TerritoryUserMap.put(a.Territory2.Name,new Set<String>{a.userid});}                  
			else{
				TerritoryUserMap.get(a.Territory2.Name).add(a.userid);
			}
			AllReps.Add(a.userid); 
		}               
		
		system.debug('*** ldw find_matching_src: total users--'+ AllReps);
		
		if(AllReps.size()>0)
			FindProductMatch(srcname,AllReps);
		
		if(productmatches.size()>0) {
			productmatches.put(srcname,repid);
			
			system.debug('*** ldw find_matching_src: conflicts--'+cws);

			if(cws!=null) srcs.addALL(cws.split(';'));
			
			for(Sales_Rep_Configuration__c sr:[select name,id,Conflict_Warning__c from Sales_Rep_Configuration__c where name IN :productmatches.KeySet()]){
				
				if(!srcs.contains(sr.name)||srcs==null) {
					Matchedsrcs='';
					for(String s: productmatches.KeySet()){
						if(s!=sr.name){
							Matchedsrcs+=s+';';
						}  
					}
					if(sr.Conflict_Warning__c==null || sr.conflict_warning__c == ''){
						sr.Conflict_Warning__c=Matchedsrcs;
					}else{
						Matchedsrcs=sr.Conflict_Warning__c+';'+Matchedsrcs;
						sr.Conflict_Warning__c='';
						for(String s:Matchedsrcs.split(';')){
							if(sr.Conflict_Warning__c==null){
								sr.Conflict_Warning__c=s+';';
							}else if(!sr.Conflict_Warning__c.contains(s)){
								sr.Conflict_Warning__c+=s+';';
							}
						}
					} 
				}     
				srctoUpdate.add(sr);
			}
			SalesRep_Config_TriggerHandler.srctriggerflag=true;   
			if(srctoUpdate.size()>0)  Update srctoUpdate;
			if(cws!=null){
				RemoveUnmatchedSRCs(productmatches.KeySet(),srcname,cws);
			}
			
		}
	}  
	
	public void RemoveUnmatchedSRCs(set<String>removesrcname,string srcname,string cws){
		system.debug('*** ldw RemoveUnmatchedSRCs: remove from src--'+ removesrcname); 
		List<Sales_Rep_Configuration__c>srctoUpdate1=new List<Sales_Rep_Configuration__c>();
		String srcname1=srcname+';';
		srcs.addALL(cws.split(';'));
		for(Sales_Rep_Configuration__c sr1:[select name,id,Conflict_Warning__c from Sales_Rep_Configuration__c where name IN :srcs]){
			
			if(sr1.Conflict_Warning__c!=null){
				if(!removesrcname.contains(sr1.name)&&sr1.Conflict_Warning__c.contains(srcname)){
					sr1.Conflict_Warning__c=sr1.Conflict_Warning__c.remove(srcname1);
					srctoUpdate1.add(sr1);
				}
			} 
		}  
		SalesRep_Config_TriggerHandler.srctriggerflag=true;   
		if(srctoUpdate1.size()>0) Update srctoUpdate1;
	}  
	
	public static Sales_Rep_Configuration__c getInstance(String srcname){
		
		if(instance==null) instance=new Sales_Rep_Configuration__c(Id=srcname);
		return instance;
	}
	
	public void FindProductMatch(String srcname,Set<String>prodreps){    
		
		terrMapList.clear();objmapList.clear();mqlmaplist.clear();

		//ProductMapping
		for(User_Mapping_Product__c uMapPrgp : [select id,Product_Group__r.name,Product_Group__c,PI_Primary__c,Product_Interests__c,User__r.name,user__c,
												Sales_Rep_Configuration__r.Sales_Rep_Name__c, Sales_Rep_Configuration__c,Sales_Rep_Configuration__r.name,Sales_Rep_Configuration__r.Assignment_object__c,
												sales_rep_configuration__r.MQL_Type__c
												from User_Mapping_Product__c  
												where User__c=:prodreps 
												order by Product_Group__c])
			
		{ 
            string thisName = uMapPrgp.Sales_Rep_Configuration__r.name;
            
			system.debug('*** ldw FindProductMatch: working on src ' + thisName);   
			system.debug('*** ldw FindProductMatch: srcname ' + srcname);   

			//User SCR Map 
			srcnamenamemap.put(thisName,uMapPrgp.Sales_Rep_Configuration__c);
			userSRCmap.put(thisName,uMapPrgp.Sales_Rep_Configuration__r.Sales_Rep_Name__c);
			
			if(srcname==thisName){	// "this" src values go into lists
				if(uMapPrgp.Sales_Rep_Configuration__r.Assignment_Object__c!=null)
					objMapList.put(thisName,uMapPrgp.Sales_Rep_Configuration__r.Assignment_Object__c.split(';'));
				if(uMapPrgp.Sales_Rep_Configuration__r.mql_type__c != null)
					mqlmaplist.put(thisName,uMapPrgp.Sales_Rep_Configuration__r.mql_Type__c.split(';'));
			}else{	// "other" srcs from the same territory, their values go into just a string
				if(uMapPrgp.Sales_Rep_Configuration__r.Assignment_object__c!=null)
					objMap.put(thisName,uMapPrgp.Sales_Rep_Configuration__r.Assignment_object__c);
				if(uMapPrgp.Sales_Rep_Configuration__r.mql_type__c != null)
					mqlmap.put(thisName,uMapPrgp.Sales_Rep_Configuration__r.mql_type__c);
			}  
			
			if(!Prods.KeySet().Contains(thisName)){
				Prods.put(thisName,new Set<String>{uMapPrgp.Product_Group__c});
			}else{
				Prods.get(thisName).add(uMapPrgp.Product_Group__c);
			}
			
		}

        //territories
        for (src_territory__c terr : [select id, sales_rep_configuration__r.name, territory_name__c from src_territory__c
                                     where sales_rep_configuration__r.name in :userSRCmap.keyset()])
        {
            string thisName = terr.Sales_Rep_Configuration__r.name;
            
            if (srcname==thisName){ //"this" src value goes into list
                if (!terrmaplist.containskey(thisName)) terrMapList.put(thisName, new list<string>());
                terrMapList.get(thisName).add(terr.territory_name__c);
            } else {	//"other" srcs, their values go into just a string
                if (!terrmap.containskey(thisName)) terrMap.put(thisName, '');
                string val = terrMap.get(thisName) + terr.territory_name__c + ';';
                terrMap.put(thisName, val);
            }
        }
        
		//productmatches
		for(String s:userSRCmap.KeySet()){
			system.debug('*** ldw FindProductMatch: products-'+ Prods.get(s).size());   
			prodflag = false;
			terrFlag = false;
			objFlag = false;
			mqlFlag = false;
			
			if(Prods.get(srcname)!=null){
				for(String pr:Prods.get(srcname)){
					if(Prods.get(s).contains(pr)){
						system.debug('*** ldw FindProductMatch: ' + s+'--Products matched');
						prodflag=true;
						break;
					}   
				}  
			}  
			
			//Territory
			if(terrMap!=null && terrMapList.get(srcname)!=null){
				for(String t:terrMapList.get(srcname)){
					if(terrMap.get(s)!=null && terrMap.get(s).contains(t)){
						system.debug('*** ldw FindProductMatch: ' + s+'--Territory Matched');
						terrFlag=true;
						break;
					} 
				}
			} 
			if(terrMap.get(s)== null && terrMapList.get(srcname) == null && terrFlag==false){
				system.debug('*** ldw FindProductMatch: ' + s+'--Territory Matched-null');
				terrFlag=true; 
			}
			
			//Assigment Object
			if(objMap!=null && objMapList.get(srcname)!=null){
				for(String ob:objMapList.get(srcname)){
					if(objMap.get(s)!=null && objMap.get(s).contains(ob)){
						system.debug('*** ldw FindProductMatch: ' + s+'--Assignment Object Matched');
						objFlag=true;
						break;
					}  
				} 
			}  
			if(objMap.get(s)== null && objMapList.get(srcname) == null && objFlag==false){
				system.debug('*** ldw FindProductMatch: ' + s+'--Assignment Object Matched-Null');
				objFlag=true;
				
			}
  
			//MQL Type            
			if(mqlMap!=null && mqlmaplist.get(srcname)!=null){
				for(String cs:mqlmaplist.get(srcname)){
					if(mqlMap.get(s)!=null && mqlMap.get(s).contains(cs)){
						system.debug('*** ldw FindProductMatch: ' + s+'--MQL type Matched');
						mqlflag=true;
						break;
					}  
				} 
			}  

			if(mqlMap.get(s) == null && mqlMaplist.get(srcname) == null && mqlflag==false){
				system.debug('*** ldw FindProductMatch: ' + s+'--MQL type Matched-Null');
				mqlflag=true;
				
			}
			
			system.debug('*** ldw FindProductMatch: ' + s+'--flags--'+prodflag + terrFlag + objFlag + mqlflag);         
			
			if (prodflag && terrFlag && objFlag && mqlFlag && srcname!=s)         
			productmatches.put(s,userSRCmap.get(s));
		}
		
		system.debug('*** ldw FindProductMatch: productmatches'+productmatches);          
		
	}

}
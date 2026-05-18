public class ServiceResourceSearch {
    public class ResourceFilter {
    @invocableVariable
    public list<serviceterritorymember> stmList;
    @invocableVariable
    public List<Skill> skills;
	@invocableVariable
	public double workTypeLevel;
        
    }
    
    public static boolean resourceHasSkills(Id resource, Integer amount_skill_selected, List<ServiceResourceSkill> lst_resource_skill){
        Integer counter = 0;
        for (ServiceResourceSkill resource_skill : lst_resource_skill){
            if(resource == resource_skill.ServiceResourceId){
                counter++;
            }
        }
        if(counter == amount_skill_selected){
            return true;
        }
        return false;
    }
    
    @invocableMethod(label='Service Resource Search')
    public static List<string> ServiceResourceQuery(list<ResourceFilter> inputlist) {
        try {
            set<string> setResourceId = new set<string>();
            set<string> setSkillId = new set<string>();
            set<string> setSTM = new set<string>();
            Map<Id, string> Resource = new Map<Id, string>();
            ResourceFilter SRS= inputlist[0];
            double workTypeLevel = SRS.workTypeLevel;
            for(serviceterritorymember stm : SRS.stmList)
                setSTM.add(stm.id);
            for(Skill sk : SRS.skills)
                setSkillId.add(sk.Id); 
            system.debug('*** Skills: ' + setSkillId);
            system.debug('*** Members: ' + setSTM);
            
            
            if(setSkillId.Size()>0){
                List<ServiceResourceSkill> lst_resource_skill = [select SkillId, SkillLevel, ServiceResourceId from  ServiceResourceSkill where SkillId in : setSkillId and SkillLevel >= : workTypeLevel];
                for(ServiceResourceSkill resource_skill : lst_resource_skill){
                    if(resourceHasSkills(resource_skill.ServiceResourceId,setSkillId.size(),lst_resource_skill)){
                        Resource.put(resource_skill.ServiceResourceId, Id.valueOf(resource_skill.ServiceResourceId));
                    }
                }
            }
            
            
            System.debug(Resource);
            if(setSTM.Size()>0){
                for (ServiceTerritoryMember STMem : [select ServiceResourceId,ServiceTerritoryId from ServiceTerritoryMember where id in : setSTM]){
                    
                    if(Resource.ContainsKey(STMem.ServiceResourceId))
                        setResourceId.add(STMem.ServiceResourceId); 
                    
                }
            }
            
            
            
            system.debug('*** ResourceList: ' + setResourceId);
            system.debug('*** ResourceMap: ' + Resource.values());
            if(setResourceId==null && Resource.Size()>0)
                for (Id ids : Resource.KeySet())
                setResourceId.add(ids);
            System.debug(setResourceId);
            if(setResourceId==null)
                return new list<string>{''};
                    else
                    return new List<string>{String.join(new list<string>(setResourceId),',')};
			} catch(DmlException e) {
				System.debug('The following exception has occurred: ' + e.getMessage());
			}
       		 return new list<string>{''};
	}

}
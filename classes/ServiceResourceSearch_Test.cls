@isTest
public class ServiceResourceSearch_Test {

    public static testmethod void resourceHasSkills(){
        ServiceResource  SR = new ServiceResource();
        sr.Name = userinfo.getLastName();
        sr.RelatedRecordId = userinfo.getUserId();
        //sr.ResourceType='Technician';
        sr.IsActive=true;
        insert sr;
        skill s =[Select id from skill limit 1];
         List<Skill> ls = new  List<Skill>();
        ls.add(s);
        ServiceResourceSkill srk = new ServiceResourceSkill();
        srk.ServiceResourceId = sr.id;
        srk.SkillId = s.id;
        srk.EffectiveStartDate = system.now();
        srk.SkillLevel=20;
        insert srk;
        
        OperatingHours OH = new OperatingHours();
        oh.Name='Africa/Algiers';
        oh.TimeZone='Africa/Algiers';
        insert oh;
        
        ServiceTerritory ST = new ServiceTerritory();
        ST.Name='Algiers';
        ST.OperatingHoursId = oh.id;
        ST.IsActive=true;
        insert ST;
        
        serviceterritorymember stm = new serviceterritorymember();
        stm.TerritoryType='S';
        stm.ServiceTerritoryId = st.id;
        stm.ServiceResourceId = SR.id;
        stm.EffectivestartDate=system.now();
        insert stm;
        list<serviceterritorymember> lstm = new list<serviceterritorymember>();
        lstm.add(stm);
        ServiceResourceSearch.ResourceFilter obj = new ServiceResourceSearch.ResourceFilter();
        obj.stmList = lstm;
        obj.skills = ls;
        obj.workTypeLevel=10;
        List<ServiceResourceSearch.ResourceFilter> lobj = new List<ServiceResourceSearch.ResourceFilter>();    
		lobj.add(obj);
        ServiceResourceSearch.ServiceResourceQuery(lobj);
        
      
    }
}
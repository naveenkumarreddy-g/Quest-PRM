<aura:application extends="force:slds">
  <!-- Create attribute to store lookup value as a sObject--> 
  <aura:attribute name="selectedLookUpRecords" type="sObject[]" default="[]"/>

  <c:MultiSkillSelectLookupCmp objectAPIName="pse__Skill__c"
                               IconName="standard:pse__Skill__c"
                               lstSelectedRecords="{!v.selectedLookUpRecords}"
                               label="Skill and Certifications"/>
   <!-- here c: is org. namespace prefix-->
</aura:application>
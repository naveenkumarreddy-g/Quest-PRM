({
	doInit: function(component, event, helper) {
		//https://stage-supportadmin.webapps.quest.com/myaccount/admingroupiframe?customerid=
		var pageUrl = window.location.href;
		
		console.log(pageUrl);
	},
	recordUpdated: function(component, event, helper) {
		var changeType = event.getParams().changeType;

		if (changeType === "ERROR") { /* handle error; do this first! */ }
		else if (changeType === "LOADED") { 
			
			var c =  component.get('v.contactRecord');
			var pageUrl = window.location.href;

			var url  = 'https://supportadmin.webapps.quest.com/myaccount/admingroupiframe?customerid=';
			if (pageUrl.indexOf('.sandbox.') > -1)
				url = 'https://stage-supportadmin.webapps.quest.com/myaccount/admingroupiframe?customerid='

			url+= c.SFDC_Contact_Id__c;
			component.set('v.url', url);
			component.set('v.loaded', true);

		}
		else if (changeType === "REMOVED") { /* handle record removal */ }
		else if (changeType === "CHANGED") { /* handle record change */ }
	},
	
})
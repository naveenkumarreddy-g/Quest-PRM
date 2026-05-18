/**
 * Created by hmudunuri on 6/23/20.
 */

({
    doInit: function (cmp, event, helper) {
        helper.getAccessInfo(cmp);
    },
    onCancel : function(cmp, event, helper) {
        // Close the action panel
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    }
});
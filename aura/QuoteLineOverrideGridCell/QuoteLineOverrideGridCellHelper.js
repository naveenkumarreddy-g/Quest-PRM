({
    handleChanges : function (cmp) {

        var pval = cmp.get('v.previousValue');
        var val = cmp.get('v.value');
        var changeType ='none';

        if (val == '' && pval != '') {
            changeType='remove';    
        } else if (pval == '' && val != '') {
            changeType='add';
        } else if (pval != val) {
            changeType='update';
        }
        console.log('changeType', changeType);
        cmp.set('v.changeType', changeType);
    },
})
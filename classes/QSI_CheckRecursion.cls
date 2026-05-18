/**
 * @description       : Can be used to keep a trigger from processing
 *                      recursively within the same transaction. 
 *                      just use "if (QSI_CheckRecursion.runOnce()) {...}"
 *                      the first time through in a transaction this will be
 *                      true, all subsequent times it will be false
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 06-15-2021
 * @last modified by  : Michael Allen
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-15-2021   Michael Allen   Initial Version                                   
**/
public with sharing class QSI_CheckRecursion {
    private static boolean run = true;

    public static boolean runOnce() {
        if (run) {
            run = false;
            return true;
        } else {
            return run;
        } 
    } 
  }
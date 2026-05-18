/**
 * Created by Ramesh Bellamkonda on 5/3/2020.
 */

public with sharing class SSGuidUtils {

    /**
    *  Generate version 4 UUID. xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxxxxxx
    *
    * @return String uuid
    */
    public static String getGUID() {
        Blob aesKey = Crypto.generateAESKey(128);
        String hexString = EncodingUtil.convertToHex(aesKey);
        String guid = hexString.substring(0, 8) + '-' + hexString.substring(8, 12) + '-' + hexString.substring(12, 16) + '-' + hexString.substring(16, 20) + '-' + hexString.substring(20);
        return guid;
    }
    
    /**
     * @description Generates Random String
     * @param None
     * @exception None 
     * @returns   Random String
     **/
    public static String generateRandomNumber(Integer len) {
        final String chars = '0123456789';
        String randStr = '';
        String currTimeInMillis = String.valueOf((DateTime.now()).getTime());
        while (randStr.length() < len) {
           Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
           randStr += chars.substring(idx, idx+1);
        }
        return randStr; 
    }

}
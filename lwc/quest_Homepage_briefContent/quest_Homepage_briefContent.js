import { LightningElement } from 'lwc';
import NetworkQuest from "@salesforce/contentAssetUrl/networkquestbluesvg";
import GPSFixedQuest from "@salesforce/contentAssetUrl/gpsfixedquestblue";
//import CertificateQuest from "@salesforce/contentAssetUrl/certificatequestbluesvg";
import DealQuest from "@salesforce/contentAssetUrl/dealteamworkquestbluesvg";
import AmericanExpress from "@salesforce/contentAssetUrl/americanexpresspng";
import Barclays from "@salesforce/contentAssetUrl/barclayspng";
import Ford from "@salesforce/contentAssetUrl/fordpng";
//import Toyota from "@salesforce/contentAssetUrl/toyotapng";

import Mid_Content from '@salesforce/label/c.Partner_Site_Home_Page_Mid_Content';
import Program_1_Title from '@salesforce/label/c.Partner_Site_Home_Page_Program_1_Title';
import Program_2_Title from '@salesforce/label/c.Partner_Site_Home_Page_Program_2_Title';
import Program_3_Title from '@salesforce/label/c.Partner_Site_Home_Page_Program_3_Title';
import Program_4_Title from '@salesforce/label/c.Partner_Site_Home_Page_Program_4_Title';
import Program_1_Content from '@salesforce/label/c.Partner_Site_Home_Page_Program_1_Content';
import Program_2_Content from '@salesforce/label/c.Partner_Site_Home_Page_Program_2_Content';
import Program_3_Content from '@salesforce/label/c.Partner_Site_Home_Page_Program_3_Content';
import Program_4_Content from '@salesforce/label/c.Partner_Site_Home_Page_Program_4_Content';
import Stat_1_Content from '@salesforce/label/c.Partner_Site_Home_Page_Stats_1_Content';
import Stat_2_Content from '@salesforce/label/c.Partner_Site_Home_Page_Stats_2_Content';
import Stat_3_Content from '@salesforce/label/c.Partner_Site_Home_Page_Stats_3_Content';
import Stat_4_Content from '@salesforce/label/c.Partner_Site_Home_Page_Stats_4_Content';
import Partner_Box_1 from '@salesforce/label/c.Partner_Site_Home_Page_Partner_Box_1_Content';
import Partner_Box_2 from '@salesforce/label/c.Partner_Site_Home_Page_Partner_Box_2_Content';
import Partner_Box_3 from '@salesforce/label/c.Partner_Site_Home_Page_Partner_Box_3_Content';
import Partner_Box_4 from '@salesforce/label/c.Partner_Site_Home_Page_Partner_Box_4_Content';
import Brand_Title from '@salesforce/label/c.Partner_Site_Home_Page_Brand_Title';
import APPLY_NOW_BTN from '@salesforce/label/c.Partner_Site_Home_ApplyNow_Btn';
import MSP_BTN from '@salesforce/label/c.Partner_Site_Home_MSP_Btn';
import FIND_PARTNER_BTN from '@salesforce/label/c.Partner_Site_Home_FindPartner_Btn';
import SIGN_IN_BTN from '@salesforce/label/c.Partner_Site_Home_SignIn_Btn';


export default class Quest_Homepage_briefContent extends LightningElement {

    labels = {
        midContent : Mid_Content,
        Program1Title : Program_1_Title,
        Program2Title : Program_2_Title,
        Program3Title : Program_3_Title,
        Program4Title : Program_4_Title,
        Program1Content : Program_1_Content,
        Program2Content : Program_2_Content,
        Program3Content : Program_3_Content,
        Program4Content : Program_4_Content,
        Stat1Content : Stat_1_Content,
        Stat2Content : Stat_2_Content,
        Stat3Content : Stat_3_Content,
        Stat4Content : Stat_4_Content,
        PartnerBox1Content : Partner_Box_1,
        PartnerBox2Content : Partner_Box_2,
        PartnerBox3Content : Partner_Box_3,
        PartnerBox4Content : Partner_Box_4,
        BrandTitle : Brand_Title,
        ApplyNowBtn : APPLY_NOW_BTN,
        MspBtn : MSP_BTN,
        FindPartnerBtn : FIND_PARTNER_BTN,
        SignInBtn : SIGN_IN_BTN
    }

    get NetworkQuestUrl() {
        return NetworkQuest;
    }
    get GPSFixedQuestUrl() {
        return GPSFixedQuest;
    }
    // get CertificateQuestUrl() {
    //     return CertificateQuest;
    // }
    get DealQuestUrl() {
        return DealQuest;
    }
    get AmericanExpresstUrl() {
        return AmericanExpress;
    }
    get BarclaysUrl() {
        return Barclays;
    }
    get FordUrl() {
        return Ford;
    }
    // get ToyotaUrl() {
    //     return Toyota;
    // }
}